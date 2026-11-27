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

  /// Cliente "web" do projeto Firebase (google-services.json, client_type 3): o login com
  /// Google no Android precisa dele para devolver o token. Não é segredo.
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '639881165162-4o7nieu17v3jo3d7esfalfkq5329uk3r.apps.googleusercontent.com',
  );

  /// Chave pública do RevenueCat para Android (goog_...; não é segredo, doc §17).
  /// Vazia = compra simulada no servidor de desenvolvimento.
  static const revenuecatAndroidKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
  );

  /// Termos e política de privacidade (doc §21). Vazios até os documentos existirem.
  static const termsUrl = String.fromEnvironment('TERMS_URL');
  static const privacyUrl = String.fromEnvironment('PRIVACY_URL');

  /// Centro padrão do mapa quando ainda não há partida (São Leopoldo, cidade de teste).
  static const defaultLon = -51.1477;
  static const defaultLat = -29.7604;

  /// Estilo de mapa provisório (OpenFreeMap, sem chave). O definitivo é PMTiles no R2 (ADR-008).
  static const mapStyleUrl = String.fromEnvironment(
    'MAP_STYLE_URL',
    defaultValue: 'https://tiles.openfreemap.org/styles/positron',
  );
}
