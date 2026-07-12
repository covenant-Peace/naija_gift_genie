import '../data/gifts.dart';
import '../data/options.dart';
import '../models/gift.dart';

/// Preferences context gathered from the form.
class PrefContext {
  String occasion;
  String relationship;
  String age;
  String gender;
  String budget; // '' | 'low' | 'medium' | 'high'
  String religion; // '' | 'islam' | 'christian' | 'traditional'
  String culture; // '' | 'yoruba' | 'igbo' | 'hausa'
  String region; // 'southwest' etc.
  List<String> interests;
  List<String> personality;
  DeliveryFilter delivery;

  PrefContext({
    this.occasion = '',
    this.relationship = '',
    this.age = '',
    this.gender = '',
    this.budget = '',
    this.religion = '',
    this.culture = '',
    this.region = 'southwest',
    List<String>? interests,
    List<String>? personality,
    this.delivery = DeliveryFilter.any,
  })  : interests = interests ?? [],
        personality = personality ?? [];

  Map<String, dynamic> toJson() => {
        'occasion': occasion,
        'relationship': relationship,
        'age': age,
        'gender': gender,
        'budget': budget,
        'religion': religion,
        'culture': culture,
        'region': region,
        'interests': interests,
        'personality': personality,
      };

  factory PrefContext.fromJson(Map<String, dynamic> j) => PrefContext(
        occasion: j['occasion'] ?? '',
        relationship: j['relationship'] ?? '',
        age: j['age'] ?? '',
        gender: j['gender'] ?? '',
        budget: j['budget'] ?? '',
        religion: j['religion'] ?? '',
        culture: j['culture'] ?? '',
        region: j['region'] ?? 'southwest',
        interests: (j['interests'] as List?)?.cast<String>() ?? [],
        personality: (j['personality'] as List?)?.cast<String>() ?? [],
      );
}

String _norm(String? s) => (s ?? '').toLowerCase();

/// Occasion synonym map, mirroring the original rule engine.
const Map<String, List<String>> _synonyms = {
  'ileya / eid al-adha': ['ileya', 'eid al-adha', 'eid', 'sallah'],
  'ramadan / eid al-fitr': [
    'ramadan',
    'eid al-fitr',
    'eid',
    'ramadan/eid'
  ],
  'naming ceremony (ìsomọlórúkọ)': [
    'naming ceremony',
    'ìsomọlórúkọ',
    'isomoloruko',
    'naming'
  ],
  'engagement / introduction': ['engagement', 'introduction'],
};

/// Horn-clause style scoring (no randomness), ported faithfully.
ScoredGift scoreGift(Gift gift, PrefContext ctx) {
  int score = 0;
  final why = <String>[];

  // Occasion match (with synonyms)
  final occ = _norm(ctx.occasion);
  final giftOccs = gift.occasions.map(_norm).toList();
  final occMatch = giftOccs.any((go) {
    if (go == occ) return true;
    final syn = _synonyms[go] ?? const [];
    return syn.contains(occ);
  });
  if (occ.isNotEmpty && occMatch) {
    score += 6;
    why.add('Matches occasion: ${ctx.occasion}');
  } else if (occ.isNotEmpty) {
    score -= 2;
  }

  // Relationship gentle tweaks
  final rel = _norm(ctx.relationship);
  if (rel.contains('spouse') || rel.contains('partner')) {
    if (['romance', 'luxury', 'fashion', 'valentine'].any((t) =>
        gift.interests.contains(t) ||
        gift.occasions.contains('valentine'))) {
      score += 2;
    }
  }
  if (rel.contains('boss') || rel.contains('client')) {
    if (['practical', 'business', 'luxury']
        .any((t) => gift.interests.contains(t))) {
      score += 2;
    }
  }

  // Culture / Region boost (Yoruba & Southwest emphasis)
  if (ctx.culture == 'yoruba' && gift.culture.contains('yoruba')) {
    score += 4;
    why.add('Yorùbá cultural fit');
  }
  if (ctx.region == 'southwest' && gift.region.contains('southwest')) {
    score += 3;
    why.add('Popular in Southwest');
  }

  // Budget alignment
  if (ctx.budget.isNotEmpty && gift.price == ctx.budget) {
    score += 3;
    why.add('Within your budget (${ctx.budget})');
  } else if (ctx.budget.isNotEmpty) {
    score += 1;
  }

  // Gender suitability
  if (ctx.gender.isNotEmpty &&
      (gift.gender.contains('any') ||
          gift.gender.contains(_norm(ctx.gender)))) {
    score += 2;
  }

  // Age suitability
  final a = _norm(ctx.age);
  if (a.isNotEmpty) {
    const map = {
      'child': 'child',
      'teen': 'teen',
      'young adult': 'young adult',
      'adult': 'adult',
      'elder': 'elder'
    };
    final ageKey = map[a];
    if (gift.audience.contains(ageKey) ||
        (gift.audience.contains('adult') &&
            (a == 'young adult' || a == 'elder'))) {
      score += 2;
    } else {
      score -= 1;
    }
  }

  // Interests overlap
  final matches = ctx.interests
      .map(_norm)
      .where((i) => gift.interests.contains(i))
      .toList();
  score += matches.length * 2;
  if (matches.isNotEmpty) {
    why.add('Interests matched: ${matches.join(', ')}');
  }

  // Personality tweaks
  for (final p in ctx.personality) {
    if (p == 'Practical' &&
        ['practical', 'home decor', 'business']
            .any((t) => gift.interests.contains(t))) {
      score += 2;
    }
    if (p == 'Luxury' &&
        ['luxury', 'fashion'].any((t) => gift.interests.contains(t))) {
      score += 2;
    }
    if (p == 'Sentimental' &&
        ['sentimental', 'books', 'art']
            .any((t) => gift.interests.contains(t))) {
      score += 2;
    }
    if (p == 'Outgoing' &&
        ['party', 'music', 'sports']
            .any((t) => gift.interests.contains(t))) {
      score += 2;
    }
    if (p == 'Eco-conscious' &&
        ['traditional', 'art'].any((t) => gift.interests.contains(t))) {
      score += 1;
    }
  }

  // Religion safety filtering
  if (ctx.religion == 'islam' && gift.halal != true) score -= 100;
  if (ctx.religion == 'christian' && gift.christian != true) score -= 25;

  // Delivery preference
  if (ctx.delivery == DeliveryFilter.digital && gift.digital) score += 1;
  if (ctx.delivery == DeliveryFilter.physical && !gift.digital) score += 1;

  return ScoredGift(gift, score, why);
}

/// Full recommendation pipeline: score -> filter(score>0) -> sort -> delivery filter -> limit.
List<ScoredGift> recommend(
  PrefContext ctx, {
  required SortMode sort,
  required DeliveryFilter delivery,
  required int limit,
}) {
  final enriched = kGifts
      .map((g) => scoreGift(g, ctx))
      .where((s) => s.score > 0)
      .toList();

  switch (sort) {
    case SortMode.alpha:
      enriched.sort((a, b) => a.gift.name.compareTo(b.gift.name));
      break;
    case SortMode.budget:
      enriched.sort((a, b) =>
          budgetBand(a.gift.price) - budgetBand(b.gift.price));
      break;
    case SortMode.score:
      enriched.sort((a, b) => b.score - a.score);
      break;
  }

  final filtered = enriched.where((s) {
    if (delivery == DeliveryFilter.any) return true;
    return delivery == DeliveryFilter.digital
        ? s.gift.digital
        : !s.gift.digital;
  }).toList();

  return filtered.take(limit).toList();
}
