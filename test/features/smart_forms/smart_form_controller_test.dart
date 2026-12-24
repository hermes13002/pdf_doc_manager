import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ged/features/pdf_editor/presentation/providers/pdf_editor_controller.dart';
import 'package:ged/features/personal_profile/domain/models/user_profile.dart';
import 'package:ged/features/smart_forms/domain/models/detected_form_field.dart';
import 'package:ged/features/smart_forms/domain/services/form_detection_engine.dart';
import 'package:ged/features/smart_forms/presentation/providers/smart_form_providers.dart';

class _FakeDetector implements FormFieldDetector {
  _FakeDetector(this._fields);

  final List<DetectedFormField> _fields;

  @override
  FormDetectionSource get source => FormDetectionSource.acroForm;

  @override
  Future<List<DetectedFormField>> detectFields(
    String pdfFilePath, {
    Set<int> skipPages = const {},
  }) async {
    return _fields.where((f) => !skipPages.contains(f.pageIndex)).toList();
  }
}

void main() {
  final sampleFields = [
    const DetectedFormField(
      id: 'f_name',
      pageIndex: 0,
      x: 50,
      y: 80,
      width: 200,
      height: 24,
      type: FormFieldType.text,
      label: 'Full Name',
    ),
    const DetectedFormField(
      id: 'f_email',
      pageIndex: 0,
      x: 50,
      y: 120,
      width: 200,
      height: 24,
      type: FormFieldType.text,
      label: 'Email Address',
    ),
    const DetectedFormField(
      id: 'f_agree',
      pageIndex: 0,
      x: 50,
      y: 160,
      width: 18,
      height: 18,
      type: FormFieldType.checkbox,
      label: 'Agree to terms',
    ),
    const DetectedFormField(
      id: 'f_yes',
      pageIndex: 0,
      x: 50,
      y: 200,
      width: 16,
      height: 16,
      type: FormFieldType.radio,
      label: 'Newsletter',
      groupId: 'newsletter',
      optionLabel: 'Yes',
    ),
    const DetectedFormField(
      id: 'f_no',
      pageIndex: 0,
      x: 120,
      y: 200,
      width: 16,
      height: 16,
      type: FormFieldType.radio,
      label: 'Newsletter',
      groupId: 'newsletter',
      optionLabel: 'No',
    ),
  ];

  ProviderContainer makeContainer() {
    return ProviderContainer(
      overrides: [
        formDetectionEngineProvider.overrideWithValue(
          FormDetectionEngine(detectors: [_FakeDetector(sampleFields)]),
        ),
      ],
    );
  }

  test('syncs values with PdfEditorController and updates derived status',
      () async {
    final container = makeContainer();
    addTearDown(container.dispose);

    final formCtrl = container.read(smartFormControllerProvider.notifier);
    final editorCtrl = container.read(pdfEditorControllerProvider.notifier);

    await formCtrl.scanDocument('/fake.pdf', autoEnterGuidedIfFound: true);

    var formState = container.read(smartFormControllerProvider);
    expect(formState.isGuidedMode, isTrue);
    expect(formState.fields, hasLength(5));

    // Apply text value -> linked element created & status becomes completed.
    formCtrl.applyTextValue(formState.fields[0], 'Ada Lovelace');
    var elements = container.read(pdfEditorControllerProvider).elements;
    formState = container.read(smartFormControllerProvider);
    expect(elements, hasLength(1));
    expect(formState.completedCount(elements), 1);

    // Deleting the element in manual mode automatically resets field to pending.
    editorCtrl.deleteElement(elements.first.id);
    elements = container.read(pdfEditorControllerProvider).elements;
    expect(formState.completedCount(elements), 0);

    // Skip field -> counted as skipped, not completed.
    formCtrl.skipField('f_email', advance: false);
    formState = container.read(smartFormControllerProvider);
    expect(formState.skippedCount(elements), 1);
    expect(formState.completedCount(elements), 0);

    // Radio group enforces single selection.
    final yesField = formState.fields.firstWhere((f) => f.id == 'f_yes');
    final noField = formState.fields.firstWhere((f) => f.id == 'f_no');
    formCtrl.selectRadioOption(yesField);
    elements = container.read(pdfEditorControllerProvider).elements;
    formState = container.read(smartFormControllerProvider);
    expect(
      formState.fields
          .firstWhere((f) => f.id == 'f_yes')
          .resolveStatus(elements),
      FormFieldStatus.completed,
    );

    formCtrl.selectRadioOption(noField);
    elements = container.read(pdfEditorControllerProvider).elements;
    formState = container.read(smartFormControllerProvider);
    expect(
      formState.fields
          .firstWhere((f) => f.id == 'f_yes')
          .resolveStatus(elements),
      FormFieldStatus.pending,
    );
    expect(
      formState.fields
          .firstWhere((f) => f.id == 'f_no')
          .resolveStatus(elements),
      FormFieldStatus.completed,
    );
  });

  test('round-trips FormSessionState JSON and applies only approved autofill items',
      () async {
    final container = makeContainer();
    addTearDown(container.dispose);

    final formCtrl = container.read(smartFormControllerProvider.notifier);
    await formCtrl.scanDocument('/fake.pdf');

    const profile = UserProfile(
      firstName: 'Ada',
      lastName: 'Byron',
      email: 'ada@veloleaf.app',
    );
    final suggestions = formCtrl.buildAutofillSuggestions(profile);
    expect(suggestions, hasLength(2));

    // User approves only the first suggestion and unchecks the second.
    formCtrl.applyAutofillItems([
      suggestions[0].copyWith(selected: true),
      suggestions[1].copyWith(selected: false),
    ]);

    final elements = container.read(pdfEditorControllerProvider).elements;
    expect(elements, hasLength(1));
    expect(elements.first.text, 'Ada Byron');

    final encoded =
        container.read(smartFormControllerProvider).toJsonString();
    final decoded = FormSessionState.tryDecode(encoded);
    expect(decoded, isNotNull);
    expect(decoded!.fields, hasLength(5));
    expect(decoded.completedCount(elements), 1);
  });

  test('supports adding, adjusting, renaming, and removing fields in Guided Mode',
      () async {
    final container = makeContainer();
    addTearDown(container.dispose);

    final formCtrl = container.read(smartFormControllerProvider.notifier);
    final added = formCtrl.addManualField(
      pageIndex: 0,
      label: 'Passport?',
      type: FormFieldType.text,
    );
    formCtrl.applyTextValue(added, 'Sample value');

    final beforeEl =
        container.read(pdfEditorControllerProvider).elements.single;
    formCtrl.updateFieldBounds(added.id, dx: 12, dy: -8, dWidth: 20);
    final afterEl =
        container.read(pdfEditorControllerProvider).elements.single;
    expect(afterEl.x, closeTo(beforeEl.x + 12, 0.01));
    expect(afterEl.y, closeTo(beforeEl.y - 8, 0.01));
    expect(afterEl.width, closeTo(beforeEl.width + 20, 0.01));

    formCtrl.updateFieldLabel(added.id, 'Reference Note');
    expect(
      container.read(smartFormControllerProvider).activeField?.label,
      'Reference Note',
    );

    formCtrl.removeField(added.id);
    expect(container.read(smartFormControllerProvider).fields, isEmpty);
  });
}
