class RatingCriterion {
  final String id;
  final String label;
  final double initialRating; // 0..5
  final bool allowHalf;

  const RatingCriterion({
    required this.id,
    required this.label,
    this.initialRating = 0.0,
    this.allowHalf = false,
  });
}
