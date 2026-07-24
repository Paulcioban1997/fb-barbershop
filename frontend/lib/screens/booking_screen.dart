import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../widgets/booking_form.dart';
import 'booking_success_screen.dart';

class BookingScreenArguments {
  const BookingScreenArguments({this.selectedService, this.selectedStyle});

  final String? selectedService;
  final String? selectedStyle;
}

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key, required this.arguments});

  final BookingScreenArguments arguments;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prendre rendez-vous'),
        backgroundColor: AppColors.section,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Formulaire de demande de rendez-vous',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Votre demande sera validee apres acceptation par le coiffeur.',
                      ),
                      const SizedBox(height: 22),
                      BookingForm(
                        initialService: arguments.selectedService,
                        initialStyle: arguments.selectedStyle,
                        onSuccess: (data) {
                          Navigator.pushReplacementNamed(
                            context,
                            '/booking-success',
                            arguments: BookingSuccessArguments(
                              clientName: data.clientName,
                              service: data.service,
                              date: data.date,
                              time: data.time,
                            ),
                          );
                        },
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
