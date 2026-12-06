import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_downloads_usage_model.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_reciter_model.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/data/requests_params/classic_download_params.dart';
import 'package:mishkat/features/classic_recitations/data/requests_params/play_classic_params.dart';

// Contract for the timeless recitations, their playback and their downloads.
abstract class ClassicRecitationsRepo {
  // Returns the reciters with their recordings.
  Future<Either<Failure, List<ClassicReciterModel>>> getReciters();

  // Starts a recording, keeping the rest of its list queued after it, from the device when it was downloaded.
  Future<Either<Failure, void>> play(PlayClassicParams params);

  // Returns the ids of the given recordings that are saved on the device.
  Future<Either<Failure, Set<String>>> getDownloadedIds(List<ClassicTrackModel> tracks);

  // Saves a recording on the device and reports progress from 0 to 1.
  Future<Either<Failure, void>> download(ClassicDownloadParams params, {required void Function(double) onProgress});

  // Removes a saved recording.
  Future<Either<Failure, void>> deleteDownload(ClassicDownloadParams params);

  // Returns how many recordings are saved and the space they take.
  Future<Either<Failure, ClassicDownloadsUsageModel>> getDownloadsUsage();

  // Removes every saved recording.
  Future<Either<Failure, void>> deleteAllDownloads();
}
