/// Represents a child player's profile and star total.
class PlayerProfile {
  const PlayerProfile({
    required this.id,
    required this.name,
    required this.avatar,
    required this.totalStars,
    required this.gamesPlayed,
  });

  final String id;
  final String name;
  final String avatar;
  final int totalStars;
  final int gamesPlayed;

  PlayerProfile copyWith({
    String? id,
    String? name,
    String? avatar,
    int? totalStars,
    int? gamesPlayed,
  }) {
    return PlayerProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      totalStars: totalStars ?? this.totalStars,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
    );
  }

  factory PlayerProfile.fromJson(Map<String, dynamic> json) {
    return PlayerProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      avatar: (json['avatar'] as String?) ?? '🐼',
      totalStars: (json['total_stars'] as num?)?.toInt() ?? 0,
      gamesPlayed: (json['games_played'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'total_stars': totalStars,
      'games_played': gamesPlayed,
    };
  }
}
