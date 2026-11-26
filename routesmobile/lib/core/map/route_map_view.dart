import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../app/env.dart';
import '../../features/routes/domain/route_detail.dart';
import '../theme/rotas_theme.dart';
import '../utils/polyline.dart';

/// Mapa da rota otimizada (guia visual, seção Mapa): trajeto em laranja sobre contorno,
/// paradas numeradas (âmbar se a posição é duvidosa) e partida.
typedef RouteMapBuilder = Widget Function({
  Key? key,
  required RouteDetail route,
  required double bottomInset,
  Stop? focus,
});

Widget _mapLibreRouteMap({
  Key? key,
  required RouteDetail route,
  required double bottomInset,
  Stop? focus,
}) => _RouteMap(key: key, route: route, bottomInset: bottomInset, focus: focus);

/// Nos testes, troca-se por um mapa falso (o MapLibre precisa de plataforma nativa).
final routeMapBuilderProvider = Provider<RouteMapBuilder>(
  (ref) => _mapLibreRouteMap,
);

class _RouteMap extends StatefulWidget {
  const _RouteMap({
    super.key,
    required this.route,
    required this.bottomInset,
    this.focus,
  });

  final RouteDetail route;
  final double bottomInset;
  final Stop? focus;

  @override
  State<_RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<_RouteMap> {
  MapLibreMapController? _map;
  bool _ready = false;

  @override
  void didUpdateWidget(_RouteMap old) {
    super.didUpdateWidget(old);
    if (!_ready) return;
    final f = widget.focus;
    if (f != null && f != old.focus && f.location != null) {
      _map?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(f.location!.lat, f.location!.lon),
          16,
        ),
      );
    }
    if (old.route != widget.route) _updateSources();
  }

  Map<String, dynamic> _routeGeoJson() => {
    'type': 'FeatureCollection',
    'features': [
      for (final leg in widget.route.legs)
        if (leg.polyline6.isNotEmpty)
          {
            'type': 'Feature',
            'properties': <String, dynamic>{},
            'geometry': {
              'type': 'LineString',
              'coordinates': decodePolyline(leg.polyline6),
            },
          },
    ],
  };

  Map<String, dynamic> _stopsGeoJson() => {
    'type': 'FeatureCollection',
    'features': [
      for (final s in widget.route.ordered)
        if (s.location != null)
          _point(s.location!, {'n': '${s.sequence}', 'review': s.needsReview}),
    ],
  };

  Map<String, dynamic> _startGeoJson() => {
    'type': 'FeatureCollection',
    'features': [
      if (widget.route.start != null) _point(widget.route.start!, {}),
    ],
  };

  Future<void> _updateSources() async {
    await _map?.setGeoJsonSource('route', _routeGeoJson());
    await _map?.setGeoJsonSource('stops', _stopsGeoJson());
    await _map?.setGeoJsonSource('start', _startGeoJson());
  }

  Future<void> _onStyleLoaded() async {
    final map = _map;
    if (map == null) return;
    final c = RotasColors.light;
    await map.addGeoJsonSource('route', _routeGeoJson());
    await map.addLineLayer(
      'route',
      'route-casing',
      const LineLayerProperties(
        lineColor: '#ECE8E0',
        lineWidth: 10,
        lineJoin: 'round',
        lineCap: 'round',
      ),
      enableInteraction: false,
    );
    await map.addLineLayer(
      'route',
      'route-line',
      LineLayerProperties(
        lineColor: _hex(c.accent),
        lineWidth: 6,
        lineJoin: 'round',
        lineCap: 'round',
      ),
      enableInteraction: false,
    );
    await map.addGeoJsonSource('start', _startGeoJson());
    await map.addCircleLayer(
      'start',
      'start-dot',
      CircleLayerProperties(
        circleRadius: 8,
        circleColor: '#FFFFFF',
        circleStrokeColor: _hex(c.ink),
        circleStrokeWidth: 4,
      ),
      enableInteraction: false,
    );
    await map.addGeoJsonSource('stops', _stopsGeoJson());
    await map.addCircleLayer(
      'stops',
      'stops-badge',
      CircleLayerProperties(
        circleRadius: 12,
        circleColor: [
          'case',
          ['get', 'review'],
          _hex(c.warnMark),
          _hex(c.ink),
        ],
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 2,
      ),
      enableInteraction: false,
    );
    await map.addSymbolLayer(
      'stops',
      'stops-number',
      const SymbolLayerProperties(
        textField: ['get', 'n'],
        textFont: ['Noto Sans Bold'],
        textSize: 11,
        textColor: '#FFFFFF',
        textAllowOverlap: true,
        textIgnorePlacement: true,
      ),
      enableInteraction: false,
    );
    _ready = true;
    await _fit();
  }

  Future<void> _fit() async {
    final pts = [
      if (widget.route.start != null) widget.route.start!,
      for (final s in widget.route.ordered)
        if (s.location != null) s.location!,
    ];
    if (pts.isEmpty) return;
    final bounds = LatLngBounds(
      southwest: LatLng(
        pts.map((p) => p.lat).reduce(math.min),
        pts.map((p) => p.lon).reduce(math.min),
      ),
      northeast: LatLng(
        pts.map((p) => p.lat).reduce(math.max),
        pts.map((p) => p.lon).reduce(math.max),
      ),
    );
    await _map?.animateCamera(
      CameraUpdate.newLatLngBounds(
        bounds,
        left: 40,
        right: 40,
        top: 90,
        bottom: widget.bottomInset + 30,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.route.start;
    return MapLibreMap(
      styleString: Env.mapStyleUrl,
      initialCameraPosition: CameraPosition(
        target: LatLng(
          start?.lat ?? Env.defaultLat,
          start?.lon ?? Env.defaultLon,
        ),
        zoom: 12,
      ),
      onMapCreated: (m) => _map = m,
      onStyleLoadedCallback: _onStyleLoaded,
      compassEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      attributionButtonPosition: AttributionButtonPosition.topRight,
    );
  }
}

Map<String, dynamic> _point(LonLat p, Map<String, dynamic> props) => {
  'type': 'Feature',
  'properties': props,
  'geometry': {
    'type': 'Point',
    'coordinates': [p.lon, p.lat],
  },
};

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
