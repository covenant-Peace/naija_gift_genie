import 'package:flutter/material.dart';
import '../models/gift.dart';
import '../theme.dart';

/// A single result card. [rankLabel] is the corner band text (BEST / ALT / TOP n).
class GiftCard extends StatelessWidget {
  final ScoredGift scored;
  final String rankLabel;
  final String? headerPill; // e.g. "Best Match 🎯" or " 🎁 — Alternative"
  final VoidCallback onAdd;
  final VoidCallback onShare;

  const GiftCard({
    super.key,
    required this.scored,
    required this.rankLabel,
    required this.onAdd,
    required this.onShare,
    this.headerPill,
  });

  @override
  Widget build(BuildContext context) {
    final g = scored.gift;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EBFF)),
        boxShadow: [softShadow],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (headerPill != null) ...[
                  const SizedBox(height: 6),
                  Pill(headerPill!),
                ],
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child:
                      Text(g.emoji, style: const TextStyle(fontSize: 34)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    g.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  g.desc,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Pill('Score: ${scored.score}'),
                    Pill('Budget: ${budgetLabel(g.price)}'),
                    Pill(g.digital ? 'Digital' : 'Physical'),
                    if (g.culture.contains('yoruba')) const Pill('Yorùbá'),
                  ],
                ),
                const SizedBox(height: 8),
                Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding:
                        const EdgeInsets.only(left: 8, bottom: 8),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    title: const Text('Why this gift? (Kí ló dé?)',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                    children: scored.why
                        .map((w) => Padding(
                              padding: const EdgeInsets.only(
                                  left: 10, top: 2, bottom: 2),
                              child: Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text('•  '),
                                  Expanded(
                                    child: Text(w,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF334155))),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: onAdd,
                      style: _btn(AppColors.primary),
                      child: const Text('Add to Shortlist'),
                    ),
                    ElevatedButton(
                      onPressed: onShare,
                      style: _btn(AppColors.secondary),
                      child: const Text('Share'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Skewed tag band in the top-left corner.
          Positioned(
            top: 8,
            left: -6,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.skewX(-0.26),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFBAE6FD), Color(0xFF93C5FD)],
                  ),
                ),
                child: Text(
                  rankLabel,
                  style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w900,
                      fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle _btn(Color c) => ElevatedButton.styleFrom(
        backgroundColor: c,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
      );
}
