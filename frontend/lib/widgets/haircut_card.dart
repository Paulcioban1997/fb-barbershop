import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../models/haircut_style.dart';

class HaircutCard extends StatelessWidget {
  const HaircutCard({
    super.key,
    required this.style,
    required this.onOpen,
    required this.onChoose,
  });

  final HaircutStyle style;
  final VoidCallback onOpen;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 110,
            width: double.infinity,
            color: const Color(0xFF171717),
            alignment: Alignment.center,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.photo_camera_back_outlined, color: AppColors.textSecondary, size: 28),
                SizedBox(height: 8),
                Text('Image a venir', style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(style.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
                const SizedBox(height: 8),
                Text(
                  style.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onChoose,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.gold),
                    ),
                    child: const Text('Choisir ce style'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
