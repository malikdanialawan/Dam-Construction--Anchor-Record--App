class Company {
  final String id;
  final String name;

  Company({
    required this.id,
    required this.name,
  });

  // We will add database conversion methods (like toMap/fromMap) here later
  // once we set up the local database.
}
