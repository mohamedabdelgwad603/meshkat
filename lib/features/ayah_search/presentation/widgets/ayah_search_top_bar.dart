import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/features/ayah_search/presentation/cubit/ayah_search_cubit.dart';
import 'package:mishkat/core/utills/functions/dismiss_keyboard.dart';

// Back button beside the search box, which opens with the keyboard ready.
class AyahSearchTopBar extends StatefulWidget {
  final String initialQuery;

  // Creates the bar with the words to show in the box at first.
  const AyahSearchTopBar({super.key, required this.initialQuery});

  // Creates the bar state.
  @override
  State<AyahSearchTopBar> createState() => _AyahSearchTopBarState();
}

// Holds the text controller of the search box.
class _AyahSearchTopBarState extends State<AyahSearchTopBar> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialQuery);

  // Releases the controller.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Empties the box and the results.
  void _clear() {
    _controller.clear();
    AyahSearchCubit.get(context).search('');
    setState(() {});
  }

  // Builds the back button and the search box with a clear button while it has text.
  @override
  Widget build(BuildContext context) {
    final cubit = AyahSearchCubit.get(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: BorderSide(color: ColorsManager.greyLight),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 20.w, 8.h),
      child: Row(
        children: [
          RoundIconButton(icon: AppIcons.back, semanticLabel: TextManager.backAction, onPressed: () => context.pop()),
          horizontalSpace(8.w),
          Expanded(
            child: TextField(
              onTapOutside: dismissKeyboard,
              controller: _controller,
              autofocus: widget.initialQuery.isEmpty,
              textInputAction: TextInputAction.search,
              onChanged: (text) {
                cubit.onQueryChanged(text);
                setState(() {});
              },
              onSubmitted: cubit.search,
              style: getRegularStyle(context: context, fontSize: 15.sp),
              decoration: InputDecoration(
                hintText: TextManager.ayahSearchHint.tr(context: context),
                hintStyle: getRegularStyle(context: context, fontSize: 15.sp, color: ColorsManager.grey),
                prefixIcon: Icon(AppIcons.search, size: 20.r, color: ColorsManager.grey),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: Icon(AppIcons.close, size: 18.r, color: ColorsManager.grey),
                        tooltip: TextManager.close.tr(context: context),
                        onPressed: _clear,
                      ),
                filled: true,
                fillColor: ColorsManager.transparent,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(borderSide: const BorderSide(color: ColorsManager.secondry, width: 1.4)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
