import '../../data/models/enums.dart';

const List<String> _monthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const List<String> _monthsLong = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December',
];
const List<String> _weekdaysShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _weekdaysLong = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

/// 12345 → "12,345"
String formatNumber(num value) {
  final negative = value < 0;
  final rounded = value.abs().round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < rounded.length; i++) {
    final remaining = rounded.length - i;
    buffer.write(rounded[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write(',');
  }
  return '${negative ? '-' : ''}$buffer';
}

/// 12400 → "12.4k"
String formatCompact(num value) {
  if (value.abs() >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value.abs() >= 10000) return '${(value / 1000).toStringAsFixed(1)}k';
  return formatNumber(value);
}

/// 125 → "02:05"; 3725 → "1:02:05"
String formatClock(int totalSeconds) {
  final s = totalSeconds < 0 ? 0 : totalSeconds;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  if (h > 0) {
    return '$h:${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }
  return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
}

/// 45 → "45m"; 145 → "2h 25m"
String formatMinutes(int minutes) {
  if (minutes < 60) return '${minutes}m';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

/// 3725 seconds → "1h 2m"
String formatSecondsAsDuration(int seconds) {
  final minutes = (seconds / 60).round();
  if (minutes < 1) return '${seconds}s';
  return formatMinutes(minutes);
}

String monthShort(DateTime d) => _monthsShort[d.month - 1];
String monthLong(DateTime d) => _monthsLong[d.month - 1];
String weekdayShort(DateTime d) => _weekdaysShort[d.weekday - 1];
String weekdayLong(DateTime d) => _weekdaysLong[d.weekday - 1];

/// "Mon, Dec 21"
String formatDateShort(DateTime d) => '${weekdayShort(d)}, ${monthShort(d)} ${d.day}';

/// "December 21, 2026"
String formatDateLong(DateTime d) => '${monthLong(d)} ${d.day}, ${d.year}';

/// "Dec 21"
String formatMonthDay(DateTime d) => '${monthShort(d)} ${d.day}';

/// "Dec 2026"
String formatMonthYear(DateTime d) => '${monthShort(d)} ${d.year}';

String formatRelativeDay(DateTime d, {DateTime? now}) {
  final ref = now ?? DateTime.now();
  final today = DateTime(ref.year, ref.month, ref.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff > 1 && diff < 7) return weekdayLong(d);
  return '${weekdayShort(d)}, ${monthShort(d)} ${d.day}';
}

String formatTime(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${d.hour >= 12 ? 'PM' : 'AM'}';
}

/// "18:30" → "6:30 PM"
String formatReminderTime(String hhmm) {
  final parts = hhmm.split(':');
  final h = int.tryParse(parts.first) ?? 18;
  final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  final hour = h % 12 == 0 ? 12 : h % 12;
  return '$hour:${m.toString().padLeft(2, '0')} ${h >= 12 ? 'PM' : 'AM'}';
}

int minutesOfDay(String hhmm) {
  final parts = hhmm.split(':');
  final h = int.tryParse(parts.first) ?? 0;
  final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  return h * 60 + m;
}

String greetingFor(DateTime d) {
  if (d.hour < 5) return 'Still up';
  if (d.hour < 12) return 'Good morning';
  if (d.hour < 17) return 'Good afternoon';
  if (d.hour < 22) return 'Good evening';
  return 'Late night grind';
}

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return 'V';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
}

String firstNameOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  return parts.isEmpty ? 'Athlete' : parts.first;
}

// ───────────────────────── Units ─────────────────────────

double kgToLbs(double kg) => kg * 2.2046226218;
double lbsToKg(double lbs) => lbs / 2.2046226218;
double cmToInches(double cm) => cm / 2.54;
double inchesToCm(double inches) => inches * 2.54;

/// kg value → "72.5 kg" or "159.8 lb"
String formatWeight(double kg, UnitSystem units, {int decimals = 1}) {
  if (units == UnitSystem.imperial) {
    return '${kgToLbs(kg).toStringAsFixed(decimals)} lb';
  }
  return '${kg.toStringAsFixed(decimals)} kg';
}

/// kg value → number only in the display unit (used by inputs).
double weightInUnit(double kg, UnitSystem units) =>
    units == UnitSystem.imperial ? kgToLbs(kg) : kg;

double weightFromUnit(double value, UnitSystem units) =>
    units == UnitSystem.imperial ? lbsToKg(value) : value;

String weightUnitLabel(UnitSystem units) => units == UnitSystem.imperial ? 'lb' : 'kg';

/// cm value → "32.3 in" or "82 cm"
String formatLength(double cm, UnitSystem units, {int decimals = 1}) {
  if (units == UnitSystem.imperial) {
    return '${cmToInches(cm).toStringAsFixed(decimals)} in';
  }
  return decimals == 0 ? '${cm.round()} cm' : '${cm.toStringAsFixed(decimals)} cm';
}

double lengthInUnit(double cm, UnitSystem units) =>
    units == UnitSystem.imperial ? cmToInches(cm) : cm;

double lengthFromUnit(double value, UnitSystem units) =>
    units == UnitSystem.imperial ? inchesToCm(value) : value;

String lengthUnitLabel(UnitSystem units) => units == UnitSystem.imperial ? 'in' : 'cm';

/// Formats a PR value. Strength records are stored in kg and converted for
/// imperial users; rep records stay as-is.
String formatPrValue(double value, String unit, UnitSystem units, {bool withUnit = true}) {
  if (unit == 'kg') {
    final converted = units == UnitSystem.imperial ? kgToLbs(value) : value;
    final text = converted % 1 == 0 ? converted.round().toString() : converted.toStringAsFixed(1);
    return withUnit ? '$text ${weightUnitLabel(units)}' : text;
  }
  final text = value % 1 == 0 ? value.round().toString() : value.toStringAsFixed(1);
  return withUnit ? '$text $unit' : text;
}

/// Display conversion for a kg PR value into the active unit.
double prValueInUnit(double value, String unit, UnitSystem units) {
  if (unit == 'kg' && units == UnitSystem.imperial) return kgToLbs(value);
  return value;
}

double prValueFromUnit(double value, String unit, UnitSystem units) {
  if (unit == 'kg' && units == UnitSystem.imperial) return lbsToKg(value);
  return value;
}

String pluralize(int count, String singular, [String? plural]) =>
    count == 1 ? singular : (plural ?? '${singular}s');
