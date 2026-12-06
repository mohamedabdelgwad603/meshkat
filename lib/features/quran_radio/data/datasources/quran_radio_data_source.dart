import 'package:mishkat/core/services/audio/audio_player_service.dart';
import 'package:mishkat/features/quran_radio/data/requests_params/play_radio_params.dart';

// Plays and stops a live station on the shared player.
abstract class QuranRadioDataSource {
  // Takes the shared player and starts the station's live stream.
  Future<void> play(PlayRadioParams params);

  // Stops the live stream.
  Future<void> stop();
}

// Implementation of QuranRadioDataSource over the shared audio player.
class QuranRadioDataSourceImp implements QuranRadioDataSource {
  final AudioPlayerService _audio;

  // Creates the data source with the shared player.
  QuranRadioDataSourceImp(this._audio);

  // Takes the shared player, loads the stream at its live edge and starts it.
  @override
  Future<void> play(PlayRadioParams params) async {
    _audio.claim(AudioOwner.radio);
    await _audio.setPlaylist([
      AudioTrack(
        id: params.station.id,
        source: params.station.streamUrl,
        isLocalFile: false,
        title: params.title,
        album: params.title,
        artist: params.artist,
      ),
    ]);
    _audio.play();
  }

  // Stops the stream so the next start joins the broadcast live, not where it was paused.
  @override
  Future<void> stop() => _audio.stop();
}
