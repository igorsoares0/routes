import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../routes/domain/route_detail.dart';

/// Uma sugestão do autocompletar (GET /v1/geocode/suggest, RF-11).
class AddressSuggestion {
  const AddressSuggestion({
    required this.label,
    required this.kind,
    required this.source,
    required this.text,
    this.district,
    this.city,
    this.location,
    this.numberStatus,
  });

  final String label;
  final String? district, city;
  final LonLat? location;

  /// "street" (falta o número) ou "address".
  final String kind;

  /// "exact" (número existe na base), "approx" ou null.
  final String? numberStatus;

  /// "cnefe" ou "here".
  final String source;

  /// O que volta para o campo ao escolher.
  final String text;

  bool get isStreet => kind == 'street';

  factory AddressSuggestion.fromJson(Map<String, dynamic> j) =>
      AddressSuggestion(
        label: j['label'] as String,
        district: j['district'] as String?,
        city: j['city'] as String?,
        location: j['location'] == null
            ? null
            : LonLat.fromJson(j['location'] as Map<String, dynamic>),
        kind: j['kind'] as String,
        numberStatus: j['number_status'] as String?,
        source: j['source'] as String,
        text: j['text'] as String,
      );

  /// Corpo "pick" de POST /stops: a parada entra já localizada.
  Map<String, dynamic> toPick() => {
    'lon': location!.lon,
    'lat': location!.lat,
    'label': label,
    'district': district,
    'source': source,
    'number_status': numberStatus,
  };
}

class SuggestRepository {
  SuggestRepository(this._api);

  final ApiClient _api;

  Future<List<AddressSuggestion>> suggest(String q, {LonLat? near}) async {
    final query = Uri(
      queryParameters: {
        'q': q,
        if (near != null) 'lon': '${near.lon}',
        if (near != null) 'lat': '${near.lat}',
      },
    ).query;
    final data = await _api.get<Map<String, dynamic>>(
      '/v1/geocode/suggest?$query',
    );
    return [
      for (final s in data['suggestions'] as List)
        AddressSuggestion.fromJson(s as Map<String, dynamic>),
    ];
  }
}

final suggestRepositoryProvider = Provider<SuggestRepository>(
  (ref) => SuggestRepository(ref.watch(apiClientProvider)),
);
