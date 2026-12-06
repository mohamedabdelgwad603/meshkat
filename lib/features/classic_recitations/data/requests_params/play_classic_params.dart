import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';

// Which recording to start, inside which list of recordings, with the texts shown on the lock screen.
class PlayClassicParams {
  final List<ClassicTrackModel> playlist;
  final int index;
  final String album;
  final String artist;
  final bool isArabic;

  // Creates the params.
  const PlayClassicParams({
    required this.playlist,
    required this.index,
    required this.album,
    required this.artist,
    required this.isArabic,
  });

  // Serializes the params.
  Map<String, dynamic> toJson() => {'track': playlist[index].id, 'count': playlist.length, 'artist': artist};
}
