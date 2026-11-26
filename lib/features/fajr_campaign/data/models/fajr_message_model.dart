// A verse or authentic hadith about Fajr with its exact source.
class FajrMessageModel {
  final bool isVerse;
  final String text;
  final String sourceAr;
  final String sourceEn;
  final String? ayahKey;
  final bool needsReview;

  // Creates the message.
  const FajrMessageModel({
    required this.isVerse,
    required this.text,
    required this.sourceAr,
    required this.sourceEn,
    required this.needsReview,
    this.ayahKey,
  });

  // Parses a message from the bundled messages JSON.
  factory FajrMessageModel.fromJson(Map<String, dynamic> json) => FajrMessageModel(
        isVerse: json['type'] == 'verse',
        text: json['text'] as String,
        sourceAr: json['source_ar'] as String? ?? '',
        sourceEn: json['source_en'] as String? ?? '',
        ayahKey: json['ayah'] as String?,
        needsReview: json['needs_review'] as bool? ?? true,
      );

  // Returns the source suited to the current language.
  String source(bool isArabic) => isArabic || sourceEn.isEmpty ? sourceAr : sourceEn;

  // Builds a placeholder message for Skeletonizer loading states.
  factory FajrMessageModel.dummy() => const FajrMessageModel(
        isVerse: false,
        text: 'من صلّى الصبح فهو في ذمة الله',
        sourceAr: 'رواه مسلم',
        sourceEn: 'Muslim',
        needsReview: true,
      );
}

// Every bundled Fajr message and the verse shown on the alarm screen.
class FajrMessagesModel {
  final List<FajrMessageModel> messages;
  final FajrMessageModel dismissVerse;

  // Creates the collection.
  const FajrMessagesModel({required this.messages, required this.dismissVerse});

  // Parses the bundled messages JSON.
  factory FajrMessagesModel.fromJson(Map<String, dynamic> json) {
    final messages = [
      for (final m in json['messages'] as List<dynamic>) FajrMessageModel.fromJson(m as Map<String, dynamic>),
    ];
    final verseKey = json['dismiss_verse'] as String?;
    return FajrMessagesModel(
      messages: messages,
      dismissVerse: messages.firstWhere((m) => m.ayahKey == verseKey, orElse: () => messages.first),
    );
  }
}
