import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

// Builds a date format in the app language, falling back to English when that language has no date data.
DateFormat safeDateFormat(BuildContext context, DateFormat Function(String locale) builder) {
  final code = context.locale.languageCode;
  return builder(DateFormat.localeExists(code) ? code : 'en');
}
