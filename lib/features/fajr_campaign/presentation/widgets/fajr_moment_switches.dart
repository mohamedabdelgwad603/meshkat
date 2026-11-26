import 'package:flutter/material.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/fajr_campaign/data/models/prayer_moment.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_switch_tile.dart';

// One switch per prayer and sunrise, with notes on Fajr while the alarm is on and on what sunrise means.
class FajrMomentSwitches extends StatelessWidget {
  final Set<PrayerMoment> selected;
  final bool alarmEnabled;
  final ValueChanged<Set<PrayerMoment>>? onChanged;

  // Creates the switches; a null callback shows them disabled.
  const FajrMomentSwitches({super.key, required this.selected, required this.alarmEnabled, required this.onChanged});

  // Builds the six switches in the order of the day.
  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final moment in PrayerMoment.values)
          FajrSwitchTile(
            title: moment.nameKey,
            hint: _hint(moment),
            value: selected.contains(moment),
            onChanged:
                change == null ? null : (v) => change(v ? {...selected, moment} : (selected.toSet()..remove(moment))),
          ),
      ],
    );
  }

  // Returns the note under a moment's switch, if it has one.
  String? _hint(PrayerMoment moment) {
    if (moment == PrayerMoment.fajr && alarmEnabled) return TextManager.fajrPrayerFajrSkipped;
    if (moment == PrayerMoment.sunrise) return TextManager.fajrSunriseHint;
    return null;
  }
}
