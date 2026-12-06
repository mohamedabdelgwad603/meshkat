import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/classic_recitations/domain/repo/classic_recitations_repo.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_downloads_usage_state.dart';

// Shows how much space the saved timeless recordings take and removes them all.
class ClassicDownloadsUsageCubit extends Cubit<ClassicDownloadsUsageState> {
  final ClassicRecitationsRepo _repo;

  // Creates the cubit with the timeless recitations repository.
  ClassicDownloadsUsageCubit(this._repo) : super(const ClassicDownloadsUsageInitial());

  // Returns the cubit provided above the given context.
  static ClassicDownloadsUsageCubit get(BuildContext context) => BlocProvider.of(context);

  // Reads how many recordings are saved and the space they take.
  Future<void> load() async {
    if (isClosed) return;
    emit(const ClassicDownloadsUsageLoading());
    final result = await _repo.getDownloadsUsage();
    if (isClosed) return;
    result.fold(
      (failure) => emit(ClassicDownloadsUsageError(failure.message)),
      (usage) => emit(ClassicDownloadsUsageSuccess(usage)),
    );
  }

  // Removes every saved recording and reads the usage again.
  Future<void> deleteAll() async {
    if (isClosed) return;
    emit(const ClassicDownloadsUsageLoading());
    final result = await _repo.deleteAllDownloads();
    if (isClosed) return;
    await result.fold((failure) async => emit(ClassicDownloadsUsageError(failure.message)), (_) => load());
  }
}
