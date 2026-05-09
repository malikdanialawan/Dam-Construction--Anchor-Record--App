class Anchor {
  final String id;
  final String companyId;
  final String holeNo;
  final String rd;
  final String depth; // Hole Depth (m)
  final DateTime date; // Drilling Date
  final String
      description; // Description (e.g., Re-drilled and anchor installed)

  Anchor({
    required this.id,
    required this.companyId,
    required this.holeNo,
    required this.rd,
    required this.depth,
    required this.date,
    required this.description,
  });
}
