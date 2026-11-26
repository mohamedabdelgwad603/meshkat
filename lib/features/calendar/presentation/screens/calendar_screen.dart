import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/calendar/presentation/cubit/calendar_cubit.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_body.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_labels.dart';

// Hijri and Gregorian calendar with today's date.
class CalendarScreen extends StatelessWidget {
  // Creates the screen.
  const CalendarScreen({super.key});

  // Provides the cubit opened on today's Hijri month and builds the body.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CalendarCubit>()..init(weekStart: calendarWeekStart(context)),
      child: const CalendarBody(),
    );
  }
}
