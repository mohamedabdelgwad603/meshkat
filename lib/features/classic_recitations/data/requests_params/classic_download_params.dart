import 'package:mishkat/core/api/download_cancel_token.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';

// Which recording to save on the device for listening without internet, and the token that can stop it.
class ClassicDownloadParams {
  final ClassicTrackModel track;
  final DownloadCancelToken? cancelToken;

  // Creates the params.
  const ClassicDownloadParams(this.track, {this.cancelToken});

  // Serializes the params.
  Map<String, dynamic> toJson() => {'track': track.id, 'url': track.url};
}
