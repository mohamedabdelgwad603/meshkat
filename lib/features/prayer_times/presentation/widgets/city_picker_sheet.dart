import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/prayer_times/data/models/city_model.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/city_search_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/city_search_state.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/dismiss_keyboard.dart';

// Opens a searchable list of cities and returns the one the user picks.
Future<CityModel?> showCityPicker(BuildContext context) {
  return showModalBottomSheet<CityModel>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: ColorsManager.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
    builder: (_) => BlocProvider(
      create: (_) => getIt<CitySearchCubit>()..load(),
      child: const CityPickerSheet(),
    ),
  );
}

// Sheet with a search box and the matching cities, labelled with their country.
class CityPickerSheet extends StatelessWidget {
  // Creates the sheet.
  const CityPickerSheet({super.key});

  // Builds the title, the search box and the list.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: BorderSide(color: ColorsManager.greyLight),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: CustomText(
                text: TextManager.chooseCity,
                style: getBoldStyle(context: context, fontSize: 18.sp, color: ColorsManager.primaryText),
              ),
            ),
            verticalSpace(10.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: TextField(
                onTapOutside: dismissKeyboard,
                onChanged: CitySearchCubit.get(context).search,
                textInputAction: TextInputAction.search,
                style: getRegularStyle(context: context, fontSize: 15.sp),
                decoration: InputDecoration(
                  hintText: TextManager.searchCityHint.tr(context: context),
                  hintStyle: getRegularStyle(context: context, fontSize: 15.sp, color: ColorsManager.grey),
                  prefixIcon: Icon(AppIcons.search, size: 20.r, color: ColorsManager.grey),
                  filled: true,
                  fillColor: ColorsManager.greyBackground,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  border: border,
                  enabledBorder: border,
                  focusedBorder:
                      border.copyWith(borderSide: const BorderSide(color: ColorsManager.secondry, width: 1.4)),
                ),
              ),
            ),
            verticalSpace(8.h),
            Expanded(
              child: BlocBuilder<CitySearchCubit, CitySearchState>(
                builder: (context, state) {
                  if (state is CitySearchError) {
                    return StateMessageView(message: state.message, onRetry: CitySearchCubit.get(context).load);
                  }
                  if (state is! CitySearchSuccess) return const Center(child: CircularProgressIndicator());
                  if (state.cities.isEmpty) return const StateMessageView(message: TextManager.noCityResults);
                  return ListView.builder(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 16.h),
                    itemCount: state.cities.length,
                    itemBuilder: (_, i) {
                      final city = state.cities[i];
                      return ListTile(
                        onTap: () => context.pop(city),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                        leading: Icon(AppIcons.pin, size: 22.r, color: ColorsManager.secondryDark),
                        title: CustomText(
                          text: city.displayName(isArabic),
                          translate: false,
                          style: getSemiBoldStyle(context: context, fontSize: 15.sp),
                        ),
                        subtitle: CustomText(
                          text: state.data.countryName(city.countryCode, isArabic),
                          translate: false,
                          style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
                        ),
                      );
                    },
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
