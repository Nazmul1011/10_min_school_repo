import 'package:easy_localization/easy_localization.dart';

/// "2 h ago", "Yesterday", "Mon", then "1 Dec". [languageCode] also decides the
/// digits, so Bangla gets "২ ঘণ্টা আগে".
String noticeTime(DateTime time, DateTime now, String languageCode) {
  final age = now.difference(time);
  final number = NumberFormat.decimalPattern(languageCode);
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(time.year, time.month, time.day)).inDays;

  if (age.inMinutes < 1) return 'time.just_now'.tr();
  if (age.inHours < 1) {
    return 'time.minutes_ago'.tr(args: [number.format(age.inMinutes)]);
  }
  if (days == 0) {
    return 'time.hours_ago'.tr(args: [number.format(age.inHours)]);
  }
  if (days == 1) return 'time.yesterday'.tr();
  if (days < 7) return DateFormat.E(languageCode).format(time);
  return DateFormat('d MMM', languageCode).format(time);
}
