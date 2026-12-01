// The language the user picked.
class SelectLanguageParams {
  final String code;

  // Creates the params.
  const SelectLanguageParams(this.code);

  // Serializes the params.
  Map<String, dynamic> toJson() => {'code': code};
}
