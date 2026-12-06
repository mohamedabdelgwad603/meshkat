import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/api/end_points.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/services/audio/audio_player_service.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/quran_radio/data/datasources/quran_radio_data_source.dart';
import 'package:mishkat/features/quran_radio/data/models/quran_radio_station_model.dart';
import 'package:mishkat/features/quran_radio/data/requests_params/play_radio_params.dart';
import 'package:mishkat/features/quran_radio/domain/repo/quran_radio_repo.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_cubit.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_state.dart';

// Shared player whose events the tests push by hand.
class _FakeAudio implements AudioPlayerService {
  final status = StreamController<PlaybackStatus>.broadcast();
  final errors = StreamController<void>.broadcast();
  final owners = StreamController<AudioOwner>.broadcast();
  AudioOwner current = AudioOwner.player;
  List<AudioTrack> tracks = const [];
  bool played = false;
  bool stopped = false;

  // Emits the pushed playback states.
  @override
  Stream<PlaybackStatus> get statusStream => status.stream;

  // Emits the pushed playback errors.
  @override
  Stream<void> get errorStream => errors.stream;

  // Emits the pushed owner changes.
  @override
  Stream<AudioOwner> get ownerStream => owners.stream;

  // Returns the current owner.
  @override
  AudioOwner get owner => current;

  // Records the new owner and announces it.
  @override
  void claim(AudioOwner owner) {
    if (current == owner) return;
    current = owner;
    owners.add(owner);
  }

  // Records the playlist.
  @override
  Future<void> setPlaylist(List<AudioTrack> tracks,
      {int initialIndex = 0, Duration initialPosition = Duration.zero}) async {
    this.tracks = tracks;
  }

  // Records that playback started.
  @override
  void play() => played = true;

  // Records that playback stopped.
  @override
  Future<void> stop() async => stopped = true;

  // Not used by these tests.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Repository that plays through the real data source, or fails when asked to.
class _Repo implements QuranRadioRepo {
  final QuranRadioDataSource source;
  bool fail = false;

  // Creates the repository over the given data source.
  _Repo(this.source);

  // Starts the stream, or returns a failure.
  @override
  Future<Either<Failure, void>> play(PlayRadioParams params) async {
    if (fail) return const Left(ServerFailure(TextManager.errorUnknown));
    await source.play(params);
    return const Right(null);
  }

  // Stops the stream.
  @override
  Future<Either<Failure, void>> stop() async {
    await source.stop();
    return const Right(null);
  }
}

// Checks how the live radio starts, stops and reacts to the shared player.
void main() {
  late _FakeAudio audio;
  late _Repo repo;
  late QuranRadioCubit cubit;

  setUp(() {
    audio = _FakeAudio();
    repo = _Repo(QuranRadioDataSourceImp(audio));
    cubit = QuranRadioCubit(repo, audio);
  });

  tearDown(() => cubit.close());

  test('the station streams over HTTPS from the official website\'s source', () {
    expect(QuranRadioStationModel.cairo.streamUrl, EndPoints.quranRadioCairoStream);
    expect(QuranRadioStationModel.cairo.streamUrl, startsWith('https://'));
    expect(QuranRadioStationModel.cairo.website, 'https://misrquran.gov.eg');
  });

  test('playing takes the shared player and loads the live stream with its lock-screen texts', () async {
    await cubit.play(title: 'Radio', artist: 'Live');
    expect(audio.owner, AudioOwner.radio);
    expect(audio.played, isTrue);
    expect(audio.tracks.single.source, EndPoints.quranRadioCairoStream);
    expect(audio.tracks.single.title, 'Radio');
    expect(cubit.state, const QuranRadioSuccess(isPlaying: true, isBuffering: true));
    audio.status.add(const PlaybackStatus(isPlaying: true, isBuffering: false, isCompleted: false));
    await pumpEventQueue();
    expect(cubit.state, const QuranRadioSuccess(isPlaying: true, isBuffering: false));
  });

  test('toggling while on stops the stream and turns the radio off', () async {
    await cubit.play(title: 'Radio', artist: 'Live');
    await cubit.toggle(title: 'Radio', artist: 'Live');
    expect(audio.stopped, isTrue);
    expect(cubit.state, const QuranRadioInitial());
    expect(cubit.isOn, isFalse);
  });

  test('a stream that cannot be reached or drops shows the unavailable message', () async {
    repo.fail = true;
    await cubit.play(title: 'Radio', artist: 'Live');
    expect(cubit.state, const QuranRadioError(TextManager.radioUnavailable));
    repo.fail = false;
    await cubit.play(title: 'Radio', artist: 'Live');
    audio.errors.add(null);
    await pumpEventQueue();
    expect(cubit.state, const QuranRadioError(TextManager.radioUnavailable));
  });

  test('another feature taking the player turns the radio off', () async {
    await cubit.play(title: 'Radio', artist: 'Live');
    audio.claim(AudioOwner.classics);
    await pumpEventQueue();
    expect(cubit.state, const QuranRadioInitial());
  });
}
