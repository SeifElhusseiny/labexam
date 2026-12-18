
import 'package:flutter/material.dart';

import 'contract/keys.dart';
import 'contract/service_scope.dart';
import 'models/appointment.dart';
import 'screens/appointments_screen.dart';
import 'variant.dart';


class BookingScreen extends StatefulWidget {
  final int doctorId;
  final String doctorName;
  final String doctorCity;

  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.doctorCity,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController patientController =
  TextEditingController();

  final TextEditingController phoneController =
  TextEditingController();

  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  bool isSaving = false;

  @override
  void dispose() {
    patientController.dispose();
    phoneController.dispose();
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }

  // DATE PICKER
  Future<void> pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? today,
      firstDate: today,
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
        dateController.text = formatDate(date);
      });
    }
  }

  // TIME PICKER
  Future<void> pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
        timeController.text = formatTime(time);
      });
    }
  }

  String formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  // SAVE BOOKING
  Future<void> confirmBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedDate == null || selectedTime == null) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final services = ServiceScope.of(context);
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);

      final appointment = Appointment(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        patientName: patientController.text.trim(),
        phone: phoneController.text.trim(),
        date: formatDate(selectedDate!),
        time: formatTime(selectedTime!),
        userEmail: services.auth.currentEmail ?? '',
      );

      await services.store.insert(appointment);

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Booking saved'),
          backgroundColor: Colors.green,
        ),
      );

      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (context) => const MyAppointmentsScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        title: const Text('Booking'),
        backgroundColor: const Color(0xFF00897B),
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // DOCTOR INFORMATION CARD
              Container(
                key: K.bookingDoctorCard,
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.doctorName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.doctorCity,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // PATIENT NAME
              const Text('Patient name *'),
              const SizedBox(height: 6),

              TextFormField(
                key: K.patientName,
                controller: patientController,
                decoration: InputDecoration(
                  hintText: 'Text field',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter the patient name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              // PHONE
              const Text('Phone *'),
              const SizedBox(height: 6),

              TextFormField(
                key: K.phone,
                controller: phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 11,
                decoration: InputDecoration(
                  hintText: '11 digits, starts ${VariantConfig.phonePrefix}',
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a phone number';
                  }

                  final phone = value.trim();
                  final String phonePrefix = VariantConfig.phonePrefix;
                  if (phone.length != 11 ||
                      !RegExp(r'^[0-9]+$').hasMatch(phone) ||
                      !phone.startsWith(phonePrefix)) {
                    return 'Phone must be 11 digits and start with $phonePrefix';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 14),

              // DATE
              const Text('Date *'),
              const SizedBox(height: 6),

              TextFormField(
                key: K.date,
                readOnly: true,
                controller: dateController,
                onTap: pickDate,
                decoration: InputDecoration(
                  hintText: 'Date picker (no past)',
                  suffixIcon: const Icon(Icons.calendar_today),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (selectedDate == null) {
                    return 'Choose a date';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              // TIME
              const Text('Time *'),
              const SizedBox(height: 6),

              TextFormField(
                key: K.time,
                readOnly: true,
                controller: timeController,
                onTap: pickTime,
                decoration: InputDecoration(
                  hintText: 'Time picker',
                  suffixIcon: const Icon(Icons.access_time),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (selectedTime == null) {
                    return 'Choose a time';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              // CONFIRM BUTTON
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: K.confirm,
                  onPressed: isSaving ? null : confirmBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00897B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                      : const Text(
                    'Confirm booking',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

