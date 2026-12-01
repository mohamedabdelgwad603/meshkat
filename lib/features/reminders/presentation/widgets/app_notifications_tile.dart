import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_switch_tile.dart';
import 'package:mishkat/features/reminders/data/requests_params/app_notifications_params.dart';
import 'package:mishkat/features/reminders/presentation/cubit/reminders_cubit.dart';
import 'package:mishkat/features/reminders/presentation/cubit/reminders_state.dart';
import 'package:mishkat/features/reminders/presentation/widgets/reminder_texts.dart';

// Settings switch for the app's own notifications: the daily reminders and the app's news.
class AppNotificationsTile extends StatefulWidget {
  // Creates the tile.
  const AppNotificationsTile({super.key});

  // Creates the tile state.
  @override
  State<AppNotificationsTile> createState() => _AppNotificationsTileState();
}

// Checks the device permission when the tile appears and whenever the app comes back to the foreground.
class _AppNotificationsTileState extends State<AppNotificationsTile> {
  late final AppLifecycleListener _lifecycle;

  // Starts listening for the app returning from the device settings and checks the permission now.
  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => RemindersCubit.get(context).refreshBlocked());
    RemindersCubit.get(context).refreshBlocked();
  }

  // Stops listening.
  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  // Builds the switch, its hint, and a tappable note when the device blocks notifications.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RemindersCubit, RemindersState>(
      builder: (context, state) {
        final cubit = RemindersCubit.get(context);
        final blocked = state is RemindersSuccess && state.blocked;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FajrSwitchTile(
              title: TextManager.appNotificationsTitle,
              hint: TextManager.appNotificationsHint,
              value: cubit.enabled,
              onChanged: state is RemindersLoading ? null : (value) => _toggle(context, value),
            ),
            if (blocked) ...[
              verticalSpace(8.h),
              _BlockedNote(onTap: cubit.openSettings),
            ],
          ],
        );
      },
    );
  }

  // Turns the notifications on or off with the reminder texts in the current language.
  void _toggle(BuildContext context, bool value) {
    RemindersCubit.get(context).setEnabled(
      AppNotificationsParams(
        enabled: value,
        languageCode: context.locale.languageCode,
        reminders: buildReminderParams(context),
      ),
    );
  }
}

// Red note saying the device blocks the app's notifications; tapping it opens the device's notification settings.
class _BlockedNote extends StatelessWidget {
  final VoidCallback onTap;

  // Creates the note.
  const _BlockedNote({required this.onTap});

  // Builds the tappable message with a forward arrow.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(color: ColorsManager.redLight, borderRadius: BorderRadius.circular(10.r)),
        child: Row(
          children: [
            Expanded(
              child: CustomText(
                text: TextManager.appNotificationsBlocked,
                style: getMediumStyle(context: context, fontSize: 12.sp, color: ColorsManager.red, height: 1.5),
              ),
            ),
            horizontalSpace(8.w),
            Icon(AppIcons.chevron, size: 16.r, color: ColorsManager.red),
          ],
        ),
      ),
    );
  }
}
