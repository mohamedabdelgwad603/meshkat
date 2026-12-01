import 'package:equatable/equatable.dart';

// The translation of one ayah's meaning as QuranEnc.com gives it, with its footnotes, unchanged.
class AyahTranslationModel extends Equatable {
  final int surah;
  final int ayah;
  final String text;
  final String footnotes;

  // Creates the translation.
  const AyahTranslationModel({required this.surah, required this.ayah, required this.text, required this.footnotes});

  // Parses a translation from the QuranEnc API or from the local cache.
  factory AyahTranslationModel.fromJson(Map<String, dynamic> json) => AyahTranslationModel(
        surah: int.parse('${json['sura']}'),
        ayah: int.parse('${json['aya']}'),
        text: json['translation'] as String? ?? '',
        footnotes: json['footnotes'] as String? ?? '',
      );

  // Serializes the translation for the local cache, without the Arabic text the API also sends.
  Map<String, dynamic> toJson() => {'sura': surah, 'aya': ayah, 'translation': text, 'footnotes': footnotes};

  // Builds a placeholder translation for Skeletonizer loading states.
  factory AyahTranslationModel.dummy() => const AyahTranslationModel(
        surah: 1,
        ayah: 1,
        text: 'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
        footnotes: '',
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [surah, ayah, text, footnotes];
}
