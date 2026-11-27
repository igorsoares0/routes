import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../features/routes/domain/route_detail.dart';

enum LocationAccess { granted, denied, deniedForever, serviceOff }

/// Localização só com o app aberto, permissão "durante o uso" (doc §18 e §19).
class LocationService {
  Future<LocationAccess> status() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceOff;
    }
    return _map(await Geolocator.checkPermission());
  }

  /// Mostra o pedido do sistema (só "durante o uso").
  Future<LocationAccess> request() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceOff;
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    return _map(p);
  }

  /// Posição atual, ou null se não vier em 15 s.
  Future<LonLat?> current() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LonLat(lon: pos.longitude, lat: pos.latitude);
    } catch (_) {
      return null;
    }
  }

  /// Última posição conhecida, sem esperar o GPS (só com permissão já dada).
  Future<LonLat?> lastKnown() async {
    try {
      if (await status() != LocationAccess.granted) return null;
      final p = await Geolocator.getLastKnownPosition();
      return p == null ? null : LonLat(lon: p.longitude, lat: p.latitude);
    } catch (_) {
      return null;
    }
  }

  /// Posição enquanto a tela de execução está aberta (a cada ~10 m andados).
  Stream<LonLat> positions() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    ),
  ).map((p) => LonLat(lon: p.longitude, lat: p.latitude));

  Future<void> openAppSettings() => Geolocator.openAppSettings();

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  LocationAccess _map(LocationPermission p) => switch (p) {
    LocationPermission.whileInUse ||
    LocationPermission.always => LocationAccess.granted,
    LocationPermission.deniedForever => LocationAccess.deniedForever,
    _ => LocationAccess.denied,
  };
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);
