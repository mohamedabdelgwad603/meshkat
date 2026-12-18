import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/ayah_search/presentation/widgets/ayah_search_shortcut_tile.dart';
import 'package:mishkat/features/surahs/data/models/surah_model.dart';
import 'package:mishkat/features/surahs/presentation/cubit/surahs_cubit.dart';
import 'package:mishkat/features/surahs/presentation/cubit/surahs_state.dart';
import 'package:mishkat/features/surahs/presentation/widgets/surah_tile.dart';
import 'package:skeletonizer/skeletonizer.dart';

// List of surahs with skeleton loading and error states, led by a row to search the ayahs while something is typed.
class SurahListView extends StatelessWidget {
  // Creates the list.
  const SurahListView({super.key});

  // Builds the list for the current state.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahsCubit, SurahsState>(
      builder: (context, state) {
        if (state is SurahsError) {
          return StateMessageView(message: state.message, onRetry: SurahsCubit.get(context).loadSurahs);
        }
        final query = state is SurahsSuccess ? state.query.trim() : '';
        final isLoading = state is! SurahsSuccess;
        final surahs = state is SurahsSuccess ? state.filtered : List.generate(10, (_) => SurahModel.dummy());
        final hasShortcut = query.isNotEmpty;
        return Skeletonizer(
          enabled: isLoading,
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: surahs.length + (hasShortcut ? 1 : 0),
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              if (hasShortcut && i == 0) return AyahSearchShortcutTile(query: query);
              return SurahTile(surah: surahs[hasShortcut ? i - 1 : i]);
            },
          ),
        );
      },
    );
  }
}
