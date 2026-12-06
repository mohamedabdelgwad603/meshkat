import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_downloads_usage_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_downloads_usage_state.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classic_delete_download_dialog.dart';
import 'package:mishkat/features/layout/presentation/cubit/layout_cubit.dart';
import 'package:mishkat/features/layout/presentation/cubit/layout_state.dart';

// Settings row with the space the saved timeless recordings take and a button that removes them all.
class ClassicDownloadsSettingsTile extends StatelessWidget {
  // Creates the row.
  const ClassicDownloadsSettingsTile({super.key});

  // Provides the usage cubit, reading the usage again whenever the settings tab is opened.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ClassicDownloadsUsageCubit>()..load(),
      child: BlocListener<LayoutCubit, LayoutState>(
        listenWhen: (previous, current) =>
            previous.tabIndex != current.tabIndex && current.tabIndex == LayoutCubit.settingsTab,
        listener: (context, _) => ClassicDownloadsUsageCubit.get(context).load(),
        child: const _UsageRow(),
      ),
    );
  }
}

// The icon, title, usage line and delete-all button.
class _UsageRow extends StatelessWidget {
  // Creates the row.
  const _UsageRow();

  // Builds the row for the current usage.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClassicDownloadsUsageCubit, ClassicDownloadsUsageState>(
      builder: (context, state) {
        final usage = state is ClassicDownloadsUsageSuccess ? state.usage : null;
        return Row(
          children: [
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(color: ColorsManager.primaryLight, borderRadius: BorderRadius.circular(12.r)),
              child: Icon(AppIcons.download, size: 20.r, color: ColorsManager.primaryText),
            ),
            horizontalSpace(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(text: TextManager.classicDownloadsTitle, style: getSemiBoldStyle(context: context)),
                  verticalSpace(2.h),
                  CustomText(
                    text: usage == null || usage.count == 0
                        ? TextManager.classicDownloadsEmpty
                        : TextManager.classicDownloadsUsage,
                    args: usage == null || usage.count == 0 ? null : ['${usage.count}', usage.megabytes],
                    style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
                  ),
                ],
              ),
            ),
            if (usage != null && usage.count > 0)
              TextButton(
                onPressed: () => _deleteAll(context),
                child: CustomText(
                  text: TextManager.classicDeleteAll,
                  style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.red),
                ),
              ),
          ],
        );
      },
    );
  }

  // Confirms, removes every saved recording and tells the recitations page to read its downloads again.
  Future<void> _deleteAll(BuildContext context) async {
    final cubit = ClassicDownloadsUsageCubit.get(context);
    if (!await showClassicDeleteDownloadDialog(context, all: true)) return;
    await cubit.deleteAll();
    await getIt<ClassicRecitationsCubit>().refreshDownloads();
  }
}
