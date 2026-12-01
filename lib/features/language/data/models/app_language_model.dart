import 'package:equatable/equatable.dart';
import 'package:mishkat/features/language/data/models/translation_edition_model.dart';

// A language the user can choose: its names, direction, whether the interface is translated into it, and its Quran translations.
class AppLanguageModel extends Equatable {
  final String code;
  final String nativeName;
  final String englishName;
  final bool rtl;
  final bool hasInterface;
  final List<TranslationEditionModel> editions;

  // Creates the language.
  const AppLanguageModel({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.rtl,
    required this.hasInterface,
    required this.editions,
  });

  // The language code the interface uses: this language when translated, English otherwise.
  String get interfaceCode => hasInterface ? code : 'en';

  // Parses a language from the bundled languages file.
  factory AppLanguageModel.fromJson(Map<String, dynamic> json) => AppLanguageModel(
        code: json['code'] as String,
        nativeName: json['nativeName'] as String,
        englishName: json['englishName'] as String,
        rtl: json['rtl'] as bool? ?? false,
        hasInterface: json['ui'] as bool? ?? false,
        editions: [
          for (final e in json['editions'] as List<dynamic>? ?? const [])
            TranslationEditionModel.fromJson(e as Map<String, dynamic>),
        ],
      );

  // Builds a placeholder language for Skeletonizer loading states.
  factory AppLanguageModel.dummy() => AppLanguageModel(
        code: 'en',
        nativeName: 'English',
        englishName: 'English',
        rtl: false,
        hasInterface: true,
        editions: [TranslationEditionModel.dummy()],
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [code, editions];
}
