import 'package:flutter/material.dart';

import '../../core/theme/rotas_theme.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/callout.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/next_stop_card.dart';
import '../../core/widgets/rotas_bottom_sheet.dart';
import '../../core/widgets/stop_badge.dart';
import '../../core/widgets/stop_list_tile.dart';
import '../../l10n/app_localizations.dart';

/// Vitrine dos componentes (só em builds de teste). Os textos aqui são dados de exemplo.
class ComponentsScreen extends StatefulWidget {
  const ComponentsScreen({super.key});

  @override
  State<ComponentsScreen> createState() => _ComponentsScreenState();
}

class _ComponentsScreenState extends State<ComponentsScreen> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = buildRotasTheme(_dark ? Brightness.dark : Brightness.light);
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final c = Theme.of(context).extension<RotasColors>()!;
          return Scaffold(
            appBar: AppBar(
              backgroundColor: c.paper,
              surfaceTintColor: Colors.transparent,
              title: Text(l.devComponentsTitle),
              actions: [
                IconButton(
                  tooltip: _dark ? 'Claro' : 'Escuro',
                  icon: Icon(_dark ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => setState(() => _dark = !_dark),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Section('PrimaryButton'),
                PrimaryButton(
                  label: 'Otimizar 12 paradas',
                  icon: Icons.arrow_forward,
                  onPressed: () {},
                ),
                const SizedBox(height: 8),
                const PrimaryButton(
                  label: 'Otimizar',
                  loading: true,
                  loadingLabel: 'Otimizando… 4s',
                  onPressed: null,
                ),
                const SizedBox(height: 8),
                const PrimaryButton(label: 'Desabilitado', onPressed: null),
                _Section('SecondaryButton'),
                SecondaryButton(
                  label: 'Colar lista',
                  icon: Icons.content_paste,
                  onPressed: () {},
                ),
                const SizedBox(height: 8),
                SecondaryButton(
                  label: 'Navegar no Waze',
                  icon: Icons.navigation,
                  variant: SecondaryVariant.ink,
                  height: 58,
                  onPressed: () {},
                ),
                _Section('StopBadge'),
                const Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StopBadge(number: 3),
                    StopBadge(number: 4, variant: StopBadgeVariant.current),
                    StopBadge(number: 5, variant: StopBadgeVariant.failed),
                    StopBadge(number: 6, variant: StopBadgeVariant.delivered),
                    StopBadge(
                      number: 14,
                      variant: StopBadgeVariant.current,
                      size: StopBadgeSize.card,
                    ),
                  ],
                ),
                _Section('InfoChip'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const InfoChip(label: 'AP 302'),
                    InfoChip(
                      label: l.packagesCount(3),
                      variant: InfoChipVariant.accent,
                      icon: Icons.inventory_2_outlined,
                    ),
                    const InfoChip(
                      label: '14:00–15:00',
                      variant: InfoChipVariant.warn,
                      mono: true,
                    ),
                    const InfoChip(
                      label: '−9,2 km',
                      variant: InfoChipVariant.ok,
                    ),
                    InfoChip(
                      label: l.packagesCount(2),
                      variant: InfoChipVariant.accent,
                      compact: true,
                    ),
                    const InfoChip(
                      label: '14:00–15:00',
                      variant: InfoChipVariant.warn,
                      compact: true,
                      mono: true,
                    ),
                  ],
                ),
                _Section('Callout'),
                Callout(
                  count: 2,
                  title: 'Endereços para conferir.',
                  message: 'O pino pode estar fora da porta.',
                  actionLabel: 'Revisar',
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                const Callout(
                  variant: CalloutVariant.ok,
                  icon: Icons.check_circle_outline,
                  message: 'Rota 9,2 km mais curta que a ordem da lista.',
                ),
                const SizedBox(height: 8),
                Callout(
                  variant: CalloutVariant.ink,
                  icon: Icons.sync,
                  message: '3 entregas esperando sinal para sincronizar.',
                  actionLabel: 'Ver',
                  onTap: () {},
                ),
                _Section('StopListTile'),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      StopListTile(
                        title: 'R. Vergueiro, 1421',
                        subtitle: 'Paraíso',
                        onRemove: () {},
                        removeTooltip: l.commonRemove,
                      ),
                      StopListTile(
                        title: 'Av. Paulista, 1578',
                        subtitle: 'Bela Vista',
                        chips: [
                          InfoChip(
                            label: l.packagesCount(3),
                            variant: InfoChipVariant.accent,
                            compact: true,
                          ),
                        ],
                        onRemove: () {},
                        removeTooltip: l.commonRemove,
                      ),
                      StopListTile(
                        title: 'R. das Flores, s/n',
                        subtitle: l.stopReviewHint,
                        variant: StopTileVariant.review,
                        onRemove: () {},
                        removeTooltip: l.commonRemove,
                      ),
                      StopListTile(
                        title: l.stopLocating('R. Augusta, 2690'),
                        variant: StopTileVariant.locating,
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      StopListTile(
                        title: 'R. Vergueiro, 1421',
                        subtitle: 'Paraíso · 2,1 km',
                        variant: StopTileVariant.optimized,
                        sequence: 1,
                        eta: '13:42',
                        onTap: () {},
                      ),
                      StopListTile(
                        title: 'R. Joaquim Floriano, 466',
                        subtitle: 'Itaim Bibi',
                        chips: const [
                          InfoChip(
                            label: '14:00–15:00',
                            variant: InfoChipVariant.warn,
                            compact: true,
                            mono: true,
                          ),
                        ],
                        variant: StopTileVariant.optimized,
                        sequence: 2,
                        eta: '14:22',
                        showDivider: false,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                _Section('NextStopCard'),
                NextStopCard(
                  sequence: 14,
                  caption: 'Próxima parada',
                  distanceLine: '1,4 km · 6 min',
                  eta: '14:22',
                  etaCaption: 'previsto',
                  address: 'R. Joaquim Floriano, 466',
                  chips: [
                    const InfoChip(label: 'AP 52'),
                    InfoChip(
                      label: l.packagesCount(3),
                      variant: InfoChipVariant.accent,
                      icon: Icons.inventory_2_outlined,
                    ),
                  ],
                  note: 'Interfone 52. Se ninguém atender, deixar com o porteiro.',
                  actions: SecondaryButton(
                    label: 'Navegar',
                    icon: Icons.navigation,
                    variant: SecondaryVariant.ink,
                    height: 58,
                    onPressed: () {},
                  ),
                ),
                _Section('RotasBottomSheet'),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    color: c.line,
                    padding: const EdgeInsets.only(top: 40),
                    child: const RotasBottomSheet(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Conteúdo da folha'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(title.toUpperCase(), style: Mono.overline(c.muted)),
    );
  }
}
