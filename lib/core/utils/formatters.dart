import 'package:cadenceiq/core/utils/num_x.dart';
import 'package:cadenceiq/core/utils/string_x.dart';
import 'package:cadenceiq/features/auth/otp_screen.dart';
import 'package:cadenceiq/models/sport.dart';
import 'package:intl/intl.dart';

abstract final class Formatters {
  static final _date = DateFormat('MMM d, yyyy');
  static final _shortDate = DateFormat('MMM d');
  static final _time = DateFormat('h:mm a');

  static String date(DateTime dt) => _date.format(dt);
  static String shortDate(DateTime dt) => _shortDate.format(dt);
  static String time(DateTime dt) => _time.format(dt);

  static String duration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) {
      if (m > 0) return '${h}h ${m}m';
      return '${h}h';
    }
    if (m > 0) {
      if (s > 0) return '${m}m ${s}s';
      return '${m}m';
    }
    return '${s}s';
  }

  static String formatPlanDistance(TrainingSport? sport, num value) {
    if (sport == TrainingSport.swimming) {
      return '${value.round()} m';
    }
    return '${value.round()} km';
  }

  static String distanceKm(double km, {bool imperial = false}) {
    if (imperial) {
      final miles = km * 0.621371;
      return '${miles.humanizedCount(decimalDigits: 1)} mi';
    }
    return '${km.humanizedCount(decimalDigits: 1)} km';
  }

  static String speedKmh(double kmh, {bool imperial = false}) {
    if (imperial) {
      final mph = kmh * 0.621371;
      return '${mph.toStringAsFixed(1)} mph';
    }
    return '${kmh.toStringAsFixed(1)} km/h';
  }

  static String elevationM(num m, {bool imperial = false}) {
    if (imperial) {
      final ft = m * 3.28084;
      return '${ft.round()} ft';
    }
    return '${m.round()} m';
  }

  static String load(num load) => load.humanizedCount(decimalDigits: 0);
  static String percent(num p) => '${(p * 100).round()}%';
  static String watts(num? w) => '${(w?.round().toString()).orPlaceholder()} W';
  static String bpm(int? hr) => '${(hr?.toString()).orPlaceholder()} bpm';
  static String calories(int c) => '${c.humanizedCount()} kcal';

  static String otpReason(OtpReason reason) {
    switch (reason) {
      case OtpReason.registration:
        return "registration";
      case OtpReason.forgotPassword:
        return "forgot-password";
      case OtpReason.resetPassword:
        return "reset-password";
    }
  }
}
