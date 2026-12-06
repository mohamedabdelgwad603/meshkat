import 'package:equatable/equatable.dart';

// What a recording is: a recitation by a sheikh of old, an ibtihal (supplication chant), an adhan, or a recitation by a reciter of today.
enum ClassicTrackKind { recitation, ibtihal, adhan, contemporary }

// One recording in the timeless recitations: its titles, the surahs it covers, its audio address, length and source.
class ClassicTrackModel extends Equatable {
  final String id;
  final ClassicTrackKind kind;
  final String titleAr;
  final String titleEn;
  final List<int> surahs;
  final String url;
  final int seconds;
  final String source;

  // Creates the track.
  const ClassicTrackModel({
    required this.id,
    required this.kind,
    required this.titleAr,
    required this.titleEn,
    required this.surahs,
    required this.url,
    required this.seconds,
    required this.source,
  });

  // Returns the title for the current language; ibtihalat and adhans keep their Arabic titles.
  String title(bool isArabic) => isArabic || titleEn.isEmpty ? _isolateNumbers(titleAr) : titleEn;

  // Keeps ayah ranges such as 21-24 reading left to right inside right-to-left text.
  static String _isolateNumbers(String text) =>
      text.replaceAllMapped(RegExp(r'\d+(?:-\d+)?'), (m) => '\u2066${m[0]}\u2069');

  // Parses a track from the bundled section file.
  factory ClassicTrackModel.fromJson(Map<String, dynamic> json) => ClassicTrackModel(
        id: json['id'] as String,
        kind: ClassicTrackKind.values.asNameMap()[json['kind']] ?? ClassicTrackKind.recitation,
        titleAr: json['titleAr'] as String? ?? '',
        titleEn: json['titleEn'] as String? ?? '',
        surahs: [for (final s in json['surahs'] as List<dynamic>? ?? const []) s as int],
        url: json['url'] as String,
        seconds: json['seconds'] as int? ?? 0,
        source: json['source'] as String? ?? '',
      );

  // Builds a placeholder track for Skeletonizer loading states.
  factory ClassicTrackModel.dummy() => const ClassicTrackModel(
        id: 'dummy',
        kind: ClassicTrackKind.recitation,
        titleAr: 'الفاتحة',
        titleEn: 'Al-Faatiha',
        surahs: [1],
        url: '',
        seconds: 1500,
        source: 'mp3quran.net',
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [id];
}
