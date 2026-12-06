import 'package:mishkat/features/quran_radio/data/models/quran_radio_station_model.dart';

// Which station to play, with the texts shown on the lock screen.
class PlayRadioParams {
  final QuranRadioStationModel station;
  final String title;
  final String artist;

  // Creates the params.
  const PlayRadioParams({required this.station, required this.title, required this.artist});

  // Serializes the params.
  Map<String, dynamic> toJson() => {'station': station.id, 'title': title, 'artist': artist};
}
