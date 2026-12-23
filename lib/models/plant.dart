// Abstraction: Plant cannot be created directly.
// Every plant type must fill in the missing parts.
abstract class Plant {
  final int? id; // the database gives this number
  final String name;
  DateTime? _lastWatered; // Encapsulation: private field

  Plant({this.id, required this.name, DateTime? lastWatered})
      : _lastWatered = lastWatered;

  // Getter: other files can read the value but cannot change it directly.
  DateTime? get lastWatered => _lastWatered;

  String get type;
  String get image;

  // How many days this plant can wait, depending on the temperature.
  int daysBetweenWatering(double temperature);

  int get daysSinceWatered {
    if (_lastWatered == null) return 999; // never watered
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final last = DateTime.utc(
        _lastWatered!.year, _lastWatered!.month, _lastWatered!.day);
    return today.difference(last).inDays;
  }

  bool needsWater(double temperature) {
    return daysSinceWatered >= daysBetweenWatering(temperature);
  }

  // The only way to change _lastWatered.
  void water() {
    _lastWatered = DateTime.now();
  }

  // Object -> Map, used to save in the database.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'lastWatered': _lastWatered?.toIso8601String(),
    };
  }

  // Map -> Object, used to read from the database.
  static Plant fromMap(Map<String, dynamic> map) {
    final int? id = map['id'];
    final String name = map['name'];
    final String? text = map['lastWatered'];
    final DateTime? date = text == null ? null : DateTime.parse(text);

    switch (map['type']) {
      case 'Fern':
        return Fern(id: id, name: name, lastWatered: date);
      case 'Herb':
        return Herb(id: id, name: name, lastWatered: date);
      default:
        return Cactus(id: id, name: name, lastWatered: date);
    }
  }
}

// Inheritance: each class below "extends" Plant.
// Polymorphism: each one answers daysBetweenWatering in its own way.
class Fern extends Plant {
  Fern({super.id, required super.name, super.lastWatered});

  @override
  String get type => 'Fern';

  @override
  String get image => 'assets/images/fern.png';

  @override
  int daysBetweenWatering(double temperature) => temperature > 25 ? 1 : 2;
}

class Herb extends Plant {
  Herb({super.id, required super.name, super.lastWatered});

  @override
  String get type => 'Herb';

  @override
  String get image => 'assets/images/herb.png';

  @override
  int daysBetweenWatering(double temperature) => temperature > 30 ? 2 : 3;
}

class Cactus extends Plant {
  Cactus({super.id, required super.name, super.lastWatered});

  @override
  String get type => 'Cactus';

  @override
  String get image => 'assets/images/cactus.png';

  @override
  int daysBetweenWatering(double temperature) => temperature > 35 ? 10 : 14;
}
