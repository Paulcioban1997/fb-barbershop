import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../models/appointment.dart';

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onDelete,
    required this.onAccept,
    required this.onRefuse,
  });

  final Appointment appointment;
  final VoidCallback onDelete;
  final VoidCallback onAccept;
  final VoidCallback onRefuse;

  Color _statusColor(String value) {
    switch (value) {
      case 'accepted':
        return AppColors.success;
      case 'refused':
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
  }

  String _statusLabel(String value) {
    switch (value) {
      case 'accepted':
        return 'Accepte';
      case 'refused':
        return 'Refuse';
      default:
        return 'En attente';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(appointment.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    appointment.clientName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color),
                  ),
                  child: Text(
                    _statusLabel(appointment.status),
                    style: TextStyle(color: color, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Telephone: ${appointment.clientPhone}'),
            Text('Courriel: ${appointment.clientEmail}'),
            const SizedBox(height: 6),
            Text('Service: ${appointment.service}'),
            Text('Date: ${appointment.appointmentDate}'),
            Text('Heure: ${appointment.appointmentTime}'),
            if (appointment.createdAt != null)
              Text('Cree le: ${appointment.createdAt}'),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (appointment.status == 'pending')
                  ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    child: const Text('Accepter'),
                  ),
                if (appointment.status == 'pending')
                  ElevatedButton(
                    onPressed: onRefuse,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                    child: const Text('Refuser'),
                  ),
                OutlinedButton(
                  onPressed: onDelete,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  child: const Text('Supprimer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
