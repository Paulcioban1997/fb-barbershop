import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../data/haircut_data.dart';
import '../data/services_data.dart';
import '../models/appointment.dart';
import '../services/appointment_api_service.dart';

class BookingSubmissionData {
  const BookingSubmissionData({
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

class BookingForm extends StatefulWidget {
  const BookingForm({
    super.key,
    required this.onSuccess,
    this.initialService,
    this.initialStyle,
  });

  final String? initialService;
  final String? initialStyle;
  final ValueChanged<BookingSubmissionData> onSuccess;

  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  final AppointmentApiService _apiService = const AppointmentApiService();

  String? _selectedService;
  String? _selectedStyle;
  DateTime? _selectedDate;
  String? _selectedTime;
  bool _acceptedRule = false;
  bool _isSubmitting = false;
  bool _isRefreshingHours = false;
  bool _availabilityLoaded = false;
  Set<String> _unavailableHours = <String>{};

  List<String> get _serviceOptions => servicesData.map((item) => item.name).toList();

  List<String> get _styleOptions => haircutData.map((item) => item.name).toList();

  @override
  void initState() {
    super.initState();
    _selectedService = widget.initialService;
    _selectedStyle = widget.initialStyle;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );

    if (!mounted) return;
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
        _selectedTime = null;
        _availabilityLoaded = false;
        _unavailableHours = <String>{};
      });
      await _refreshAvailabilities();
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _refreshAvailabilities() async {
    if (_selectedDate == null) {
      return;
    }

    final selectedDate = _formatDate(_selectedDate!);
    setState(() {
      _isRefreshingHours = true;
      _availabilityLoaded = false;
      _selectedTime = null;
    });
    try {
      final blocked = await _apiService.getUnavailableHours(selectedDate);
      if (!mounted || _selectedDate == null || _formatDate(_selectedDate!) != selectedDate) return;
      setState(() {
        _unavailableHours = blocked;
        _availabilityLoaded = true;
      });
    } on AppointmentApiException catch (error) {
      if (mounted && _selectedDate != null && _formatDate(_selectedDate!) == selectedDate) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted && _selectedDate != null && _formatDate(_selectedDate!) == selectedDate) {
        setState(() => _isRefreshingHours = false);
      }
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedService == null || _selectedService!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choisissez un service.')));
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choisissez une date.')));
      return;
    }

    if (!_availabilityLoaded || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choisissez une heure.')));
      return;
    }

    if (!_acceptedRule) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vous devez accepter la condition de confirmation.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final appointment = Appointment(
        clientName: _nameController.text.trim(),
        clientEmail: _emailController.text.trim(),
        clientPhone: _phoneController.text.trim(),
        service: _selectedService!.trim(),
        appointmentDate: _formatDate(_selectedDate!),
        appointmentTime: _selectedTime!,
        styleName: _selectedStyle,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      );

      await _apiService.createAppointment(appointment);

      if (!mounted) {
        return;
      }

      widget.onSuccess(
        BookingSubmissionData(
          clientName: appointment.clientName,
          service: appointment.service,
          date: appointment.appointmentDate,
          time: appointment.appointmentTime,
        ),
      );
    } on AppointmentApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Nom complet'),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) {
                return 'Le nom est obligatoire.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Adresse courriel'),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) {
                return 'Le courriel est obligatoire.';
              }
              final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
              if (!regex.hasMatch(text)) {
                return 'Le courriel est invalide.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phoneController,
            decoration: const InputDecoration(labelText: 'Numero de telephone'),
            keyboardType: TextInputType.phone,
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) {
                return 'Le telephone est obligatoire.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            isExpanded: true,
            value: _selectedService,
            decoration: const InputDecoration(labelText: 'Service'),
            items: _serviceOptions
                .map((service) => DropdownMenuItem(value: service, child: Text(service)))
                .toList(),
            onChanged: (value) => setState(() => _selectedService = value),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Le service est obligatoire.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String?>(
            isExpanded: true,
            value: _selectedStyle,
            decoration: const InputDecoration(labelText: 'Style de coupe (facultatif)'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Aucun style specifique'),
              ),
              ..._styleOptions
                  .map((style) => DropdownMenuItem<String?>(value: style, child: Text(style))),
            ],
            onChanged: (value) => setState(() => _selectedStyle = value),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  _selectedDate == null ? 'Date non selectionnee' : 'Date: ${_formatDate(_selectedDate!)}',
                ),
              ),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: const Text('Choisir la date'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('Heures disponibles', style: TextStyle(fontWeight: FontWeight.w600)),
              if (_isRefreshingHours) ...[
                const SizedBox(width: 10),
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
              const SizedBox(width: 12),
              TextButton.icon(
                onPressed: _isRefreshingHours ? null : _refreshAvailabilities,
                icon: const Icon(Icons.refresh),
                label: const Text('Actualiser'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_selectedDate == null)
            const Text('Choisissez d abord une date pour voir les disponibilites.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.bookingHours.map((hour) {
                final blocked = _unavailableHours.contains(hour);
                return ChoiceChip(
                  label: Text(hour),
                  selected: _selectedTime == hour,
                  onSelected: blocked || !_availabilityLoaded || _isRefreshingHours
                      ? null
                      : (selected) {
                          setState(() {
                            _selectedTime = selected ? hour : null;
                          });
                        },
                  selectedColor: AppColors.gold,
                  disabledColor: const Color(0xFF3A3A3A),
                  labelStyle: TextStyle(
                    color: blocked
                        ? AppColors.textSecondary
                        : _selectedTime == hour
                            ? Colors.black
                            : Colors.white,
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Message ou note (facultatif)'),
          ),
          const SizedBox(height: 14),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _acceptedRule,
            onChanged: (value) => setState(() => _acceptedRule = value ?? false),
            title: const Text(
              'Je comprends que le rendez-vous doit etre accepte par FB Barbershop avant d etre confirme.',
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'La confirmation courriel sera envoyee par le backend FastAPI une fois configure.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                    )
                  : const Text('Envoyer la demande'),
            ),
          ),
        ],
      ),
    );
  }
}
