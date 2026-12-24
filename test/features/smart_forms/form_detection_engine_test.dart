import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ged/features/pdf_editor/domain/utils/pdf_coordinate_converter.dart';
import 'package:ged/features/smart_forms/domain/models/detected_form_field.dart';
import 'package:ged/features/smart_forms/domain/services/form_detection_engine.dart';

void main() {
  group('FormDetectionEngine helpers', () {
    test('humanizes readable AcroForm/XFA field names', () {
      expect(
        FormDetectionEngine.humanizeFieldName(
          'topmostSubform[0].Page1[0].first_name[0]',
        ),
        'First Name',
      );
      expect(
        FormDetectionEngine.humanizeFieldName('phoneNumber'),
        'Phone Number',
      );
      expect(
        FormDetectionEngine.humanizeFieldName('DOB'),
        'DOB',
      );
    });

    test('rejects cryptic auto-generated field names', () {
      expect(FormDetectionEngine.humanizeFieldName('Text1'), isNull);
      expect(FormDetectionEngine.humanizeFieldName('undefined_4'), isNull);
      expect(FormDetectionEngine.humanizeFieldName('Check Box3'), isNull);
      expect(FormDetectionEngine.humanizeFieldName('Field 12'), isNull);
      expect(FormDetectionEngine.humanizeFieldName('f1'), isNull);
    });

    test('cleans nearby printed PDF labels', () {
      expect(
        FormDetectionEngine.cleanNearbyLabel('  First Name: *  '),
        'First Name',
      );
      expect(
        FormDetectionEngine.cleanNearbyLabel('Email ____'),
        'Email',
      );
      expect(
        FormDetectionEngine.cleanNearbyLabel('☐ Yes'),
        'Yes',
      );
      expect(
        FormDetectionEngine.cleanNearbyLabel('12/24/2026'),
        isNull,
      );
    });

    test('refines textual field types into date or signature', () {
      expect(
        FormDetectionEngine.refineTextFieldType(label: 'Date of Birth'),
        FormFieldType.date,
      );
      expect(
        FormDetectionEngine.refineTextFieldType(label: 'Applicant Signature'),
        FormFieldType.signature,
      );
      expect(
        FormDetectionEngine.refineTextFieldType(label: 'Signature Date'),
        FormFieldType.date,
      );
      expect(
        FormDetectionEngine.refineTextFieldType(label: 'Full Name'),
        FormFieldType.text,
      );
    });

    test('sorts detected fields in reading order with row banding', () {
      const fLastName = DetectedFormField(
        id: 'last',
        pageIndex: 0,
        x: 260,
        y: 102,
        width: 150,
        height: 24,
        type: FormFieldType.text,
        label: 'Last Name',
      );
      const fFirstName = DetectedFormField(
        id: 'first',
        pageIndex: 0,
        x: 60,
        y: 108, // Slightly lower within same 14pt row band.
        width: 150,
        height: 24,
        type: FormFieldType.text,
        label: 'First Name',
      );
      const fPage2 = DetectedFormField(
        id: 'p2',
        pageIndex: 1,
        x: 60,
        y: 40,
        width: 150,
        height: 24,
        type: FormFieldType.text,
        label: 'City',
      );

      final sorted = FormDetectionEngine.sortInReadingOrder([
        fPage2,
        fLastName,
        fFirstName,
      ]);

      expect(sorted.map((f) => f.id).toList(), ['first', 'last', 'p2']);
    });
  });

  group('PdfCoordinateConverter pdfRectToDisplayRect round-trip', () {
    for (final rotation in [0, 1, 2, 3]) {
      test('round-trips cleanly for rotation=$rotation', () {
        const pageW = 600.0;
        const pageH = 800.0;
        const original = Rect.fromLTWH(80, 120, 200, 40);

        final pdfRect = PdfCoordinateConverter.displayRectToPdfRect(
          displayRect: original,
          unrotatedPageWidth: pageW,
          unrotatedPageHeight: pageH,
          rotationQuarterTurns: rotation,
        );

        final back = PdfCoordinateConverter.pdfRectToDisplayRect(
          left: pdfRect.left,
          bottom: pdfRect.top, // Rect.fromLTWH stores PDF bottom in .top
          right: pdfRect.right,
          top: pdfRect.top + pdfRect.height,
          unrotatedPageWidth: pageW,
          unrotatedPageHeight: pageH,
          rotationQuarterTurns: rotation,
        );

        expect(back.left, closeTo(original.left, 0.01));
        expect(back.top, closeTo(original.top, 0.01));
        expect(back.width, closeTo(original.width, 0.01));
        expect(back.height, closeTo(original.height, 0.01));
      });
    }
  });
}
