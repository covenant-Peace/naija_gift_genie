import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gift.dart';
import 'recommender.dart';

/// Local persistence, equivalent to the web app's localStorage usage.
class Storage {
  static const _profileKey = 'naija_gift_genie_profile_v2';
  static const _shortlistKey = 'naija_gift_genie_shortlist_v2';

  static Future<void> saveProfile(PrefContext ctx) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_profileKey, jsonEncode(ctx.toJson()));
  }

  static Future<PrefContext?> loadProfile() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_profileKey);
    if (raw == null) return null;
    try {
      return PrefContext.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearProfile() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_profileKey);
  }

  static Future<List<String>> loadShortlistIds() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_shortlistKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<String>();
    } catch (_) {
      return [];
    }
  }

  static Future<void> addToShortlist(Gift g) async {
    final p = await SharedPreferences.getInstance();
    final ids = await loadShortlistIds();
    if (!ids.contains(g.id)) {
      ids.add(g.id);
      await p.setString(_shortlistKey, jsonEncode(ids));
    }
  }
}
