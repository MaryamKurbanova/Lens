class TacticLogic {
  static List<String> extractTags(String aiResponse) {
    final tags = <String>{};
    final normalized = aiResponse.toLowerCase();

    if (normalized.contains('gaslighting')) tags.add('#Gaslighting');
    if (normalized.contains('projection')) tags.add('#Projection');
    if (normalized.contains('guilt')) tags.add('#GuiltTripping');
    if (normalized.contains('deflection')) tags.add('#Deflection');
    if (normalized.contains('love bomb')) tags.add('#LoveBombing');
    if (normalized.contains('control')) tags.add('#Control');

    if (tags.isEmpty) tags.add('#PatternReviewNeeded');
    return tags.toList(growable: false);
  }
}
