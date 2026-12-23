import 'package:flutter/material.dart';

import '../database/plant_database.dart';
import '../models/plant.dart';
import '../services/weather_service.dart';
import '../widgets/plant_card.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PlantDatabase _database = PlantDatabase();
  final WeatherService _weatherService = WeatherService();

  List<Plant> _plants = [];
  Weather? _weather;
  bool _weatherFailed = false;

  // Lifecycle: runs once when the screen is created.
  @override
  void initState() {
    super.initState();
    _loadPlants();
    _loadWeather();
  }

  // Lifecycle: runs when the screen is removed from the widget tree.
  @override
  void deactivate() {
    debugPrint('HomeScreen deactivated');
    super.deactivate();
  }

  Future<void> _loadPlants() async {
    final plants = await _database.getPlants();
    if (!mounted) return; // the screen may be closed by now
    setState(() => _plants = plants);
  }

  Future<void> _loadWeather() async {
    setState(() => _weatherFailed = false);
    try {
      final weather = await _weatherService.getTodayWeather();
      if (!mounted) return;
      setState(() => _weather = weather);
    } catch (error) {
      if (!mounted) return;
      setState(() => _weatherFailed = true);
    }
  }

  Future<void> _openDetails(Plant plant) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(
          plant: plant,
          temperature: _weather?.maxTemperature,
          database: _database,
        ),
      ),
    );
    _loadPlants(); // the plant may have been watered or deleted
  }

  Future<void> _showAddDialog() async {
    String name = '';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        // Saves the new plant, then closes the dialog.
        Future<void> save(String type) async {
          if (name.trim().isEmpty) return;
          final plant = Plant.fromMap({'name': name.trim(), 'type': type});
          await _database.addPlant(plant);
          if (dialogContext.mounted) Navigator.pop(dialogContext);
        }

        return AlertDialog(
          title: const Text('New plant'),
          content: TextField(
            decoration: const InputDecoration(labelText: 'Name'),
            onChanged: (value) => name = value,
          ),
          actions: [
            TextButton(onPressed: () => save('Fern'), child: const Text('Fern')),
            TextButton(onPressed: () => save('Herb'), child: const Text('Herb')),
            TextButton(
                onPressed: () => save('Cactus'), child: const Text('Cactus')),
          ],
        );
      },
    );
    _loadPlants();
  }

  Widget _buildBanner() {
    String title = 'Checking the weather...';
    String subtitle = '';

    if (_weatherFailed) {
      title = 'No weather. Check the internet.';
      subtitle = 'Press refresh to try again.';
    } else if (_weather != null) {
      final temperature = _weather!.maxTemperature;
      final count = _plants.where((p) => p.needsWater(temperature)).length;
      title = 'Today: ${temperature.round()}°C';
      subtitle = '$count plant(s) need water';
      if (_weather!.usedDefaultLocation) subtitle += ' (Baghdad weather)';
    }

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.wb_sunny, color: Colors.orange, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                Text(subtitle),
              ],
            ),
          ),
          IconButton(
              onPressed: _loadWeather, icon: const Icon(Icons.refresh)),
        ],
      ),
    );
  }

  // A horizontal list of the plants that need water now.
  Widget _buildThirstyList() {
    final temperature = _weather?.maxTemperature;
    if (temperature == null) return const SizedBox();

    final thirsty =
        _plants.where((p) => p.needsWater(temperature)).toList();
    if (thirsty.isEmpty) return const SizedBox();

    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: thirsty.length,
        itemBuilder: (context, index) {
          final plant = thirsty[index];
          return Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Column(
              children: [
                CircleAvatar(
                    radius: 28, backgroundImage: AssetImage(plant.image)),
                Text(plant.name, style: const TextStyle(fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plant Shelf')),
      body: SafeArea(
        // Keeps a phone-like width when the browser window is wide.
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                _buildBanner(),
                _buildThirstyList(),
                Expanded(
                  child: _plants.isEmpty
                      ? const Center(child: Text('No plants yet. Press +'))
                      : GridView.count(
                          crossAxisCount: 2,
                          childAspectRatio: 0.8,
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 80),
                          children: [
                            for (final plant in _plants)
                              PlantCard(
                                plant: plant,
                                temperature: _weather?.maxTemperature,
                                onTap: () => _openDetails(plant),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
