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
///
/// [run] = execução (guia, "Marcadores"): só o trecho atual em laranja, os próximos
/// tracejados; parada atual laranja, pendentes brancas com borda, feitas viram ponto cinza;
/// posição do motorista no mapa (RF-47).
typedef RouteMapBuilder = Widget Function({
  Key? key,
  required RouteDetail route,
  required double bottomInset,
  Stop? focus,
  bool run,
});

Widget _mapLibreRouteMap({
  Key? key,
  required RouteDetail route,
  required double bottomInset,
  Stop? focus,
  bool run = false,
}) => _RouteMap(
  key: key,
  route: route,
  bottomInset: bottomInset,
  focus: focus,
  run: run,
);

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
    this.run = false,
  });

  final RouteDetail route;
  final double bottomInset;
  final Stop? focus;
  final bool run;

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
        if (leg.polyline6.isNotEmpty && _legKind(leg) != 'done')
          {
            'type': 'Feature',
            'properties': <String, dynamic>{'kind': _legKind(leg)},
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
          _point(s.location!, {
            'n': '${s.sequence}',
            'review': s.needsReview,
            'state': _stopState(s),
          }),
    ],
  };

  /// plan = mapa da rota otimizada; na execução: current | pending | done.
  String _legKind(Leg leg) {
    if (!widget.run) return 'plan';
    final cur = widget.route.currentLeg;
    if (widget.route.isDone || leg.idx < cur) return 'done';
    return leg.idx == cur ? 'current' : 'next';
  }

  String _stopState(Stop s) {
    if (!widget.run) return 'plan';
    if (!s.isPending) return 'done';
    return s.id == widget.route.nextStop?.id ? 'current' : 'pending';
  }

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
    const solid = [
      'in',
      ['get', 'kind'],
      [
        'literal',
        ['plan', 'current'],
      ],
    ];
    await map.addLineLayer(
      'route',
      'route-next',
      const LineLayerProperties(
        lineColor: '#9C958A',
        lineWidth: 4,
        lineDasharray: [0.5, 2],
        lineCap: 'round',
      ),
      filter: [
        '==',
        ['get', 'kind'],
        'next',
      ],
      enableInteraction: false,
    );
    await map.addLineLayer(
      'route',
      'route-casing',
      LineLayerProperties(
        lineColor: widget.run ? '#FFFFFF' : '#ECE8E0',
        lineWidth: 10,
        lineJoin: 'round',
        lineCap: 'round',
      ),
      filter: solid,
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
      filter: solid,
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
        circleRadius: [
          'match',
          ['get', 'state'],
          'current',
          16,
          'done',
          6,
          12,
        ],
        circleColor: [
          'match',
          ['get', 'state'],
          'current',
          _hex(c.accent),
          'done',
          '#B5AEA1',
          'pending',
          '#FFFFFF',
          [
            'case',
            ['get', 'review'],
            _hex(c.warnMark),
            _hex(c.ink),
          ],
        ],
        circleStrokeColor: [
          'match',
          ['get', 'state'],
          'pending',
          _hex(c.ink),
          '#FFFFFF',
        ],
        circleStrokeWidth: [
          'match',
          ['get', 'state'],
          'done',
          0,
          2,
        ],
      ),
      enableInteraction: false,
    );
    await map.addSymbolLayer(
      'stops',
      'stops-number',
      SymbolLayerProperties(
        textField: [
          'match',
          ['get', 'state'],
          'done',
          '',
          ['get', 'n'],
        ],
        textFont: const ['Noto Sans Bold'],
        textSize: [
          'match',
          ['get', 'state'],
          'current',
          14,
          11,
        ],
        textColor: [
          'match',
          ['get', 'state'],
          'pending',
          _hex(c.ink),
          '#FFFFFF',
        ],
        textAllowOverlap: true,
        textIgnorePlacement: true,
      ),
      enableInteraction: false,
    );
    _ready = true;
    final f = widget.focus?.location;
    if (widget.run && f != null) {
      await _map?.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(f.lat, f.lon), 15),
      );
    } else {
      await _fit();
    }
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
      // Execução: ponto azul do motorista (permissão "durante o uso" já pedida no início)
      myLocationEnabled: widget.run,
      myLocationRenderMode: MyLocationRenderMode.normal,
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
