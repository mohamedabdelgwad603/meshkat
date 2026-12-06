// Translated texts of the Ramadan countdown notifications: the title and one body for each number of days left.
class RamadanRemindersParams {
  // Largest number of days left that gets its own body; the countdown never starts further out.
  static const int maxDays = 100;

  final String title;
  final Map<int, String> bodies;

  // Creates the params.
  const RamadanRemindersParams({required this.title, required this.bodies});

  // Converts the params to JSON.
  Map<String, dynamic> toJson() => {
        'title': title,
        'bodies': {for (final e in bodies.entries) '${e.key}': e.value},
      };
}
