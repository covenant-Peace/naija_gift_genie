import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../data/options.dart';
import '../logic/recommender.dart';
import '../logic/storage.dart';
import '../models/gift.dart';
import '../theme.dart';
import '../widgets/gift_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Form state
  String _occasion = '';
  String _relationship = '';
  String _age = '';
  String _gender = '';
  String _budget = '';
  String _religion = '';
  String _culture = '';
  String _region = 'southwest';
  final Set<String> _interests = {};
  final Set<String> _personality = {};

  // Results controls
  SortMode _sort = SortMode.score;
  DeliveryFilter _delivery = DeliveryFilter.any;
  int _limit = 9;

  List<ScoredGift> _results = [];
  bool _hasRun = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final p = await Storage.loadProfile();
    if (p == null || !mounted) return;
    setState(() {
      _occasion = p.occasion;
      _relationship = p.relationship;
      _age = p.age;
      _gender = p.gender;
      _budget = p.budget;
      _religion = p.religion;
      _culture = p.culture;
      _region = p.region.isEmpty ? 'southwest' : p.region;
      _interests
        ..clear()
        ..addAll(p.interests);
      _personality
        ..clear()
        ..addAll(p.personality);
    });
  }

  PrefContext _ctx() => PrefContext(
        occasion: _occasion,
        relationship: _relationship,
        age: _age,
        gender: _gender,
        budget: _budget,
        religion: _religion,
        culture: _culture,
        region: _region,
        interests: _interests.toList(),
        personality: _personality.toList(),
        delivery: _delivery,
      );

  void _runRecommend() {
    setState(() {
      _results = recommend(
        _ctx(),
        sort: _sort,
        delivery: _delivery,
        limit: _limit,
      );
      _hasRun = true;
    });
    if (_results.isNotEmpty) _toast(' Recommendations ready.');
  }

  Future<void> _reset() async {
    await Storage.clearProfile();
    setState(() {
      _occasion = '';
      _relationship = '';
      _age = '';
      _gender = '';
      _budget = '';
      _religion = '';
      _culture = '';
      _region = 'southwest';
      _interests.clear();
      _personality.clear();
      _sort = SortMode.score;
      _delivery = DeliveryFilter.any;
      _limit = 9;
      _results = [];
      _hasRun = false;
    });
    _toast('Reset done.');
  }

  Future<void> _saveProfile() async {
    await Storage.saveProfile(_ctx());
    _toast('Profile saved.');
  }

  String _buildRecommendationText() {
    final ctx = _ctx();
    final recs = recommend(ctx,
        sort: _sort, delivery: _delivery, limit: _limit);
    if (recs.isEmpty) {
      return 'No recommendations yet. Fill the form and try again.';
    }
    final best = recs[0];
    final alt = recs.length > 1 ? recs[1] : null;
    final lines = <String>[];
    lines.add('Naija Gift Genie — Recommendation');
    lines.add(
        'Occasion: ${ctx.occasion.isEmpty ? '-' : ctx.occasion} | Relationship: ${ctx.relationship.isEmpty ? '-' : ctx.relationship} | Budget: ${ctx.budget.isEmpty ? '-' : ctx.budget}');
    lines.add(
        'Culture: ${ctx.culture.isEmpty ? '-' : ctx.culture} | Region: ${ctx.region.isEmpty ? '-' : ctx.region}');
    lines.add(
        'Interests: ${ctx.interests.isEmpty ? '-' : ctx.interests.join(', ')}');
    lines.add('');
    lines.add(
        'Best Match: ${best.gift.emoji} ${best.gift.name} — ${best.gift.desc} [${budgetLabel(best.gift.price)}]');
    if (best.why.isNotEmpty) lines.add('Why: ${best.why.join('; ')}');
    if (alt != null) {
      lines.add('');
      lines.add(
          'Alternative  : ${alt.gift.emoji} ${alt.gift.name} — ${alt.gift.desc} [${budgetLabel(alt.gift.price)}]');
      if (alt.why.isNotEmpty) lines.add('Why: ${alt.why.join('; ')}');
    }
    lines.add('');
    lines.add(' Share this with your loved ones!');
    return lines.join('\n');
  }

  void _saveRecommendation() {
    // No filesystem download on mobile — share the text instead.
    Share.share(_buildRecommendationText(), subject: 'Naija Gift Genie');
  }

  Future<void> _copyRecommendation() async {
    await Clipboard.setData(
        ClipboardData(text: _buildRecommendationText()));
    _toast('Copied recommendation to clipboard!');
  }

  Future<void> _addToShortlist(Gift g) async {
    await Storage.addToShortlist(g);
    _toast('Added to shortlist.');
  }

  void _shareGift(Gift g) {
    Share.share(
        '${g.emoji} ${g.name} — ${g.desc} (Budget: ${budgetLabel(g.price)})',
        subject: 'Gift idea');
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.footerBg,
        duration: const Duration(milliseconds: 1800),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 980;
                  final form = _formCard();
                  final results = _resultsCard();
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(maxWidth: 1100),
                        child: wide
                            ? Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  SizedBox(width: 360, child: form),
                                  const SizedBox(width: 16),
                                  Expanded(child: results),
                                ],
                              )
                            : Column(
                                children: [
                                  form,
                                  const SizedBox(height: 16),
                                  results,
                                ],
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _footerBar(),
    );
  }

  // ---------- Header ----------
  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.bg, Colors.white],
        ),
        border: Border(
            bottom: BorderSide(color: Color(0xFFE9E7FF), width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const SweepGradient(
                colors: [
                  AppColors.primary,
                  AppColors.secondary,
                  AppColors.accent,
                  AppColors.primary,
                ],
              ),
              boxShadow: [softShadow],
            ),
            child: const Text('🎁', style: TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Flexible(
                      child: Text(
                        'Recommend App',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDBEAFE),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text('Ready',
                          style: TextStyle(
                              fontSize: 12, color: Color(0xFF0EA5E9))),
                    ),
                  ],
                ),
                const Text(
                  'Smart, culture-aware gift suggestions — tuned for Nigeria 🇳🇬',
                  style:
                      TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Form ----------
  Widget _card({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE6EBFF)),
          boxShadow: [softShadow],
        ),
        padding: const EdgeInsets.all(16),
        child: child,
      );

  Widget _label(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(s,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2A44))),
      );

  Widget _dropdown({
    required String label,
    required String value,
    required String hint,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        DropdownButtonFormField<String>(
          value: value.isEmpty ? null : value,
          isExpanded: true,
          hint: Text(hint,
              style: const TextStyle(fontSize: 14, color: AppColors.muted)),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }

  List<DropdownMenuItem<String>> _plainItems(List<String> values) => values
      .map((v) => DropdownMenuItem(
          value: v, child: Text(v, overflow: TextOverflow.ellipsis)))
      .toList();

  List<DropdownMenuItem<String>> _mapItems(Map<String, String> m) => m.entries
      .map((e) => DropdownMenuItem(
          value: e.key,
          child: Text(e.value, overflow: TextOverflow.ellipsis)))
      .toList();

  Widget _chips(List<List<String>> data, Set<String> selected) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: data.map((pair) {
        final label = pair[0];
        final emoji = pair[1];
        final isSel = selected.contains(label);
        return GestureDetector(
          onTap: () => setState(() {
            if (isSel) {
              selected.remove(label);
            } else {
              selected.add(label);
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: isSel ? AppColors.chipSelBg : AppColors.chipBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                  color:
                      isSel ? AppColors.chipSelBorder : AppColors.chipBorder),
            ),
            child: Text(
              '$emoji $label',
              style: TextStyle(
                fontSize: 13,
                color: isSel ? AppColors.chipSelFg : AppColors.chipFg,
                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Lay children out as columns if wide enough, else stacked.
  Widget _responsiveRow(List<Widget> children) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 360) {
        return Column(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              children[i],
            ]
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: children[i]),
          ]
        ],
      );
    });
  }

  Widget _formCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Tell us about the person',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              Pill('more about the person'),
            ],
          ),
          const SizedBox(height: 12),
          _responsiveRow([
            _dropdown(
              label: 'Occasion',
              value: _occasion,
              hint: 'Select occasion',
              items: _plainItems(kOccasions),
              onChanged: (v) => setState(() => _occasion = v ?? ''),
            ),
            _dropdown(
              label: 'Relationship',
              value: _relationship,
              hint: 'Choose',
              items: _plainItems(kRelationships),
              onChanged: (v) => setState(() => _relationship = v ?? ''),
            ),
          ]),
          const SizedBox(height: 10),
          _responsiveRow([
            _dropdown(
              label: 'Age Group',
              value: _age,
              hint: 'Any',
              items: _plainItems(kAgeGroups),
              onChanged: (v) => setState(() => _age = v ?? ''),
            ),
            _dropdown(
              label: 'Gender',
              value: _gender,
              hint: 'Any',
              items: _plainItems(kGenders),
              onChanged: (v) => setState(() => _gender = v ?? ''),
            ),
            _dropdown(
              label: 'Budget',
              value: _budget,
              hint: 'Any',
              items: _mapItems(kBudgets),
              onChanged: (v) => setState(() => _budget = v ?? ''),
            ),
          ]),
          const SizedBox(height: 10),
          _label('Interests'),
          _chips(kInterests, _interests),
          const SizedBox(height: 12),
          _responsiveRow([
            _dropdown(
              label: 'Religion / Preference',
              value: _religion,
              hint: 'No preference',
              items: _mapItems(kReligions),
              onChanged: (v) => setState(() => _religion = v ?? ''),
            ),
            _dropdown(
              label: 'Culture',
              value: _culture,
              hint: 'General Nigeria',
              items: _mapItems(kCultures),
              onChanged: (v) => setState(() => _culture = v ?? ''),
            ),
          ]),
          const SizedBox(height: 10),
          _dropdown(
            label: 'Region',
            value: _region,
            hint: 'Southwest',
            items: _mapItems(kRegions),
            onChanged: (v) => setState(() => _region = v ?? 'southwest'),
          ),
          const SizedBox(height: 10),
          _label('Personality'),
          _chips(kPersonality, _personality),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _actionButton('✨ Get Recommendations', AppColors.primary,
                  _runRecommend),
              _actionButton('Reset', AppColors.secondary, _reset),
              _ghostButton('Save Profile', _saveProfile),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Runs 100% offline. Your preferences & shortlist are saved on this device only.',
            style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  // ---------- Results ----------
  Widget _resultsCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Results',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Pill(_hasRun ? '${_results.length} found' : '—'),
            ],
          ),
          const SizedBox(height: 12),
          _responsiveRow([
            _dropdown(
              label: 'Sort by',
              value: _sortValue(_sort),
              hint: 'Best match',
              items: const [
                DropdownMenuItem(value: 'score', child: Text('Best match')),
                DropdownMenuItem(
                    value: 'budget', child: Text('Budget (low → high)')),
                DropdownMenuItem(value: 'alpha', child: Text('A–Z')),
              ],
              onChanged: (v) {
                setState(() => _sort = _sortFrom(v));
                if (_hasRun) _runRecommend();
              },
            ),
            _dropdown(
              label: 'Delivery',
              value: _deliveryValue(_delivery),
              hint: 'Any',
              items: const [
                DropdownMenuItem(value: 'any', child: Text('Any')),
                DropdownMenuItem(value: 'digital', child: Text('Digital')),
                DropdownMenuItem(
                    value: 'physical', child: Text('Physical')),
              ],
              onChanged: (v) {
                setState(() => _delivery = _deliveryFrom(v));
                if (_hasRun) _runRecommend();
              },
            ),
            _dropdown(
              label: 'How many',
              value: '$_limit',
              hint: '9',
              items: const [
                DropdownMenuItem(value: '6', child: Text('6')),
                DropdownMenuItem(value: '9', child: Text('9')),
                DropdownMenuItem(value: '12', child: Text('12')),
                DropdownMenuItem(value: '18', child: Text('18')),
              ],
              onChanged: (v) {
                setState(() => _limit = int.tryParse(v ?? '9') ?? 9);
                if (_hasRun) _runRecommend();
              },
            ),
          ]),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          if (_results.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No suggestions yet. Fill the form and tap Get Recommendations ✨',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              ),
            )
          else
            _resultsGrid(),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _actionButton(
                  '💾 Save Recommendation', AppColors.success, _saveRecommendation),
              _ghostButton('Copy to Clipboard', _copyRecommendation),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resultsGrid() {
    return LayoutBuilder(builder: (context, c) {
      int cols = 1;
      if (c.maxWidth >= 1080) {
        cols = 3;
      } else if (c.maxWidth >= 680) {
        cols = 2;
      }
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _results.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.62,
        ),
        itemBuilder: (context, i) {
          final s = _results[i];
          String rank;
          String? headerPill;
          if (i == 0) {
            rank = 'BEST';
            headerPill = 'Best Match 🎯';
          } else if (i == 1) {
            rank = 'ALT';
            headerPill = '🎁 — Alternative';
          } else {
            rank = 'TOP ${i + 1}';
          }
          return GiftCard(
            scored: s,
            rankLabel: rank,
            headerPill: headerPill,
            onAdd: () => _addToShortlist(s.gift),
            onShare: () => _shareGift(s.gift),
          );
        },
      );
    });
  }

  // ---------- Footer ----------
  Widget _footerBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Center(
          heightFactor: 1, // don't expand to fill the screen
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.footerBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              '❄️🎊 • Prolog-based reasoning 🧠',
              style: TextStyle(color: AppColors.footerFg, fontSize: 13),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Button helpers ----------
  Widget _actionButton(String label, Color color, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(label),
    );
  }

  Widget _ghostButton(String label, VoidCallback onTap) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF312E81),
        side: const BorderSide(color: Color(0xFFC7D2FE)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(label),
    );
  }

  // ---------- enum <-> string ----------
  String _sortValue(SortMode m) =>
      m == SortMode.budget ? 'budget' : (m == SortMode.alpha ? 'alpha' : 'score');
  SortMode _sortFrom(String? v) => v == 'budget'
      ? SortMode.budget
      : (v == 'alpha' ? SortMode.alpha : SortMode.score);

  String _deliveryValue(DeliveryFilter d) => d == DeliveryFilter.digital
      ? 'digital'
      : (d == DeliveryFilter.physical ? 'physical' : 'any');
  DeliveryFilter _deliveryFrom(String? v) => v == 'digital'
      ? DeliveryFilter.digital
      : (v == 'physical' ? DeliveryFilter.physical : DeliveryFilter.any);
}
