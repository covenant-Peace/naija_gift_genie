/// A single gift entry in the knowledge base.
class Gift {
  final String id;
  final String name;
  final String emoji;
  final String price; // 'low' | 'medium' | 'high'
  final List<String> audience;
  final List<String> gender;
  final List<String> occasions;
  final List<String> culture;
  final List<String> region;
  final bool halal;
  final bool christian;
  final bool digital;
  final List<String> interests;
  final String desc;

  const Gift({
    required this.id,
    required this.name,
    required this.emoji,
    required this.price,
    required this.audience,
    required this.gender,
    required this.occasions,
    required this.culture,
    required this.region,
    required this.halal,
    required this.christian,
    required this.digital,
    required this.interests,
    required this.desc,
  });
}

/// A gift enriched with a computed match score and reasons ("why").
class ScoredGift {
  final Gift gift;
  final int score;
  final List<String> why;
  const ScoredGift(this.gift, this.score, this.why);
}

String budgetLabel(String price) {
  switch (price) {
    case 'low':
      return 'Low (≤ ₦25k)';
    case 'medium':
      return 'Medium (₦25k–₦80k)';
    default:
      return 'High (₦80k+)';
  }
}

int budgetBand(String price) =>
    price == 'low' ? 1 : (price == 'medium' ? 2 : 3);
