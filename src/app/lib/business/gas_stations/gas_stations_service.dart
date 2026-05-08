import 'package:app/access/gas_stations/gas_stations_repository.dart';
import 'package:app/business/gas_stations/gas_station.dart';

abstract interface class GasStationsService {
  factory GasStationsService(GasStationsRepository repository) =
      _GasStationsService;

  Future<List<GasStation>> fetchStations();
}

final class _GasStationsService implements GasStationsService {
  final GasStationsRepository _repository;
  List<GasStation>? _cache;

  _GasStationsService(this._repository);

  @override
  Future<List<GasStation>> fetchStations() async {
    if (_cache != null) return _cache!;
    final data = await _repository.fetchStations();
    _cache = data.map(GasStation.fromData).toList();
    return _cache!;
  }
}
