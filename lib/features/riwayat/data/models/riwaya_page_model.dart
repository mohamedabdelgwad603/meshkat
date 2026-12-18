import 'package:mishkat/features/reader/data/models/mushaf_word_model.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_line_model.dart';

// One page of a reading's mushaf with its lines as printed by the King Fahd Complex.
class RiwayaPageModel {
  final int number;
  final int juz;
  final List<RiwayaLineModel> lines;

  // Creates the page.
  const RiwayaPageModel({required this.number, required this.juz, required this.lines});

  // Parses the page from the bundled page layout JSON.
  factory RiwayaPageModel.fromJson(Map<String, dynamic> json, int number) => RiwayaPageModel(
        number: number,
        juz: json['juz'] as int,
        lines: (json['lines'] as List<dynamic>)
            .map((e) => RiwayaLineModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  // Builds a placeholder fifteen-line page for Skeletonizer loading states.
  factory RiwayaPageModel.dummy() =>
      RiwayaPageModel(number: 1, juz: 1, lines: List.generate(15, (_) => RiwayaLineModel.dummy()));

  // Returns the first word printed on the page.
  MushafWordModel get firstWord => lines.expand((l) => l.words).first;

  // Tells whether this is one of the two decorated opening pages with fewer, centered lines.
  bool get isOpening => number <= 2;
}
