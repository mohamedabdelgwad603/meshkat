import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_alarm_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_alarm_body.dart';

// Full-screen Fajr alarm opened from the alarm notification; silenced by holding «استيقظت».
class FajrAlarmScreen extends StatelessWidget {
  final String? payload;

  // Creates the screen for the alarm described by the notification payload.
  const FajrAlarmScreen({super.key, this.payload});

  // Provides the cubit, shows over the lock screen and builds the body.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<FajrAlarmCubit>()..open(payload), child: const FajrAlarmBody());
  }
}
