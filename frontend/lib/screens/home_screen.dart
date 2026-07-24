import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../data/haircut_data.dart';
import '../data/services_data.dart';
import '../models/haircut_style.dart';
import '../widgets/custom_footer.dart';
import '../widgets/custom_navbar.dart';
import '../widgets/haircut_card.dart';
import '../widgets/hero_section.dart';
import '../widgets/section_title.dart';
import '../widgets/service_card.dart';
import 'booking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _servicesKey = GlobalKey();
  final GlobalKey _galleryKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  void _scrollToKey(GlobalKey key) {
    final context = key.currentContext;
    if (context == null) {
      return;
    }
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      alignment: 0.08,
    );
  }

  void _goBooking({String? service, String? style}) {
    Navigator.pushNamed(
      context,
      '/booking',
      arguments: BookingScreenArguments(selectedService: service, selectedStyle: style),
    );
  }

  int _galleryCrossAxisCount(double width) {
    if (width >= 1300) {
      return 4;
    }
    if (width >= 900) {
      return 3;
    }
    if (width >= 600) {
      return 2;
    }
    return 1;
  }

  void _openHaircutDialog(HaircutStyle style) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.section,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0x33D2AD6D)),
                    ),
                    alignment: Alignment.center,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_library_outlined, size: 40, color: AppColors.textSecondary),
                        SizedBox(height: 10),
                        Text('Nouvelle image a importer', style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(style.name, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(style.description),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _goBooking(style: style.name);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Reserver cette coupe'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          CustomNavbar(
            onAccueil: _scrollToTop,
            onServices: () => _scrollToKey(_servicesKey),
            onGalerie: () => _scrollToKey(_galleryKey),
            onContact: () => _scrollToKey(_contactKey),
            onBooking: _goBooking,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeroSection(
                    onPrimaryAction: _goBooking,
                    onSecondaryAction: () => _scrollToKey(_servicesKey),
                  ),
                  _sectionContainer(
                    child: const SectionTitle(
                      title: 'Votre style, notre precision',
                      subtitle:
                          'Chez FB Barbershop, chaque coupe est realisee avec soin, precision et attention aux details. '
                          'Que vous recherchiez un degrade moderne, une coupe classique, un contour precis ou un service de barbe, '
                          'notre objectif est de vous offrir un resultat propre, elegant et adapte a votre style.',
                    ),
                  ),
                  _sectionContainer(
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: const [
                        _Advantage(icon: Icons.auto_awesome, label: 'Coupes modernes'),
                        _Advantage(icon: Icons.people, label: 'Service personnalise'),
                        _Advantage(icon: Icons.verified, label: 'Finition professionnelle'),
                      ],
                    ),
                  ),
                  Container(
                    key: _servicesKey,
                    child: _sectionContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle(title: 'Services et tarifs'),
                          const SizedBox(height: 20),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final width = constraints.maxWidth;
                              int columns = 1;
                              if (width >= 1180) {
                                columns = 3;
                              } else if (width >= 760) {
                                columns = 2;
                              }
                              final cardWidth = (width - ((columns - 1) * 14)) / columns;

                              return Wrap(
                                spacing: 14,
                                runSpacing: 14,
                                children: servicesData
                                    .map(
                                      (service) => SizedBox(
                                        width: cardWidth,
                                        height: 270,
                                        child: ServiceCard(
                                          service: service,
                                          onSelect: () => _goBooking(service: service.name),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    key: _galleryKey,
                    child: _sectionContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle(title: 'Galerie des coupes'),
                          const SizedBox(height: 20),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = _galleryCrossAxisCount(constraints.maxWidth);
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: haircutData.length,
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  mainAxisSpacing: 14,
                                  crossAxisSpacing: 14,
                                  childAspectRatio: 0.76,
                                ),
                                itemBuilder: (context, index) {
                                  final style = haircutData[index];
                                  return HaircutCard(
                                    style: style,
                                    onOpen: () => _openHaircutDialog(style),
                                    onChoose: () => _goBooking(style: style.name),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  _sectionContainer(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.section,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0x33D2AD6D)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pret pour votre prochaine coupe ?',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Choisissez votre service, votre date et votre heure. '
                            'Votre demande sera ensuite confirmee par FB Barbershop.',
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: _goBooking,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('Prendre rendez-vous'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    key: _contactKey,
                    child: CustomFooter(
                      onAccueil: _scrollToTop,
                      onServices: () => _scrollToKey(_servicesKey),
                      onGalerie: () => _scrollToKey(_galleryKey),
                      onBooking: _goBooking,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionContainer({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: child,
        ),
      ),
    );
  }
}

class _Advantage extends StatelessWidget {
  const _Advantage({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.section,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x33D2AD6D)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.gold),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
