import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/core/database/app_database.dart';
import 'package:ged/core/storage/local_storage_service.dart';
import 'package:ged/features/documents/data/repositories/drift_document_repository.dart';
import 'package:ged/features/documents/domain/models/document_item.dart';
import 'package:ged/features/pdf_editor/data/services/pdf_export_service.dart';
import 'package:ged/features/pdf_editor/domain/models/editor_element.dart';
import 'package:ged/features/personal_profile/domain/models/user_profile.dart';
import 'package:ged/features/personal_profile/domain/services/autofill_matcher.dart';
import 'package:ged/features/smart_forms/data/engines/native_acroform_detector.dart';
import 'package:ged/features/smart_forms/domain/models/detected_form_field.dart';
import 'package:ged/features/smart_forms/domain/services/form_detection_engine.dart';
import 'package:path/path.dart' as p;
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium_lib;

void main() {
  late pdfium_lib.PDFium pdfium;

  setUpAll(() {
    pdfium = pdfium_lib.getPdfium();
    pdfium.FPDF_InitLibrary();
  });

  test('detects all fields, types, labels, radio groups, and options from sample AcroForm PDF',
      () async {
    final samplePath = p.normalize(
      p.join(Directory.current.path, 'test/fixtures/veloleaf_sample_acroform.pdf'),
    );
    expect(File(samplePath).existsSync(), isTrue);

    final engine = FormDetectionEngine(
      detectors: [NativeAcroFormDetector(pdfium: pdfium)],
    );
    final fields = await engine.scanDocument(samplePath);

    // 16 widget annotations total:
    // Text1 (First Name), last_name, email_addr, Text2 (Phone), dob,
    // company_name, address (multiline), contact_method (combo),
    // emergency_name (blocked from autofill), 3 gender radios,
    // 2 checkboxes, applicant_sig, date_signed.
    expect(fields, hasLength(16));

    DetectedFormField byLabel(String label) =>
        fields.firstWhere((f) => f.label == label);

    expect(byLabel('First Name').type, FormFieldType.text);
    expect(byLabel('Last Name').type, FormFieldType.text);
    expect(byLabel('Email Address').type, FormFieldType.text);
    expect(byLabel('Phone Number').type, FormFieldType.text);
    expect(byLabel('Date of Birth').type, FormFieldType.date);
    expect(byLabel('Company').type, FormFieldType.text);
    expect(byLabel('Residential Address').isMultiline, isTrue);
    expect(
      byLabel('Preferred Contact Method').choices,
      ['Email', 'Phone', 'WhatsApp'],
    );
    expect(byLabel('Applicant Signature').type, FormFieldType.signature);
    expect(byLabel('Date Signed').type, FormFieldType.date);

    final radios = fields.where((f) => f.type == FormFieldType.radio).toList();
    expect(radios, hasLength(3));
    expect(radios.map((r) => r.groupId).toSet(), {'gender'});
    expect(
      radios.map((r) => r.optionLabel).toSet(),
      {'Male', 'Female', 'Other'},
    );

    final checkboxes =
        fields.where((f) => f.type == FormFieldType.checkbox).toList();
    expect(checkboxes, hasLength(2));

    // Verify autofill matches core + custom fields and blocks Emergency Contact Name.
    const profile = UserProfile(
      firstName: 'Ada',
      lastName: 'Byron',
      email: 'ada@veloleaf.app',
      phone: '+447700900123',
      dateOfBirth: 'Dec 10, 1815',
      customFields: [
        CustomProfileField(id: 'c1', label: 'Company', value: 'Analytical Labs'),
      ],
    );
    expect(
      AutofillMatcher.match(
        profile: profile,
        label: byLabel('First Name').label,
      )?.value,
      'Ada',
    );
    expect(
      AutofillMatcher.match(
        profile: profile,
        label: byLabel('Company').label,
      )?.value,
      'Analytical Labs',
    );
    expect(
      AutofillMatcher.match(
        profile: profile,
        label: byLabel('Emergency Contact Name').label,
      ),
      isNull,
    );
  });

  test('exports filled AcroForm PDF with flattenAcroForms=true and removes widget annotations',
      () async {
    final tempRoot = await Directory.systemTemp.createTemp('ged_acro_export_');
    final db = AppDatabase(NativeDatabase.memory());
    try {
      final storage = LocalStorageService(
        documentsDirProvider: () async =>
            Directory(p.join(tempRoot.path, 'docs'))..createSync(recursive: true),
        tempDirProvider: () async =>
            Directory(p.join(tempRoot.path, 'temp'))..createSync(recursive: true),
      );
      final repo = DriftDocumentRepository(db);
      final exportService = PdfExportService(
        storageService: storage,
        documentRepository: repo,
        pdfium: pdfium,
      );

      final samplePath = p.normalize(
        p.join(Directory.current.path, 'test/fixtures/veloleaf_sample_acroform.pdf'),
      );
      final now = DateTime.now();
      final doc = DocumentItem(
        id: 'doc-acro-1',
        title: 'Sample AcroForm',
        originalFilePath: samplePath,
        createdAt: now,
        updatedAt: now,
      );
      await repo.save(doc);

      final updated = await exportService.exportEditedPdf(
        document: doc,
        elements: const [
          EditorElement(
            id: 'el-1',
            pageIndex: 0,
            x: 54,
            y: 122,
            width: 220,
            height: 20,
            type: EditorElementType.text,
            text: 'Ada',
            fontSize: 12,
          ),
          EditorElement(
            id: 'el-2',
            pageIndex: 0,
            x: 120,
            y: 440,
            width: 14,
            height: 14,
            type: EditorElementType.radioMark,
          ),
        ],
        flattenAcroForms: true,
      );

      expect(updated.editedFilePath, isNotNull);
      expect(File(updated.editedFilePath!).existsSync(), isTrue);

      // Exported copy should have flattened widgets (0 AcroForm fields remaining).
      final exportedFields = await NativeAcroFormDetector(pdfium: pdfium)
          .detectFields(updated.editedFilePath!);
      expect(exportedFields, isEmpty);

      // Original file remains untouched with all 16 AcroForm fields intact.
      final originalFields =
          await NativeAcroFormDetector(pdfium: pdfium).detectFields(samplePath);
      expect(originalFields, hasLength(16));
    } finally {
      await db.close();
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    }
  });
}
