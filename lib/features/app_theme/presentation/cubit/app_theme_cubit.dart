import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/features/app_theme/data/requests_params/save_theme_params.dart';
import 'package:mishkat/features/app_theme/domain/repo/app_theme_repo.dart';
import 'package:mishkat/features/app_theme/presentation/cubit/app_theme_state.dart';

// Holds the light or dark colour scheme and switches the shared palette.
class AppThemeCubit extends Cubit<AppThemeState> {
  final AppThemeRepo _repo;

  // Creates the cubit with the theme repository.
  AppThemeCubit(this._repo) : super(const AppThemeInitial());

  // Returns the cubit provided above the given context.
  static AppThemeCubit get(BuildContext context) => BlocProvider.of(context);

  // Whether the dark scheme is in use.
  bool get isDark => ColorsManager.isDark;

  // Reads the saved scheme, following the device setting when the user never chose one.
  Future<void> load() async {
    if (isClosed) return;
    emit(const AppThemeLoading());
    final result = await _repo.getTheme();
    if (isClosed) return;
    result.fold(
      (failure) => emit(AppThemeError(failure.message)),
      (theme) {
        ColorsManager.isDark =
            theme.isDark ?? PlatformDispatcher.instance.platformBrightness == Brightness.dark;
        emit(AppThemeSuccess(isDark: ColorsManager.isDark));
      },
    );
  }

  // Switches between the light and dark schemes and saves the choice.
  Future<void> toggle() async {
    ColorsManager.isDark = !ColorsManager.isDark;
    if (isClosed) return;
    emit(AppThemeSuccess(isDark: ColorsManager.isDark));
    final result = await _repo.saveTheme(SaveThemeParams(isDark: ColorsManager.isDark));
    if (isClosed) return;
    result.fold((failure) => emit(AppThemeError(failure.message)), (_) {});
  }
}
