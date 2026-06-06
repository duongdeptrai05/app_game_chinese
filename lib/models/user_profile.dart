class UserProfile {
  final String uid;
  final String username;
  final String email;
  final int streak;
  final int level;
  final int coins;
  final bool isDarkMode;
  final DateTime? lastStudyDate;

  const UserProfile({
    required this.uid,
    required this.username,
    required this.email,
    this.streak = 0,
    this.level = 1,
    this.coins = 100,
    this.isDarkMode = false,
    this.lastStudyDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'streak': streak,
      'level': level,
      'coins': coins,
      'isDarkMode': isDarkMode,
      if (lastStudyDate != null) 'lastStudyDate': lastStudyDate!.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    return UserProfile(
      uid: uid,
      username: map['username'] as String? ?? '',
      email: map['email'] as String? ?? '',
      streak: (map['streak'] as num?)?.toInt() ?? 0,
      level: (map['level'] as num?)?.toInt() ?? 1,
      coins: (map['coins'] as num?)?.toInt() ?? 100,
      isDarkMode: map['isDarkMode'] as bool? ?? false,
      lastStudyDate: map['lastStudyDate'] != null
          ? DateTime.tryParse(map['lastStudyDate'].toString())
          : null,
    );
  }

  UserProfile copyWith({
    String? username,
    String? email,
    int? streak,
    int? level,
    int? coins,
    bool? isDarkMode,
    DateTime? lastStudyDate,
  }) {
    return UserProfile(
      uid: uid,
      username: username ?? this.username,
      email: email ?? this.email,
      streak: streak ?? this.streak,
      level: level ?? this.level,
      coins: coins ?? this.coins,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
    );
  }
}
