import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:ffi/ffi.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium_lib;
// ignore: implementation_imports
import 'package:pdfrx_engine/src/native/worker.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../documents/domain/models/document_item.dart';
import '../../../documents/domain/repositories/document_repository.dart';
import '../../domain/models/editor_element.dart';
import '../../domain/utils/pdf_coordinate_converter.dart';

typedef _NativeWriteBlock = Int Function(
  Pointer<pdfium_lib.FPDF_FILEWRITE_> self,
  Pointer<Void> data,
  UnsignedLong size,
);

/// Exports an edited PDF by modifying a loaded copy of the **original** PDF
/// using PDFium (MIT / BSD-3-Clause) and saving a brand-new file in GED's
/// `edited` directory without altering the original file.
class PdfExportService {
  PdfExportService({
    required this._storageService,
    required this._documentRepository,
    DateTime Function()? clock,
    String Function()? idGenerator,
    pdfium_lib.PDFium? pdfium,
  })  : _clock = clock ?? DateTime.now,
        _idGenerator = idGenerator ?? IdGenerator.next,
        _injectedPdfium = pdfium;

  final LocalStorageService _storageService;
  final DocumentRepository _documentRepository;
  final DateTime Function() _clock;
  final String Function() _idGenerator;
  final pdfium_lib.PDFium? _injectedPdfium;

  static pdfium_lib.PDFium? _cachedPdfium;
  static bool _libraryInitialized = false;

  /// Applies [elements] to [document.originalFilePath], writes a new PDF into
  /// GED's private `edited` directory, updates Drift metadata, and returns the
  /// updated [DocumentItem].
  Future<DocumentItem> exportEditedPdf({
    required DocumentItem document,
    required List<EditorElement> elements,
    String? formSessionJson,
    bool flattenAcroForms = false,
  }) async {
    AppLogger.info(
      'Starting PDF export: id=${document.id}, elements=${elements.length}',
      name: 'GED.Export',
    );

    final sourceFile = File(document.originalFilePath);
    if (!await sourceFile.exists()) {
      throw const StorageException(
        'The original PDF file could not be found on this device.',
      );
    }

    final dirs = await _storageService.initialize();
    final exportId = _idGenerator();
    final outputFileName = '${document.id}_edited_$exportId.pdf';
    final tempPath = p.join(dirs.temp.path, 'export_$outputFileName.tmp');
    final targetPath = p.join(dirs.editedPdfs.path, outputFileName);
    final tempFile = File(tempPath);

    // Pre-decode signature images on Dart side before entering PDFium FFI section.
    final decodedImages = <String, _RawBgraImage>{};
    for (final element in elements) {
      final path = element.imagePath;
      if (!element.type.isSignature ||
          path == null ||
          decodedImages.containsKey(path)) {
        continue;
      }
      decodedImages[path] = await _decodeSignatureToBgra(path);
    }

    final payload = _ExportJobPayload(
      sourcePath: document.originalFilePath,
      tempPath: tempPath,
      elements: [
        for (final e in elements)
          _SerializableElement(
            pageIndex: e.pageIndex,
            x: e.x,
            y: e.y,
            width: e.width,
            height: e.height,
            type: e.type,
            text: e.text,
            imagePath: e.imagePath,
            fontSize: e.fontSize,
            colorValue: e.colorValue,
          ),
      ],
      decodedImages: decodedImages,
      flattenAcroForms: flattenAcroForms,
    );

    try {
      final injected = _injectedPdfium;
      final pageCount = injected != null
          ? _runPdfiumExport(payload, injected)
          : await BackgroundWorker.compute(
              (job) => _runPdfiumExport(job, _getWorkerPdfium()),
              payload,
            );

      final targetFile = await _moveSafely(tempFile, targetPath);
      final fileSize = await targetFile.length();
      final now = _clock();

      final updated = DocumentItem(
        id: document.id,
        title: document.title,
        originalFilePath: document.originalFilePath,
        editedFilePath: targetFile.path,
        exportedFilePath: document.exportedFilePath,
        thumbnailPath: document.thumbnailPath,
        pageCount: pageCount,
        fileSizeBytes: fileSize,
        status: DocumentStatus.edited,
        createdAt: document.createdAt,
        updatedAt: now,
        lastOpenedAt: now,
        annotationsJson: EditorElement.encodeList(elements),
        formSessionJson: formSessionJson ?? document.formSessionJson,
      );

      await _documentRepository.save(updated);
      AppLogger.info(
        'PDF exported successfully: id=${updated.id}, editedPath="${updated.editedFilePath}", bytes=$fileSize',
        name: 'GED.Export',
      );
      return updated;
    } on AppException catch (error, stackTrace) {
      AppLogger.error(
        'PDF export failed: ${error.message}',
        error: error,
        stackTrace: stackTrace,
        name: 'GED.Export',
      );
      await _safeDelete(tempFile);
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'PDF export unexpected error',
        error: error,
        stackTrace: stackTrace,
        name: 'GED.Export',
      );
      await _safeDelete(tempFile);
      throw StorageException('Could not save the edited PDF.', cause: error);
    }
  }

  static pdfium_lib.PDFium _getWorkerPdfium() {
    final instance = _cachedPdfium ??= pdfium_lib.getPdfium();
    if (!_libraryInitialized) {
      instance.FPDF_InitLibrary();
      _libraryInitialized = true;
    }
    return instance;
  }

  /// Runs synchronously inside `pdfrx`'s [BackgroundWorker] isolate so PDFium
  /// native font-mapper callbacks stay on the isolate that registered them.
  static int _runPdfiumExport(
    _ExportJobPayload payload,
    pdfium_lib.PDFium pdfium,
  ) {
    final grouped = <int, List<_SerializableElement>>{};
    for (final element in payload.elements) {
      grouped.putIfAbsent(element.pageIndex, () => []).add(element);
    }

    final pathPtr = payload.sourcePath.toNativeUtf8();
    pdfium_lib.FPDF_DOCUMENT pdfDoc = nullptr;
    final nativeBuffers = <Pointer<NativeType>>[];
    final bitmapsToDestroy = <pdfium_lib.FPDF_BITMAP>[];
    RandomAccessFile? raf;
    Pointer<pdfium_lib.FPDF_FILEWRITE_>? fileWritePtr;
    NativeCallable<_NativeWriteBlock>? writeCallable;

    try {
      pdfDoc = pdfium.FPDF_LoadDocument(pathPtr.cast<Char>(), nullptr);
      if (pdfDoc == nullptr) {
        final errCode = pdfium.FPDF_GetLastError();
        if (errCode == 4) {
          // FPDF_ERR_PASSWORD
          throw const StorageException(
            'This PDF is password-protected and cannot be edited.',
          );
        }
        if (errCode == 3 || errCode == 5) {
          // FPDF_ERR_FORMAT / FPDF_ERR_SECURITY
          throw const StorageException(
            'This PDF appears to be damaged or uses unsupported security.',
          );
        }
        throw const StorageException(
          'Could not open the original PDF for editing.',
        );
      }

      final pageCount = pdfium.FPDF_GetPageCount(pdfDoc);
      for (final entry in grouped.entries) {
        final pageIndex = entry.key;
        if (pageIndex < 0 || pageIndex >= pageCount) {
          continue;
        }

        final page = pdfium.FPDF_LoadPage(pdfDoc, pageIndex);
        if (page == nullptr) {
          continue;
        }

        try {
          // Flatten existing AcroForm widgets before stamping new content so
          // filled values are never hidden underneath interactive annotations.
          if (payload.flattenAcroForms) {
            pdfium.FPDFPage_Flatten(page, pdfium_lib.FLAT_NORMALDISPLAY);
          }

          final pageW = pdfium.FPDF_GetPageWidthF(page);
          final pageH = pdfium.FPDF_GetPageHeightF(page);
          final rotation = pdfium.FPDFPage_GetRotation(page);

          for (final element in entry.value) {
            final pdfRect = PdfCoordinateConverter.displayRectToPdfRect(
              displayRect: Rect.fromLTWH(
                element.x,
                element.y,
                element.width,
                element.height,
              ),
              unrotatedPageWidth: pageW,
              unrotatedPageHeight: pageH,
              rotationQuarterTurns: rotation,
            );

            switch (element.type) {
              case EditorElementType.text:
              case EditorElementType.date:
                _insertTextElementStatic(
                  pdfium: pdfium,
                  doc: pdfDoc,
                  page: page,
                  element: element,
                  pdfRect: pdfRect,
                );
              case EditorElementType.checkmark:
                _insertCheckmarkElementStatic(
                  pdfium: pdfium,
                  page: page,
                  element: element,
                  pdfRect: pdfRect,
                );
              case EditorElementType.radioMark:
                _insertRadioMarkElementStatic(
                  pdfium: pdfium,
                  page: page,
                  element: element,
                  pdfRect: pdfRect,
                );
              case EditorElementType.drawnSignature:
              case EditorElementType.importedSignature:
                final rawImage = payload.decodedImages[element.imagePath];
                if (rawImage != null) {
                  _insertImageElementStatic(
                    pdfium: pdfium,
                    doc: pdfDoc,
                    page: page,
                    rawImage: rawImage,
                    pdfRect: pdfRect,
                    nativeBuffers: nativeBuffers,
                    bitmapsToDestroy: bitmapsToDestroy,
                  );
                }
            }
          }

          pdfium.FPDFPage_GenerateContent(page);
        } finally {
          pdfium.FPDF_ClosePage(page);
        }
      }

      raf = File(payload.tempPath).openSync(mode: FileMode.write);
      Object? writeError;

      int onWriteBlock(
        Pointer<pdfium_lib.FPDF_FILEWRITE_> self,
        Pointer<Void> data,
        int size,
      ) {
        if (writeError != null || size <= 0) {
          return writeError == null ? 1 : 0;
        }
        try {
          final view = data.cast<Uint8>().asTypedList(size);
          raf!.writeFromSync(view);
          return 1;
        } catch (err) {
          writeError = err;
          return 0;
        }
      }

      writeCallable = NativeCallable<_NativeWriteBlock>.isolateLocal(
        onWriteBlock,
        exceptionalReturn: 0,
      );
      fileWritePtr = calloc<pdfium_lib.FPDF_FILEWRITE_>();
      fileWritePtr.ref.version = 1;
      fileWritePtr.ref.WriteBlock = writeCallable.nativeFunction;

      final ok = pdfium.FPDF_SaveAsCopy(pdfDoc, fileWritePtr, 0);
      raf.flushSync();
      raf.closeSync();
      raf = null;

      if (ok == 0 || writeError != null) {
        throw StorageException(
          'Failed to write the edited PDF file.',
          cause: writeError,
        );
      }

      return pageCount;
    } finally {
      if (raf != null) {
        try {
          raf.closeSync();
        } catch (_) {}
      }
      writeCallable?.close();
      if (fileWritePtr != null) {
        calloc.free(fileWritePtr);
      }
      for (final bitmap in bitmapsToDestroy) {
        pdfium.FPDFBitmap_Destroy(bitmap);
      }
      for (final buf in nativeBuffers) {
        calloc.free(buf);
      }
      if (pdfDoc != nullptr) {
        pdfium.FPDF_CloseDocument(pdfDoc);
      }
      calloc.free(pathPtr);
    }
  }

  static void _insertTextElementStatic({
    required pdfium_lib.PDFium pdfium,
    required pdfium_lib.FPDF_DOCUMENT doc,
    required pdfium_lib.FPDF_PAGE page,
    required _SerializableElement element,
    required Rect pdfRect,
  }) {
    final content = (element.text ?? '').trim();
    if (content.isEmpty) {
      return;
    }

    final fontPtr = 'Helvetica'.toNativeUtf8();
    try {
      final fontSize = element.fontSize.clamp(6.0, 96.0);
      final lineHeight = fontSize * 1.25;
      final wrappedLines = _wrapTextToWidth(
        text: content,
        maxWidthPt: pdfRect.width,
        fontSize: fontSize,
      );

      final a = (element.colorValue >> 24) & 0xFF;
      final r = (element.colorValue >> 16) & 0xFF;
      final g = (element.colorValue >> 8) & 0xFF;
      final b = element.colorValue & 0xFF;

      for (var i = 0; i < wrappedLines.length; i++) {
        final line = wrappedLines[i];
        if (line.isEmpty) {
          continue;
        }
        final textObj = pdfium.FPDFPageObj_NewTextObj(
          doc,
          fontPtr.cast<Char>(),
          fontSize,
        );
        if (textObj == nullptr) {
          continue;
        }

        final widePtr = line.toNativeUtf16();
        try {
          pdfium.FPDFText_SetText(
            textObj,
            widePtr.cast<pdfium_lib.FPDF_WCHAR>(),
          );
          pdfium.FPDFPageObj_SetFillColor(textObj, r, g, b, a);

          final baselineY =
              pdfRect.bottom - (fontSize * 0.85) - (i * lineHeight);
          pdfium.FPDFPageObj_Transform(
            textObj,
            1,
            0,
            0,
            1,
            pdfRect.left,
            baselineY,
          );
          pdfium.FPDFPage_InsertObject(page, textObj);
        } finally {
          calloc.free(widePtr);
        }
      }
    } finally {
      calloc.free(fontPtr);
    }
  }

  /// Word-wraps paragraphs using approximate Helvetica glyph widths so exported
  /// text stays inside [maxWidthPt] instead of overflowing onto one long line.
  static List<String> _wrapTextToWidth({
    required String text,
    required double maxWidthPt,
    required double fontSize,
  }) {
    final safeWidth = maxWidthPt > fontSize ? maxWidthPt : fontSize * 2;
    final result = <String>[];

    double estimateWidth(String value) {
      var units = 0.0;
      for (final code in value.runes) {
        final ch = String.fromCharCode(code);
        if (ch == ' ' || ch == 'i' || ch == 'l' || ch == 'I' || ch == '.' || ch == ',' || ch == ':') {
          units += 0.28;
        } else if (ch == 'm' || ch == 'w' || ch == 'M' || ch == 'W') {
          units += 0.82;
        } else if (code >= 65 && code <= 90) {
          units += 0.64;
        } else {
          units += 0.52;
        }
      }
      return units * fontSize;
    }

    for (final paragraph in text.split('\n')) {
      final trimmedParagraph = paragraph.trimRight();
      if (trimmedParagraph.isEmpty) {
        result.add('');
        continue;
      }

      final words = trimmedParagraph.split(RegExp(r'\s+'));
      var currentLine = '';

      for (final word in words) {
        if (word.isEmpty) {
          continue;
        }
        final candidate = currentLine.isEmpty ? word : '$currentLine $word';
        if (estimateWidth(candidate) <= safeWidth) {
          currentLine = candidate;
          continue;
        }

        if (currentLine.isNotEmpty) {
          result.add(currentLine);
          currentLine = '';
        }

        // Break very long single words/tokens across lines so nothing clips off-page.
        if (estimateWidth(word) <= safeWidth) {
          currentLine = word;
        } else {
          var chunk = '';
          for (final rune in word.runes) {
            final char = String.fromCharCode(rune);
            final next = '$chunk$char';
            if (chunk.isNotEmpty && estimateWidth(next) > safeWidth) {
              result.add(chunk);
              chunk = char;
            } else {
              chunk = next;
            }
          }
          currentLine = chunk;
        }
      }

      if (currentLine.isNotEmpty) {
        result.add(currentLine);
      }
    }

    return result;
  }

  static void _insertCheckmarkElementStatic({
    required pdfium_lib.PDFium pdfium,
    required pdfium_lib.FPDF_PAGE page,
    required _SerializableElement element,
    required Rect pdfRect,
  }) {
    final left = pdfRect.left;
    final bottom = pdfRect.top; // Rect.fromLTWH stores PDF bottom in .top
    final w = pdfRect.width;
    final h = pdfRect.height;

    final startX = left + w * 0.16;
    final startY = bottom + h * 0.48;
    final midX = left + w * 0.40;
    final midY = bottom + h * 0.22;
    final endX = left + w * 0.85;
    final endY = bottom + h * 0.78;

    final pathObj = pdfium.FPDFPageObj_CreateNewPath(startX, startY);
    if (pathObj == nullptr) {
      return;
    }

    final a = (element.colorValue >> 24) & 0xFF;
    final r = (element.colorValue >> 16) & 0xFF;
    final g = (element.colorValue >> 8) & 0xFF;
    final b = element.colorValue & 0xFF;

    pdfium.FPDFPath_LineTo(pathObj, midX, midY);
    pdfium.FPDFPath_LineTo(pathObj, endX, endY);
    pdfium.FPDFPageObj_SetStrokeColor(pathObj, r, g, b, a);
    pdfium.FPDFPageObj_SetStrokeWidth(pathObj, (w < h ? w : h) * 0.12);
    pdfium.FPDFPath_SetDrawMode(pathObj, pdfium_lib.FPDF_FILLMODE_NONE, 1);
    pdfium.FPDFPage_InsertObject(page, pathObj);
  }

  static void _insertRadioMarkElementStatic({
    required pdfium_lib.PDFium pdfium,
    required pdfium_lib.FPDF_PAGE page,
    required _SerializableElement element,
    required Rect pdfRect,
  }) {
    final cx = pdfRect.left + pdfRect.width / 2;
    final cy = pdfRect.top + pdfRect.height / 2; // Rect.fromLTWH stores PDF bottom in .top
    final minDim =
        pdfRect.width < pdfRect.height ? pdfRect.width : pdfRect.height;
    final r = minDim * 0.30;
    const k = 0.5522847498; // cubic Bezier circle approximation

    final pathObj = pdfium.FPDFPageObj_CreateNewPath(cx + r, cy);
    if (pathObj == nullptr) {
      return;
    }

    final a = (element.colorValue >> 24) & 0xFF;
    final red = (element.colorValue >> 16) & 0xFF;
    final g = (element.colorValue >> 8) & 0xFF;
    final b = element.colorValue & 0xFF;

    pdfium.FPDFPath_BezierTo(pathObj, cx + r, cy + r * k, cx + r * k, cy + r, cx, cy + r);
    pdfium.FPDFPath_BezierTo(pathObj, cx - r * k, cy + r, cx - r, cy + r * k, cx - r, cy);
    pdfium.FPDFPath_BezierTo(pathObj, cx - r, cy - r * k, cx - r * k, cy - r, cx, cy - r);
    pdfium.FPDFPath_BezierTo(pathObj, cx + r * k, cy - r, cx + r, cy - r * k, cx + r, cy);
    pdfium.FPDFPath_Close(pathObj);
    pdfium.FPDFPageObj_SetFillColor(pathObj, red, g, b, a);
    pdfium.FPDFPath_SetDrawMode(pathObj, pdfium_lib.FPDF_FILLMODE_WINDING, 0);
    pdfium.FPDFPage_InsertObject(page, pathObj);
  }

  static void _insertImageElementStatic({
    required pdfium_lib.PDFium pdfium,
    required pdfium_lib.FPDF_DOCUMENT doc,
    required pdfium_lib.FPDF_PAGE page,
    required _RawBgraImage rawImage,
    required Rect pdfRect,
    required List<Pointer<NativeType>> nativeBuffers,
    required List<pdfium_lib.FPDF_BITMAP> bitmapsToDestroy,
  }) {
    final byteCount = rawImage.bgraBytes.length;
    final buffer = calloc<Uint8>(byteCount);
    buffer.asTypedList(byteCount).setAll(0, rawImage.bgraBytes);
    nativeBuffers.add(buffer);

    final bitmap = pdfium.FPDFBitmap_CreateEx(
      rawImage.width,
      rawImage.height,
      pdfium_lib.FPDFBitmap_BGRA,
      buffer.cast<Void>(),
      rawImage.width * 4,
    );
    if (bitmap == nullptr) {
      return;
    }
    bitmapsToDestroy.add(bitmap);

    final imageObj = pdfium.FPDFPageObj_NewImageObj(doc);
    if (imageObj == nullptr) {
      return;
    }

    final pagePtr = calloc<pdfium_lib.FPDF_PAGE>();
    pagePtr.value = page;
    try {
      pdfium.FPDFImageObj_SetBitmap(pagePtr, 1, imageObj, bitmap);
    } finally {
      calloc.free(pagePtr);
    }

    // Preserve aspect ratio identically to Flutter's BoxFit.contain preview
    // so stretched bounding boxes never distort or enlarge the signature.
    final boxW = pdfRect.width;
    final boxH = pdfRect.height;
    final bottom = pdfRect.top; // Rect.fromLTWH stores PDF bottom in .top
    final imgAspect = rawImage.width / rawImage.height;
    final boxAspect = boxW / boxH;

    late final double drawW;
    late final double drawH;
    if (imgAspect > boxAspect) {
      drawW = boxW;
      drawH = boxW / imgAspect;
    } else {
      drawH = boxH;
      drawW = boxH * imgAspect;
    }

    final drawLeft = pdfRect.left + (boxW - drawW) / 2;
    final drawBottom = bottom + (boxH - drawH) / 2;

    pdfium.FPDFImageObj_SetMatrix(
      imageObj,
      drawW,
      0,
      0,
      drawH,
      drawLeft,
      drawBottom,
    );
    pdfium.FPDFPage_InsertObject(page, imageObj);
  }

  Future<_RawBgraImage> _decodeSignatureToBgra(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw StorageException('Signature image not found: $imagePath');
    }

    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const StorageException('Could not decode signature image.');
    }

    // Cap oversized imported signature images to keep exported PDFs lightweight.
    final resized = (decoded.width > 1200 || decoded.height > 600)
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height * 2 ? 1200 : null,
            height: decoded.width < decoded.height * 2 ? 600 : null,
            interpolation: img.Interpolation.average,
          )
        : decoded;

    final rgba = resized.convert(numChannels: 4);
    final bgra = Uint8List(rgba.width * rgba.height * 4);
    var offset = 0;

    for (var y = 0; y < rgba.height; y++) {
      for (var x = 0; x < rgba.width; x++) {
        final pixel = rgba.getPixel(x, y);
        bgra[offset++] = pixel.b.toInt();
        bgra[offset++] = pixel.g.toInt();
        bgra[offset++] = pixel.r.toInt();
        bgra[offset++] = pixel.a.toInt();
      }
    }

    return _RawBgraImage(
      width: rgba.width,
      height: rgba.height,
      bgraBytes: bgra,
    );
  }

  Future<File> _moveSafely(File source, String targetPath) async {
    final target = File(targetPath);
    if (await target.exists()) {
      throw const StorageException(
        'An exported PDF with the same name already exists.',
      );
    }
    try {
      return await source.rename(targetPath);
    } on FileSystemException {
      final copied = await source.copy(targetPath);
      await _safeDelete(source);
      return copied;
    }
  }

  Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}

class _RawBgraImage {
  const _RawBgraImage({
    required this.width,
    required this.height,
    required this.bgraBytes,
  });

  final int width;
  final int height;
  final Uint8List bgraBytes;
}

class _SerializableElement {
  const _SerializableElement({
    required this.pageIndex,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.type,
    required this.text,
    required this.imagePath,
    required this.fontSize,
    required this.colorValue,
  });

  final int pageIndex;
  final double x;
  final double y;
  final double width;
  final double height;
  final EditorElementType type;
  final String? text;
  final String? imagePath;
  final double fontSize;
  final int colorValue;
}

class _ExportJobPayload {
  const _ExportJobPayload({
    required this.sourcePath,
    required this.tempPath,
    required this.elements,
    required this.decodedImages,
    this.flattenAcroForms = false,
  });

  final String sourcePath;
  final String tempPath;
  final List<_SerializableElement> elements;
  final Map<String, _RawBgraImage> decodedImages;
  final bool flattenAcroForms;
}

