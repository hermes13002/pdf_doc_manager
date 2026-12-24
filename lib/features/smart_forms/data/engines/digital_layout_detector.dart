import 'dart:ffi';
import 'dart:io';
import 'dart:ui';

import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium_lib;
// ignore: implementation_imports
import 'package:pdfrx_engine/src/native/worker.dart';

import '../../../../core/utils/app_logger.dart';
import '../../../pdf_editor/domain/utils/pdf_coordinate_converter.dart';
import '../../domain/models/detected_form_field.dart';
import '../../domain/services/form_detection_engine.dart';
import '../../domain/services/layout_page_analyzer.dart';

/// Detects fillable areas inside **non-interactive digital PDFs** (Word/Docs
/// exports and printed forms with blank lines, vector input lines, checkbox
/// glyphs, small square boxes, and trailing-colon labels).
///
/// Runs 100% offline on `pdfrx`'s [BackgroundWorker] isolate using PDFium.
class DigitalLayoutDetector implements FormFieldDetector {
  DigitalLayoutDetector({pdfium_lib.PDFium? pdfium})
      : _injectedPdfium = pdfium;

  static const int _maxCharsPerPage = 12000;
  static const int _maxObjectsPerPage = 4000;

  final pdfium_lib.PDFium? _injectedPdfium;

  static pdfium_lib.PDFium? _cachedPdfium;
  static bool _libraryInitialized = false;

  @override
  FormDetectionSource get source => FormDetectionSource.digitalLayout;

  @override
  Future<List<DetectedFormField>> detectFields(
    String pdfFilePath, {
    Set<int> skipPages = const {},
  }) async {
    final file = File(pdfFilePath);
    if (!await file.exists()) {
      return const [];
    }

    try {
      final job = _LayoutScanJob(
        filePath: pdfFilePath,
        skipPages: skipPages.toList(),
      );
      final injected = _injectedPdfium;
      final fields = injected != null
          ? _scanPdfium(job, injected)
          : await BackgroundWorker.compute(
              (payload) => _scanPdfium(payload, _getWorkerPdfium()),
              job,
            );
      AppLogger.info(
        'Digital layout scan finished: path="$pdfFilePath", fields=${fields.length}',
        name: 'GED.SmartForms',
      );
      return fields;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Digital layout scan failed for "$pdfFilePath"',
        error: error,
        stackTrace: stackTrace,
        name: 'GED.SmartForms',
      );
      return const [];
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

  static List<DetectedFormField> _scanPdfium(
    _LayoutScanJob job,
    pdfium_lib.PDFium pdfium,
  ) {
    final skipSet = job.skipPages.toSet();
    final pathPtr = job.filePath.toNativeUtf8();
    pdfium_lib.FPDF_DOCUMENT doc = nullptr;

    final leftPtr = calloc<Double>();
    final rightPtr = calloc<Double>();
    final bottomPtr = calloc<Double>();
    final topPtr = calloc<Double>();

    final fLeftPtr = calloc<Float>();
    final fBottomPtr = calloc<Float>();
    final fRightPtr = calloc<Float>();
    final fTopPtr = calloc<Float>();

    final results = <DetectedFormField>[];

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
          final pageW = pdfium.FPDF_GetPageWidthF(page);
          final pageH = pdfium.FPDF_GetPageHeightF(page);
          final rotation = pdfium.FPDFPage_GetRotation(page);

          // 1. Extract characters & bounding boxes.
          final chars = <LayoutChar>[];
          textPage = pdfium.FPDFText_LoadPage(page);
          if (textPage != nullptr) {
            final charCount = pdfium.FPDFText_CountChars(textPage);
            final limit =
                charCount > _maxCharsPerPage ? _maxCharsPerPage : charCount;
            for (var i = 0; i < limit; i++) {
              final codeUnit = pdfium.FPDFText_GetUnicode(textPage, i);
              if (codeUnit == 0 || codeUnit == 0xFFFE) {
                continue;
              }
              final ch = String.fromCharCode(codeUnit);
              if (ch == '\r' || ch == '\n') {
                continue;
              }
              final ok = pdfium.FPDFText_GetCharBox(
                textPage,
                i,
                leftPtr,
                rightPtr,
                bottomPtr,
                topPtr,
              );
              if (ok == 0) {
                continue;
              }
              final displayRect = PdfCoordinateConverter.pdfRectToDisplayRect(
                left: leftPtr.value,
                bottom: bottomPtr.value,
                right: rightPtr.value,
                top: topPtr.value,
                unrotatedPageWidth: pageW,
                unrotatedPageHeight: pageH,
                rotationQuarterTurns: rotation,
              );
              chars.add(LayoutChar(char: ch, rect: displayRect));
            }
          }

          // Skip image-only / scanned pages (Milestone 4 handles those with OCR).
          if (chars.where((c) => c.char.trim().isNotEmpty).length < 4) {
            continue;
          }

          // 2. Extract simple vector geometry (horizontal input lines & small checkbox squares).
          final horizontalLines = <Rect>[];
          final smallBoxes = <Rect>[];
          final objCount = pdfium.FPDFPage_CountObjects(page);
          final objLimit =
              objCount > _maxObjectsPerPage ? _maxObjectsPerPage : objCount;

          for (var i = 0; i < objLimit; i++) {
            final obj = pdfium.FPDFPage_GetObject(page, i);
            if (obj == nullptr) {
              continue;
            }
            if (pdfium.FPDFPageObj_GetType(obj) != pdfium_lib.FPDF_PAGEOBJ_PATH) {
              continue;
            }
            final ok = pdfium.FPDFPageObj_GetBounds(
              obj,
              fLeftPtr,
              fBottomPtr,
              fRightPtr,
              fTopPtr,
            );
            if (ok == 0) {
              continue;
            }
            final rect = PdfCoordinateConverter.pdfRectToDisplayRect(
              left: fLeftPtr.value,
              bottom: fBottomPtr.value,
              right: fRightPtr.value,
              top: fTopPtr.value,
              unrotatedPageWidth: pageW,
              unrotatedPageHeight: pageH,
              rotationQuarterTurns: rotation,
            );
            if (rect.width >= 45 &&
                rect.width <= pageW * 0.80 &&
                rect.height <= 3.0) {
              horizontalLines.add(rect);
            } else if (rect.width >= 7 &&
                rect.width <= 22 &&
                rect.height >= 7 &&
                rect.height <= 22) {
              final ratio = rect.width / rect.height;
              if (ratio >= 0.7 && ratio <= 1.4) {
                smallBoxes.add(rect);
              }
            }
          }

          final detected = LayoutPageAnalyzer.analyzePage(
            pageIndex: pageIndex,
            pageWidth: rotation % 2 == 1 ? pageH : pageW,
            pageHeight: rotation % 2 == 1 ? pageW : pageH,
            chars: chars,
            horizontalLines: horizontalLines,
            smallBoxes: smallBoxes,
          );
          results.addAll(detected);
        } finally {
          if (textPage != nullptr) {
            pdfium.FPDFText_ClosePage(textPage);
          }
          pdfium.FPDF_ClosePage(page);
        }
      }
    } finally {
      calloc.free(fTopPtr);
      calloc.free(fRightPtr);
      calloc.free(fBottomPtr);
      calloc.free(fLeftPtr);
      calloc.free(topPtr);
      calloc.free(bottomPtr);
      calloc.free(rightPtr);
      calloc.free(leftPtr);
      if (doc != nullptr) {
        pdfium.FPDF_CloseDocument(doc);
      }
      calloc.free(pathPtr);
    }

    return results;
  }
}

class _LayoutScanJob {
  const _LayoutScanJob({
    required this.filePath,
    required this.skipPages,
  });

  final String filePath;
  final List<int> skipPages;
}
