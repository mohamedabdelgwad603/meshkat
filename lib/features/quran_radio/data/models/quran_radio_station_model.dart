import 'package:mishkat/core/api/end_points.dart';

// A live radio station: its stream address and its official website.
class QuranRadioStationModel {
  final String id;
  final String streamUrl;
  final String website;

  // Creates the station.
  const QuranRadioStationModel({required this.id, required this.streamUrl, required this.website});

  // The Holy Quran Radio from Cairo, streamed from its official website's source.
  static const QuranRadioStationModel cairo = QuranRadioStationModel(
    id: 'quran_radio_cairo',
    streamUrl: EndPoints.quranRadioCairoStream,
    website: EndPoints.quranRadioCairoWebsite,
  );

  // Parses a station from a map.
  factory QuranRadioStationModel.fromJson(Map<String, dynamic> json) => QuranRadioStationModel(
        id: json['id'] as String,
        streamUrl: json['streamUrl'] as String,
        website: json['website'] as String? ?? '',
      );

  // Builds a placeholder station for Skeletonizer loading states.
  factory QuranRadioStationModel.dummy() => cairo;
}
