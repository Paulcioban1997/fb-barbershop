import 'package:flutter/material.dart';

import '../config/app_colors.dart';

class CustomNavbar extends StatelessWidget {
  const CustomNavbar({
    super.key,
    required this.onAccueil,
    required this.onServices,
    required this.onGalerie,
    required this.onContact,
    required this.onBooking,
  });

  final VoidCallback onAccueil;
  final VoidCallback onServices;
  final VoidCallback onGalerie;
  final VoidCallback onContact;
  final VoidCallback onBooking;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xF0101010),
        border: Border(bottom: BorderSide(color: Color(0x22D2AD6D))),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 900;
          if (isMobile) {
            return Row(
              children: [
                _Logo(onTap: onAccueil),
                const Spacer(),
                PopupMenuButton<String>(
                  color: AppColors.section,
                  onSelected: (value) {
                    switch (value) {
                      case 'home':
                        onAccueil();
                        break;
                      case 'services':
                        onServices();
                        break;
                      case 'gallery':
                        onGalerie();
                        break;
                      case 'contact':
                        onContact();
                        break;
                      case 'booking':
                        onBooking();
                        break;
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'home', child: Text('Accueil')),
                    PopupMenuItem(value: 'services', child: Text('Services')),
                    PopupMenuItem(value: 'gallery', child: Text('Galerie')),
                    PopupMenuItem(value: 'contact', child: Text('Contact')),
                    PopupMenuItem(value: 'booking', child: Text('Prendre rendez-vous')),
                  ],
                  child: const Icon(Icons.menu, color: AppColors.textPrimary),
                ),
              ],
            );
          }

          return Row(
            children: [
              _Logo(onTap: onAccueil),
              const Spacer(),
              _NavButton(label: 'Accueil', onPressed: onAccueil),
              _NavButton(label: 'Services', onPressed: onServices),
              _NavButton(label: 'Galerie', onPressed: onGalerie),
              _NavButton(label: 'Contact', onPressed: onContact),
              const SizedBox(width: 14),
              ElevatedButton(
                onPressed: onBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Prendre rendez-vous'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo/fb_barbershop_logo.png',
            height: 40,
            width: 40,
            fit: BoxFit.cover,
            errorBuilder: (context, _, __) => Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text(
                  'FB',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'FB Barbershop',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(color: AppColors.textPrimary),
      ),
    );
  }
}
