import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_state.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_labels.dart';

// «الفجر القادم بعد ...» ticking every second, or nothing until prayer times are known.
class FajrNextFajrCountdown extends StatefulWidget {
  final TextStyle style;

  // Creates the countdown with the given text style.
  const FajrNextFajrCountdown({super.key, required this.style});

  // Creates the countdown state.
  @override
  State<FajrNextFajrCountdown> createState() => _FajrNextFajrCountdownState();
}

// Holds the one-second ticker.
class _FajrNextFajrCountdownState extends State<FajrNextFajrCountdown> {
  Timer? _ticker;

  // Starts ticking.
  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  // Stops ticking.
  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // Builds the countdown text on its own layer, so its tick does not repaint the page around it.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      builder: (context, state) {
        if (state is! PrayerTimesSuccess) return const SizedBox.shrink();
        final now = DateTime.now();
        return RepaintBoundary(
          child: CustomText(
            text: TextManager.fajrNextFajr,
            args: [formatCountdown(context, state.data.nextFajr(now).difference(now))],
            style: widget.style,
          ),
        );
      },
    );
  }
}
