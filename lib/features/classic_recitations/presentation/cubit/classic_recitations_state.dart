import 'package:equatable/equatable.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_reciter_model.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';

// Base state of the timeless recitations screen.
abstract class ClassicRecitationsState extends Equatable {
  // Creates the base state.
  const ClassicRecitationsState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The recordings have not loaded yet.
class ClassicRecitationsInitial extends ClassicRecitationsState {
  // Creates the initial state.
  const ClassicRecitationsInitial();
}

// The recordings are loading.
class ClassicRecitationsLoading extends ClassicRecitationsState {
  // Creates the loading state.
  const ClassicRecitationsLoading();
}

// The reciters, the chosen reciter and kind, and what is playing.
class ClassicRecitationsSuccess extends ClassicRecitationsState {
  final List<ClassicReciterModel> reciters;
  final int reciterIndex;
  final ClassicTrackKind kind;
  final ClassicTrackModel? current;
  final String? currentReciterId;
  final bool isPlaying;
  final bool isBuffering;
  final Set<String> downloaded;
  final Map<String, double> progress;
  final String? downloadError;

  // Creates the success state.
  const ClassicRecitationsSuccess({
    required this.reciters,
    required this.reciterIndex,
    required this.kind,
    this.current,
    this.currentReciterId,
    this.isPlaying = false,
    this.isBuffering = false,
    this.downloaded = const {},
    this.progress = const {},
    this.downloadError,
  });

  // The chosen reciter.
  ClassicReciterModel get reciter => reciters[reciterIndex];

  // The kinds of recording any reciter has, shown as the page's sections.
  List<ClassicTrackKind> get sections => [
        for (final k in ClassicTrackKind.values)
          if (reciters.any((r) => r.kinds.contains(k))) k,
      ];

  // The positions of the reciters who have recordings of the chosen kind.
  List<int> get artistIndexes => [
        for (var i = 0; i < reciters.length; i++)
          if (reciters[i].kinds.contains(kind)) i,
      ];

  // The recordings shown in the list.
  List<ClassicTrackModel> get tracks => reciter.tracksOf(kind);

  // The reciter of the recording that is playing.
  ClassicReciterModel? get currentReciter {
    for (final r in reciters) {
      if (r.id == currentReciterId) return r;
    }
    return null;
  }

  // Every recording of every reciter.
  List<ClassicTrackModel> get allTracks => [for (final r in reciters) ...r.tracks];

  // Returns a copy with the given fields replaced; clearCurrent removes the playing recording and clearDownloadError the last download failure.
  ClassicRecitationsSuccess copyWith({
    int? reciterIndex,
    ClassicTrackKind? kind,
    ClassicTrackModel? current,
    String? currentReciterId,
    bool? isPlaying,
    bool? isBuffering,
    Set<String>? downloaded,
    Map<String, double>? progress,
    String? downloadError,
    bool clearCurrent = false,
    bool clearDownloadError = false,
  }) =>
      ClassicRecitationsSuccess(
        reciters: reciters,
        reciterIndex: reciterIndex ?? this.reciterIndex,
        kind: kind ?? this.kind,
        current: clearCurrent ? null : current ?? this.current,
        currentReciterId: clearCurrent ? null : currentReciterId ?? this.currentReciterId,
        isPlaying: isPlaying ?? this.isPlaying,
        isBuffering: isBuffering ?? this.isBuffering,
        downloaded: downloaded ?? this.downloaded,
        progress: progress ?? this.progress,
        downloadError: clearDownloadError ? null : downloadError ?? this.downloadError,
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [
        reciters,
        reciterIndex,
        kind,
        current,
        currentReciterId,
        isPlaying,
        isBuffering,
        downloaded,
        progress,
        downloadError,
      ];
}

// The recordings failed to load; message is a translation key.
class ClassicRecitationsError extends ClassicRecitationsState {
  final String message;

  // Creates the error state.
  const ClassicRecitationsError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
