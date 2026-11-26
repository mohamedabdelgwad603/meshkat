import 'package:mishkat/features/fajr_campaign/data/models/prayer_moment.dart';

// The translated texts of every Fajr notification, saved so background actions can schedule in the right language.
class FajrNotificationTextsModel {
  final String alarmTitle;
  final String alarmBody;
  final String snoozeLabel;
  final String stopLabel;
  final String bedtimeTitle;
  final String bedtimeBody;
  final String enableAlarmLabel;
  final String prayerTitle;
  final Map<PrayerMoment, String> prayerNames;
  final String sunriseTitle;
  final String sunriseBody;
  final String preTitle;
  final String preSunriseTitle;
  final Map<int, String> preBodies;
  final String refreshTitle;
  final String refreshBody;

  // Creates the texts; prayerTitle and preTitle contain {} where the prayer name goes, preBodies are keyed by minutes.
  const FajrNotificationTextsModel({
    required this.alarmTitle,
    required this.alarmBody,
    required this.snoozeLabel,
    required this.stopLabel,
    required this.bedtimeTitle,
    required this.bedtimeBody,
    required this.enableAlarmLabel,
    required this.prayerTitle,
    required this.prayerNames,
    required this.sunriseTitle,
    required this.sunriseBody,
    required this.preTitle,
    required this.preSunriseTitle,
    required this.preBodies,
    required this.refreshTitle,
    required this.refreshBody,
  });

  // Returns the title shown when the given moment comes in.
  String titleAt(PrayerMoment moment) =>
      moment == PrayerMoment.sunrise ? sunriseTitle : prayerTitle.replaceFirst('{}', _name(moment));

  // Returns the body shown when the given moment comes in.
  String bodyAt(PrayerMoment moment) => moment == PrayerMoment.sunrise ? sunriseBody : '';

  // Returns the title of the reminder sent shortly before the given moment.
  String preTitleFor(PrayerMoment moment) =>
      moment == PrayerMoment.sunrise ? preSunriseTitle : preTitle.replaceFirst('{}', _name(moment));

  // Returns the body of the reminder sent the given minutes before a moment.
  String preBodyFor(int minutes) => preBodies[minutes] ?? '';

  // Returns the translated name of a moment, or its code name when it is missing.
  String _name(PrayerMoment moment) => prayerNames[moment] ?? moment.name;

  // Parses the texts from the local cache, falling back to the Arabic texts for anything missing.
  factory FajrNotificationTextsModel.fromJson(Map<String, dynamic> json) {
    final f = FajrNotificationTextsModel.fallback();
    final names = json['prayerNames'] as Map<String, dynamic>? ?? const {};
    final bodies = json['preBodies'] as Map<String, dynamic>? ?? const {};
    String text(String key, String fallback) => json[key] as String? ?? fallback;
    return FajrNotificationTextsModel(
      alarmTitle: text('alarmTitle', f.alarmTitle),
      alarmBody: text('alarmBody', f.alarmBody),
      snoozeLabel: text('snoozeLabel', f.snoozeLabel),
      stopLabel: text('stopLabel', f.stopLabel),
      bedtimeTitle: text('bedtimeTitle', f.bedtimeTitle),
      bedtimeBody: text('bedtimeBody', f.bedtimeBody),
      enableAlarmLabel: text('enableAlarmLabel', f.enableAlarmLabel),
      prayerTitle: text('prayerTitle', f.prayerTitle),
      prayerNames: {
        for (final p in PrayerMoment.values)
          if (names[p.name] is String)
            p: names[p.name] as String
          else if (f.prayerNames[p] != null)
            p: f.prayerNames[p]!,
      },
      sunriseTitle: text('sunriseTitle', f.sunriseTitle),
      sunriseBody: text('sunriseBody', f.sunriseBody),
      preTitle: text('preTitle', f.preTitle),
      preSunriseTitle: text('preSunriseTitle', f.preSunriseTitle),
      preBodies: bodies.isEmpty
          ? f.preBodies
          : {
              for (final e in bodies.entries)
                if (int.tryParse(e.key) != null && e.value is String) int.parse(e.key): e.value as String,
            },
      refreshTitle: text('refreshTitle', f.refreshTitle),
      refreshBody: text('refreshBody', f.refreshBody),
    );
  }

  // Serializes the texts for the local cache.
  Map<String, dynamic> toJson() => {
        'alarmTitle': alarmTitle,
        'alarmBody': alarmBody,
        'snoozeLabel': snoozeLabel,
        'stopLabel': stopLabel,
        'bedtimeTitle': bedtimeTitle,
        'bedtimeBody': bedtimeBody,
        'enableAlarmLabel': enableAlarmLabel,
        'prayerTitle': prayerTitle,
        'prayerNames': {for (final e in prayerNames.entries) e.key.name: e.value},
        'sunriseTitle': sunriseTitle,
        'sunriseBody': sunriseBody,
        'preTitle': preTitle,
        'preSunriseTitle': preSunriseTitle,
        'preBodies': {for (final e in preBodies.entries) '${e.key}': e.value},
        'refreshTitle': refreshTitle,
        'refreshBody': refreshBody,
      };

  // Builds Arabic fallback texts used before the app has saved translated ones.
  factory FajrNotificationTextsModel.fallback() => const FajrNotificationTextsModel(
        alarmTitle: 'حان وقت الفجر',
        alarmBody: 'الصلاة خير من النوم',
        snoozeLabel: 'غفوة ٥ دقائق',
        stopLabel: 'استيقظت',
        bedtimeTitle: 'مِشكاة',
        bedtimeBody: 'نام بدري عشان تلحق الفجر 🌙',
        enableAlarmLabel: 'اضبط منبّه الفجر',
        prayerTitle: 'حان الآن موعد صلاة {}',
        prayerNames: {
          PrayerMoment.fajr: 'الفجر',
          PrayerMoment.dhuhr: 'الظهر',
          PrayerMoment.asr: 'العصر',
          PrayerMoment.maghrib: 'المغرب',
          PrayerMoment.isha: 'العشاء',
        },
        sunriseTitle: 'حان وقت الشروق',
        sunriseBody: 'انتهى وقت صلاة الفجر',
        preTitle: 'اقترب موعد صلاة {}',
        preSunriseTitle: 'اقترب الشروق، أدرك صلاة الفجر',
        preBodies: {5: 'بعد ٥ دقائق', 10: 'بعد ١٠ دقائق', 15: 'بعد ١٥ دقيقة'},
        refreshTitle: 'مِشكاة',
        refreshBody: 'افتح مِشكاة لتحديث المواعيد',
      );
}
