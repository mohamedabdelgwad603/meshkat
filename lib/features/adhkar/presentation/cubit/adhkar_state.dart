import 'package:equatable/equatable.dart';
import 'package:mishkat/features/adhkar/data/models/dhikr_model.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';

// Base state of the adhkar screens.
abstract class AdhkarState extends Equatable {
  // Creates the base state.
  const AdhkarState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The adhkar have not loaded yet.
class AdhkarInitial extends AdhkarState {
  // Creates the initial state.
  const AdhkarInitial();
}

// The adhkar are loading.
class AdhkarLoading extends AdhkarState {
  // Creates the loading state.
  const AdhkarLoading();
}

// The requested adhkar sets are available.
class AdhkarSuccess extends AdhkarState {
  final Map<AdhkarKind, List<DhikrModel>> sets;

  // Creates the success state.
  const AdhkarSuccess(this.sets);

  // Returns the adhkar of the given set, or an empty list when it was not loaded.
  List<DhikrModel> of(AdhkarKind kind) => sets[kind] ?? const [];

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [for (final e in sets.entries) '${e.key.name}:${e.value.length}'];
}

// The adhkar failed to load; message is a translation key.
class AdhkarError extends AdhkarState {
  final String message;

  // Creates the error state.
  const AdhkarError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
