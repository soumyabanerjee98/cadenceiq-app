import 'package:intl/intl.dart';

extension DateTimeX on DateTime? {
  String formattedDate(String languageCode) {
    if (this == null) return 'N/A';

    return DateFormat('d MMM yyyy', languageCode).format(this!);
  }
}