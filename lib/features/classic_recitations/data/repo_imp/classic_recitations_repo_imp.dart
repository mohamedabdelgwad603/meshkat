import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/core/services/audio/audio_player_service.dart';
import 'package:mishkat/features/classic_recitations/data/datasources/classic_recitations_local_data_source.dart';
import 'package:mishkat/features/classic_recitations/data/datasources/classic_downloads_data_source.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_downloads_usage_model.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/data/requests_params/classic_download_params.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_reciter_model.dart';
import 'package:mishkat/features/classic_recitations/data/requests_params/play_classic_params.dart';
import 'package:mishkat/features/classic_recitations/domain/repo/classic_recitations_repo.dart';

// Implementation of ClassicRecitationsRepo over the bundled file, the saved downloads and the shared audio player.
class ClassicRecitationsRepoImp implements ClassicRecitationsRepo {
  final ClassicRecitationsLocalDataSource _local;
  final ClassicDownloadsDataSource _downloads;
  final AudioPlayerService _audio;

  // Creates the repository with its data sources and the shared player.
  ClassicRecitationsRepoImp(this._local, this._downloads, this._audio);

  // Returns the reciters with their recordings.
  @override
  Future<Either<Failure, List<ClassicReciterModel>>> getReciters() => safeExecute(request: _local.getReciters);

  // Takes the shared player and starts the chosen recording with the rest of its list queued, saved ones from the device.
  @override
  Future<Either<Failure, void>> play(PlayClassicParams params) => safeExecute(request: () async {
        final files = await Future.wait(params.playlist.map(_downloads.localFile));
        _audio.claim(AudioOwner.classics);
        await _audio.setPlaylist(
          [
            for (final (i, t) in params.playlist.indexed)
              AudioTrack(
                id: t.id,
                source: files[i] ?? t.url,
                isLocalFile: files[i] != null,
                title: t.title(params.isArabic),
                album: params.album,
                artist: params.artist,
              ),
          ],
          initialIndex: params.index,
        );
        _audio.play();
      });

  // Returns the ids of the given recordings that are saved on the device.
  @override
  Future<Either<Failure, Set<String>>> getDownloadedIds(List<ClassicTrackModel> tracks) =>
      safeExecute(request: () => _downloads.downloadedIds(tracks));

  // Saves a recording on the device and reports progress from 0 to 1.
  @override
  Future<Either<Failure, void>> download(ClassicDownloadParams params, {required void Function(double) onProgress}) =>
      safeExecute(request: () => _downloads.download(params, onProgress: onProgress));

  // Removes a saved recording.
  @override
  Future<Either<Failure, void>> deleteDownload(ClassicDownloadParams params) =>
      safeExecute(request: () => _downloads.delete(params));

  // Returns how many recordings are saved and the space they take.
  @override
  Future<Either<Failure, ClassicDownloadsUsageModel>> getDownloadsUsage() => safeExecute(request: _downloads.usage);

  // Removes every saved recording.
  @override
  Future<Either<Failure, void>> deleteAllDownloads() => safeExecute(request: _downloads.deleteAll);
}
