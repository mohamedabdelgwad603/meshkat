import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/ayah_search/data/models/ayah_search_results_model.dart';
import 'package:mishkat/features/ayah_search/presentation/cubit/ayah_search_cubit.dart';
import 'package:mishkat/features/ayah_search/presentation/cubit/ayah_search_state.dart';
import 'package:mishkat/features/ayah_search/presentation/widgets/ayah_search_count.dart';
import 'package:mishkat/features/ayah_search/presentation/widgets/ayah_search_intro.dart';
import 'package:mishkat/features/ayah_search/presentation/widgets/ayah_search_result_tile.dart';
import 'package:skeletonizer/skeletonizer.dart';

// The explanation before typing, a skeleton while searching, or the count and the ayahs found.
class AyahSearchResultsView extends StatelessWidget {
  // Creates the view.
  const AyahSearchResultsView({super.key});

  // Builds the view for the current search state.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AyahSearchCubit, AyahSearchState>(
      builder: (context, state) {
        if (state is AyahSearchInitial) return const AyahSearchIntro();
        if (state is AyahSearchError) {
          return StateMessageView(message: state.message, onRetry: AyahSearchCubit.get(context).retry);
        }
        if (state is AyahSearchSuccess && state.data.results.isEmpty) {
          return const StateMessageView(message: TextManager.noResults);
        }
        final loading = state is! AyahSearchSuccess;
        final data = state is AyahSearchSuccess ? state.data : AyahSearchResultsModel.dummy();
        return Skeletonizer(
          enabled: loading,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(child: AyahSearchCount(count: data.results.length)),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: data.results.length,
                  separatorBuilder: (_, __) => verticalSpace(10.h),
                  itemBuilder: (_, i) => AyahSearchResultTile(result: data.results[i]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
