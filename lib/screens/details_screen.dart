import 'package:flutter/material.dart';

import '../database/plant_database.dart';
import '../models/plant.dart';

class DetailsScreen extends StatefulWidget {
  final Plant plant;
  final double? temperature;
  final PlantDatabase database;

  const DetailsScreen({
    super.key,
    required this.plant,
    required this.temperature,
    required this.database,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  Future<void> _water() async {
    setState(() => widget.plant.water());
    await widget.database.updatePlant(widget.plant);
  }

  Future<void> _delete() async {
    await widget.database.deletePlant(widget.plant.id!);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;
    final temperature = widget.temperature;

    String advice = 'Waiting for the weather.';
    String interval = 'Unknown';
    if (temperature != null) {
      advice = plant.needsWater(temperature)
          ? 'Water it today.'
          : 'No water needed today.';
      interval = 'Every ${plant.daysBetweenWatering(temperature)} day(s)';
    }

    final lastWatered = plant.lastWatered == null
        ? 'Never'
        : '${plant.daysSinceWatered} day(s) ago';

    return Scaffold(
      appBar: AppBar(title: Text(plant.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 90,
              backgroundImage: AssetImage(plant.image),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.local_florist),
            title: const Text('Type'),
            subtitle: Text(plant.type),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('Last watered'),
            subtitle: Text(lastWatered),
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('In today\'s weather'),
            subtitle: Text(interval),
          ),
          ListTile(
            leading: const Icon(Icons.water_drop, color: Colors.blue),
            title: Text(advice),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                  onPressed: _water, child: const Text('I watered it')),
              TextButton(onPressed: _delete, child: const Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}
