import 'package:flutter_test/flutter_test.dart';
import 'package:routesmobile/core/utils/polyline.dart';

void main() {
  test(
    'decodifica polyline com precisão 5 (exemplo da documentação do Google)',
    () {
      final pts = decodePolyline('_p~iF~ps|U_ulLnnqC_mqNvxq`@', precision: 5);
      expect(pts, [
        [-120.2, 38.5],
        [-120.95, 40.7],
        [-126.453, 43.252],
      ]);
    },
  );

  test('decodifica polyline com precisão 6 (Valhalla)', () {
    // (lat -29.7604, lon -51.1477) e (-29.7946, -51.1527), codificados com precisão 6
    final pts = decodePolyline(r'~wlww@fzxp`BnxaAnwH');
    expect(pts[0][0], closeTo(-51.1477, 1e-6));
    expect(pts[0][1], closeTo(-29.7604, 1e-6));
    expect(pts[1][0], closeTo(-51.1527, 1e-6));
    expect(pts[1][1], closeTo(-29.7946, 1e-6));
  });
}
