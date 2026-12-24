import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium_lib;
// ignore: implementation_imports
import 'package:pdfrx_engine/src/native/worker.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/models/detected_form_field.dart';
import '../../domain/services/form_detection_engine.dart';
import '../../domain/services/ocr_layout_mapper.dart';

/// On-device OCR fallback detector for **scanned / image-only PDF pages**.
///
/// Runs 100% locally via `google_mlkit_text_recognition` (bundled Latin model,
/// zero internet access required) and feeds recognized words into the exact same
/// [LayoutPageAnalyzer] heuristics used for digital PDFs.
///
/// Only runs on pages that:
/// 1. Were not already claimed by [NativeAcroFormDetector] or
///    [DigitalLayoutDetector].
/// 2. Have fewer than [_minDigitalTextChars] selectable text characters (so
///    normal digital pages never waste CPU or battery).
class OcrFormDetector implements FormFieldDetector {
  OcrFormDetector({
    this.maxPagesToOcr = 10,
    this.maxBitmapDimensionPx = 1600,
    pdfium_lib.PDFium? pdfium,
  }) : _injectedPdfium = pdfium;

  static const int _minDigitalTextChars = 20;

  /// Hard cap so opening a large scanned book never stalls the device.
  final int maxPagesToOcr;

  /// Maximum rendered edge in pixels (~150 DPI on A4/Letter, ~3 MB RAM).
  final int maxBitmapDimensionPx;

  final pdfium_lib.PDFium? _injectedPdfium;

  static pdfium_lib.PDFium? _cachedPdfium;
  static bool _libraryInitialized = false;

  @override
  FormDetectionSource get source => FormDetectionSource.ocrLayout;

  @override
  Future<List<DetectedFormField>> detectFields(
    String pdfFilePath, {
    Set<int> skipPages = const {},
  }) async {
    // ML Kit is mobile-only; desktop/host test runs gracefully skip OCR.
    if (!Platform.isAndroid && !Platform.isIOS) {
      return const [];
    }

    final file = File(pdfFilePath);
    if (!await file.exists()) {
      return const [];
    }

    final candidatePages = await _findScannedPages(
      pdfFilePath,
      skipPages: skipPages,
    );
    if (candidatePages.isEmpty) {
      return const [];
    }

    final limitedPages = candidatePages.take(maxPagesToOcr).toList();
    final results = <DetectedFormField>[];
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      for (final pageIndex in limitedPages) {
        final rendered = await _renderPageToTempPng(pdfFilePath, pageIndex);
        if (rendered == null) {
          continue;
        }
        final tempFile = File(rendered.pngPath);
        try {
          final inputImage = InputImage.fromFilePath(rendered.pngPath);
          final recognized = await recognizer.processImage(inputImage);

          final words = <OcrWord>[];
          for (final block in recognized.blocks) {
            for (final line in block.lines) {
              for (final element in line.elements) {
                if (element.text.trim().isNotEmpty) {
                  words.add(
                    OcrWord(
                      text: element.text,
                      boundingBox: element.boundingBox,
                    ),
                  );
                }
              }
            }
          }

          final pageFields = OcrLayoutMapper.analyzeOcrPage(
            pageIndex: pageIndex,
            words: words,
            imageWidth: rendered.imageWidth.toDouble(),
            imageHeight: rendered.imageHeight.toDouble(),
            pageWidthPt: rendered.displayPageWidthPt,
            pageHeightPt: rendered.displayPageHeightPt,
            horizontalLines: rendered.horizontalLines,
          );
          results.addAll(pageFields);
        } on MissingPluginException {
          AppLogger.info(
            'ML Kit plugin unavailable; skipping OCR scan.',
            name: 'GED.SmartForms',
          );
          return const [];
        } catch (error, stackTrace) {
          AppLogger.error(
            'OCR failed on page ${pageIndex + 1} of "$pdfFilePath"',
            error: error,
            stackTrace: stackTrace,
            name: 'GED.SmartForms',
          );
        } finally {
          await _safeDeleteDir(tempFile.parent);
        }
      }

      AppLogger.info(
        'OCR scan finished: path="$pdfFilePath", scannedPages=${limitedPages.length}, fields=${results.length}',
        name: 'GED.SmartForms',
      );
      return results;
    } finally {
      try {
        await recognizer.close();
      } catch (_) {}
    }
  }

  Future<List<int>> _findScannedPages(
    String pdfFilePath, {
    required Set<int> skipPages,
  }) async {
    try {
      final job = _FindScannedJob(
        filePath: pdfFilePath,
        skipPages: skipPages.toList(),
        minTextChars: _minDigitalTextChars,
      );
      final injected = _injectedPdfium;
      return injected != null
          ? _findScannedPagesPdfium(job, injected)
          : await BackgroundWorker.compute(
              (payload) => _findScannedPagesPdfium(payload, _getWorkerPdfium()),
              job,
            );
    } catch (_) {
      return const [];
    }
  }

  Future<_RenderedPageResult?> _renderPageToTempPng(
    String pdfFilePath,
    int pageIndex,
  ) async {
    final tempDir = await Directory.systemTemp.createTemp('veloleaf_ocr_');
    final pngPath = p.join(tempDir.path, 'page_$pageIndex.png');
    try {
      final job = _RenderPageJob(
        filePath: pdfFilePath,
        pageIndex: pageIndex,
        outputPngPath: pngPath,
        maxDimensionPx: maxBitmapDimensionPx,
      );
      final injected = _injectedPdfium;
      final result = injected != null
          ? _renderPagePdfium(job, injected)
          : await BackgroundWorker.compute(
              (payload) => _renderPagePdfium(payload, _getWorkerPdfium()),
              job,
            );
      if (result == null) {
        await _safeDeleteDir(tempDir);
      }
      return result;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed rendering page ${pageIndex + 1} for OCR',
        error: error,
        stackTrace: stackTrace,
        name: 'GED.SmartForms',
      );
      await _safeDeleteDir(tempDir);
      return null;
    }
  }

  static Future<void> _safeDeleteDir(Directory dir) async {
    try {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {}
  }

  static pdfium_lib.PDFium _getWorkerPdfium() {
    final instance = _cachedPdfium ??= pdfium_lib.getPdfium();
    if (!_libraryInitialized) {
      instance.FPDF_InitLibrary();
      _libraryInitialized = true;
    }
    return instance;
  }

  static List<int> _findScannedPagesPdfium(
    _FindScannedJob job,
    pdfium_lib.PDFium pdfium,
  ) {
    final skipSet = job.skipPages.toSet();
    final pathPtr = job.filePath.toNativeUtf8();
    pdfium_lib.FPDF_DOCUMENT doc = nullptr;
    final scanned = <int>[];

    try {
      doc = pdfium.FPDF_LoadDocument(pathPtr.cast<Char>(), nullptr);
      if (doc == nullptr) {
        return const [];
      }
      final pageCount = pdfium.FPDF_GetPageCount(doc);
      for (var pageIndex = 0; pageIndex < pageCount; pageIndex++) {
        if (skipSet.contains(pageIndex)) {
          continue;
        }
        final page = pdfium.FPDF_LoadPage(doc, pageIndex);
        if (page == nullptr) {
          continue;
        }
        pdfium_lib.FPDF_TEXTPAGE textPage = nullptr;
        try {
          textPage = pdfium.FPDFText_LoadPage(page);
          var visibleChars = 0;
          if (textPage != nullptr) {
            final total = pdfium.FPDFText_CountChars(textPage);
            final limit = total > 200 ? 200 : total;
            for (var i = 0; i < limit; i++) {
              final code = pdfium.FPDFText_GetUnicode(textPage, i);
              if (code > 32 && code != 0xFFFE) {
                visibleChars++;
                if (visibleChars >= job.minTextChars) {
                  break;
                }
              }
            }
          }
          if (visibleChars < job.minTextChars) {
            scanned.add(pageIndex);
          }
        } finally {
          if (textPage != nullptr) {
            pdfium.FPDFText_ClosePage(textPage);
          }
          pdfium.FPDF_ClosePage(page);
        }
      }
    } finally {
      if (doc != nullptr) {
        pdfium.FPDF_CloseDocument(doc);
      }
      calloc.free(pathPtr);
    }

    return scanned;
  }

  static _RenderedPageResult? _renderPagePdfium(
    _RenderPageJob job,
    pdfium_lib.PDFium pdfium,
  ) {
    final pathPtr = job.filePath.toNativeUtf8();
    pdfium_lib.FPDF_DOCUMENT doc = nullptr;
    pdfium_lib.FPDF_PAGE page = nullptr;
    pdfium_lib.FPDF_BITMAP bitmap = nullptr;

    try {
      doc = pdfium.FPDF_LoadDocument(pathPtr.cast<Char>(), nullptr);
      if (doc == nullptr) {
        return null;
      }
      page = pdfium.FPDF_LoadPage(doc, job.pageIndex);
      if (page == nullptr) {
        return null;
      }

      final pageW = pdfium.FPDF_GetPageWidthF(page);
      final pageH = pdfium.FPDF_GetPageHeightF(page);
      if (pageW <= 0 || pageH <= 0) {
        return null;
      }

      final maxSide = pageW > pageH ? pageW : pageH;
      final scale = job.maxDimensionPx / maxSide;
      final imgW = (pageW * scale).round().clamp(1, job.maxDimensionPx);
      final imgH = (pageH * scale).round().clamp(1, job.maxDimensionPx);

      bitmap = pdfium.FPDFBitmap_Create(imgW, imgH, 0);
      if (bitmap == nullptr) {
        return null;
      }

      // White background for transparent scanned overlays.
      pdfium.FPDFBitmap_FillRect(bitmap, 0, 0, imgW, imgH, 0xFFFFFFFF);
      pdfium.FPDF_RenderPageBitmap(
        bitmap,
        page,
        0,
        0,
        imgW,
        imgH,
        0,
        pdfium_lib.FPDF_ANNOT | pdfium_lib.FPDF_REVERSE_BYTE_ORDER,
      );

      final stride = pdfium.FPDFBitmap_GetStride(bitmap);
      final bufPtr = pdfium.FPDFBitmap_GetBuffer(bitmap).cast<Uint8>();
      final bytes = bufPtr.asTypedList(stride * imgH);

      // Lightweight dark-pixel scan catches blank drawn lines on scanned forms
      // that OCR alone ignores because there are no underscore characters.
      final horizontalLines = OcrLayoutMapper.detectHorizontalLinesFromRgba(
        rgbaBytes: bytes,
        imageWidth: imgW,
        imageHeight: imgH,
        rowStride: stride,
        pageWidthPt: pageW,
        pageHeightPt: pageH,
      );

      final decoded = img.Image.fromBytes(
        width: imgW,
        height: imgH,
        bytes: bytes.buffer,
        numChannels: 4,
        rowStride: stride,
        order: img.ChannelOrder.rgba,
      );
      final pngBytes = img.encodePng(decoded, level: 1);
      File(job.outputPngPath).writeAsBytesSync(pngBytes);

      return _RenderedPageResult(
        pngPath: job.outputPngPath,
        imageWidth: imgW,
        imageHeight: imgH,
        displayPageWidthPt: pageW,
        displayPageHeightPt: pageH,
        horizontalLines: horizontalLines,
      );
    } finally {
      if (bitmap != nullptr) {
        pdfium.FPDFBitmap_Destroy(bitmap);
      }
      if (page != nullptr) {
        pdfium.FPDF_ClosePage(page);
      }
      if (doc != nullptr) {
        pdfium.FPDF_CloseDocument(doc);
      }
      calloc.free(pathPtr);
    }
  }
}

class _FindScannedJob {
  const _FindScannedJob({
    required this.filePath,
    required this.skipPages,
    required this.minTextChars,
  });

  final String filePath;
  final List<int> skipPages;
  final int minTextChars;
}

class _RenderPageJob {
  const _RenderPageJob({
    required this.filePath,
    required this.pageIndex,
    required this.outputPngPath,
    required this.maxDimensionPx,
  });

  final String filePath;
  final int pageIndex;
  final String outputPngPath;
  final int maxDimensionPx;
}

class _RenderedPageResult {
  const _RenderedPageResult({
    required this.pngPath,
    required this.imageWidth,
    required this.imageHeight,
    required this.displayPageWidthPt,
    required this.displayPageHeightPt,
    this.horizontalLines = const [],
  });

  final String pngPath;
  final int imageWidth;
  final int imageHeight;
  final double displayPageWidthPt;
  final double displayPageHeightPt;
  final List<Rect> horizontalLines;
}
