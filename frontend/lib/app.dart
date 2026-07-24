import 'package:flutter/material.dart';

import 'config/app_colors.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/booking_success_screen.dart';
import 'screens/home_screen.dart';

class FBBarbershopApp extends StatelessWidget {
  const FBBarbershopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FB Barbershop',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          surface: AppColors.card,
          primary: AppColors.gold,
          secondary: AppColors.barberBlue,
        ),
        cardTheme: CardThemeData(
          color: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0x33D2AD6D)),
          ),
          elevation: 4,
        ),
        textTheme: const TextTheme(
          displaySmall: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.1,
          ),
          headlineMedium: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.section,
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0x55D2AD6D)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0x55D2AD6D)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.gold),
          ),
        ),
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const HomeScreen());
          case '/booking':
            final args = settings.arguments;
            final bookingArgs = args is BookingScreenArguments ? args : const BookingScreenArguments();
            return MaterialPageRoute(
              builder: (_) => BookingScreen(arguments: bookingArgs),
            );
          case '/booking-success':
            final args = settings.arguments;
            final successArgs = args is BookingSuccessArguments
                ? args
                : const BookingSuccessArguments(
                    clientName: '',
                    service: '',
                    date: '',
                    time: '',
                  );
            return MaterialPageRoute(
              builder: (_) => BookingSuccessScreen(arguments: successArgs),
            );
          case '/admin':
            return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());
          default:
            return MaterialPageRoute(builder: (_) => const HomeScreen());
        }
      },
    );
  }
}
