// Body of the request that saves the chosen colour scheme.
class SaveThemeParams {
  final bool isDark;

  // Creates the params for the chosen scheme.
  const SaveThemeParams({required this.isDark});

  // Converts the params to the stored JSON shape.
  Map<String, dynamic> toJson() => {'is_dark': isDark};
}
