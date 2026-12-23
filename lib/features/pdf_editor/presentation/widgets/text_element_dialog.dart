import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// Opens a compact, text-only bottom sheet so users have generous room for
/// multiline text while keeping the PDF visible above.
///
/// Font size and color live in the editor's contextual bar when a text box is
/// selected.
Future<String?> showTextElementDialog(
  BuildContext context, {
  String initialText = '',
  String title = 'Add text',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _TextElementBottomSheet(
      title: title,
      initialText: initialText,
    ),
  );
}

class _TextElementBottomSheet extends StatefulWidget {
  const _TextElementBottomSheet({
    required this.title,
    required this.initialText,
  });

  final String title;
  final String initialText;

  @override
  State<_TextElementBottomSheet> createState() =>
      _TextElementBottomSheetState();
}

class _TextElementBottomSheetState extends State<_TextElementBottomSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.md + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.title, style: theme.textTheme.titleMedium),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: AppSpacing.xs),
              FilledButton(
                onPressed: _controller.text.trim().isEmpty ? null : _submit,
                child: const Text('Apply'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 3,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: 'Type your text here...',
              helperText: 'You can press Enter to add multiple lines.',
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }
}
