enum FuelType { regular, super_, diesel }

extension FuelTypeExtension on FuelType {
  String get gasTypeLabel => switch (this) {
    FuelType.regular => 'Régulier',
    FuelType.super_ => 'Super',
    FuelType.diesel => 'Diesel',
  };

  String get displayName => switch (this) {
    FuelType.regular => 'Ordinaire',
    FuelType.super_ => 'Super',
    FuelType.diesel => 'Diesel',
  };
}
