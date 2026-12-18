import 'package:mishkat/features/reader/data/models/mushaf_word_model.dart';

// Kinds of line a page of a reading's mushaf is made of.
enum RiwayaLineType { text, surahHeader, basmala }

// One printed line of a reading's mushaf page.
class RiwayaLineModel {
  final RiwayaLineType type;
  final int? surahNumber;
  final String text;
  final List<MushafWordModel> words;

  // Creates the line.
  const RiwayaLineModel({required this.type, this.surahNumber, this.text = '', this.words = const []});

  // Parses the line from the bundled page layout JSON.
  factory RiwayaLineModel.fromJson(Map<String, dynamic> json) {
    switch (json['type'] as String) {
      case 'surah':
        return RiwayaLineModel(type: RiwayaLineType.surahHeader, surahNumber: json['surah'] as int);
      case 'basmala':
        return RiwayaLineModel(type: RiwayaLineType.basmala, text: json['t'] as String);
      default:
        return RiwayaLineModel(
          type: RiwayaLineType.text,
          words: (json['words'] as List<dynamic>)
              .map((e) => MushafWordModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
    }
  }

  // Builds a placeholder text line for Skeletonizer loading states.
  factory RiwayaLineModel.dummy() =>
      RiwayaLineModel(type: RiwayaLineType.text, words: List.generate(7, (_) => MushafWordModel.dummy()));
}
