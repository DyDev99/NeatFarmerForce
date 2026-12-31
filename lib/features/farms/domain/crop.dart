/// What grows on a farm. Stored by name: do not rename a value.
enum Crop {
  rice('Rice', 110),
  corn('Corn', 100),
  banana('Bananas', null),
  cassava('Cassava', 300),
  vegetables('Vegetables', 60),
  mango('Mangoes', null),
  pepper('Pepper', null),
  cashew('Cashews', null),
  beans('Beans', 75);

  const Crop(this.label, this.daysToHarvest);

  /// English name. Translate it with `context.tr`.
  final String label;

  /// About how long it grows. Null for plants that stay for years.
  final int? daysToHarvest;

  String get picture => 'assets/pictures/crop_${this == vegetables ? 'veg' : name}.svg';

  String get suggestedFarmName => switch (this) {
    Crop.rice => 'Rice field',
    Crop.corn => 'Corn field',
    Crop.banana => 'Banana garden',
    Crop.cassava => 'Cassava farm',
    Crop.vegetables => 'Vegetable farm',
    Crop.mango => 'Mango farm',
    Crop.pepper => 'Pepper farm',
    Crop.cashew => 'Cashew farm',
    Crop.beans => 'Bean farm',
  };
}
