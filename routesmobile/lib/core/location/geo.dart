import 'dart:math' as math;

import '../../features/routes/domain/route_detail.dart';

/// Distância em metros entre dois pontos (haversine).
double distanceM(LonLat a, LonLat b) {
  const r = 6371000.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(b.lat - a.lat), dLon = rad(b.lon - a.lon);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.lat)) *
          math.cos(rad(b.lat)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.sqrt(h));
}

/// RF-47: perto o bastante para sugerir "Chegou? Marcar entregue".
const arrivalRadiusM = 50.0;
