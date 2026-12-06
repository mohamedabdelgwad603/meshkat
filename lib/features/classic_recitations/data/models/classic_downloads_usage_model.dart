// How many recordings are saved on the device and how much space they take.
class ClassicDownloadsUsageModel {
  final int count;
  final int bytes;

  // Creates the usage.
  const ClassicDownloadsUsageModel({required this.count, required this.bytes});

  // Reads the usage from JSON.
  factory ClassicDownloadsUsageModel.fromJson(Map<String, dynamic> json) =>
      ClassicDownloadsUsageModel(count: json['count'] as int? ?? 0, bytes: json['bytes'] as int? ?? 0);

  // Placeholder used while loading.
  factory ClassicDownloadsUsageModel.dummy() => const ClassicDownloadsUsageModel(count: 12, bytes: 240000000);

  // The space taken in megabytes, rounded to one decimal.
  String get megabytes => (bytes / (1024 * 1024)).toStringAsFixed(1);
}
