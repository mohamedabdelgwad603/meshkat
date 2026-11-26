import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/calendar/presentation/cubit/calendar_cubit.dart';
import 'package:mishkat/features/calendar/presentation/cubit/calendar_state.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_labels.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_month_card.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_mode_switch.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_occasions_list.dart';
import 'package:mishkat/features/calendar/presentation/widgets/hijri_offset_card.dart';
import 'package:mishkat/features/calendar/presentation/widgets/today_date_card.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';

// Calendar page: today's card, the Hijri or Gregorian switch, the month grid, its occasions and the Hijri adjustment.
class CalendarBody extends StatelessWidget {
  // Creates the body.
  const CalendarBody({super.key});

  // Builds the bar over the scrolling content of the current state.
  @override
  Widget build(BuildContext context) {
    final cubit = CalendarCubit.get(context);
    return Scaffold(
      backgroundColor: ColorsManager.greyBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrayerTimesTopBar(
              title: TextManager.calendarTitle,
              actionIcon: AppIcons.restart,
              actionLabel: TextManager.calendarGoToday,
              onAction: cubit.goToToday,
            ),
            Expanded(
              child: BlocBuilder<CalendarCubit, CalendarState>(
                builder: (context, state) {
                  if (state is CalendarError) {
                    return StateMessageView(
                      message: state.message,
                      onRetry: () => cubit.init(weekStart: calendarWeekStart(context)),
                    );
                  }
                  if (state is! CalendarSuccess) return const Center(child: CircularProgressIndicator());
                  return ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 28.h),
                    children: [
                      TodayDateCard(today: state.today),
                      verticalSpace(16.h),
                      CalendarModeSwitch(mode: state.month.mode, onChanged: cubit.switchMode),
                      verticalSpace(12.h),
                      CalendarMonthCard(
                          month: state.month, weekStart: calendarWeekStart(context), onMove: cubit.moveMonth),
                      verticalSpace(12.h),
                      CalendarOccasionsList(days: state.month.days),
                      verticalSpace(12.h),
                      HijriOffsetCard(offset: state.hijriOffset, onChange: cubit.changeHijriOffset),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
