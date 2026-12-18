import 'package:mishkat/features/reader/data/models/mushaf_surah_model.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_page_model.dart';

// A whole mushaf in one reading: its laid-out pages and the 114 surahs with their ayah counts in that reading.
class RiwayaMushafModel {
  final Riwaya riwaya;
  final List<MushafSurahModel> surahs;
  final List<RiwayaPageModel> pages;

  // Creates the mushaf.
  const RiwayaMushafModel({required this.riwaya, required this.surahs, required this.pages});

  // Parses the mushaf from the bundled page layout JSON of the given reading.
  factory RiwayaMushafModel.fromJson(Map<String, dynamic> json, Riwaya riwaya) {
    final surahs = json['surahs'] as List<dynamic>;
    final pages = json['pages'] as List<dynamic>;
    return RiwayaMushafModel(
      riwaya: riwaya,
      surahs: [for (var i = 0; i < surahs.length; i++) MushafSurahModel.fromJson(surahs[i] as Map<String, dynamic>, i + 1)],
      pages: [for (var i = 0; i < pages.length; i++) RiwayaPageModel.fromJson(pages[i] as Map<String, dynamic>, i + 1)],
    );
  }

  // Builds a placeholder one-page mushaf for Skeletonizer loading states.
  factory RiwayaMushafModel.dummy(Riwaya riwaya) =>
      RiwayaMushafModel(riwaya: riwaya, surahs: [MushafSurahModel.dummy()], pages: [RiwayaPageModel.dummy()]);

  // Returns the surah with the given number.
  MushafSurahModel surah(int number) => surahs[(number - 1).clamp(0, surahs.length - 1).toInt()];
}
