import 'package:equatable/equatable.dart';

// The days the user marked Fajr as prayed and the 40-day challenge, with the counts shown on screen.
class FajrTrackingModel extends Equatable {
  final Set<String> prayedDays;
  final DateTime? challengeStart;

  static const int challengeLength = 40;

  // Creates the tracking data; days are stored as yyyy-mm-dd keys.
  const FajrTrackingModel({this.prayedDays = const {}, this.challengeStart});

  // Returns the storage key of a calendar date.
  static String keyOf(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  // Tells whether the given date is marked.
  bool isPrayed(DateTime date) => prayedDays.contains(keyOf(date));

  // Returns the run of marked days ending today, or ending yesterday while today is still open.
  int currentStreak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!isPrayed(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    while (isPrayed(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  // Returns the longest run of consecutive marked days.
  int get longestStreak {
    final dates = prayedDays.map(DateTime.parse).toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final date in dates) {
      run = previous != null && DateTime(previous.year, previous.month, previous.day + 1) == date ? run + 1 : 1;
      if (run > best) best = run;
      previous = date;
    }
    return best;
  }

  // Returns, for each of the 40 challenge days, whether it is marked; empty when no challenge is running.
  List<bool> challengeDays() {
    final start = challengeStart;
    if (start == null) return const [];
    return [
      for (var i = 0; i < challengeLength; i++) isPrayed(DateTime(start.year, start.month, start.day + i)),
    ];
  }

  // Returns how many challenge days are marked.
  int get challengeDone => challengeDays().where((d) => d).length;

  // Tells whether every challenge day is marked.
  bool get challengeCompleted => challengeStart != null && challengeDone == challengeLength;

  // Returns the challenge day number of today, from 1, or null outside the challenge.
  int? challengeDayOf(DateTime today) {
    final start = challengeStart;
    if (start == null) return null;
    final index =
        DateTime(today.year, today.month, today.day).difference(DateTime(start.year, start.month, start.day)).inDays;
    return index >= 0 && index < challengeLength ? index + 1 : null;
  }

  // Tells whether a challenge day before today was left unmarked.
  bool missedChallengeDay(DateTime today) {
    final current = challengeDayOf(today) ?? (challengeStart == null ? 0 : challengeLength + 1);
    final days = challengeDays();
    for (var i = 0; i < days.length && i < current - 1; i++) {
      if (!days[i]) return true;
    }
    return false;
  }

  // Returns how many days of the month are marked and how many have begun up to today.
  (int prayed, int elapsed) monthStats(DateTime today) {
    var prayed = 0;
    for (var d = 1; d <= today.day; d++) {
      if (isPrayed(DateTime(today.year, today.month, d))) prayed++;
    }
    return (prayed, today.day);
  }

  // Parses the tracking data from the stored day list and challenge start.
  factory FajrTrackingModel.fromJson(Map<String, dynamic> json) => FajrTrackingModel(
        prayedDays: {for (final d in json['days'] as List<dynamic>? ?? const []) d as String},
        challengeStart: DateTime.tryParse(json['challengeStart'] as String? ?? ''),
      );

  // Returns a copy with the given fields replaced; pass clearChallenge to end the challenge.
  FajrTrackingModel copyWith({Set<String>? prayedDays, DateTime? challengeStart, bool clearChallenge = false}) =>
      FajrTrackingModel(
        prayedDays: prayedDays ?? this.prayedDays,
        challengeStart: clearChallenge ? null : (challengeStart ?? this.challengeStart),
      );

  // Builds empty tracking data for Skeletonizer loading states.
  factory FajrTrackingModel.dummy() => const FajrTrackingModel();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [prayedDays, challengeStart];
}
