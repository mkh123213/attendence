import 'dart:ui';
import 'package:intl/intl.dart';

const kWorkStart = '09:00';
const kWorkEnd = '17:00';
const kHousingEnd = '16:30';
const kTravelThursdayEnd = '14:00';

int timeToMinutes(String? timeStr) {
  if (timeStr == null || timeStr.isEmpty) return 0;
  final parts = timeStr.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

String minutesToTime(int mins) {
  final h = (mins ~/ 60).toString().padLeft(2, '0');
  final m = (mins % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

String getCurrentTime() {
  final now = DateTime.now();
  return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
}

String getTodayDate() {
  return DateFormat('yyyy-MM-dd').format(DateTime.now());
}

bool isThursday() => DateTime.now().weekday == DateTime.thursday;

String computeCheckInStatus(String checkInTime) {
  final checkin = timeToMinutes(checkInTime);
  final workStart = timeToMinutes(kWorkStart);
  return checkin <= workStart ? 'present' : 'late';
}

bool isEarlyCheckout(
  String checkOutTime, {
  bool hasHousing = false,
  bool hasTravelPermission = false,
}) {
  final checkout = timeToMinutes(checkOutTime);
  if (hasTravelPermission && isThursday()) {
    return checkout < timeToMinutes(kTravelThursdayEnd);
  }
  if (hasHousing) {
    return checkout < timeToMinutes(kHousingEnd);
  }
  return checkout < timeToMinutes(kWorkEnd);
}

String computeCheckOutStatus(
  String checkOutTime, {
  bool hasHousing = false,
  bool hasTravelPermission = false,
}) {
  final checkout = timeToMinutes(checkOutTime);

  if (hasTravelPermission && isThursday()) {
    final travelEnd = timeToMinutes(kTravelThursdayEnd);
    return checkout >= travelEnd ? 'travel_permission' : 'early_leave';
  }

  if (hasHousing) {
    final housingEnd = timeToMinutes(kHousingEnd);
    return checkout >= housingEnd ? 'present' : 'early_leave';
  }

  final workEnd = timeToMinutes(kWorkEnd);
  return checkout >= workEnd ? 'present' : 'early_leave';
}

String formatDateLocalized(String? dateStr, {bool isArabic = false}) {
  if (dateStr == null || dateStr.isEmpty) return '';
  final d = DateTime.tryParse(dateStr);
  if (d == null) return dateStr;
  final locale = isArabic ? 'ar' : 'en';
  return DateFormat('EEEE, d MMMM yyyy', locale).format(d);
}

String? calcWorkingHours(String? checkIn, String? checkOut) {
  if (checkIn == null || checkOut == null) return null;
  final diff = timeToMinutes(checkOut) - timeToMinutes(checkIn);
  if (diff <= 0) return null;
  final h = diff ~/ 60;
  final m = diff % 60;
  return '${h}h ${m}m';
}

enum AttendanceStatus {
  present,
  late,
  absent,
  earlyLeave,
  travelPermission,
  pending,
}

AttendanceStatus parseStatus(String? status) {
  switch (status) {
    case 'present':
      return AttendanceStatus.present;
    case 'late':
      return AttendanceStatus.late;
    case 'absent':
      return AttendanceStatus.absent;
    case 'early_leave':
      return AttendanceStatus.earlyLeave;
    case 'travel_permission':
      return AttendanceStatus.travelPermission;
    default:
      return AttendanceStatus.pending;
  }
}

({String label, Color color}) getStatusDisplay(
  AttendanceStatus status, {
  bool isArabic = false,
}) {
  switch (status) {
    case AttendanceStatus.present:
      return (
        label: isArabic ? 'حاضر' : 'Present',
        color: const Color(0xFF22C55E),
      );
    case AttendanceStatus.late:
      return (
        label: isArabic ? 'متأخر' : 'Late',
        color: const Color(0xFFF59E0B),
      );
    case AttendanceStatus.absent:
      return (
        label: isArabic ? 'غائب' : 'Absent',
        color: const Color(0xFFEF4444),
      );
    case AttendanceStatus.earlyLeave:
      return (
        label: isArabic ? 'مغادرة مبكرة' : 'Early Leave',
        color: const Color(0xFFF97316),
      );
    case AttendanceStatus.travelPermission:
      return (
        label: isArabic ? 'إذن سفر' : 'Travel Permission',
        color: const Color(0xFFA855F7),
      );
    case AttendanceStatus.pending:
      return (
        label: isArabic ? 'لم يُسجَّل' : 'Not Recorded',
        color: const Color(0xFF6B7280),
      );
  }
}
