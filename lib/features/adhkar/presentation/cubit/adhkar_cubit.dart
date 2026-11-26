import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/adhkar/data/models/dhikr_model.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';
import 'package:mishkat/features/adhkar/domain/repo/adhkar_repo.dart';
import 'package:mishkat/features/adhkar/presentation/cubit/adhkar_state.dart';

// Loads the adhkar sets a screen shows.
class AdhkarCubit extends Cubit<AdhkarState> {
  final AdhkarRepo _repo;
  List<AdhkarKind> _kinds = const [];

  // Creates the cubit with the adhkar repository.
  AdhkarCubit(this._repo) : super(const AdhkarInitial());

  // Returns the cubit provided above the given context.
  static AdhkarCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads the given sets in order and shows an error if any of them fails.
  Future<void> load(List<AdhkarKind> kinds) async {
    _kinds = kinds;
    if (isClosed) return;
    emit(const AdhkarLoading());
    final sets = <AdhkarKind, List<DhikrModel>>{};
    for (final kind in kinds) {
      final result = await _repo.getAdhkar(AdhkarParams(kind));
      if (isClosed) return;
      final failure = result.fold((f) => f, (list) {
        sets[kind] = list;
        return null;
      });
      if (failure != null) {
        emit(AdhkarError(failure.message));
        return;
      }
    }
    if (isClosed) return;
    emit(AdhkarSuccess(sets));
  }

  // Loads the last requested sets again.
  Future<void> reload() => load(_kinds);
}
