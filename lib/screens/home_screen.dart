import 'package:flutter/material.dart';
import '../models/player_profile.dart';
import '../models/urdu_item.dart';
import '../services/game_backend_service.dart';
import 'alphabet_explorer_screen.dart';
import 'game_screen.dart';
import 'leaderboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.backend});

  final GameBackendService? backend;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _avatars = ['🐼', '🦁', '🐰', '🦊', '🐱', '🦋'];

  late final GameBackendService _backend;
  final TextEditingController _nameController = TextEditingController();

  List<UrduItem> _items = defaultUrduItems;
  PlayerProfile? _player;
  String _selectedAvatar = _avatars.first;
  bool _loading = true;
  bool _savingProfile = false;

  @override
  void initState() {
    super.initState();
    _backend = widget.backend ?? GameBackendService();
    _initData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    final results = await Future.wait([
      _backend.loadUrduItems(),
      _backend.loadSavedPlayer(),
    ]);
    if (!mounted) return;
    setState(() {
      _items = results[0] as List<UrduItem>;
      _player = results[1] as PlayerProfile?;
      if (_player != null) {
        _nameController.text = _player!.name;
        _selectedAvatar = _player!.avatar;
      }
      _loading = false;
    });
  }

  Future<void> _savePlayer() async {
    setState(() => _savingProfile = true);
    final profile = await _backend.createOrUpdatePlayer(
      name: _nameController.text,
      avatar: _selectedAvatar,
      existing: _player,
    );
    if (!mounted) return;
    setState(() {
      _player = profile;
      _savingProfile = false;
    });
  }

  Future<void> _startGame(UrduGameMode mode) async {
    final player = _player;
    if (player == null) return;

    final updatedPlayer = await Navigator.of(context).push<PlayerProfile>(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          mode: mode,
          items: _items,
          player: player,
          backend: _backend,
        ),
      ),
    );

    if (updatedPlayer != null && mounted) {
      setState(() => _player = updatedPlayer);
    }
  }

  void _openEditProfileDialog() {
    _nameController.text = _player?.name ?? '';
    _selectedAvatar = _player?.avatar ?? _avatars.first;

    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('پروفائل تبدیل کریں', textDirection: TextDirection.rtl),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(
                  labelText: 'بچے کا نام',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: _avatars.map((avatar) {
                  final selected = _selectedAvatar == avatar;
                  return ChoiceChip(
                    label: Text(avatar, style: const TextStyle(fontSize: 22)),
                    selected: selected,
                    onSelected: (_) =>
                        setDialogState(() => _selectedAvatar = avatar),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('منسوخ'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _savePlayer();
              },
              child: const Text('محفوظ کریں'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'حروفِ تہجی کا کھیل ✨',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'ستاروں کی فہرست',
            icon: const Icon(Icons.emoji_events_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LeaderboardScreen(
                    backend: _backend,
                    currentPlayer: _player,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBackendBadge(),
              const SizedBox(height: 14),
              if (_player == null)
                _buildOnboardingCard()
              else ...[
                _buildPlayerBanner(_player!),
                const SizedBox(height: 20),
                _GameModeCard(
                  emoji: '🔤',
                  title: 'حروف پہچانو',
                  subtitle: 'تصویر دیکھ کر درست اردو حرف چنیں',
                  color: const Color(0xFF3A86FF),
                  onTap: () => _startGame(UrduGameMode.letterMatch),
                ),
                const SizedBox(height: 14),
                _GameModeCard(
                  emoji: '🍎',
                  title: 'لفظ ملاؤ',
                  subtitle: 'تصویر دیکھ کر درست اردو لفظ چنیں',
                  color: const Color(0xFFFF6B6B),
                  onTap: () => _startGame(UrduGameMode.wordMatch),
                ),
                const SizedBox(height: 14),
                _GameModeCard(
                  emoji: '📖',
                  title: 'حروفِ تہجی سیکھو',
                  subtitle: 'تمام حروف اور ان کے الفاظ دیکھیں',
                  color: const Color(0xFF2A9D8F),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AlphabetExplorerScreen(items: _items),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackendBadge() {
    final connected = _backend.isSupabaseConnected;
    return Align(
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: connected
              ? Colors.green.withValues(alpha: 0.12)
              : Colors.amber.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          connected
              ? '☁️ Supabase Connected'
              : '📱 Offline Demo Mode (Supabase ready)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: connected ? Colors.green.shade800 : Colors.brown.shade800,
          ),
        ),
      ),
    );
  }

  Widget _buildOnboardingCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text('🎈 خوش آمدید!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'کھیل شروع کرنے کے لیے اپنا نام اور تصویر چنیں',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _nameController,
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              hintText: 'مثلاً: زین، عائشہ...',
              hintTextDirection: TextDirection.rtl,
              labelText: 'بچے کا نام',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _avatars.map((avatar) {
              final selected = _selectedAvatar == avatar;
              return ChoiceChip(
                label: Text(avatar, style: const TextStyle(fontSize: 26)),
                selected: selected,
                onSelected: (_) => setState(() => _selectedAvatar = avatar),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _savingProfile ? null : _savePlayer,
              child: _savingProfile
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'کھیل شروع کریں 🚀',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerBanner(PlayerProfile player) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(player.avatar, style: const TextStyle(fontSize: 34)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سلام، ${player.name}!',
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '⭐ ${player.totalStars} ستارے  •  🎮 ${player.gamesPlayed} کھیل',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _openEditProfileDialog,
            icon: const Icon(Icons.edit_rounded, color: Colors.white),
            tooltip: 'پروفائل تبدیل کریں',
          ),
        ],
      ),
    );
  }
}

class _GameModeCard extends StatelessWidget {
  const _GameModeCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(26),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: color.withValues(alpha: 0.45), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 34)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
