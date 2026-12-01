import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/reminders/data/models/daily_reminder_model.dart';
import 'package:mishkat/features/reminders/data/requests_params/schedule_reminders_params.dart';

// Builds the daily reminder texts translated into the current language.
ScheduleRemindersParams buildReminderParams(BuildContext context) => ScheduleRemindersParams(
      title: TextManager.appName.tr(context: context),
      messages: {
        for (final reminder in DailyReminderModel.all) reminder.messageKey: reminder.messageKey.tr(context: context),
      },
    );
