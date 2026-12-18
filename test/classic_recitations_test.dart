import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/services/audio/audio_player_service.dart';
import 'package:mishkat/core/api/api_consumer.dart';
import 'package:mishkat/core/api/download_cancel_token.dart';
import 'package:mishkat/features/classic_recitations/data/datasources/classic_downloads_data_source.dart';
import 'package:mishkat/features/classic_recitations/data/datasources/classic_recitations_local_data_source.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_reciter_model.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/data/repo_imp/classic_recitations_repo_imp.dart';
import 'package:mishkat/features/classic_recitations/data/requests_params/classic_download_params.dart';
import 'package:mishkat/features/classic_recitations/data/requests_params/play_classic_params.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';

// Writes a small file in place of a real download, or fails when asked to.
class _FakeApi implements ApiConsumer {
  bool fail = false;

  // Writes the bytes and reports progress, or throws after leaving a partial file; with a token it waits until cancelled.
  @override
  Future<void> download(
    String url,
    String savePath, {
    void Function(double progress)? onProgress,
    DownloadCancelToken? cancelToken,
  }) async {
    File(savePath).writeAsBytesSync(List.filled(fail ? 10 : 2048, 7));
    if (fail) throw const SocketException('offline');
    if (cancelToken != null) {
      onProgress?.call(0.3);
      while (!cancelToken.isCancelled) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      throw const SocketException('cancelled');
    }
    onProgress?.call(0.5);
    onProgress?.call(1);
  }

  // No other request is expected.
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

// Records what the repository asks of the shared player.
class _FakeAudio implements AudioPlayerService {
  AudioOwner? claimed;
  List<AudioTrack> tracks = const [];
  int? startIndex;
  bool played = false;

  // Records the owner.
  @override
  void claim(AudioOwner owner) => claimed = owner;

  // Records the playlist and the starting index.
  @override
  Future<void> setPlaylist(List<AudioTrack> tracks,
      {int initialIndex = 0, Duration initialPosition = Duration.zero}) async {
    this.tracks = tracks;
    startIndex = initialIndex;
  }

  // Records that playback started.
  @override
  void play() => played = true;

  // Not used by these tests.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Checks the bundled timeless recitations and how a recording starts.
void main() {
  late List<ClassicReciterModel> reciters;

  setUpAll(() async {
    reciters = await ClassicRecitationsLocalDataSourceImp(loadAsset: (p) => File(p).readAsString()).getReciters();
  });

  test('Sheikh Mohamed Refaat has his 31 surahs from mp3quran.net', () {
    final refaat = reciters.firstWhere((r) => r.id == 'refaat');
    expect(refaat.tracks.length, 31);
    expect(refaat.kinds, [ClassicTrackKind.recitation]);
    for (final t in refaat.tracks) {
      expect(t.surahs.single, inInclusiveRange(1, 114));
      expect(
          t.url, 'https://cdn.mp3quran.net/audio/muhammad-refaat/r1/${t.surahs.single.toString().padLeft(3, '0')}.mp3');
    }
  });

  test('Sheikh Mohamed Omran has recitations linked to surahs, ibtihalat and adhans', () {
    final omran = reciters.firstWhere((r) => r.id == 'omran');
    expect(omran.kinds, [ClassicTrackKind.recitation, ClassicTrackKind.ibtihal, ClassicTrackKind.adhan]);
    expect(omran.tracksOf(ClassicTrackKind.recitation).length, 136);
    expect(omran.tracksOf(ClassicTrackKind.ibtihal).length, 31);
    expect(omran.tracksOf(ClassicTrackKind.adhan).length, 4);
    for (final t in omran.tracksOf(ClassicTrackKind.recitation)) {
      expect(t.surahs, isNotEmpty, reason: t.titleAr);
      expect(t.titleEn, isNotEmpty, reason: t.titleAr);
    }
  });

  test('every recording has a unique id, a secure address and a named source', () {
    final all = [for (final r in reciters) ...r.tracks];
    expect({for (final t in all) t.id}.length, all.length);
    expect(all.every((t) => t.url.startsWith('https://')), isTrue);
    expect(all.every((t) => t.source.isNotEmpty), isTrue);
    final raw = jsonDecode(File('assets/recitations/classics.json').readAsStringSync()) as Map<String, dynamic>;
    expect((raw['reciters'] as List).length, 18);
  });

  test('every recitation names its surahs in mushaf order of the first one, with an English title', () {
    for (final r in reciters) {
      final list = r.tracksOf(ClassicTrackKind.recitation);
      for (final t in list) {
        expect(t.surahs, isNotEmpty, reason: t.titleAr);
        expect(t.surahs.every((s) => s >= 1 && s <= 114), isTrue, reason: t.titleAr);
        expect(t.titleEn, isNotEmpty, reason: t.titleAr);
      }
      final firsts = [for (final t in list) t.surahs.first];
      expect(firsts, [...firsts]..sort(), reason: r.id);
    }
  });

  test('the Egyptian Radio recitations credit the Jami al-Turath library', () {
    for (final id in ['bahtimi', 'shuaisha', 'fashni', 'shashai', 'zaher']) {
      final reciter = reciters.firstWhere((r) => r.id == id);
      expect(reciter.sourcesOf(ClassicTrackKind.recitation), ['archive.org · جامع التراث'], reason: id);
    }
    expect(reciters.firstWhere((r) => r.id == 'sayyad').sourcesOf(ClassicTrackKind.recitation), ['mp3quran.net']);
  });

  test('the ibtihalat section gathers the great munshids, not only Sheikh Mohamed Omran', () {
    final state = ClassicRecitationsSuccess(reciters: reciters, reciterIndex: 0, kind: ClassicTrackKind.ibtihal);
    expect(state.sections, ClassicTrackKind.values);
    final munshids = [for (final i in state.artistIndexes) reciters[i].id];
    expect(munshids, containsAll(['omran', 'naqshbandi', 'tobar', 'fashni', 'bahtimi']));
    for (final i in state.artistIndexes) {
      final list = reciters[i].tracksOf(ClassicTrackKind.ibtihal);
      expect(list, isNotEmpty);
      expect(list.every((t) => t.titleAr.isNotEmpty && t.surahs.isEmpty), isTrue, reason: reciters[i].id);
      expect({for (final t in list) t.titleAr}.length, list.length, reason: '${reciters[i].id} has repeated titles');
    }
  });

  test('playing takes the shared player and starts at the chosen recording with the rest queued', () async {
    final audio = _FakeAudio();
    final temp = Directory.systemTemp.createTempSync('classics_play');
    final downloads = ClassicDownloadsDataSourceImp(_FakeApi(), baseDir: () async => temp);
    final repo = ClassicRecitationsRepoImp(
      ClassicRecitationsLocalDataSourceImp(loadAsset: (p) => File(p).readAsString()),
      downloads,
      audio,
    );
    final list = reciters.firstWhere((r) => r.id == 'omran').tracksOf(ClassicTrackKind.ibtihal);
    await downloads.download(ClassicDownloadParams(list[3]), onProgress: (_) {});
    await repo.play(
        PlayClassicParams(playlist: list, index: 3, album: 'تلاوات خالدة', artist: 'الشيخ محمد عمران', isArabic: true));
    expect(audio.claimed, AudioOwner.classics);
    expect(audio.tracks.length, list.length);
    expect(audio.startIndex, 3);
    expect(audio.tracks[3].title, list[3].titleAr);
    expect(audio.played, isTrue);
    expect(audio.tracks[3].isLocalFile, isTrue, reason: 'a downloaded recording plays from the device');
    expect(File(audio.tracks[3].source).existsSync(), isTrue);
    expect(audio.tracks[2].isLocalFile, isFalse);
    expect(audio.tracks[2].source, list[2].url);
    temp.deleteSync(recursive: true);
  });

  test('recordings download to the device, count toward the used space and can be removed', () async {
    final temp = Directory.systemTemp.createTempSync('classics_dl');
    final api = _FakeApi();
    final downloads = ClassicDownloadsDataSourceImp(api, baseDir: () async => temp);
    final all = [for (final r in reciters) ...r.tracks];
    final a = all.firstWhere((t) => t.kind == ClassicTrackKind.ibtihal);
    final b = all.firstWhere((t) => t.kind == ClassicTrackKind.contemporary);
    final progress = <double>[];
    await downloads.download(ClassicDownloadParams(a), onProgress: progress.add);
    await downloads.download(ClassicDownloadParams(b), onProgress: (_) {});
    expect(progress.last, 1);
    expect(await downloads.downloadedIds(all), {a.id, b.id});
    expect((await downloads.usage()).count, 2);
    expect((await downloads.usage()).bytes, 4096);

    api.fail = true;
    final c = all.firstWhere((t) => t.kind == ClassicTrackKind.adhan);
    await expectLater(downloads.download(ClassicDownloadParams(c), onProgress: (_) {}), throwsA(isA<SocketException>()));
    expect(await downloads.localFile(c), isNull, reason: 'a failed download leaves nothing playable');
    expect((await downloads.usage()).count, 2, reason: 'no partial file is left behind');

    await downloads.delete(ClassicDownloadParams(a));
    expect(await downloads.downloadedIds(all), {b.id});
    await downloads.deleteAll();
    expect(await downloads.downloadedIds(all), isEmpty);
    expect((await downloads.usage()).count, 0);
    temp.deleteSync(recursive: true);
  });

  test('a cancelled download stops and leaves nothing on the device', () async {
    final temp = Directory.systemTemp.createTempSync('classics_cancel');
    final downloads = ClassicDownloadsDataSourceImp(_FakeApi(), baseDir: () async => temp);
    final all = [for (final r in reciters) ...r.tracks];
    final token = DownloadCancelToken();
    final started = Completer<void>();
    final running = downloads.download(
      ClassicDownloadParams(all.first, cancelToken: token),
      onProgress: (_) => started.isCompleted ? null : started.complete(),
    );
    await started.future;
    token.cancel();
    await expectLater(running, throwsA(anything));
    expect(token.isCancelled, isTrue);
    expect(await downloads.localFile(all.first), isNull);
    expect((await downloads.usage()).count, 0);
    expect(temp.listSync(recursive: true).whereType<File>(), isEmpty, reason: 'the partial file is removed');
    temp.deleteSync(recursive: true);
  });

  test('every recording gets its own file name', () async {
    final temp = Directory.systemTemp.createTempSync('classics_names');
    final downloads = ClassicDownloadsDataSourceImp(_FakeApi(), baseDir: () async => temp);
    final all = [for (final r in reciters) ...r.tracks];
    final paths = <String>{};
    for (final t in all) {
      await downloads.download(ClassicDownloadParams(t), onProgress: (_) {});
    }
    for (final t in all) {
      paths.add((await downloads.localFile(t))!);
    }
    expect(paths.length, all.length);
    temp.deleteSync(recursive: true);
  });

  test('the contemporary section holds today\'s reciters, one surah per recording in mushaf order', () {
    final ids = [
      for (final r in reciters)
        if (r.kinds.contains(ClassicTrackKind.contemporary)) r.id,
    ];
    expect(ids, [
      'hazza',
      'ebada',
      'islam_sobhi',
      'raad_kurdi',
      'yasser_dosari',
      'mansour_salimi',
      'bandar_balilah',
      'abdulrahman_oosi'
    ]);
    for (final id in ids) {
      final r = reciters.firstWhere((r) => r.id == id);
      expect(r.kinds, [ClassicTrackKind.contemporary], reason: id);
      final surahs = [for (final t in r.tracks) t.surahs.single];
      expect(surahs, [...surahs]..sort(), reason: id);
      expect(surahs.toSet().length, surahs.length, reason: id);
    }
    final ebada = reciters.firstWhere((r) => r.id == 'ebada');
    expect(ebada.tracks.length, 114);
    expect(ebada.sourcesOf(ClassicTrackKind.contemporary), ['archive.org']);
    expect(reciters.firstWhere((r) => r.id == 'hazza').sourcesOf(ClassicTrackKind.contemporary), ['mp3quran.net']);
  });
}
