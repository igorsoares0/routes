import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/stop_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../routes/domain/route_detail.dart';
import '../../routes/presentation/route_controller.dart';

/// RF-34: reordenar arrastando, sem nova otimização. O servidor recalcula trechos e horários.
class ReorderScreen extends ConsumerStatefulWidget {
  const ReorderScreen({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<ReorderScreen> createState() => _ReorderScreenState();
}

class _ReorderScreenState extends ConsumerState<ReorderScreen> {
  List<Stop>? _order;
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await ref.read(routeControllerProvider(widget.routeId).notifier).setOrder(
        [for (final s in _order!) s.id],
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErrorText(AppLocalizations.of(context), e)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final route = ref.watch(routeControllerProvider(widget.routeId)).value;
    _order ??= route?.ordered;
    final order = _order ?? [];

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l.commonBack,
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    onPressed: () => context.pop(),
                  ),
                  Text(
                    l.reorderTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Text(
                l.reorderHint,
                style: TextStyle(fontSize: 14, color: c.ink2),
              ),
            ),
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: order.length,
                onReorderItem: (from, to) => setState(() {
                  // O índice de destino já vem ajustado pela remoção.
                  order.insert(to, order.removeAt(from));
                }),
                itemBuilder: (context, i) {
                  final s = order[i];
                  return Container(
                    key: ValueKey(s.id),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.line),
                    ),
                    child: ListTile(
                      minVerticalPadding: 12,
                      leading: StopBadge(number: i + 1),
                      title: Text(
                        s.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: s.district == null ? null : Text(s.district!),
                      trailing: ReorderableDragStartListener(
                        index: i,
                        child: Icon(Icons.drag_handle, color: c.muted),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: PrimaryButton(
                label: l.reorderSave,
                loading: _busy,
                onPressed: order.length > 1 ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
