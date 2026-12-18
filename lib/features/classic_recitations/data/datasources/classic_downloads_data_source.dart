import 'dart:convert';
import 'dart:io';

import 'package:mishkat/core/api/api_consumer.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_downloads_usage_model.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/data/requests_params/classic_download_params.dart';
import 'package:path_provider/path_provider.dart';

// Saves timeless recordings as files on the device so they play without internet.
abstract class ClassicDownloadsDataSource {
  // Returns the ids of the given recordings that are saved on the device.
  Future<Set<String>> downloadedIds(List<ClassicTrackModel> tracks);

  // Returns the saved file of a recording, or null when it must stream.
  Future<String?> localFile(ClassicTrackModel track);

  // Downloads a recording, reports progress from 0 to 1 and stops when the params' token is cancelled.
  Future<void> download(ClassicDownloadParams params, {required void Function(double progress) onProgress});

  // Removes a saved recording.
  Future<void> delete(ClassicDownloadParams params);

  // Returns how many recordings are saved and the space they take.
  Future<ClassicDownloadsUsageModel> usage();

  // Removes every saved recording.
  Future<void> deleteAll();
}

// File-system implementation of ClassicDownloadsDataSource.
class ClassicDownloadsDataSourceImp implements ClassicDownloadsDataSource {
  final ApiConsumer _api;
  final Future<Directory> Function() _baseDir;
  Directory? _root;

  // Creates the data source; the base folder can be replaced in tests.
  ClassicDownloadsDataSourceImp(this._api, {Future<Directory> Function()? baseDir})
      : _baseDir = baseDir ?? getApplicationDocumentsDirectory;

  // Returns the ids of the given recordings that are saved on the device.
  @override
  Future<Set<String>> downloadedIds(List<ClassicTrackModel> tracks) async {
    final dir = await _folder();
    final names = {
      for (final f in dir.listSync().whereType<File>())
        if (!f.path.endsWith('.part') && f.lengthSync() > 0) f.uri.pathSegments.last,
    };
    return {for (final t in tracks) if (names.contains(_fileName(t))) t.id};
  }

  // Returns the saved file of a recording, or null when it must stream.
  @override
  Future<String?> localFile(ClassicTrackModel track) async {
    final file = File(await _path(track));
    return file.existsSync() && file.lengthSync() > 0 ? file.path : null;
  }

  // Downloads into a partial file first so an interrupted or cancelled download is never played.
  @override
  Future<void> download(ClassicDownloadParams params, {required void Function(double progress) onProgress}) async {
    final path = await _path(params.track);
    final partial = File('$path.part');
    try {
      await _api.download(params.track.url, partial.path, onProgress: onProgress, cancelToken: params.cancelToken);
      await partial.rename(path);
    } finally {
      if (partial.existsSync()) await partial.delete();
    }
  }

  // Removes a saved recording.
  @override
  Future<void> delete(ClassicDownloadParams params) async {
    final file = File(await _path(params.track));
    if (file.existsSync()) await file.delete();
  }

  // Returns how many recordings are saved and the space they take.
  @override
  Future<ClassicDownloadsUsageModel> usage() async {
    final files = (await _folder()).listSync().whereType<File>().where((f) => !f.path.endsWith('.part')).toList();
    return ClassicDownloadsUsageModel(
      count: files.length,
      bytes: files.fold(0, (sum, f) => sum + f.lengthSync()),
    );
  }

  // Removes every saved recording.
  @override
  Future<void> deleteAll() async {
    final dir = await _folder();
    if (dir.existsSync()) await dir.delete(recursive: true);
    _root = null;
  }

  // Returns the local path of a recording's file.
  Future<String> _path(ClassicTrackModel track) async => '${(await _folder()).path}/${_fileName(track)}';

  // Returns the downloads folder, creating it on first use.
  Future<Directory> _folder() async {
    final dir = _root ??= Directory('${(await _baseDir()).path}/classics_audio');
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  // Names a recording's file by a stable hash of its id, keeping its audio extension.
  static String _fileName(ClassicTrackModel track) {
    var hash = 0xcbf29ce484222325;
    for (final byte in utf8.encode(track.id)) {
      hash = (hash ^ byte) * 0x100000001b3;
    }
    final ext = RegExp(r'\.(mp3|m4a|ogg|aac)$', caseSensitive: false).firstMatch(Uri.parse(track.url).path);
    return '${hash.toUnsigned(64).toRadixString(16)}${ext?.group(0)?.toLowerCase() ?? '.mp3'}';
  }
}
