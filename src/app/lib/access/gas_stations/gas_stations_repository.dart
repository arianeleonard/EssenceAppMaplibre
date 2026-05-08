import 'dart:convert';
import 'dart:isolate';

import 'package:app/access/gas_stations/data/gas_station_feature_data.dart';
import 'package:archive/archive.dart';
import 'package:dio/dio.dart';

abstract interface class GasStationsRepository {
  factory GasStationsRepository(Dio dio) = _GasStationsRepository;

  Future<List<GasStationFeatureData>> fetchStations();
}

final class _GasStationsRepository implements GasStationsRepository {
  static const _stationsUrl =
      'https://regieessencequebec.ca/stations.geojson.gz';

  final Dio _dio;

  _GasStationsRepository(this._dio);

  @override
  Future<List<GasStationFeatureData>> fetchStations() async {
    final response = await _dio.get<List<int>>(
      _stationsUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    return Isolate.run(() => _parseGzip(response.data!));
  }
}

List<GasStationFeatureData> _parseGzip(List<int> bytes) {
  List<int> decompressed;
  try {
    decompressed = GZipDecoder().decodeBytes(bytes);
  } catch (_) {
    // HTTP client (OkHttp on Android) already decompressed the response.
    decompressed = bytes;
  }
  final jsonString = utf8.decode(decompressed);
  final json = jsonDecode(jsonString) as Map<String, dynamic>;
  final features = json['features'] as List<dynamic>;
  return features
      .map(
        (f) =>
            GasStationFeatureData.fromGeoJsonFeature(f as Map<String, dynamic>),
      )
      .toList();
}
