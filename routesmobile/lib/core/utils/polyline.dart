/// Decodifica polyline codificada (algoritmo do Google). O Valhalla usa precisão 6.
///
/// Devolve pares [lon, lat], prontos para GeoJSON.
List<List<double>> decodePolyline(String encoded, {int precision = 6}) {
  final factor = _pow10(precision);
  final coords = <List<double>>[];
  var index = 0, lat = 0, lon = 0;

  int next() {
    var result = 0, shift = 0, b = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);
    return (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
  }

  while (index < encoded.length) {
    lat += next();
    lon += next();
    coords.add([lon / factor, lat / factor]);
  }
  return coords;
}

double _pow10(int n) {
  var v = 1.0;
  for (var i = 0; i < n; i++) {
    v *= 10;
  }
  return v;
}
