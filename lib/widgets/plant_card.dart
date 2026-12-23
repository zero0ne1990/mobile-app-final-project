import 'package:flutter/material.dart';

import '../models/plant.dart';

class PlantCard extends StatelessWidget {
  final Plant plant;
  final double? temperature; // null while the weather is unknown
  final VoidCallback onTap;

  const PlantCard({
    super.key,
    required this.plant,
    required this.temperature,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    String label = '...';
    Color color = Colors.grey;
    if (temperature != null) {
      final thirsty = plant.needsWater(temperature!);
      label = thirsty ? 'WATER' : 'WAIT';
      color = thirsty ? Colors.blue : Colors.green;
    }

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              // Expanded gives the picture all the space left in the card.
              Expanded(
                child: Stack(
                  children: [
                    Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(plant.image, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(label,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(plant.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(plant.type),
            ],
          ),
        ),
      ),
    );
  }
}
