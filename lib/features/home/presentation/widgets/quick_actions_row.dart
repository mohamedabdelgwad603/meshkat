import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:mishkat/features/bookmarks/presentation/cubit/bookmarks_state.dart';
import 'package:mishkat/features/home/presentation/widgets/quick_action_tile.dart';
import 'package:mishkat/features/layout/presentation/cubit/layout_cubit.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';

// Horizontally scrolling shortcuts: memorization, prayer times, timeless recitations, ibtihalat and similar phrases first.
class QuickActionsRow extends StatelessWidget {
  // Creates the shortcuts strip.
  const QuickActionsRow({super.key});

  // Builds the scrolling tiles.
  @override
  Widget build(BuildContext context) {
    final layout = LayoutCubit.get(context);
    final tiles = [
      QuickActionTile(
        icon: AppIcons.userSound,
        label: TextManager.classicsContemporary,
        onTap: () => context.pushNamed(PageName.classicRecitations, arguments: ClassicTrackKind.contemporary),
      ),
      QuickActionTile(icon: AppIcons.reciter, label: TextManager.quickHifz, onTap: () => _openHifz(context)),
      QuickActionTile(
        icon: AppIcons.mosque,
        label: TextManager.prayerTimesTitle,
        onTap: () => context.pushNamed(PageName.prayerTimes),
      ),
      QuickActionTile(
        icon: AppIcons.microphone,
        label: TextManager.classicsTitle,
        onTap: () => context.pushNamed(PageName.classicRecitations),
      ),
      QuickActionTile(
        icon: AppIcons.handsPraying,
        label: TextManager.classicsIbtihalat,
        onTap: () => context.pushNamed(PageName.classicRecitations, arguments: ClassicTrackKind.ibtihal),
      ),
      QuickActionTile(
        icon: AppIcons.compare,
        label: TextManager.mutashabihatTitle,
        onTap: () => context.pushNamed(PageName.mutashabihatBrowse),
      ),
      QuickActionTile(icon: AppIcons.book, label: TextManager.quickSurahs, onTap: () => layout.openMushaf()),
      QuickActionTile(icon: AppIcons.grid, label: TextManager.quickJuz, onTap: () => layout.openMushaf(surahsTab: 1)),
      QuickActionTile(icon: AppIcons.tafsir, label: TextManager.quickTafsir, onTap: () => _openTafsir(context)),
      QuickActionTile(
        icon: AppIcons.headphones,
        label: TextManager.quickRecitations,
        onTap: () => context.pushNamed(PageName.player),
      ),
      QuickActionTile(
        icon: AppIcons.calendar,
        label: TextManager.calendarTitle,
        onTap: () => context.pushNamed(PageName.calendar),
      ),
    ];
    return SizedBox(
      height: 112.h,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = _tileWidth(constraints.maxWidth);
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: _edge),
            itemCount: tiles.length,
            separatorBuilder: (_, __) => horizontalSpace(_gap),
            itemBuilder: (_, i) => SizedBox(width: width, child: tiles[i]),
          );
        },
      ),
    );
  }

  // Space before the first tile.
  double get _edge => 14.w;

  // Space between two tiles.
  double get _gap => 4.w;

  // Sizes the tiles so four and a half fit on screen, the cut-off half showing that the strip scrolls.
  double _tileWidth(double available) => (available - _edge - 4 * _gap) / 4.5;

  // Opens memorization mode on the last-read ayah, or on Al-Fatiha when nothing was read yet.
  void _openHifz(BuildContext context) {
    final state = context.read<BookmarksCubit>().state;
    final lastRead = state is BookmarksSuccess ? state.lastRead : null;
    context.pushNamed(
      PageName.hifz,
      arguments: HifzArgs(surahNumber: lastRead?.surahNumber ?? 1, fromAyah: lastRead?.ayahNumber ?? 1),
    );
  }

  // Opens the tafsir of the last-read ayah, or of Al-Fatiha when nothing was read yet.
  void _openTafsir(BuildContext context) {
    final state = context.read<BookmarksCubit>().state;
    final lastRead = state is BookmarksSuccess ? state.lastRead : null;
    context.pushNamed(
      PageName.tafsir,
      arguments: TafsirArgs(surahNumber: lastRead?.surahNumber ?? 1, ayahNumber: lastRead?.ayahNumber ?? 1),
    );
  }
}
