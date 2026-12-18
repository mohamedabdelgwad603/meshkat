import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/services/audio/audio_player_service.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/data/requests_params/classic_download_params.dart';
import 'package:mishkat/core/api/download_cancel_token.dart';
import 'package:mishkat/features/classic_recitations/data/requests_params/play_classic_params.dart';
import 'package:mishkat/features/classic_recitations/domain/repo/classic_recitations_repo.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';

// Drives the timeless recitations: choosing a reciter and kind, and playing recordings on the shared player.
class ClassicRecitationsCubit extends Cubit<ClassicRecitationsState> {
  final ClassicRecitationsRepo _repo;
  final AudioPlayerService _audio;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  final Map<String, DownloadCancelToken> _cancelTokens = {};
  final Map<String, Future<Object?>> _running = {};
  List<ClassicTrackModel> _playlist = const [];

  // Creates the cubit and follows the shared player while it plays these recordings.
  ClassicRecitationsCubit(this._repo, this._audio) : super(const ClassicRecitationsInitial()) {
    _subscriptions
      ..add(_audio.statusStream.listen((s) {
        if (_audio.owner != AudioOwner.classics) return;
        _update((d) => d.copyWith(isPlaying: s.isPlaying, isBuffering: s.isBuffering));
      }))
      ..add(_audio.currentIndexStream.listen((i) {
        if (_audio.owner != AudioOwner.classics || i == null || i >= _playlist.length) return;
        _update((d) => d.copyWith(current: _playlist[i]));
      }))
      ..add(_audio.ownerStream.listen((owner) {
        if (owner == AudioOwner.classics) return;
        _update((d) => d.copyWith(isPlaying: false, isBuffering: false, clearCurrent: true));
      }));
  }

  // Returns the cubit provided above the given context.
  static ClassicRecitationsCubit get(BuildContext context) => BlocProvider.of(context);

  // Emits the position inside the playing recording.
  Stream<Duration> get positionStream => _audio.positionStream;

  // Emits the length of the playing recording once known.
  Stream<Duration?> get durationStream => _audio.durationStream;

  // Opens the page on the given section, loading the reciters first when they are not ready yet.
  Future<void> open({ClassicTrackKind? kind}) async {
    final current = state;
    if (current is ClassicRecitationsSuccess) {
      if (kind != null) selectKind(kind);
      await refreshDownloads();
      return;
    }
    if (current is ClassicRecitationsLoading) return;
    await load(kind: kind);
  }

  // Loads the reciters and opens on the given section's first reciter, or on the first reciter's recitations.
  Future<void> load({ClassicTrackKind? kind}) async {
    if (isClosed) return;
    emit(const ClassicRecitationsLoading());
    final result = await _repo.getReciters();
    if (isClosed) return;
    result.fold(
      (failure) => emit(ClassicRecitationsError(failure.message)),
      (reciters) {
        final wanted = kind == null ? -1 : reciters.indexWhere((r) => r.kinds.contains(kind));
        emit(ClassicRecitationsSuccess(
          reciters: reciters,
          reciterIndex: wanted < 0 ? 0 : wanted,
          kind: wanted < 0 ? reciters.first.kinds.first : kind!,
        ));
      },
    );
    await refreshDownloads();
  }

  // Reads which recordings are saved on the device, for example after they were cleared from the settings.
  Future<void> refreshDownloads() async {
    final current = state;
    if (current is! ClassicRecitationsSuccess) return;
    final result = await _repo.getDownloadedIds(current.allTracks);
    if (isClosed) return;
    result.fold((_) {}, (ids) => _update((d) => d.copyWith(downloaded: ids)));
  }

  // Saves a recording on the device, showing its progress, after any cancelled download of it has cleaned up.
  Future<void> download(ClassicTrackModel track) async {
    final current = state;
    if (current is! ClassicRecitationsSuccess) return;
    if (current.downloaded.contains(track.id) || current.progress.containsKey(track.id)) return;
    final token = DownloadCancelToken();
    _cancelTokens[track.id] = token;
    _setProgress(track.id, 0);
    final previous = _running[track.id];
    if (previous != null) await previous;
    if (token.isCancelled) return;
    var shown = 0.0;
    final running = _repo.download(ClassicDownloadParams(track, cancelToken: token), onProgress: (p) {
      if (token.isCancelled || (p - shown < 0.01 && p < 1)) return;
      shown = p;
      _setProgress(track.id, p);
    });
    _running[track.id] = running;
    final result = await running;
    if (_running[track.id] == running) _running.remove(track.id);
    if (_cancelTokens[track.id] == token) _cancelTokens.remove(track.id);
    if (isClosed || token.isCancelled) return;
    result.fold(
      (failure) => _update((d) => d.copyWith(progress: _without(d.progress, track.id), downloadError: failure.message)),
      (_) => _update((d) => d.copyWith(
            progress: _without(d.progress, track.id),
            downloaded: {...d.downloaded, track.id},
          )),
    );
  }

  // Stops a running download of a recording and brings back its download arrow.
  void cancelDownload(ClassicTrackModel track) {
    _cancelTokens.remove(track.id)?.cancel();
    _update((d) => d.copyWith(progress: _without(d.progress, track.id)));
  }

  // Removes a saved recording from the device.
  Future<void> deleteDownload(ClassicTrackModel track) async {
    final result = await _repo.deleteDownload(ClassicDownloadParams(track));
    if (isClosed) return;
    result.fold(
      (failure) => _update((d) => d.copyWith(downloadError: failure.message)),
      (_) => _update((d) => d.copyWith(downloaded: {...d.downloaded}..remove(track.id))),
    );
  }

  // Forgets the last download failure once it was shown.
  void clearDownloadError() => _update((d) => d.copyWith(clearDownloadError: true));

  // Shows the progress of one download.
  void _setProgress(String id, double value) => _update((d) => d.copyWith(progress: {...d.progress, id: value}));

  // Returns the progress map without one download.
  static Map<String, double> _without(Map<String, double> progress, String id) => {...progress}..remove(id);

  // Shows another reciter of the open section.
  void selectReciter(int index) => _update((d) => d.copyWith(reciterIndex: index));

  // Opens another section, keeping the chosen reciter when he has recordings of that kind.
  void selectKind(ClassicTrackKind kind) => _update((d) {
        final keep = d.reciter.kinds.contains(kind);
        final index = keep ? d.reciterIndex : d.reciters.indexWhere((r) => r.kinds.contains(kind));
        return d.copyWith(kind: kind, reciterIndex: index < 0 ? d.reciterIndex : index);
      });

  // Plays a recording of the shown list, or pauses and resumes it when it is already the playing one.
  Future<void> playAt(int index, {required String album, required String artist, required bool isArabic}) async {
    final current = state;
    if (current is! ClassicRecitationsSuccess) return;
    final track = current.tracks[index];
    if (current.current == track && _audio.owner == AudioOwner.classics) return togglePlay();
    _playlist = current.tracks;
    _update((d) => d.copyWith(current: track, currentReciterId: d.reciter.id, isBuffering: true));
    final result = await _repo.play(
      PlayClassicParams(playlist: _playlist, index: index, album: album, artist: artist, isArabic: isArabic),
    );
    if (isClosed) return;
    result.fold((failure) => emit(ClassicRecitationsError(failure.message)), (_) {});
  }

  // Pauses or resumes the playing recording.
  Future<void> togglePlay() async {
    final current = state;
    if (current is! ClassicRecitationsSuccess || current.current == null) return;
    current.isPlaying ? await _audio.pause() : _audio.play();
  }

  // Moves to the next or previous recording of the playing list.
  Future<void> skip(int delta) async {
    final current = state;
    if (current is! ClassicRecitationsSuccess || current.current == null) return;
    final index = _playlist.indexOf(current.current!) + delta;
    if (index < 0 || index >= _playlist.length) return;
    await _audio.seek(Duration.zero, index: index);
  }

  // Jumps to a position inside the playing recording.
  Future<void> seek(Duration position) => _audio.seek(position);

  // Applies a change to the success state.
  void _update(ClassicRecitationsSuccess Function(ClassicRecitationsSuccess d) change) {
    final current = state;
    if (isClosed || current is! ClassicRecitationsSuccess) return;
    emit(change(current));
  }

  // Stops following the player; playback itself continues in the background.
  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
