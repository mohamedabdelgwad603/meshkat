// One dhikr: its text, how many times to say it and its source.
class DhikrModel {
  final String text;
  final int count;
  final String source;

  // Creates the dhikr.
  const DhikrModel({required this.text, required this.count, required this.source});

  // Parses a dhikr from the bundled adhkar JSON.
  factory DhikrModel.fromJson(Map<String, dynamic> json) => DhikrModel(
        text: json['text'] as String,
        count: (json['count'] as int?) ?? 1,
        source: json['source'] as String? ?? '',
      );

  // Builds a placeholder dhikr for Skeletonizer loading states.
  factory DhikrModel.dummy() =>
      const DhikrModel(text: 'نص الذكر يظهر هنا بعد التحميل من الملف المعتمد', count: 1, source: 'المصدر');
}
