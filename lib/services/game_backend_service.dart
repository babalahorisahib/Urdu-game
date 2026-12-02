import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/player_profile.dart';
import '../models/urdu_item.dart';

enum UrduGameMode {
  letterMatch('letter_match', 'حروف پہچانو'),
  wordMatch('word_match', 'لفظ ملاؤ');

  const UrduGameMode(this.dbValue, this.urduTitle);

  final String dbValue;
  final String urduTitle;
}

/// Handles Supabase persistence with automatic local fallback so the game
/// works smoothly both online (with Supabase) and offline/demo mode.
class GameBackendService {
  GameBackendService({SupabaseClient? client}) : _overrideClient = client;

  static const String _prefsPlayerKey = 'urdu_game_player_v1';
  final SupabaseClient? _overrideClient;

  SupabaseClient? get _client {
    if (_overrideClient != null) return _overrideClient;
    if (!SupabaseConfig.isConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  bool get isSupabaseConnected => _client != null;

  Future<List<UrduItem>> loadUrduItems() async {
    final client = _client;
    if (client == null) return defaultUrduItems;

    try {
      final rows = await client
          .from('urdu_items')
          .select()
          .order('sort_order', ascending: true);

      if (rows.isEmpty) return defaultUrduItems;
      return rows.map((row) => UrduItem.fromJson(row)).toList();
    } catch (e) {
      debugPrint('Supabase loadUrduItems fallback: $e');
      return defaultUrduItems;
    }
  }

  Future<PlayerProfile?> loadSavedPlayer() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsPlayerKey);
    if (raw == null) return null;

    try {
      final localProfile = PlayerProfile.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );

      final client = _client;
      if (client != null && !localProfile.id.startsWith('local-')) {
        try {
          final remote = await client
              .from('kids_players')
              .select()
              .eq('id', localProfile.id)
              .maybeSingle();
          if (remote != null) {
            final synced = PlayerProfile.fromJson(remote);
            await _saveLocalPlayer(synced);
            return synced;
          }
        } catch (e) {
          debugPrint('Supabase refresh player skipped: $e');
        }
      }
      return localProfile;
    } catch (_) {
      return null;
    }
  }

  Future<PlayerProfile> createOrUpdatePlayer({
    required String name,
    required String avatar,
    PlayerProfile? existing,
  }) async {
    final trimmedName = name.trim().isEmpty ? 'ننھا دوست' : name.trim();
    final client = _client;

    if (client != null) {
      try {
        if (existing != null && !existing.id.startsWith('local-')) {
          final updated = await client
              .from('kids_players')
              .update({'name': trimmedName, 'avatar': avatar})
              .eq('id', existing.id)
              .select()
              .single();
          final profile = PlayerProfile.fromJson(updated);
          await _saveLocalPlayer(profile);
          return profile;
        }

        final created = await client
            .from('kids_players')
            .insert({'name': trimmedName, 'avatar': avatar})
            .select()
            .single();
        final profile = PlayerProfile.fromJson(created);
        await _saveLocalPlayer(profile);
        return profile;
      } catch (e) {
        debugPrint('Supabase createOrUpdatePlayer fallback: $e');
      }
    }

    final localProfile = (existing ??
            PlayerProfile(
              id: 'local-${DateTime.now().millisecondsSinceEpoch}',
              name: trimmedName,
              avatar: avatar,
              totalStars: 0,
              gamesPlayed: 0,
            ))
        .copyWith(name: trimmedName, avatar: avatar);
    await _saveLocalPlayer(localProfile);
    return localProfile;
  }

  Future<PlayerProfile> recordGameScore({
    required PlayerProfile player,
    required UrduGameMode mode,
    required int score,
    required int starsEarned,
    required int totalQuestions,
  }) async {
    final client = _client;
    if (client != null && !player.id.startsWith('local-')) {
      try {
        await client.from('game_scores').insert({
          'player_id': player.id,
          'game_mode': mode.dbValue,
          'score': score,
          'stars_earned': starsEarned,
          'total_questions': totalQuestions,
        });

        final refreshed = await client
            .from('kids_players')
            .select()
            .eq('id', player.id)
            .single();
        final updatedProfile = PlayerProfile.fromJson(refreshed);
        await _saveLocalPlayer(updatedProfile);
        return updatedProfile;
      } catch (e) {
        debugPrint('Supabase recordGameScore fallback: $e');
      }
    }

    final updatedLocal = player.copyWith(
      totalStars: player.totalStars + starsEarned,
      gamesPlayed: player.gamesPlayed + 1,
    );
    await _saveLocalPlayer(updatedLocal);
    return updatedLocal;
  }

  Future<List<PlayerProfile>> fetchLeaderboard({PlayerProfile? currentPlayer}) async {
    final client = _client;
    if (client != null) {
      try {
        final rows = await client
            .from('kids_players')
            .select()
            .order('total_stars', ascending: false)
            .order('updated_at', ascending: false)
            .limit(15);
        return rows.map((row) => PlayerProfile.fromJson(row)).toList();
      } catch (e) {
        debugPrint('Supabase fetchLeaderboard fallback: $e');
      }
    }

    return currentPlayer != null ? [currentPlayer] : [];
  }

  Future<void> _saveLocalPlayer(PlayerProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsPlayerKey, jsonEncode(profile.toJson()));
  }
}
