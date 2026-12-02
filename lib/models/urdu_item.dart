import 'package:flutter/material.dart';

/// Represents one Urdu alphabet learning card (letter, word, and emoji).
class UrduItem {
  const UrduItem({
    required this.id,
    required this.letter,
    required this.word,
    required this.romanHint,
    required this.emoji,
    required this.color,
    required this.sortOrder,
  });

  final int id;
  final String letter;
  final String word;
  final String romanHint;
  final String emoji;
  final Color color;
  final int sortOrder;

  factory UrduItem.fromJson(Map<String, dynamic> json) {
    return UrduItem(
      id: (json['id'] as num).toInt(),
      letter: json['letter'] as String,
      word: json['word'] as String,
      romanHint: (json['roman_hint'] as String?) ?? '',
      emoji: (json['emoji'] as String?) ?? '⭐',
      color: _parseHexColor((json['color_hex'] as String?) ?? '#FF9F1C'),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  static Color _parseHexColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    }
    return const Color(0xFFFF9F1C);
  }
}

/// Built-in Urdu alphabet & vocabulary deck used offline or before Supabase is configured.
const List<UrduItem> defaultUrduItems = [
  UrduItem(
    id: 1,
    letter: 'ا',
    word: 'انار',
    romanHint: 'Anaar',
    emoji: '🍎',
    color: Color(0xFFFF6B6B),
    sortOrder: 1,
  ),
  UrduItem(
    id: 2,
    letter: 'ب',
    word: 'بلی',
    romanHint: 'Billi',
    emoji: '🐱',
    color: Color(0xFF4ECDC4),
    sortOrder: 2,
  ),
  UrduItem(
    id: 3,
    letter: 'پ',
    word: 'پتنگ',
    romanHint: 'Patang',
    emoji: '🪁',
    color: Color(0xFFFF9F1C),
    sortOrder: 3,
  ),
  UrduItem(
    id: 4,
    letter: 'ت',
    word: 'تتلی',
    romanHint: 'Titli',
    emoji: '🦋',
    color: Color(0xFFA663CC),
    sortOrder: 4,
  ),
  UrduItem(
    id: 5,
    letter: 'ٹ',
    word: 'ٹماٹر',
    romanHint: 'Tamatar',
    emoji: '🍅',
    color: Color(0xFFE63946),
    sortOrder: 5,
  ),
  UrduItem(
    id: 6,
    letter: 'ج',
    word: 'جہاز',
    romanHint: 'Jahaz',
    emoji: '✈️',
    color: Color(0xFF3A86FF),
    sortOrder: 6,
  ),
  UrduItem(
    id: 7,
    letter: 'چ',
    word: 'چاند',
    romanHint: 'Chaand',
    emoji: '🌙',
    color: Color(0xFF8338EC),
    sortOrder: 7,
  ),
  UrduItem(
    id: 8,
    letter: 'د',
    word: 'درخت',
    romanHint: 'Darakht',
    emoji: '🌳',
    color: Color(0xFF2A9D8F),
    sortOrder: 8,
  ),
  UrduItem(
    id: 9,
    letter: 'ر',
    word: 'ریل گاڑی',
    romanHint: 'Rail Gaari',
    emoji: '🚂',
    color: Color(0xFFF77F00),
    sortOrder: 9,
  ),
  UrduItem(
    id: 10,
    letter: 'س',
    word: 'سیب',
    romanHint: 'Saib',
    emoji: '🍏',
    color: Color(0xFF52B788),
    sortOrder: 10,
  ),
  UrduItem(
    id: 11,
    letter: 'ش',
    word: 'شیر',
    romanHint: 'Sher',
    emoji: '🦁',
    color: Color(0xFFE07A5F),
    sortOrder: 11,
  ),
  UrduItem(
    id: 12,
    letter: 'ع',
    word: 'عینک',
    romanHint: 'Ainak',
    emoji: '👓',
    color: Color(0xFF457B9D),
    sortOrder: 12,
  ),
  UrduItem(
    id: 13,
    letter: 'ف',
    word: 'فوارہ',
    romanHint: 'Fawara',
    emoji: '⛲',
    color: Color(0xFF00B4D8),
    sortOrder: 13,
  ),
  UrduItem(
    id: 14,
    letter: 'ک',
    word: 'کتاب',
    romanHint: 'Kitaab',
    emoji: '📖',
    color: Color(0xFFF4A261),
    sortOrder: 14,
  ),
  UrduItem(
    id: 15,
    letter: 'گ',
    word: 'گلاب',
    romanHint: 'Gulaab',
    emoji: '🌹',
    color: Color(0xFFE63946),
    sortOrder: 15,
  ),
  UrduItem(
    id: 16,
    letter: 'م',
    word: 'مچھلی',
    romanHint: 'Machli',
    emoji: '🐟',
    color: Color(0xFF118AB2),
    sortOrder: 16,
  ),
  UrduItem(
    id: 17,
    letter: 'ہ',
    word: 'ہاتھی',
    romanHint: 'Haathi',
    emoji: '🐘',
    color: Color(0xFF6D597A),
    sortOrder: 17,
  ),
  UrduItem(
    id: 18,
    letter: 'ی',
    word: 'یکا',
    romanHint: 'Yakka',
    emoji: '🐎',
    color: Color(0xFFB56576),
    sortOrder: 18,
  ),
];
