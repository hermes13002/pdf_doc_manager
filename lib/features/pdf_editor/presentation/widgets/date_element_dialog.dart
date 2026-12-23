import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';

/// Opens a dialog defaulting to today's date with date picker and manual edit.
Future<String?> showDateElementDialog(
  BuildContext context, {
  String? initialDateText,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _DateElementDialog(initialDateText: initialDateText),
  );
}

class _DateElementDialog extends StatefulWidget {
  const _DateElementDialog({this.initialDateText});

  final String? initialDateText;

  @override
  State<_DateElementDialog> createState() => _DateElementDialogState();
}

class _DateElementDialogState extends State<_DateElementDialog> {
  static final DateFormat _readableFormat = DateFormat('MMM d, y');
  late final TextEditingController _controller;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialDateText ?? _readableFormat.format(_selectedDate),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _controller.text = _readableFormat.format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Insert date'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Date text',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_month_outlined, size: 18),
            label: const Text('Choose from calendar'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _controller.text.trim().isEmpty
              ? null
              : () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Insert'),
        ),
      ],
    );
  }
}

