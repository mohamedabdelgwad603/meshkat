import 'package:equatable/equatable.dart';

// What the user chose: the language, whether the first-launch choice was made, and the translation picked per language.
class LanguageSelectionModel extends Equatable {
  final String languageCode;
  final bool chosen;
  final Map<String, String> editionByLanguage;

  // Creates the selection.
  const LanguageSelectionModel({required this.languageCode, required this.chosen, required this.editionByLanguage});

  // Parses the selection from the local cache.
  factory LanguageSelectionModel.fromJson(Map<String, dynamic> json) => LanguageSelectionModel(
        languageCode: json['language'] as String? ?? 'ar',
        chosen: json['chosen'] as bool? ?? false,
        editionByLanguage: {
          for (final e in (json['editions'] as Map<String, dynamic>? ?? const {}).entries) e.key: '${e.value}',
        },
      );

  // Serializes the selection for the local cache.
  Map<String, dynamic> toJson() => {'language': languageCode, 'chosen': chosen, 'editions': editionByLanguage};

  // Builds a placeholder selection for Skeletonizer loading states.
  factory LanguageSelectionModel.dummy() =>
      const LanguageSelectionModel(languageCode: 'ar', chosen: false, editionByLanguage: {});

  // Returns a copy with the given fields replaced.
  LanguageSelectionModel copyWith({String? languageCode, bool? chosen, Map<String, String>? editionByLanguage}) =>
      LanguageSelectionModel(
        languageCode: languageCode ?? this.languageCode,
        chosen: chosen ?? this.chosen,
        editionByLanguage: editionByLanguage ?? this.editionByLanguage,
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [languageCode, chosen, editionByLanguage];
}
