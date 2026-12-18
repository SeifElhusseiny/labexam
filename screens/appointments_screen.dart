import 'package:flutter/material.dart';

import '../booking_screen.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../models/doctor.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  static const Color _teal = Color(0xFF00897B);
  static const Color _ink = Color(0xFF183331);
  static const Color _muted = Color(0xFF718381);

  late Future<List<Appointment>> _appointments;
  bool _loadingDoctors = false;

  @override
  void initState() {
    super.initState();
    _appointments = ServiceScope.of(context).store.getAll();
  }

  void _reload() {
    setState(() {
      _appointments = ServiceScope.of(context).store.getAll();
    });
  }

  Future<void> _addAppointment() async {
    setState(() => _loadingDoctors = true);
    try {
      final doctors = await ServiceScope.of(context).api.fetchDoctors();
      if (!mounted) return;

      if (doctors.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No doctors are available right now.')),
        );
        return;
      }

      final selectedDoctor = await showModalBottomSheet<Doctor>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => _DoctorPickerSheet(doctors: doctors),
      );

      if (!mounted || selectedDoctor == null) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BookingScreen(
            doctorId: selectedDoctor.id,
            doctorName: selectedDoctor.name,
            doctorCity: selectedDoctor.city,
          ),
        ),
      );
      if (mounted) _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load doctors: $e')),
      );
    } finally {
      if (mounted) setState(() => _loadingDoctors = false);
    }
  }

  Future<void> _confirmDelete(Appointment appointment) async {
    final store = ServiceScope.of(context).store;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete appointment?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          '${appointment.patientName} with ${appointment.doctorName}\n'
              '${appointment.date} at ${appointment.time}',
        ),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep appointment'),
          ),
          TextButton(
            key: K.confirmDelete,
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await store.delete(appointment.id!);
    if (mounted) {
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment deleted')),
      );
    }
  }

  DateTime? _dateOf(Appointment appointment) {
    try {
      final parts = appointment.date.split('-').map(int.parse).toList();
      return DateTime(parts[0], parts[1], parts[2]);
    } catch (_) {
      return null;
    }
  }

  String _prettyDate(String value) {
    final date = _dateOf(
      Appointment(
        doctorId: 0,
        doctorName: '',
        patientName: '',
        phone: '',
        date: value,
        time: '',
        userEmail: '',
      ),
    );
    if (date == null) return value;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  bool _isUpcoming(Appointment appointment) {
    final date = _dateOf(appointment);
    if (date == null) return false;
    final today = DateTime.now();
    return !date.isBefore(DateTime(today.year, today.month, today.day));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F8F7),
        foregroundColor: _ink,
        elevation: 0,
        title: const Text(
          'My appointments',
          style: TextStyle(fontWeight: FontWeight.w800, color: _ink),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loadingDoctors ? null : _addAppointment,
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        icon: _loadingDoctors
            ? const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : const Icon(Icons.add_rounded),
        label: Text(_loadingDoctors ? 'Loading doctors' : 'Book appointment'),
      ),
      body: FutureBuilder<List<Appointment>>(
        future: _appointments,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 42, color: Colors.redAccent),
                    const SizedBox(height: 12),
                    const Text(
                      'We couldn’t load your appointments.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final appointments = snapshot.data!;
          final upcoming = appointments.where(_isUpcoming).length;

          return RefreshIndicator(
            color: _teal,
            onRefresh: () async => _reload(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                _summaryCard(appointments.length, upcoming),
                const SizedBox(height: 25),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your bookings',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${appointments.length} total',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                if (appointments.isEmpty)
                  _emptyState()
                else
                  ...appointments.map(_buildCard),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _summaryCard(int total, int upcoming) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF008F80), Color(0xFF00695F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: _teal.withOpacity(0.17),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Stay on top of your health',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your visits, all in one place.',
            style: TextStyle(color: Color(0xFFD7F3EF), fontSize: 12),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _statTile(
                  icon: Icons.calendar_month_rounded,
                  value: '$total',
                  label: 'Total bookings',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statTile(
                  icon: Icons.event_available_rounded,
                  value: '$upcoming',
                  label: 'Upcoming',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statTile({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFD7F3EF),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEAF0EF)),
      ),
      child: Column(
        children: [
          Container(
            height: 76,
            width: 76,
            decoration: const BoxDecoration(
              color: Color(0xFFE4F4F1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              color: _teal,
              size: 34,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No appointments yet',
            key: K.emptyAppointments,
            style: TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Choose a doctor and book your first visit. Your appointments will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, height: 1.45, fontSize: 12),
          ),
          const SizedBox(height: 17),
          OutlinedButton.icon(
            onPressed: _loadingDoctors ? null : _addAppointment,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Book your first visit'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _teal,
              side: const BorderSide(color: _teal),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Appointment appointment) {
    final id = appointment.id!;
    final upcoming = _isUpcoming(appointment);

    return Container(
      key: K.appointmentCard(id),
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEAF0EF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF183331).withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F4F1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.medical_services_rounded,
                  color: _teal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.doctorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Patient: ${appointment.patientName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: upcoming
                      ? const Color(0xFFE4F4F1)
                      : const Color(0xFFF0F2F2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  upcoming ? 'Upcoming' : 'Completed',
                  style: TextStyle(
                    color: upcoming ? _teal : _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(height: 1, color: Color(0xFFEDF1F0)),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _detail(
                  Icons.calendar_today_rounded,
                  _prettyDate(appointment.date),
                ),
              ),
              Expanded(
                child: _detail(Icons.access_time_rounded, appointment.time),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 15, color: _muted),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  appointment.phone,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ),
              IconButton(
                key: K.appointmentDelete(id),
                onPressed: () => _confirmDelete(appointment),
                tooltip: 'Delete appointment',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFD65B5B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 15, color: _teal),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _ink,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _DoctorPickerSheet extends StatelessWidget {
  const _DoctorPickerSheet({required this.doctors});

  final List<Doctor> doctors;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.72,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const BoxDecoration(
          color: Color(0xFFF8FBFA),
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 4,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFCAD6D4),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 18),
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Choose a doctor',
                    style: TextStyle(
                      color: Color(0xFF183331),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(Icons.medical_services_rounded, color: Color(0xFF00897B)),
              ],
            ),
            const SizedBox(height: 6),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select a doctor to continue booking.',
                style: TextStyle(color: Color(0xFF718381), fontSize: 12),
              ),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: doctors.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final doctor = doctors[index];
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: const BorderSide(color: Color(0xFFEAF0EF)),
                      ),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE4F4F1),
                        child: Icon(
                          Icons.person_rounded,
                          color: Color(0xFF00897B),
                        ),
                      ),
                      title: Text(
                        doctor.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(doctor.city),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: Color(0xFF00897B),
                      ),
                      onTap: () => Navigator.pop(context, doctor),
                    ),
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
