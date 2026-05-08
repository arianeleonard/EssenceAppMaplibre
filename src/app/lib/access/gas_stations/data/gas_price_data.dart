import 'package:json_annotation/json_annotation.dart';

part 'gas_price_data.g.dart';

@JsonSerializable()
final class GasPriceData {
  @JsonKey(name: 'GasType')
  final String? gasType;

  @JsonKey(name: 'Price')
  final String? priceString;

  @JsonKey(name: 'IsAvailable')
  final bool? isAvailable;

  const GasPriceData({this.gasType, this.priceString, this.isAvailable});

  factory GasPriceData.fromJson(Map<String, dynamic> json) =>
      _$GasPriceDataFromJson(json);

  Map<String, dynamic> toJson() => _$GasPriceDataToJson(this);

  double? parsePrice() {
    if (isAvailable != true) return null;
    final raw = priceString;
    if (raw == null) return null;
    return double.tryParse(raw.replaceAll('\u00A2', '').trim());
  }
}
