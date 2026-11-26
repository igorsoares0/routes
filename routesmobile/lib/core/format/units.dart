import 'package:intl/intl.dart';

/// Distâncias: metros na API; no app, km ou milhas conforme a preferência (doc §19, RNF-17).
const _metersPerMile = 1609.344;

/// 41200 m → "41,2 km" (pt) / "25.6 mi" (en, milhas).
String formatDistance(int meters, String units, String locale) {
  final value = units == 'mi' ? meters / _metersPerMile : meters / 1000;
  return '${NumberFormat('0.0', locale).format(value)} ${units == 'mi' ? 'mi' : 'km'}';
}

/// Só o número, para quem mostra a unidade separada ("20,0" + " km").
String formatDistanceValue(int meters, String units, String locale) {
  final value = units == 'mi' ? meters / _metersPerMile : meters / 1000;
  return NumberFormat('0.0', locale).format(value);
}

String unitLabel(String units) => units == 'mi' ? 'mi' : 'km';
