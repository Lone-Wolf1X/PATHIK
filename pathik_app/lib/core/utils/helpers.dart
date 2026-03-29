import 'package:intl/intl.dart';

class Helpers {
  Helpers._();

  static String formatNPR(double amount) {
    final formatter = NumberFormat('#,##0', 'en_US');
    return 'Rs. ${formatter.format(amount)}';
  }

  static String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toStringAsFixed(0)} m';
    }
    return '${distanceKm.toStringAsFixed(1)} km';
  }

  static String formatDuration(int seconds) {
    if (seconds < 60) return '$seconds sec';
    final minutes = seconds ~/ 60;
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}m';
  }

  static String formatDateTime(DateTime dt) {
    return DateFormat('MMM d, yyyy • h:mm a').format(dt);
  }

  static String formatTime(DateTime dt) {
    return DateFormat('h:mm a').format(dt);
  }

  static double calculateFare({
    required double distanceKm,
    required double durationMinutes,
    double baseFare = 50.0,
    double perKmRate = 25.0,
    double perMinRate = 3.0,
  }) {
    final fare = baseFare + (distanceKm * perKmRate) + (durationMinutes * perMinRate);
    return double.parse(fare.toStringAsFixed(2));
  }

  static String maskedPhone(String phone) {
    if (phone.length < 6) return phone;
    return '${phone.substring(0, 3)}****${phone.substring(phone.length - 3)}';
  }

  static String getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
