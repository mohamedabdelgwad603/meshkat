// The number of days added to the Umm al-Qura date to match the local moon sighting.
class HijriOffsetParams {
  final int days;

  // Creates the params.
  const HijriOffsetParams(this.days);

  // Serializes the params.
  Map<String, dynamic> toJson() => {'days': days};
}
