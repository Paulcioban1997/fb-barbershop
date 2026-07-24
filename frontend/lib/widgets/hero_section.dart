import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_constants.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.onPrimaryAction,
    required this.onSecondaryAction,
  });

  final VoidCallback onPrimaryAction;
  final VoidCallback onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return SizedBox(
      height: isMobile ? 560 : 660,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0E0E0E), Color(0xFF171717), Color(0xFF101010)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            top: -120,
            right: -140,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.barberBlue.withValues(alpha: 0.14),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -110,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.barberRed.withValues(alpha: 0.12),
              ),
            ),
          ),
          Container(color: const Color(0xA60D0D0D)),
          Align(
            alignment: isMobile ? Alignment.center : Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 56),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/images/logo/fb_barbershop_logo.png',
                      height: isMobile ? 84 : 112,
                      errorBuilder: (context, _, __) => Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.gold),
                        ),
                        child: const Text('FB', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Text('FB Barbershop', style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(height: 12),
                    const Text(
                      'Style, precision et confiance',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Des coupes modernes, des contours precis et un service personnalise.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 18),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone_in_talk, color: AppColors.gold),
                        SizedBox(width: 8),
                        Text(AppConstants.phoneNumber),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        ElevatedButton(
                          onPressed: onPrimaryAction,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                          ),
                          child: const Text('Prendre rendez-vous'),
                        ),
                        OutlinedButton(
                          onPressed: onSecondaryAction,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.gold),
                            foregroundColor: AppColors.textPrimary,
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                          ),
                          child: const Text('Voir les services'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
