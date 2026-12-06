// The saved colour scheme; a null isDark means the user never chose and the device setting is followed.
class AppThemeModel {
  final bool? isDark;

  // Creates the model.
  const AppThemeModel({this.isDark});

  // Reads the model from its stored JSON.
  factory AppThemeModel.fromJson(Map<String, dynamic> json) => AppThemeModel(isDark: json['is_dark'] as bool?);

  // Placeholder used while loading.
  factory AppThemeModel.dummy() => const AppThemeModel(isDark: false);
}
