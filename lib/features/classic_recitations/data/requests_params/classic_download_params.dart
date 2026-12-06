import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';

// Which recording to save on the device for listening without internet.
class ClassicDownloadParams {
  final ClassicTrackModel track;

  // Creates the params.
  const ClassicDownloadParams(this.track);

  // Serializes the params.
  Map<String, dynamic> toJson() => {'track': track.id, 'url': track.url};
}
