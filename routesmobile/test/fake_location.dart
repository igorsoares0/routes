import 'package:routesmobile/core/location/location_service.dart';
import 'package:routesmobile/features/routes/domain/route_detail.dart';

/// Localização falsa para testes (o geolocator precisa do aparelho).
class FakeLocation extends LocationService {
  FakeLocation({
    this.access = LocationAccess.denied,
    this.grantOnRequest = true,
  });

  LocationAccess access;
  bool grantOnRequest;
  LonLat? here = const LonLat(lon: -51.1477, lat: -29.7604);
  int requests = 0, settingsOpened = 0;

  @override
  Future<LocationAccess> status() async => access;

  @override
  Future<LocationAccess> request() async {
    requests++;
    if (access == LocationAccess.denied && grantOnRequest) {
      access = LocationAccess.granted;
    }
    return access;
  }

  @override
  Future<LonLat?> current() async => here;

  @override
  Future<void> openAppSettings() async => settingsOpened++;
}
