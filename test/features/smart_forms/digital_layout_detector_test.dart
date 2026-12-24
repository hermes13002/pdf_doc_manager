import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ged/features/smart_forms/data/engines/digital_layout_detector.dart';
import 'package:ged/features/smart_forms/data/engines/native_acroform_detector.dart';
import 'package:ged/features/smart_forms/domain/models/detected_form_field.dart';
import 'package:ged/features/smart_forms/domain/services/form_detection_engine.dart';
import 'package:ged/features/smart_forms/domain/services/layout_page_analyzer.dart';
import 'package:path/path.dart' as p;
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium_lib;

void main() {
  late pdfium_lib.PDFium pdfium;

  setUpAll(() {
    pdfium = pdfium_lib.getPdfium();
    pdfium.FPDF_InitLibrary();
  });

  test('detects blanks, vector lines, checkboxes, date, and signature on flat PDF without noise',
      () async {
    final flatPath = p.normalize(
      p.join(Directory.current.path, 'test/fixtures/veloleaf_sample_flat_form.pdf'),
    );
    expect(File(flatPath).existsSync(), isTrue);

    final engine = FormDetectionEngine(
      detectors: [
        NativeAcroFormDetector(pdfium: pdfium),
        DigitalLayoutDetector(pdfium: pdfium),
      ],
    );

    final fields = await engine.scanDocument(flatPath);
    final labels = fields.map((f) => f.label).toList();

    // Every real fillable field should be discovered from layout heuristics.
    expect(labels, contains('Full Name'));
    expect(labels, contains('Phone Number'));
    expect(labels, contains('Email Address'));
    expect(labels, contains('Date of Birth'));
    expect(labels, contains('Company'));
    expect(labels, contains('Residential Address'));
    expect(labels, contains('Email'));
    expect(labels, contains('Phone'));
    expect(labels, contains('WhatsApp'));
    expect(labels, contains('I agree to the terms and conditions'));
    expect(labels, contains('Applicant Signature'));
    expect(labels, contains('Date Signed'));

    // Noise must NOT be falsely detected.
    expect(
      labels.any((l) => l.toLowerCase().contains('instructions')),
      isFalse,
    );
    expect(
      labels.any((l) => l.toLowerCase().contains('printable registration')),
      isFalse,
    );

    // Semantic type checks.
    DetectedFormField byLabel(String label) =>
        fields.firstWhere((f) => f.label == label);

    expect(byLabel('Date of Birth').type, FormFieldType.date);
    expect(byLabel('Date Signed').type, FormFieldType.date);
    expect(byLabel('Applicant Signature').type, FormFieldType.signature);
    expect(byLabel('Email').type, FormFieldType.checkbox);
    expect(byLabel('Phone').type, FormFieldType.checkbox);
    expect(byLabel('WhatsApp').type, FormFieldType.checkbox);
    expect(
      byLabel('I agree to the terms and conditions').type,
      FormFieldType.checkbox,
    );
    expect(
      fields.every((f) => f.source == FormDetectionSource.digitalLayout),
      isTrue,
    );
  });

  test('does not duplicate fields on pages already claimed by NativeAcroFormDetector',
      () async {
    final acroPath = p.normalize(
      p.join(Directory.current.path, 'test/fixtures/veloleaf_sample_acroform.pdf'),
    );

    final engine = FormDetectionEngine(
      detectors: [
        NativeAcroFormDetector(pdfium: pdfium),
        DigitalLayoutDetector(pdfium: pdfium),
      ],
    );

    final fields = await engine.scanDocument(acroPath);
    expect(fields, hasLength(16));
    expect(
      fields.every((f) => f.source == FormDetectionSource.acroForm),
      isTrue,
    );
  });

  test('LayoutPageAnalyzer detects unicode checkbox glyphs and ignores prose colons',
      () {
    List<LayoutChar> lineChars(String text, {required double startX, required double y}) {
      return [
        for (var i = 0; i < text.length; i++)
          LayoutChar(
            char: text[i],
            rect: Rect.fromLTWH(startX + i * 6.0, y, 5.5, 11.0),
          ),
      ];
    }

    final chars = <LayoutChar>[
      ...lineChars('☐ Receive updates', startX: 50, y: 120),
      ...lineChars(
        'Please review the following notes before you continue:',
        startX: 50,
        y: 160,
      ),
    ];

    final fields = LayoutPageAnalyzer.analyzePage(
      pageIndex: 0,
      pageWidth: 612,
      pageHeight: 792,
      chars: chars,
    );

    expect(fields, hasLength(1));
    expect(fields.first.type, FormFieldType.checkbox);
    expect(fields.first.label, 'Receive updates');
  });
}
