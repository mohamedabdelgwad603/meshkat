import 'package:flutter/widgets.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/language/data/models/language_selection_model.dart';
import 'package:mishkat/features/language/domain/repo/language_repo.dart';
import 'package:mishkat/features/splash/presentation/cubit/splash_state.dart';

// Keeps the splash on screen for a short moment, then signals that it is done.
class SplashCubit extends Cubit<SplashState> {
  static const Duration displayDuration = Duration(milliseconds: 2500);

  final LanguageRepo _languages;

  // Creates the cubit with the language repository, in its initial state.
  SplashCubit(this._languages) : super(const SplashInitial());

  // Returns the cubit provided above the given context.
  static SplashCubit get(BuildContext context) => BlocProvider.of(context);

  // Waits for the display duration, then finishes and says whether the language still has to be chosen.
  Future<void> start() async {
    final results = await Future.wait([Future<void>.delayed(displayDuration), _languages.getSelection()]);
    if (isClosed) return;
    final selection = results[1] as Either<Failure, LanguageSelectionModel>;
    emit(SplashFinished(needsLanguage: selection.fold((_) => false, (s) => !s.chosen)));
  }
}
