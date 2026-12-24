import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium_lib;
// ignore: implementation_imports
import 'package:pdfrx_engine/src/native/worker.dart';

import '../../../../core/utils/app_logger.dart';
import '../../../pdf_editor/domain/utils/pdf_coordinate_converter.dart';
import '../../domain/models/detected_form_field.dart';
import '../../domain/services/form_detection_engine.dart';

/// Inspects a PDF's internal AcroForm structure using PDFium on `pdfrx`'s
/// [BackgroundWorker] isolate so scanning stays fast, safe, and 100% offline.
class NativeAcroFormDetector implements FormFieldDetector {
  NativeAcroFormDetector({pdfium_lib.PDFium? pdfium})
      : _injectedPdfium = pdfium;

  final pdfium_lib.PDFium? _injectedPdfium;

  static pdfium_lib.PDFium? _cachedPdfium;
  static bool _libraryInitialized = false;

  @override
  FormDetectionSource get source => FormDetectionSource.acroForm;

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
      final injected = _injectedPdfium;
      final fields = injected != null
          ? _scanPdfium(pdfFilePath, injected)
          : await BackgroundWorker.compute(
              (path) => _scanPdfium(path, _getWorkerPdfium()),
              pdfFilePath,
            );
      AppLogger.info(
        'AcroForm scan finished: path="$pdfFilePath", fields=${fields.length}',
        name: 'GED.SmartForms',
      );
      return fields;
    } catch (error, stackTrace) {
      AppLogger.error(
        'AcroForm scan failed for "$pdfFilePath"',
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
    String filePath,
    pdfium_lib.PDFium pdfium,
  ) {
    final pathPtr = filePath.toNativeUtf8();
    pdfium_lib.FPDF_DOCUMENT doc = nullptr;
    pdfium_lib.FPDF_FORMHANDLE formHandle = nullptr;
    Pointer<pdfium_lib.FPDF_FORMFILLINFO>? formInfo;
    final rectPtr = calloc<pdfium_lib.FS_RECTF>();

    final results = <DetectedFormField>[];
    var fallbackCounter = 1;

    try {
      doc = pdfium.FPDF_LoadDocument(pathPtr.cast<Char>(), nullptr);
      if (doc == nullptr) {
        return const [];
      }

      formInfo = calloc<pdfium_lib.FPDF_FORMFILLINFO>();
      formInfo.ref.version = 1;
      formHandle = pdfium.FPDFDOC_InitFormFillEnvironment(doc, formInfo);
      if (formHandle == nullptr) {
        return const [];
      }

      final pageCount = pdfium.FPDF_GetPageCount(doc);
      for (var pageIndex = 0; pageIndex < pageCount; pageIndex++) {
        final page = pdfium.FPDF_LoadPage(doc, pageIndex);
        if (page == nullptr) {
          continue;
        }

        pdfium_lib.FPDF_TEXTPAGE textPage = nullptr;
        try {
          final annotCount = pdfium.FPDFPage_GetAnnotCount(page);
          if (annotCount <= 0) {
            continue;
          }

          final pageW = pdfium.FPDF_GetPageWidthF(page);
          final pageH = pdfium.FPDF_GetPageHeightF(page);
          final rotation = pdfium.FPDFPage_GetRotation(page);
          textPage = pdfium.FPDFText_LoadPage(page);

          // Collect widget bounds first so nearby-label probes stop at adjacent
          // widgets instead of swallowing neighboring labels (e.g. "Male Female").
          final widgetRects = <(int, double, double, double, double)>[];
          for (var i = 0; i < annotCount; i++) {
            final a = pdfium.FPDFPage_GetAnnot(page, i);
            if (a == nullptr) {
              continue;
            }
            try {
              if (pdfium.FPDFAnnot_GetSubtype(a) == pdfium_lib.FPDF_ANNOT_WIDGET &&
                  pdfium.FPDFAnnot_GetRect(a, rectPtr) != 0) {
                widgetRects.add((
                  i,
                  rectPtr.ref.left,
                  rectPtr.ref.bottom,
                  rectPtr.ref.right,
                  rectPtr.ref.top,
                ));
              }
            } finally {
              pdfium.FPDFPage_CloseAnnot(a);
            }
          }

          for (var annotIndex = 0; annotIndex < annotCount; annotIndex++) {
            final annot = pdfium.FPDFPage_GetAnnot(page, annotIndex);
            if (annot == nullptr) {
              continue;
            }

            try {
              final subtype = pdfium.FPDFAnnot_GetSubtype(annot);
              if (subtype != pdfium_lib.FPDF_ANNOT_WIDGET) {
                continue;
              }

              final fieldTypeCode =
                  pdfium.FPDFAnnot_GetFormFieldType(formHandle, annot);
              if (fieldTypeCode == pdfium_lib.FPDF_FORMFIELD_PUSHBUTTON ||
                  fieldTypeCode == pdfium_lib.FPDF_FORMFIELD_UNKNOWN) {
                continue;
              }

              final flags =
                  pdfium.FPDFAnnot_GetFormFieldFlags(formHandle, annot);
              if ((flags & pdfium_lib.FPDF_FORMFLAG_READONLY) != 0) {
                continue;
              }

              if (pdfium.FPDFAnnot_GetRect(annot, rectPtr) == 0) {
                continue;
              }

              final left = rectPtr.ref.left;
              final bottom = rectPtr.ref.bottom;
              final right = rectPtr.ref.right;
              final top = rectPtr.ref.top;

              final displayRect = PdfCoordinateConverter.pdfRectToDisplayRect(
                left: left,
                bottom: bottom,
                right: right,
                top: top,
                unrotatedPageWidth: pageW,
                unrotatedPageHeight: pageH,
                rotationQuarterTurns: rotation,
              );

              if (displayRect.width < 4 || displayRect.height < 4) {
                continue;
              }

              final rawName = _readUtf16Buffer(
                (buf, len) => pdfium.FPDFAnnot_GetFormFieldName(
                  formHandle,
                  annot,
                  buf,
                  len,
                ),
              );
              final altName = _readUtf16Buffer(
                (buf, len) => pdfium.FPDFAnnot_GetFormFieldAlternateName(
                  formHandle,
                  annot,
                  buf,
                  len,
                ),
              );
              final rawValue = _readUtf16Buffer(
                (buf, len) => pdfium.FPDFAnnot_GetFormFieldValue(
                  formHandle,
                  annot,
                  buf,
                  len,
                ),
              );

              final isChecked = fieldTypeCode ==
                          pdfium_lib.FPDF_FORMFIELD_CHECKBOX ||
                      fieldTypeCode == pdfium_lib.FPDF_FORMFIELD_RADIOBUTTON
                  ? pdfium.FPDFAnnot_IsChecked(formHandle, annot) != 0
                  : false;

              final isMultiline =
                  (flags & pdfium_lib.FPDF_FORMFLAG_TEXT_MULTILINE) != 0;
              final isRequired =
                  (flags & pdfium_lib.FPDF_FORMFLAG_REQUIRED) != 0;

              final choices = <String>[];
              if (fieldTypeCode == pdfium_lib.FPDF_FORMFIELD_COMBOBOX ||
                  fieldTypeCode == pdfium_lib.FPDF_FORMFIELD_LISTBOX) {
                final optionCount =
                    pdfium.FPDFAnnot_GetOptionCount(formHandle, annot);
                for (var opt = 0; opt < optionCount && opt < 40; opt++) {
                  final optLabel = _readUtf16Buffer(
                    (buf, len) => pdfium.FPDFAnnot_GetOptionLabel(
                      formHandle,
                      annot,
                      opt,
                      buf,
                      len,
                    ),
                  );
                  if (optLabel != null && optLabel.trim().isNotEmpty) {
                    choices.add(optLabel.trim());
                  }
                }
              }

              final isChoiceToggle =
                  fieldTypeCode == pdfium_lib.FPDF_FORMFIELD_CHECKBOX ||
                      fieldTypeCode == pdfium_lib.FPDF_FORMFIELD_RADIOBUTTON;

              final nearbyText = textPage != nullptr
                  ? _findNearbyLabel(
                      pdfium: pdfium,
                      textPage: textPage,
                      annotIndex: annotIndex,
                      left: left,
                      bottom: bottom,
                      right: right,
                      top: top,
                      preferRight: isChoiceToggle,
                      widgetRects: widgetRects,
                    )
                  : null;

              final cleanAlt = FormDetectionEngine.cleanNearbyLabel(altName);
              final cleanName = FormDetectionEngine.humanizeFieldName(rawName);
              final resolvedLabel = cleanAlt ??
                  nearbyText ??
                  cleanName ??
                  _defaultLabelFor(fieldTypeCode, fallbackCounter++);

              FormFieldType semanticType = switch (fieldTypeCode) {
                pdfium_lib.FPDF_FORMFIELD_CHECKBOX => FormFieldType.checkbox,
                pdfium_lib.FPDF_FORMFIELD_RADIOBUTTON => FormFieldType.radio,
                pdfium_lib.FPDF_FORMFIELD_SIGNATURE => FormFieldType.signature,
                _ => FormDetectionEngine.refineTextFieldType(
                    label: resolvedLabel,
                    rawFieldName: rawName,
                  ),
              };

              String? optionLabel;
              String? groupId;
              if (semanticType == FormFieldType.radio) {
                groupId = (rawName != null && rawName.trim().isNotEmpty)
                    ? rawName.trim()
                    : 'radio_p${pageIndex}_$annotIndex';
                final exportValue = _readUtf16Buffer(
                  (buf, len) => pdfium.FPDFAnnot_GetFormFieldExportValue(
                    formHandle,
                    annot,
                    buf,
                    len,
                  ),
                );
                optionLabel = FormDetectionEngine.cleanNearbyLabel(exportValue) ??
                    nearbyText ??
                    resolvedLabel;
              }

              results.add(
                DetectedFormField(
                  id: 'acro_p${pageIndex}_a$annotIndex',
                  pageIndex: pageIndex,
                  x: displayRect.left,
                  y: displayRect.top,
                  width: displayRect.width,
                  height: displayRect.height,
                  type: semanticType,
                  label: resolvedLabel,
                  rawFieldName: rawName?.trim(),
                  groupId: groupId,
                  optionLabel: optionLabel,
                  choices: choices,
                  initialValue: (rawValue != null && rawValue.trim().isNotEmpty)
                      ? rawValue.trim()
                      : null,
                  initiallyChecked: isChecked,
                  source: FormDetectionSource.acroForm,
                  confidence: FormFieldConfidence.high,
                  isMultiline: isMultiline,
                  isRequired: isRequired,
                ),
              );
            } finally {
              pdfium.FPDFPage_CloseAnnot(annot);
            }
          }
        } finally {
          if (textPage != nullptr) {
            pdfium.FPDFText_ClosePage(textPage);
          }
          pdfium.FPDF_ClosePage(page);
        }
      }
    } finally {
      calloc.free(rectPtr);
      if (formHandle != nullptr) {
        pdfium.FPDFDOC_ExitFormFillEnvironment(formHandle);
      }
      if (formInfo != null) {
        calloc.free(formInfo);
      }
      if (doc != nullptr) {
        pdfium.FPDF_CloseDocument(doc);
      }
      calloc.free(pathPtr);
    }

    return results;
  }

  static String? _findNearbyLabel({
    required pdfium_lib.PDFium pdfium,
    required pdfium_lib.FPDF_TEXTPAGE textPage,
    required int annotIndex,
    required double left,
    required double bottom,
    required double right,
    required double top,
    required bool preferRight,
    required List<(int, double, double, double, double)> widgetRects,
  }) {
    // Clamp horizontal probes so they never bleed into adjacent widgets on the
    // same row (common with horizontal radio button groups and 2-column forms).
    var maxRight = right + 160;
    var minLeft = left - 180;
    for (final (otherIdx, ol, ob, or, ot) in widgetRects) {
      if (otherIdx == annotIndex) {
        continue;
      }
      final overlapsVertically = ot >= bottom - 4 && ob <= top + 4;
      if (!overlapsVertically) {
        continue;
      }
      if (ol >= right - 1 && ol - 2 < maxRight) {
        maxRight = ol - 2;
      }
      if (or <= left + 1 && or + 2 > minLeft) {
        minLeft = or + 2;
      }
    }

    final probes = preferRight
        ? <(double, double, double, double)>[
            if (maxRight > right + 4) (right + 2, bottom - 4, maxRight, top + 4),
            if (left - 2 > minLeft + 4) (minLeft, bottom - 4, left - 2, top + 4),
            (left - 4, top + 2, maxRight, top + 22),
          ]
        : <(double, double, double, double)>[
            if (left - 2 > minLeft + 4) (minLeft, bottom - 3, left - 2, top + 4),
            (left - 4, top + 2, right + 10, top + 24),
          ];

    for (final (l, b, r, t) in probes) {
      final raw = _readBoundedText(pdfium, textPage, l, t, r, b);
      final cleaned = FormDetectionEngine.cleanNearbyLabel(raw);
      if (cleaned != null) {
        return cleaned;
      }
    }
    return null;
  }

  static String? _readBoundedText(
    pdfium_lib.PDFium pdfium,
    pdfium_lib.FPDF_TEXTPAGE textPage,
    double left,
    double top,
    double right,
    double bottom,
  ) {
    final count = pdfium.FPDFText_GetBoundedText(
      textPage,
      left,
      top,
      right,
      bottom,
      nullptr,
      0,
    );
    if (count <= 0 || count > 256) {
      return null;
    }

    final buffer = calloc<UnsignedShort>(count + 1);
    try {
      final written = pdfium.FPDFText_GetBoundedText(
        textPage,
        left,
        top,
        right,
        bottom,
        buffer,
        count + 1,
      );
      if (written <= 0) {
        return null;
      }
      final units = buffer.cast<Uint16>().asTypedList(written);
      final end = units.indexOf(0);
      return String.fromCharCodes(end >= 0 ? units.sublist(0, end) : units);
    } finally {
      calloc.free(buffer);
    }
  }

  static String? _readUtf16Buffer(
    int Function(Pointer<pdfium_lib.FPDF_WCHAR> buffer, int byteLen) getter,
  ) {
    final bytesNeeded = getter(nullptr, 0);
    if (bytesNeeded <= 2) {
      return null;
    }
    final unitCount = (bytesNeeded / 2).ceil() + 1;
    final buffer = calloc<Uint16>(unitCount);
    try {
      final writtenBytes = getter(
        buffer.cast<pdfium_lib.FPDF_WCHAR>(),
        bytesNeeded,
      );
      if (writtenBytes <= 2) {
        return null;
      }
      final units = buffer.asTypedList((writtenBytes / 2).floor());
      final end = units.indexOf(0);
      final text = String.fromCharCodes(
        end >= 0 ? units.sublist(0, end) : units,
      ).trim();
      return text.isEmpty ? null : text;
    } finally {
      calloc.free(buffer);
    }
  }

  static String _defaultLabelFor(int fieldTypeCode, int index) {
    return switch (fieldTypeCode) {
      pdfium_lib.FPDF_FORMFIELD_CHECKBOX => 'Checkbox $index',
      pdfium_lib.FPDF_FORMFIELD_RADIOBUTTON => 'Option $index',
      pdfium_lib.FPDF_FORMFIELD_SIGNATURE => 'Signature $index',
      _ => 'Text field $index',
    };
  }
}
