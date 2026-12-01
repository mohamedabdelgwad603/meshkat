// The Quran translation the user picked for one language.
class SelectEditionParams {
  final String languageCode;
  final String editionKey;

  // Creates the params.
  const SelectEditionParams({required this.languageCode, required this.editionKey});

  // Serializes the params.
  Map<String, dynamic> toJson() => {'language': languageCode, 'edition': editionKey};
}
