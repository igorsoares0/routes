import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../app/env.dart';
import '../../features/routes/domain/route_detail.dart';

/// Mapa para escolher um ponto: o pino fica fixo no centro e o motorista arrasta o mapa.
/// Avisa o centro sempre que o mapa para de mexer.
typedef PinPickerBuilder = Widget Function({
  Key? key,
  required LonLat initial,
  required double zoom,
  required ValueChanged<LonLat> onCenterChanged,
});

Widget _mapLibrePicker({
  Key? key,
  required LonLat initial,
  required double zoom,
  required ValueChanged<LonLat> onCenterChanged,
}) => _MapLibrePinPicker(
  key: key,
  initial: initial,
  zoom: zoom,
  onCenterChanged: onCenterChanged,
);

/// Nos testes, troca-se pelo mapa falso (o MapLibre precisa de plataforma nativa).
final pinPickerBuilderProvider = Provider<PinPickerBuilder>(
  (ref) => _mapLibrePicker,
);

class _MapLibrePinPicker extends StatefulWidget {
  const _MapLibrePinPicker({
    super.key,
    required this.initial,
    required this.zoom,
    required this.onCenterChanged,
  });

  final LonLat initial;
  final double zoom;
  final ValueChanged<LonLat> onCenterChanged;

  @override
  State<_MapLibrePinPicker> createState() => _MapLibrePinPickerState();
}

class _MapLibrePinPickerState extends State<_MapLibrePinPicker> {
  MapLibreMapController? _map;

  @override
  Widget build(BuildContext context) {
    return MapLibreMap(
      styleString: Env.mapStyleUrl,
      initialCameraPosition: CameraPosition(
        target: LatLng(widget.initial.lat, widget.initial.lon),
        zoom: widget.zoom,
      ),
      trackCameraPosition: true,
      onMapCreated: (m) => _map = m,
      onCameraIdle: () {
        final t = _map?.cameraPosition?.target;
        if (t != null) {
          widget.onCenterChanged(LonLat(lon: t.longitude, lat: t.latitude));
        }
      },
      compassEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      attributionButtonPosition: AttributionButtonPosition.bottomLeft,
    );
  }
}
