import 'package:flutter_test/flutter_test.dart';

import 'package:finalproject/models/plant.dart';

void main() {
  test('a new plant needs water, a watered plant does not', () {
    final Plant plant = Fern(name: 'Test');
    expect(plant.needsWater(20), true);

    plant.water();
    expect(plant.needsWater(20), false);
  });

  test('hot weather shortens the watering interval', () {
    final Plant fern = Fern(name: 'Test');
    expect(fern.daysBetweenWatering(20), 2);
    expect(fern.daysBetweenWatering(40), 1);
  });

  test('a plant keeps its type after toMap and fromMap', () {
    final copy = Plant.fromMap(Cactus(name: 'Test').toMap());
    expect(copy, isA<Cactus>());
  });
}
