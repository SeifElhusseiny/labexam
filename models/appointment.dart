class Appointment {
  final int? id;
  final int doctorId;
  final String doctorName;
  final String patientName;
  final String phone;
  final String date; // yyyy-MM-dd
  final String time; // HH:mm
  final String userEmail;

  const Appointment({
    this.id,
    required this.doctorId,
    required this.doctorName,
    required this.patientName,
    required this.phone,
    required this.date,
    required this.time,
    required this.userEmail,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'patientName': patientName,
      'phone': phone,
      'date': date,
      'time': time,
      'userEmail': userEmail,
    };
  }

  factory Appointment.fromMap(Map<String, Object?> map) {
    return Appointment(
      id: map['id'] as int?,
      doctorId: map['doctorId'] as int,
      doctorName: map['doctorName'] as String,
      patientName: map['patientName'] as String,
      phone: map['phone'] as String,
      date: map['date'] as String,
      time: map['time'] as String,
      userEmail: map['userEmail'] as String,
    );
  }
}
