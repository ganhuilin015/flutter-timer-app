import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timer/providers/theme_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/stopwatch_entry.dart';
import '../providers/stopwatch_provider.dart';

class AddStopwatchSheet extends StatefulWidget {
  final StopwatchEntry? existing;

  const AddStopwatchSheet({super.key, this.existing});

  @override
  State<AddStopwatchSheet> createState() => _AddStopwatchSheetState();
}

class _AddStopwatchSheetState extends State<AddStopwatchSheet> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim().isEmpty ? '' : _nameCtrl.text.trim();

    final provider = context.read<StopwatchProvider>();
    if (widget.existing case final existing?) {
      await provider.updateStopwatch(
        existing.id,
        name: name,
      );
    } else {
      await provider.addStopwatch(StopwatchEntry(
        id: const Uuid().v4(),
        name: name,
      ));
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final color = context.watch<ThemeProvider>();

    return Container(
      decoration: BoxDecoration(
        color: color.surface(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: color.onSurface(context), borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text(widget.existing == null ? 'New Stopwatch' : 'Edit Stopwatch',
              style: TextStyle(color: color.primary(context), fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Stopwatch name', prefixIcon: Icon(Icons.label_outline)),
            style: TextStyle(color: color.onSurface(context)),
            textCapitalization: TextCapitalization.words,
            autofocus: true,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: color.primary(context),
                foregroundColor: color.onPrimary(context)
              ),
              child: Text(widget.existing == null ? 'Add Stopwatch' : 'Save Changes'),
            ),
          ),
        ],
      ),
    );
  }
}
