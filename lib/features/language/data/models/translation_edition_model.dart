import 'package:equatable/equatable.dart';

// One Quran translation with the body that prepared it, its version and last update, and the site that serves it.
class TranslationEditionModel extends Equatable {
  // Site names of the two translation sources.
  static const String quranEnc = 'quranenc';
  static const String quranCom = 'qurancom';

  final String key;
  final String title;
  final String description;
  final String version;
  final DateTime lastUpdate;
  final bool rtl;
  final String source;

  // Creates the edition; source is QuranEnc.com unless said otherwise.
  const TranslationEditionModel({
    required this.key,
    required this.title,
    required this.description,
    required this.version,
    required this.lastUpdate,
    required this.rtl,
    this.source = quranEnc,
  });

  // Returns the Quran.com translation id of an edition served by Quran.com, or null.
  int? get quranComId => source == quranCom ? int.tryParse(key.split('_').last) : null;

  // Parses an edition from the bundled list or from the QuranEnc list API.
  factory TranslationEditionModel.fromJson(Map<String, dynamic> json) => TranslationEditionModel(
        key: json['key'] as String,
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        version: '${json['version'] ?? ''}',
        lastUpdate: DateTime.fromMillisecondsSinceEpoch(
          (int.tryParse('${json['lastUpdate'] ?? json['last_update'] ?? 0}') ?? 0) * 1000,
          isUtc: true,
        ),
        rtl: (json['direction'] as String?) == 'rtl',
        source: json['source'] as String? ?? quranEnc,
      );

  // Serializes the edition for the local cache.
  Map<String, dynamic> toJson() => {
        'key': key,
        'title': title,
        'description': description,
        'version': version,
        'lastUpdate': lastUpdate.millisecondsSinceEpoch ~/ 1000,
        'direction': rtl ? 'rtl' : 'ltr',
        'source': source,
      };

  // Builds a placeholder edition for Skeletonizer loading states.
  factory TranslationEditionModel.dummy() => TranslationEditionModel(
        key: 'english_saheeh',
        title: 'English Translation - Noor International Center',
        description: 'Issued by Noor International Center.',
        version: '1.0.0',
        lastUpdate: DateTime.utc(2026),
        rtl: false,
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [key, version, lastUpdate, source];
}
