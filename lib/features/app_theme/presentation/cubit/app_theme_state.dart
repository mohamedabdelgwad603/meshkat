// States of the app colour scheme.
sealed class AppThemeState {
  // Creates the state.
  const AppThemeState();
}

// Before the saved scheme is read.
class AppThemeInitial extends AppThemeState {
  // Creates the state.
  const AppThemeInitial();
}

// While the saved scheme is read.
class AppThemeLoading extends AppThemeState {
  // Creates the state.
  const AppThemeLoading();
}

// The scheme in use.
class AppThemeSuccess extends AppThemeState {
  final bool isDark;

  // Creates the state.
  const AppThemeSuccess({required this.isDark});
}

// Reading or saving the scheme failed; the app keeps the scheme it shows.
class AppThemeError extends AppThemeState {
  final String message;

  // Creates the state.
  const AppThemeError(this.message);
}
