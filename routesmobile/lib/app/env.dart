/// Configuração por build: `flutter run --dart-define=API_BASE_URL=http://...`
///
/// - Chrome / Windows: http://localhost:8000 (padrão)
/// - Emulador Android: http://10.0.2.2:8000
/// - Celular na mesma rede: `http://IP-DO-PC:8000`
class Env {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  /// Centro padrão do mapa quando ainda não há partida (São Leopoldo, cidade de teste).
  static const defaultLon = -51.1477;
  static const defaultLat = -29.7604;

  /// Estilo de mapa provisório (OpenFreeMap, sem chave). O definitivo é PMTiles no R2 (ADR-008).
  static const mapStyleUrl = String.fromEnvironment(
    'MAP_STYLE_URL',
    defaultValue: 'https://tiles.openfreemap.org/styles/positron',
  );
}
