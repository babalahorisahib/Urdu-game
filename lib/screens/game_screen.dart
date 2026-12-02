import 'dart:math';
import 'package:flutter/material.dart';
import '../models/player_profile.dart';
import '../models/urdu_item.dart';
import '../services/game_backend_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.mode,
    required this.items,
    required this.player,
    required this.backend,
  });

  final UrduGameMode mode;
  final List<UrduItem> items;
  final PlayerProfile player;
  final GameBackendService backend;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int _totalQuestions = 6;
  final Random _random = Random();

  late List<UrduItem> _questionDeck;
  late List<UrduItem> _currentOptions;

  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOptionId;
  bool _answeredCorrectly = false;
  String _feedbackText = '';
  bool _savingScore = false;

  @override
  void initState() {
    super.initState();
    final shuffled = List<UrduItem>.from(widget.items)..shuffle(_random);
    _questionDeck = shuffled.take(min(_totalQuestions, shuffled.length)).toList();
    _buildOptionsForCurrent();
  }

  UrduItem get _target => _questionDeck[_currentIndex];

  void _buildOptionsForCurrent() {
    final distractors = widget.items
        .where((item) => item.id != _target.id)
        .toList()
      ..shuffle(_random);
    _currentOptions = [_target, ...distractors.take(3)]..shuffle(_random);
    _selectedOptionId = null;
    _answeredCorrectly = false;
    _feedbackText = '';
  }

  Future<void> _onOptionTap(UrduItem chosen) async {
    if (_answeredCorrectly || _savingScore) return;

    if (chosen.id == _target.id) {
      setState(() {
        _selectedOptionId = chosen.id;
        _answeredCorrectly = true;
        _score += 1;
        _feedbackText = 'شاباش! بالکل درست 🎉';
      });

      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;

      if (_currentIndex + 1 < _questionDeck.length) {
        setState(() {
          _currentIndex += 1;
          _buildOptionsForCurrent();
        });
      } else {
        await _finishRound();
      }
    } else {
      setState(() {
        _selectedOptionId = chosen.id;
        _feedbackText = 'دوبارہ کوشش کریں! 💪';
      });
    }
  }

  Future<void> _finishRound() async {
    setState(() => _savingScore = true);
    final total = _questionDeck.length;
    final starsEarned = _score == total
        ? 3
        : _score >= (total * 0.6).ceil()
            ? 2
            : _score > 0
                ? 1
                : 0;

    final updatedPlayer = await widget.backend.recordGameScore(
      player: widget.player,
      mode: widget.mode,
      score: _score,
      starsEarned: starsEarned,
      totalQuestions: total,
    );

    if (!mounted) return;
    setState(() => _savingScore = false);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 52)),
              const SizedBox(height: 8),
              const Text(
                'بہت خوب!',
                textDirection: TextDirection.rtl,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'آپ کا اسکور: $_score / $total',
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      i < starsEarned ? Icons.star_rounded : Icons.star_border_rounded,
                      color: const Color(0xFFFFB703),
                      size: 44,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(updatedPlayer);
                  },
                  child: const Text('واپس ہوم پر جائیں'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _questionDeck.length;
    final progress = (_currentIndex + 1) / total;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.mode.urduTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '⭐ $_score',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  backgroundColor: Colors.grey.shade200,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'سوال ${_currentIndex + 1} از $total',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                decoration: BoxDecoration(
                  color: _target.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _target.color.withValues(alpha: 0.45),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(_target.emoji, style: const TextStyle(fontSize: 68)),
                    const SizedBox(height: 10),
                    Text(
                      widget.mode == UrduGameMode.letterMatch
                          ? 'یہ تصویر کس حرف سے شروع ہوتی ہے؟'
                          : 'اس تصویر کا درست اردو لفظ چنیں:',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.mode == UrduGameMode.letterMatch
                          ? '${_target.word} (${_target.romanHint})'
                          : 'حرف: ${_target.letter} (${_target.romanHint})',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AnimatedOpacity(
                opacity: _feedbackText.isEmpty ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: Text(
                  _feedbackText.isEmpty ? ' ' : _feedbackText,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: _answeredCorrectly
                        ? Colors.green.shade700
                        : Colors.orange.shade800,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.25,
                  children: _currentOptions.map((option) {
                    final isSelected = _selectedOptionId == option.id;
                    final isCorrect = option.id == _target.id;

                    Color bgColor = Colors.white;
                    Color borderColor = option.color.withValues(alpha: 0.5);
                    if (isSelected && isCorrect) {
                      bgColor = Colors.green.shade100;
                      borderColor = Colors.green;
                    } else if (isSelected && !isCorrect) {
                      bgColor = Colors.orange.shade100;
                      borderColor = Colors.orange;
                    }

                    return InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => _onOptionTap(option),
                      child: Ink(
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: borderColor, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            widget.mode == UrduGameMode.letterMatch
                                ? option.letter
                                : option.word,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontSize: widget.mode == UrduGameMode.letterMatch
                                  ? 46
                                  : 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade900,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
