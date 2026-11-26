import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/city_picker_sheet.dart';

// Asks for the device position and shows a translated message when it fails.
Future<void> useDeviceLocation(BuildContext context) async {
  final error = await PrayerTimesCubit.get(context).useDeviceLocation();
  if (error != null && context.mounted) _showError(context, error);
}

// Lets the user pick a city and uses it as the prayer-times location.
Future<void> pickCity(BuildContext context) async {
  final city = await showCityPicker(context);
  if (city == null || !context.mounted) return;
  final error = await PrayerTimesCubit.get(context).selectCity(city);
  if (error != null && context.mounted) _showError(context, error);
}

// Shows a translated error message in a snack bar.
void _showError(BuildContext context, String message) {
  context.showSnack(CustomText(text: message, style: getMediumStyle(context: context, color: ColorsManager.white)));
}
