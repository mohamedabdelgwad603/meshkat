import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';
import 'package:mishkat/features/riwayat/domain/repo/riwayat_repo.dart';
import 'package:mishkat/features/riwayat/presentation/cubit/riwaya_reader_state.dart';

// Loads a reading's mushaf and pages through it; reading only, so nothing is saved.
class RiwayaReaderCubit extends Cubit<RiwayaReaderState> {
  final RiwayatRepo _repo;

  // Creates the cubit with the readings repository.
  RiwayaReaderCubit(this._repo) : super(const RiwayaReaderInitial());

  // Returns the cubit provided above the given context.
  static RiwayaReaderCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads the reading's mushaf and opens it on the given page.
  Future<void> load(Riwaya riwaya, int pageIndex) async {
    if (isClosed) return;
    emit(const RiwayaReaderLoading());
    final result = await _repo.getMushaf(riwaya);
    if (isClosed) return;
    result.fold(
      (failure) => emit(RiwayaReaderError(failure.message)),
      (mushaf) {
        final index = pageIndex.clamp(0, mushaf.pages.length - 1).toInt();
        emit(RiwayaReaderSuccess(mushaf: mushaf, initialPageIndex: index, currentPageIndex: index));
      },
    );
  }

  // Records the newly shown page.
  void onPageChanged(int index) {
    final current = state;
    if (current is! RiwayaReaderSuccess) return;
    if (isClosed) return;
    emit(current.copyWith(currentPageIndex: index));
  }
}
