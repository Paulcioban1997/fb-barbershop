import 'package:flutter/material.dart';

import '../config/app_colors.dart';

class BookingSuccessArguments {
  const BookingSuccessArguments({
    required this.clientName,
    required this.service,
    required this.date,
    required this.time,
  });

  final String clientName;
  final String service;
  final String date;
  final String time;
}

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key, required this.arguments});

  final BookingSuccessArguments arguments;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.success, size: 54),
                      const SizedBox(height: 14),
                      Text(
                        'Demande envoyee avec succes',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Votre demande de rendez-vous a ete envoyee a FB Barbershop. '
                        'Le rendez-vous n est pas encore confirme. Vous recevrez une reponse '
                        'apres son acceptation ou son refus.',
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.section,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0x44D2AD6D)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Client: ${arguments.clientName}'),
                            Text('Service: ${arguments.service}'),
                            Text('Date: ${arguments.date}'),
                            Text('Heure: ${arguments.time}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('Retour a l accueil'),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                '/booking',
                                (route) => false,
                              );
                            },
                            child: const Text('Faire une autre demande'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Note: l envoi reel des courriels sera gere uniquement par FastAPI.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
