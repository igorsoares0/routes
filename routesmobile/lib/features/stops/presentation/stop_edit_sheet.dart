import 'package:flutter/material.dart';

import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';
import '../../routes/domain/route_detail.dart';

/// O que a folha de edição devolve.
sealed class StopEditResult {}

/// Campos alterados, no formato do PATCH /v1/stops/{id}.
class StopEditSave extends StopEditResult {
  StopEditSave(this.changes);
  final Map<String, dynamic> changes;
}

class StopEditDelete extends StopEditResult {}

class StopEditUngroup extends StopEditResult {}

/// RF-14: editar endereço, complementos, observação, pacotes, janela e prioridade.
Future<StopEditResult?> showStopEditSheet(BuildContext context, Stop stop) =>
    showModalBottomSheet<StopEditResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _StopEditSheet(stop: stop),
    );

class _StopEditSheet extends StatefulWidget {
  const _StopEditSheet({required this.stop});
  final Stop stop;

  @override
  State<_StopEditSheet> createState() => _StopEditSheetState();
}

class _StopEditSheetState extends State<_StopEditSheet> {
  late final _address = TextEditingController(text: widget.stop.rawAddress);
  late final _complements = TextEditingController(
    text: widget.stop.complements.join(', '),
  );
  late final _notes = TextEditingController(text: widget.stop.notes ?? '');
  late int _packages = widget.stop.packageCount;
  late TimeOfDay? _from = _parse(widget.stop.timeWindowStart);
  late TimeOfDay? _to = _parse(widget.stop.timeWindowEnd);
  late bool _priority = widget.stop.priority > 0;

  @override
  void dispose() {
    _address.dispose();
    _complements.dispose();
    _notes.dispose();
    super.dispose();
  }

  Map<String, dynamic> _changes() {
    final s = widget.stop;
    final out = <String, dynamic>{};
    final address = _address.text.trim();
    if (address.isNotEmpty && address != s.rawAddress) {
      out['raw_address'] = address;
    }
    final comps = [
      for (final c in _complements.text.split(','))
        if (c.trim().isNotEmpty) c.trim(),
    ];
    if (comps.join('|') != s.complements.join('|')) out['complements'] = comps;
    final notes = _notes.text.trim();
    if (notes != (s.notes ?? '')) out['notes'] = notes;
    if (_packages != s.packageCount) out['package_count'] = _packages;
    final from = _format(_from), to = _format(_to);
    if (from != s.timeWindowStart || to != s.timeWindowEnd) {
      out['time_window_start'] = from;
      out['time_window_end'] = to;
    }
    final priority = _priority ? 50 : 0;
    if (priority != s.priority) out['priority'] = priority;
    return out;
  }

  Future<void> _pick(bool start) async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          (start ? _from : _to) ?? TimeOfDay(hour: start ? 9 : 12, minute: 0),
    );
    if (picked != null) setState(() => start ? _from = picked : _to = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final text = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.stopEditTitle, style: text.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _address,
              decoration: InputDecoration(labelText: l.stopFieldAddress),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _complements,
              decoration: InputDecoration(labelText: l.stopFieldComplements),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(labelText: l.stopFieldNotes),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(l.stopFieldPackages, style: text.titleMedium),
                ),
                IconButton.outlined(
                  tooltip: l.commonLess,
                  onPressed: _packages > 1
                      ? () => setState(() => _packages--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    '$_packages',
                    textAlign: TextAlign.center,
                    style: Mono.l(c.ink).copyWith(fontSize: 20),
                  ),
                ),
                IconButton.outlined(
                  tooltip: l.commonMore,
                  onPressed: () => setState(() => _packages++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l.stopFieldWindow, style: text.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pick(true),
                    child: Text(
                      _from == null
                          ? l.stopWindowFrom
                          : '${l.stopWindowFrom} ${localizations.formatTimeOfDay(_from!, alwaysUse24HourFormat: true)}',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pick(false),
                    child: Text(
                      _to == null
                          ? l.stopWindowTo
                          : '${l.stopWindowTo} ${localizations.formatTimeOfDay(_to!, alwaysUse24HourFormat: true)}',
                    ),
                  ),
                ),
              ],
            ),
            if (_from != null || _to != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() => _from = _to = null),
                  child: Text(l.stopWindowNone),
                ),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _priority,
              activeThumbColor: c.accent,
              onChanged: (v) => setState(() => _priority = v),
              title: Text(l.stopFieldPriority),
              subtitle: Text(l.stopPriorityHint),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: l.commonSave,
              onPressed: () => Navigator.pop(context, StopEditSave(_changes())),
            ),
            if (widget.stop.packageCount > 1) ...[
              const SizedBox(height: 8),
              SecondaryButton(
                label: l.stopUngroup(widget.stop.packageCount),
                icon: Icons.call_split,
                onPressed: () => Navigator.pop(context, StopEditUngroup()),
              ),
            ],
            const SizedBox(height: 4),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: c.danger),
              onPressed: () => Navigator.pop(context, StopEditDelete()),
              icon: const Icon(Icons.delete_outline),
              label: Text(l.stopDelete),
            ),
          ],
        ),
      ),
    );
  }
}

TimeOfDay? _parse(String? hhmmss) {
  if (hhmmss == null) return null;
  final parts = hhmmss.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

String? _format(TimeOfDay? t) => t == null
    ? null
    : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';
