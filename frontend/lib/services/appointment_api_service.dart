import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/appointment.dart';

class AppointmentApiException implements Exception {
  AppointmentApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AppointmentApiService {
  const AppointmentApiService();

  static const Duration _timeout = Duration(seconds: 12);

  Future<Appointment> createAppointment(Appointment appointment) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/appointments'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(appointment.toCreateJson()),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        return Appointment.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      }

      if (response.statusCode == 409) {
        throw AppointmentApiException(
          'Cette heure vient d etre reservee. Veuillez choisir une autre heure.',
          statusCode: 409,
        );
      }

      throw AppointmentApiException(
        _extractErrorMessage(response.body, fallback: 'Erreur serveur lors de la creation du rendez-vous.'),
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw AppointmentApiException(
        'Impossible de communiquer avec le serveur. Verifiez que le backend est demarre.',
      );
    } on http.ClientException {
      throw AppointmentApiException(
        'Impossible de communiquer avec le serveur. Verifiez que le backend est demarre.',
      );
    }
  }

  Future<Set<String>> getUnavailableHours(String date) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/appointments/availability').replace(queryParameters: {'day': date});
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw AppointmentApiException('Disponibilités indisponibles.', statusCode: response.statusCode);
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['unavailable'] as List).cast<String>().toSet();
    } on TimeoutException {
      throw AppointmentApiException('Le serveur ne répond pas.');
    } on http.ClientException {
      throw AppointmentApiException('Impossible de joindre le serveur.');
    }
  }

  Future<List<Appointment>> getAppointments({required String adminKey}) async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/appointments'), headers: {'X-Admin-Key': adminKey}).timeout(_timeout);
      if (response.statusCode == 200) {
        final rawList = jsonDecode(response.body) as List<dynamic>;
        return rawList
            .map((item) => Appointment.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      throw AppointmentApiException(
        _extractErrorMessage(response.body, fallback: 'Impossible de recuperer les rendez-vous.'),
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw AppointmentApiException(
        'Impossible de communiquer avec le serveur. Verifiez que le backend est demarre.',
      );
    } on http.ClientException {
      throw AppointmentApiException(
        'Impossible de communiquer avec le serveur. Verifiez que le backend est demarre.',
      );
    }
  }

  Future<Appointment> updateAppointmentStatus(int id, String status, {required String adminKey}) async {
    try {
      final response = await http
          .patch(
            Uri.parse('${ApiConfig.baseUrl}/appointments/$id/status'),
            headers: {'Content-Type': 'application/json', 'X-Admin-Key': adminKey},
            body: jsonEncode({'status': status}),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return Appointment.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      }

      throw AppointmentApiException(
        _extractErrorMessage(response.body, fallback: 'Impossible de mettre a jour le statut.'),
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw AppointmentApiException(
        'Impossible de communiquer avec le serveur. Verifiez que le backend est demarre.',
      );
    } on http.ClientException {
      throw AppointmentApiException(
        'Impossible de communiquer avec le serveur. Verifiez que le backend est demarre.',
      );
    }
  }

  Future<void> deleteAppointment(int id, {required String adminKey}) async {
    try {
      final response = await http
          .delete(Uri.parse('${ApiConfig.baseUrl}/appointments/$id'), headers: {'X-Admin-Key': adminKey})
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw AppointmentApiException(
          _extractErrorMessage(response.body, fallback: 'Suppression impossible.'),
          statusCode: response.statusCode,
        );
      }
    } on TimeoutException {
      throw AppointmentApiException(
        'Impossible de communiquer avec le serveur. Verifiez que le backend est demarre.',
      );
    } on http.ClientException {
      throw AppointmentApiException(
        'Impossible de communiquer avec le serveur. Verifiez que le backend est demarre.',
      );
    }
  }

  String _extractErrorMessage(String responseBody, {required String fallback}) {
    try {
      final data = jsonDecode(responseBody) as Map<String, dynamic>;
      final detail = data['detail'];
      if (detail is String && detail.trim().isNotEmpty) {
        return detail;
      }
      return fallback;
    } catch (_) {
      return fallback;
    }
  }
}
