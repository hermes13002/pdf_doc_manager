import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ged/features/smart_forms/domain/models/detected_form_field.dart';
import 'package:ged/features/smart_forms/domain/services/ocr_layout_mapper.dart';

void main() {
  test('maps OCR pixel word boxes into PDF points and tags results as ocrLayout',
      () {
    // Simulated 1200x1600 rendered bitmap of a 600x800 PDF (exact 2x scale).
    const words = [
      OcrWord(text: 'Full', boundingBox: Rect.fromLTWH(100, 200, 48, 22)),
      OcrWord(text: 'Name:', boundingBox: Rect.fromLTWH(158, 200, 68, 22)),
      OcrWord(
        text: '______________________',
        boundingBox: Rect.fromLTWH(240, 204, 340, 18),
      ),
      OcrWord(text: 'Email', boundingBox: Rect.fromLTWH(100, 280, 60, 22)),
      OcrWord(text: 'Address:', boundingBox: Rect.fromLTWH(170, 280, 92, 22)),
      OcrWord(text: '☐', boundingBox: Rect.fromLTWH(100, 360, 24, 24)),
      OcrWord(text: 'I', boundingBox: Rect.fromLTWH(140, 360, 12, 22)),
      OcrWord(text: 'agree', boundingBox: Rect.fromLTWH(162, 360, 60, 22)),
      OcrWord(
        text: 'Applicant',
        boundingBox: Rect.fromLTWH(100, 460, 98, 22),
      ),
      OcrWord(
        text: 'Signature:',
        boundingBox: Rect.fromLTWH(210, 460, 110, 22),
      ),
      OcrWord(
        text: '__________________',
        boundingBox: Rect.fromLTWH(332, 464, 280, 18),
      ),
    ];

    final fields = OcrLayoutMapper.analyzeOcrPage(
      pageIndex: 0,
      words: words,
      imageWidth: 1200,
      imageHeight: 1600,
      pageWidthPt: 600,
      pageHeightPt: 800,
    );

    final byLabel = {for (final f in fields) f.label: f};
    expect(byLabel.keys, contains('Full Name'));
    expect(byLabel.keys, contains('Email Address'));
    expect(byLabel.keys, contains('I agree'));
    expect(byLabel.keys, contains('Applicant Signature'));

    // Coordinate scaling check: Full Name blank starts at pixel 240 -> 120pt.
    expect(byLabel['Full Name']!.x, closeTo(120, 1.0));
    expect(byLabel['Full Name']!.type, FormFieldType.text);
    expect(byLabel['I agree']!.type, FormFieldType.checkbox);
    expect(byLabel['Applicant Signature']!.type, FormFieldType.signature);

    expect(
      fields.every((f) => f.source == FormDetectionSource.ocrLayout),
      isTrue,
    );
    expect(
      fields.every((f) => f.confidence == FormFieldConfidence.medium),
      isTrue,
    );
    expect(
      fields.every((f) => f.id.startsWith('ocr_p0_')),
      isTrue,
    );
  });

  test('handles empty OCR results and invalid image dimensions safely', () {
    expect(
      OcrLayoutMapper.analyzeOcrPage(
        pageIndex: 0,
        words: const [],
        imageWidth: 1200,
        imageHeight: 1600,
        pageWidthPt: 600,
        pageHeightPt: 800,
      ),
      isEmpty,
    );
    expect(
      OcrLayoutMapper.analyzeOcrPage(
        pageIndex: 0,
        words: const [
          OcrWord(text: 'Name:', boundingBox: Rect.fromLTWH(10, 10, 50, 20)),
        ],
        imageWidth: 0,
        imageHeight: 1600,
        pageWidthPt: 600,
        pageHeightPt: 800,
      ),
      isEmpty,
    );
  });

  test('detectHorizontalLinesFromRgba finds thin drawn blank lines and ignores thick dark blocks',
      () {
    const w = 600;
    const h = 400;
    final stride = w * 4;
    // Start with all-white RGBA canvas.
    final rgba = Uint8List(stride * h)..fillRange(0, stride * h, 255);

    void drawDarkRect(int x0, int y0, int x1, int y1) {
      for (var y = y0; y <= y1; y++) {
        for (var x = x0; x <= x1; x++) {
          final offset = y * stride + x * 4;
          rgba[offset] = 30;
          rgba[offset + 1] = 30;
          rgba[offset + 2] = 30;
          rgba[offset + 3] = 255;
        }
      }
    }

    // Thin fillable line (2px thick, 200px wide) at y=150.
    drawDarkRect(150, 150, 350, 151);

    // Thick dark photo/banner (30px tall) at y=250..280 (must be ignored).
    drawDarkRect(100, 250, 300, 280);

    final lines = OcrLayoutMapper.detectHorizontalLinesFromRgba(
      rgbaBytes: rgba,
      imageWidth: w,
      imageHeight: h,
      rowStride: stride,
      pageWidthPt: 600,
      pageHeightPt: 400,
    );

    expect(lines, hasLength(1));
    expect(lines.first.left, closeTo(150, 2));
    expect(lines.first.right, closeTo(350, 2));
    expect(lines.first.top, closeTo(150, 2));

    // Feeding that detected line + OCR label "Email:" detects the blank field!
    final fields = OcrLayoutMapper.analyzeOcrPage(
      pageIndex: 0,
      words: const [
        OcrWord(text: 'Email:', boundingBox: Rect.fromLTWH(80, 134, 58, 18)),
      ],
      imageWidth: w.toDouble(),
      imageHeight: h.toDouble(),
      pageWidthPt: 600,
      pageHeightPt: 400,
      horizontalLines: lines,
    );
    expect(fields.map((f) => f.label), contains('Email'));
    expect(fields.first.source, FormDetectionSource.ocrLayout);
  });
}
