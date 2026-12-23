import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/plant.dart';

// All database code lives in this class.
// Hive stores each plant as a Map under a number (its key).
class PlantDatabase {
  Box? _box;

  // Opens the database once, then reuses it.
  Future<Box> _open() async {
    if (_box != null) return _box!;

    await Hive.initFlutter();
    final bool firstTime = !await Hive.boxExists('plants');
    final box = await Hive.openBox('plants');

    // Runs only the first time the app is used.
    if (firstTime) {
      for (final plant in _startingPlants()) {
        await box.add(plant.toMap());
      }
    }

    _box = box;
    return box;
  }

  // Example plants so the shelf is not empty on first run.
  List<Plant> _startingPlants() {
    final now = DateTime.now();
    DateTime daysAgo(int days) => now.subtract(Duration(days: days));

    return [
      Fern(name: 'al7aneena', lastWatered: daysAgo(3)),
      Cactus(name: 'soldierboy', lastWatered: daysAgo(3)),
      Herb(name: 'Herb the Herb', lastWatered: daysAgo(4)),
      Cactus(name: 'azoz the F student', lastWatered: daysAgo(20)),

    ];
  }

  // Read
  Future<List<Plant>> getPlants() async {
    final box = await _open();
    return box.keys.map((key) {
      final map = Map<String, dynamic>.from(box.get(key));
      map['id'] = key;
      return Plant.fromMap(map);
    }).toList();
  }

  // Create
  Future<void> addPlant(Plant plant) async {
    final box = await _open();
    await box.add(plant.toMap());
  }

  // Update
  Future<void> updatePlant(Plant plant) async {
    final box = await _open();
    await box.put(plant.id, plant.toMap());
  }

  // Delete
  Future<void> deletePlant(int id) async {
    final box = await _open();
    await box.delete(id);
  }
}
