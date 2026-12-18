class VariantConfig {
  // Replace with your actual Student ID
  static const String studentId = '22p0215';

  static int get _lastDigit => int.parse(studentId[studentId.length - 1]);
  static int get _secondLastDigit =>
      int.parse(studentId[studentId.length - 2]);

  static String get phonePrefix {
    switch (_lastDigit) {
      case 0:
      case 4:
      case 8:
        return '010';
      case 1:
      case 5:
      case 9:
        return '011';
      case 2:
      case 6:
        return '012';
      case 3:
      case 7:
      default:
        return '015';
    }
  }

  static bool get newestBookingsFirst => _secondLastDigit.isOdd;

  static int get personalBookingDoctorId => _lastDigit + 1;
}