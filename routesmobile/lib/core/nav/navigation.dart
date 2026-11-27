import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/routes/domain/route_detail.dart';
import '../../features/settings/presentation/me_controller.dart';

/// App de navegação para levar o motorista até a parada (RF-41).
enum NavApp {
  waze('Waze'),
  googleMaps('Google Maps'),
  appleMaps('Apple Maps');

  const NavApp(this.label);
  final String label;

  static NavApp? fromPref(String? v) => switch (v) {
    'waze' => waze,
    'google_maps' => googleMaps,
    'apple_maps' => appleMaps,
    _ => null, // automático
  };
}

/// Links que abrem a navegação direto no destino.
Uri navigationUri(
  NavApp app,
  LonLat p, {
  required bool android,
}) => switch (app) {
  NavApp.waze => Uri.parse(
    'https://waze.com/ul?ll=${p.lat},${p.lon}&navigate=yes',
  ),
  NavApp.googleMaps when android => Uri.parse(
    'google.navigation:q=${p.lat},${p.lon}&mode=d',
  ),
  NavApp.googleMaps => Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=${p.lat},${p.lon}&travelmode=driving',
  ),
  NavApp.appleMaps => Uri.parse(
    'https://maps.apple.com/?daddr=${p.lat},${p.lon}&dirflg=d',
  ),
};

class Navigation {
  bool get _android => Platform.isAndroid;

  /// Automático: Waze se estiver instalado; senão o mapa do sistema.
  Future<NavApp> resolve(NavApp? chosen) async {
    if (chosen != null) return chosen;
    if (await canLaunchUrl(Uri.parse('waze://'))) return NavApp.waze;
    return Platform.isIOS ? NavApp.appleMaps : NavApp.googleMaps;
  }

  Future<bool> open(NavApp app, LonLat p) async {
    final uri = navigationUri(app, p, android: _android);
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return true;
    }
    // App escolhido não abriu: tenta o Google Maps pelo navegador.
    return launchUrl(
      navigationUri(NavApp.googleMaps, p, android: false),
      mode: LaunchMode.externalApplication,
    );
  }
}

final navigationProvider = Provider<Navigation>((ref) => Navigation());

/// App que o botão "Navegar" vai abrir (Ajustes → app de navegação).
final navAppProvider = FutureProvider<NavApp>((ref) {
  final pref = ref.watch(meControllerProvider).value?.prefs.navApp;
  return ref.watch(navigationProvider).resolve(NavApp.fromPref(pref));
});
