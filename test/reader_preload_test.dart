import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/bookmarks/data/models/last_read_model.dart';
import 'package:mishkat/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:mishkat/features/reader/data/datasources/mushaf_script_local_data_source.dart';
import 'package:mishkat/features/reader/data/models/mushaf_model.dart';
import 'package:mishkat/features/reader/data/models/surah_text_model.dart';
import 'package:mishkat/features/reader/data/requests_params/surah_text_params.dart';
import 'package:mishkat/features/reader/domain/repo/reader_repo.dart';
import 'package:mishkat/features/reader/presentation/cubit/reader_cubit.dart';
import 'package:mishkat/features/reader/presentation/cubit/reader_state.dart';

// Reader repository stub that serves an already loaded mushaf and counts slow loads.
class _LoadedRepo implements ReaderRepo {
  int slowLoads = 0;

  // Returns the mushaf as if it had to be read from the bundle.
  @override
  Future<Either<Failure, MushafModel>> getMushaf() async {
    slowLoads++;
    return Right(MushafModel.dummy());
  }

  // Returns a mushaf that is already in memory.
  @override
  MushafModel? get loadedMushaf => MushafModel.dummy();

  // Does nothing because the mushaf is already in memory.
  @override
  Future<void> preloadMushaf() async {}

  // Not used by these tests.
  @override
  Future<Either<Failure, SurahTextModel>> getSurahText(SurahTextParams params) => throw UnimplementedError();
}

// Bookmarks cubit stub that ignores last-read saves.
class _Bookmarks extends Fake implements BookmarksCubit {
  // Ignores the saved position.
  @override
  Future<void> saveLastRead(LastReadModel lastRead) async {}
}

// Checks that the reader opens at once when the mushaf was preloaded and that preloading fills the cache.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reader shows the mushaf without a loading state once it is preloaded', () {
    final repo = _LoadedRepo();
    final cubit = ReaderCubit(repo, _Bookmarks());
    final states = <ReaderState>[];
    final sub = cubit.stream.listen(states.add);
    cubit.load(1);
    expect(cubit.state, isA<ReaderSuccess>());
    expect(repo.slowLoads, 0);
    sub.cancel();
    cubit.close();
  });

  test('the bundled mushaf is kept in memory after the first read', () async {
    final source = MushafScriptLocalDataSourceImp();
    expect(source.loadedMushaf, isNull);
    final mushaf = await source.getMushaf();
    expect(source.loadedMushaf, same(mushaf));
    expect(mushaf.pages.length, 604);
  });
}
