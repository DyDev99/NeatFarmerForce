import 'package:nff_farmer_app/features/farms/domain/farm.dart';

abstract interface class FarmsRepository {
  /// In the order they were added. Emits again after every change.
  Stream<List<Farm>> watchAll();

  /// Adds the farm, or replaces the one with the same id.
  Future<void> save(Farm farm);

  /// The farm and its diary go away, here and on the other phones.
  Future<void> remove(String id);
}
