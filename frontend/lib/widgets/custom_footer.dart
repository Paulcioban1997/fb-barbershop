import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_constants.dart';

class CustomFooter extends StatelessWidget {
  const CustomFooter({
    super.key,
    required this.onAccueil,
    required this.onServices,
    required this.onGalerie,
    required this.onBooking,
  });

  final VoidCallback onAccueil;
  final VoidCallback onServices;
  final VoidCallback onGalerie;
  final VoidCallback onBooking;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.section,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FB Barbershop',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Telephone : (438) 994-1855'),
              const SizedBox(height: 8),
              const Text(AppConstants.footerTagline),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  TextButton(onPressed: onAccueil, child: const Text('Accueil')),
                  TextButton(onPressed: onServices, child: const Text('Services')),
                  TextButton(onPressed: onGalerie, child: const Text('Galerie')),
                  TextButton(onPressed: onBooking, child: const Text('Prendre rendez-vous')),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Site cree par PMC Solutions AI'),
              const SizedBox(height: 8),
              const Text('© 2026 FB Barbershop. Tous droits reserves.'),
            ],
          ),
        ),
      ),
    );
  }
}
