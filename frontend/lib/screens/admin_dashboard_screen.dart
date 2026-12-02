import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../models/appointment.dart';
import '../services/appointment_api_service.dart';
import '../widgets/appointment_card.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AppointmentApiService _apiService = const AppointmentApiService();

  bool _loading = false;
  String? _adminKey;
  int _sessionGeneration = 0;
  int _loadGeneration = 0;
  final _keyController = TextEditingController();
  String _filter = 'all';
  List<Appointment> _appointments = const [];

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    final key = _adminKey ?? _keyController.text.trim();
    if (key.isEmpty || !mounted) return;
    final session = _sessionGeneration;
    final request = ++_loadGeneration;
    bool current() => mounted && session == _sessionGeneration && request == _loadGeneration;
    setState(() => _loading = true);
    try {
      final result = await _apiService.getAppointments(adminKey: key);
      if (!current()) {
        return;
      }
      setState(() {
        _adminKey = key;
        _keyController.clear();
        _appointments = result;
      });
    } on AppointmentApiException catch (error) {
      if (!current()) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (current()) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _updateStatus(int id, String status) async {
    final key = _adminKey;
    if (key == null) return;
    final session = _sessionGeneration;
    try {
      await _apiService.updateAppointmentStatus(id, status, adminKey: key);
      if (mounted && session == _sessionGeneration) await _loadAppointments();
    } on AppointmentApiException catch (error) {
      if (!mounted || session != _sessionGeneration) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _deleteAppointment(int id) async {
    final key = _adminKey;
    if (key == null) return;
    final session = _sessionGeneration;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: const Text('Supprimer ce rendez-vous ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );

    if (shouldDelete != true || !mounted || session != _sessionGeneration) {
      return;
    }

    try {
      await _apiService.deleteAppointment(id, adminKey: key);
      if (mounted && session == _sessionGeneration) await _loadAppointments();
    } on AppointmentApiException catch (error) {
      if (!mounted || session != _sessionGeneration) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  List<Appointment> get _filtered {
    if (_filter == 'all') {
      return _appointments;
    }
    return _appointments.where((item) => item.status == _filter).toList();
  }

  int _countByStatus(String status) {
    return _appointments.where((item) => item.status == status).length;
  }

  @override
  Widget build(BuildContext context) {
    if (_adminKey == null) {
      return Scaffold(appBar: AppBar(title: const Text('Accès du salon')), body: Center(child: SingleChildScrollView(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Espace réservé au coiffeur'), const SizedBox(height: 16),
        TextField(controller: _keyController, obscureText: true, decoration: const InputDecoration(labelText: 'Clé administrateur'), onSubmitted: (_) { if (!_loading) _loadAppointments(); }),
        const SizedBox(height: 16), ElevatedButton(onPressed: _loading ? null : _loadAppointments, child: Text(_loading ? 'Connexion…' : 'Se connecter')),
      ]))))));
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.section,
        title: const Text('Gestion des rendez-vous'),
        actions: [
          IconButton(onPressed: _loading ? null : _loadAppointments, icon: const Icon(Icons.refresh)),
          IconButton(tooltip: 'Déconnexion', onPressed: () => setState(() { _sessionGeneration++; _loadGeneration++; _loading = false; _adminKey = null; _appointments = const []; _keyController.clear(); }), icon: const Icon(Icons.logout)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _FilterChip(
                  label: 'Tous (${_appointments.length})',
                  selected: _filter == 'all',
                  onSelected: () => setState(() => _filter = 'all'),
                ),
                _FilterChip(
                  label: 'En attente (${_countByStatus('pending')})',
                  selected: _filter == 'pending',
                  onSelected: () => setState(() => _filter = 'pending'),
                ),
                _FilterChip(
                  label: 'Acceptes (${_countByStatus('accepted')})',
                  selected: _filter == 'accepted',
                  onSelected: () => setState(() => _filter = 'accepted'),
                ),
                _FilterChip(
                  label: 'Refuses (${_countByStatus('refused')})',
                  selected: _filter == 'refused',
                  onSelected: () => setState(() => _filter = 'refused'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _filtered.isEmpty
                      ? const Center(child: Text('Aucun rendez-vous pour ce filtre.'))
                      : ListView.builder(
                          itemCount: _filtered.length,
                          itemBuilder: (context, index) {
                            final appointment = _filtered[index];
                            return AppointmentCard(
                              appointment: appointment,
                              onDelete: appointment.id == null
                                  ? () {}
                                  : () => _deleteAppointment(appointment.id!),
                              onAccept: appointment.id == null
                                  ? () {}
                                  : () => _updateStatus(appointment.id!, 'accepted'),
                              onRefuse: appointment.id == null
                                  ? () {}
                                  : () => _updateStatus(appointment.id!, 'refused'),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.gold,
      labelStyle: TextStyle(color: selected ? Colors.black : Colors.white),
    );
  }
}
