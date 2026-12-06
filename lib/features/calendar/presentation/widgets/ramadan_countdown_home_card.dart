import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/features/calendar/presentation/cubit/ramadan_countdown_cubit.dart';
import 'package:mishkat/features/calendar/presentation/cubit/ramadan_countdown_state.dart';
import 'package:mishkat/features/calendar/presentation/widgets/ramadan_countdown_card.dart';

// Home countdown to Ramadan, shown only from Jumada al-Akhirah until Ramadan begins; tapping it opens the calendar.
class RamadanCountdownHomeCard extends StatelessWidget {
  // Creates the card.
  const RamadanCountdownHomeCard({super.key});

  // Provides the cubit and shows the card with spacing above it only while the countdown is visible.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RamadanCountdownCubit>()..load(),
      child: BlocBuilder<RamadanCountdownCubit, RamadanCountdownState>(
        builder: (context, state) {
          if (state is! RamadanCountdownSuccess || !state.countdown.visible) return const SizedBox.shrink();
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                verticalSpace(16.h),
                RamadanCountdownCard(countdown: state.countdown, onTap: () => _openCalendar(context)),
              ],
            ),
          );
        },
      ),
    );
  }

  // Opens the calendar and reloads the countdown on return, in case the Hijri adjustment changed.
  Future<void> _openCalendar(BuildContext context) async {
    final cubit = RamadanCountdownCubit.get(context);
    await context.pushNamed(PageName.calendar);
    await cubit.load();
  }
}
