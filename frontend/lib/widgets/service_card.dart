import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../models/barber_service.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.service,
    required this.onSelect,
  });

  final BarberService service;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(service.icon, size: 28, color: AppColors.gold),
            const SizedBox(height: 14),
            Text(
              service.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(service.description, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 14),
            Text(
              service.price,
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onSelect,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Choisir ce service'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
