import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/rotas_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../routes/domain/route_detail.dart';
import '../data/photo_service.dart';
import 'run_controller.dart';

/// Tela 9 do doc §6: comprovante (mockup Comprovante.dc.html, RF-42 e RF-43).
///
/// Entregue: foto opcional + observação. Não entregue: motivo + foto e observação opcionais.
/// Grava no celular na hora; a foto sobe junto com a conclusão quando houver sinal.
/// Devolve true ao confirmar (a execução mostra "Desfazer").
class ProofScreen extends ConsumerStatefulWidget {
  const ProofScreen({
    super.key,
    required this.routeId,
    required this.stopId,
    this.failed = false,
  });

  final String routeId;
  final String stopId;
  final bool failed;

  @override
  ConsumerState<ProofScreen> createState() => _ProofScreenState();
}

const _reasons = ['absent', 'not_found', 'refused', 'other'];

class _ProofScreenState extends ConsumerState<ProofScreen> {
  late bool _failed = widget.failed;
  String _reason = 'absent'; // como no mockup: o mais comum já vem marcado
  String? _photo;
  final _note = TextEditingController();
  bool _saving = false, _shooting = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final l = AppLocalizations.of(context);
    setState(() => _shooting = true);
    try {
      final path = await ref.read(photoServiceProvider).take();
      if (path == null || !mounted) return;
      final old = _photo;
      setState(() => _photo = path);
      await ref.read(photoServiceProvider).discard(old);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.proofCameraFailed)));
      }
    } finally {
      if (mounted) setState(() => _shooting = false);
    }
  }

  Future<void> _removePhoto() async {
    final old = _photo;
    setState(() => _photo = null);
    await ref.read(photoServiceProvider).discard(old);
  }

  bool _confirmed = false;

  void _close() => context.pop(false);

  Future<void> _confirm() async {
    setState(() => _saving = true);
    final note = _note.text.trim();
    await ref
        .read(runActionsProvider)
        .complete(
          widget.routeId,
          widget.stopId,
          _failed ? 'failed' : 'delivered',
          failureReason: _failed ? _reason : null,
          notes: note.isEmpty ? null : note,
          photoPath: _photo,
        );
    _confirmed = true;
    if (mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final route = ref.watch(runRouteProvider(widget.routeId)).value;
    final stop = route?.stops.where((s) => s.id == widget.stopId).firstOrNull;
    // Próxima depois desta, para o botão "ir para a 15"
    final after = route?.ordered
        .where((s) => s.isPending && s.id != widget.stopId)
        .firstOrNull;

    return PopScope(
      // Saiu sem confirmar (X ou voltar): a foto tirada não vale e sai do celular
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_confirmed) {
          ref.read(photoServiceProvider).discard(_photo);
        }
      },
      child: Scaffold(
        backgroundColor: c.paper,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(stop: stop, onClose: _close),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _Toggle(
                  failed: _failed,
                  onChanged: (v) => setState(() => _failed = v),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                  children: _failed
                      ? [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                            child: Text(
                              l.proofWhatHappened,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          for (final r in _reasons)
                            _ReasonTile(
                              label: failureReasonLabel(l, r),
                              selected: _reason == r,
                              onTap: () => setState(() => _reason = r),
                            ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SmallPhoto(
                                path: _photo,
                                busy: _shooting,
                                tooltip: l.proofAddPhoto,
                                onTap: _takePhoto,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _note,
                                  minLines: 2,
                                  maxLines: 3,
                                  maxLength: 1000,
                                  decoration: InputDecoration(
                                    hintText: l.proofNoteOptional,
                                    counterText: '',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ]
                      : [
                          _PhotoBox(
                            path: _photo,
                            busy: _shooting,
                            onTake: _takePhoto,
                            onRemove: _removePhoto,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l.proofNote,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: c.muted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _note,
                            minLines: 3,
                            maxLines: 5,
                            maxLength: 1000,
                            decoration: InputDecoration(
                              hintText: l.proofNoteHint,
                              counterText: '',
                            ),
                          ),
                        ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 62,
                      child: FilledButton(
                        onPressed: _saving || stop == null ? null : _confirm,
                        style: FilledButton.styleFrom(
                          backgroundColor: _failed ? c.ink : c.accent,
                          foregroundColor: _failed ? c.paper : c.onAccent,
                          textStyle: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(switch ((_failed, after?.sequence)) {
                          (false, final int n) => l.proofConfirmNext(n),
                          (true, final int n) => l.proofRegisterNext(n),
                          (false, _) => l.proofConfirmLast,
                          (true, _) => l.proofRegisterLast,
                        }),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.proofSavedOffline,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Motivo de "não entregue" no idioma do app.
String failureReasonLabel(AppLocalizations l, String r) => switch (r) {
  'absent' => l.reasonAbsent,
  'not_found' => l.reasonNotFound,
  'refused' => l.reasonRefused,
  _ => l.reasonOther,
};

class _Header extends StatelessWidget {
  const _Header({required this.stop, required this.onClose});

  final Stop? stop;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final s = stop;
    final details = [
      if (s != null) ...s.complements,
      if (s != null && s.packageCount > 1) l.packagesCount(s.packageCount),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 12, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: l.proofClose,
            icon: const Icon(Icons.close),
            onPressed: onClose,
          ),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('${s?.sequence ?? ''}', style: Mono.s(c.onAccent)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s?.title ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (details.isNotEmpty)
                  Text(details, style: TextStyle(fontSize: 13, color: c.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.failed, required this.onChanged});

  final bool failed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    Widget option(String label, bool value) {
      final on = failed == value;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          child: Material(
            color: on ? c.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onChanged(value),
              child: SizedBox(
                height: 50,
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                      color: on ? c.paper : c.ink2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.divider,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          option(l.runDelivered, false),
          const SizedBox(width: 4),
          option(l.runNotDelivered, true),
        ],
      ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected ? c.ink : c.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? c.ink : c.muted,
                        width: selected ? 7 : 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Caixa grande da foto (entregue): tracejada para tirar; com a foto, trocar ou remover.
class _PhotoBox extends StatelessWidget {
  const _PhotoBox({
    required this.path,
    required this.busy,
    required this.onTake,
    required this.onRemove,
  });

  final String? path;
  final bool busy;
  final VoidCallback onTake;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    if (path != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 260,
              child: Image.file(
                File(path!),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(color: c.divider),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: busy ? null : onTake,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l.proofRetake),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l.proofRemovePhoto),
                ),
              ),
            ],
          ),
        ],
      );
    }
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: busy ? null : onTake,
        child: CustomPaint(
          painter: _DashedBorder(c.fieldBorder, 20),
          child: SizedBox(
            height: 260,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: c.accentTint,
                    shape: BoxShape.circle,
                  ),
                  child: busy
                      ? Padding(
                          padding: const EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: c.accentText,
                          ),
                        )
                      : Icon(
                          Icons.photo_camera_outlined,
                          size: 30,
                          color: c.accentText,
                        ),
                ),
                const SizedBox(height: 10),
                Text(
                  l.proofTakePhoto,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.proofPhotoHint,
                  style: TextStyle(fontSize: 13.5, color: c.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão pequeno de foto (não entregue).
class _SmallPhoto extends StatelessWidget {
  const _SmallPhoto({
    required this.path,
    required this.busy,
    required this.tooltip,
    required this.onTap,
  });

  final String? path;
  final bool busy;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onTap,
          child: CustomPaint(
            painter: path == null ? _DashedBorder(c.fieldBorder, 14) : null,
            child: SizedBox(
              width: 76,
              height: 76,
              child: path != null
                  ? Image.file(
                      File(path!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(color: c.divider),
                    )
                  : Icon(Icons.photo_camera_outlined, color: c.ink2),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ).deflate(1),
      );
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 7), paint);
        d += 12;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
