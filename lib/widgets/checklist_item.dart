import 'package:flutter/material.dart';

/// A checklist row that renders either a Checkbox (bool) or a TextField (String)
class ChecklistItem extends StatelessWidget {
  final String label;
  final dynamic value; // bool or String
  final void Function(dynamic) onChanged;
  final bool readOnly;

  const ChecklistItem({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    if (value is bool) {
      return _BoolItem(
          label: label,
          value: value as bool,
          onChanged: onChanged,
          readOnly: readOnly);
    }
    return _StringItem(
        label: label,
        value: value as String,
        onChanged: onChanged,
        readOnly: readOnly);
  }
}

class _BoolItem extends StatelessWidget {
  final String label;
  final bool value;
  final void Function(dynamic) onChanged;
  final bool readOnly;

  const _BoolItem(
      {required this.label,
      required this.value,
      required this.onChanged,
      required this.readOnly});

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      title: Text(label, style: const TextStyle(fontSize: 14)),
      value: value,
      onChanged: readOnly ? null : (v) => onChanged(v ?? false),
      contentPadding: EdgeInsets.zero,
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}

class _StringItem extends StatefulWidget {
  final String label;
  final String value;
  final void Function(dynamic) onChanged;
  final bool readOnly;

  const _StringItem(
      {required this.label,
      required this.value,
      required this.onChanged,
      required this.readOnly});

  @override
  State<_StringItem> createState() => _StringItemState();
}

class _StringItemState extends State<_StringItem> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(_StringItem old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && _controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // In read-only mode show colored indicator: green for OK, red for anything else
    if (widget.readOnly) {
      final isOk = widget.value.trim().toUpperCase() == 'OK' ||
          widget.value.trim().isEmpty;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              isOk ? Icons.check_circle : Icons.warning_amber_rounded,
              color: isOk ? Colors.green : Colors.red,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${widget.label}: ${widget.value.isEmpty ? 'OK' : widget.value}',
                style: TextStyle(
                  fontSize: 13,
                  color: isOk ? Colors.black87 : Colors.red.shade700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(widget.label,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: _controller,
              onChanged: widget.onChanged,
              decoration: InputDecoration(
                hintText: 'OK',
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6)),
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
