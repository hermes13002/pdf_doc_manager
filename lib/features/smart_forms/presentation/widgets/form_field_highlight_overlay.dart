import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../pdf_editor/domain/models/editor_element.dart';
import '../../domain/models/detected_form_field.dart';

/// Renders interactive highlight outlines over detected form fields inside
/// `pdfrx`'s `pageOverlaysBuilder`.
class FormFieldHighlightOverlay extends StatelessWidget {
  const FormFieldHighlightOverlay({
    required this.fields,
    required this.elements,
    required this.activeFieldId,
    required this.pageRectSize,
    required this.pageWidthPt,
    required this.pageHeightPt,
    required this.onTapField,
    super.key,
  });

  final List<DetectedFormField> fields;
  final List<EditorElement> elements;
  final String? activeFieldId;
  final Size pageRectSize;
  final double pageWidthPt;
  final double pageHeightPt;
  final ValueChanged<DetectedFormField> onTapField;

  @override
  Widget build(BuildContext context) {
    if (fields.isEmpty || pageWidthPt <= 0 || pageHeightPt <= 0) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final scaleX = pageRectSize.width / pageWidthPt;
    final scaleY = pageRectSize.height / pageHeightPt;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final field in fields)
          _FieldHighlightBox(
            field: field,
            status: field.resolveStatus(elements),
            isActive: field.id == activeFieldId,
            left: field.x * scaleX,
            top: field.y * scaleY,
            width: (field.width * scaleX).clamp(16.0, pageRectSize.width),
            height: (field.height * scaleY).clamp(16.0, pageRectSize.height),
            primaryColor: colorScheme.primary,
            onTap: () => onTapField(field),
          ),
      ],
    );
  }
}

class _FieldHighlightBox extends StatelessWidget {
  const _FieldHighlightBox({
    required this.field,
    required this.status,
    required this.isActive,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.primaryColor,
    required this.onTap,
  });

  final DetectedFormField field;
  final FormFieldStatus status;
  final bool isActive;
  final double left;
  final double top;
  final double width;
  final double height;
  final Color primaryColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = switch ((isActive, status)) {
      (true, _) => primaryColor,
      (false, FormFieldStatus.completed) => AppColors.success,
      (false, FormFieldStatus.skipped) => AppColors.warning,
      (false, FormFieldStatus.pending) => primaryColor.withValues(alpha: 0.65),
    };

    final fillColor = switch ((isActive, status)) {
      (true, _) => primaryColor.withValues(alpha: 0.16),
      (false, FormFieldStatus.completed) =>
        AppColors.success.withValues(alpha: 0.06),
      (false, FormFieldStatus.skipped) =>
        AppColors.warning.withValues(alpha: 0.08),
      (false, FormFieldStatus.pending) => primaryColor.withValues(alpha: 0.07),
    };

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: borderColor,
              width: isActive ? 2.4 : 1.2,
            ),
          ),
          child: isActive
              ? const SizedBox.shrink()
              : status == FormFieldStatus.completed
                  ? Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : null,
        ),
      ),
    );
  }
}
