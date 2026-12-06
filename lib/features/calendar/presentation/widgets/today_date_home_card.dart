import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/features/calendar/presentation/cubit/today_date_cubit.dart';
import 'package:mishkat/features/calendar/presentation/cubit/today_date_state.dart';
import 'package:mishkat/features/calendar/presentation/widgets/today_date_card.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/home_next_prayer_strip.dart';

// Home card with today's Hijri and Gregorian dates that opens the calendar, and the next prayer under them.
class TodayDateHomeCard extends StatelessWidget {
  // Creates the card.
  const TodayDateHomeCard({super.key});

  // Provides the cubit and shows the card once today's dates are ready.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TodayDateCubit>()..load(),
      child: BlocBuilder<TodayDateCubit, TodayDateState>(
        builder: (context, state) {
          if (state is! TodayDateSuccess) return const SizedBox.shrink();
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: TodayDateCard(
              today: state.today,
              onTap: () => _openCalendar(context),
              footer: const HomeNextPrayerStrip(),
            ),
          );
        },
      ),
    );
  }

  // Opens the calendar and reloads today's dates on return, in case the Hijri adjustment changed.
  Future<void> _openCalendar(BuildContext context) async {
    final cubit = TodayDateCubit.get(context);
    await context.pushNamed(PageName.calendar);
    await cubit.load();
  }
}
