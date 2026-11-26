// The bundled adhkar sets.
enum AdhkarKind { morning, evening, sleep }

// Which adhkar set to read from the bundled files.
class AdhkarParams {
  final AdhkarKind kind;

  // Creates the params for the given set.
  const AdhkarParams(this.kind);

  // Serializes the params.
  Map<String, dynamic> toJson() => {'kind': kind.name};
}
