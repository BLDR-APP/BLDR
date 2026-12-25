/// Dados do Profile HUB v2 (Figma 158:123).
class ProfileIdentity {
  final String id;
  final String fullName;
  final String? username;
  final String? avatarUrl;
  final String? email;
  final String? bio;

  /// `false` quando a coluna `bio` ainda não existe no banco (migration
  /// `20261118000035` não aplicada). Nesse caso a edição de bio fica desligada.
  final bool bioSupported;

  const ProfileIdentity({
    required this.id,
    required this.fullName,
    this.username,
    this.avatarUrl,
    this.email,
    this.bio,
    this.bioSupported = true,
  });

  ProfileIdentity copyWith({
    String? fullName,
    String? username,
    String? avatarUrl,
    bool clearAvatar = false,
    String? bio,
  }) =>
      ProfileIdentity(
        id: id,
        fullName: fullName ?? this.fullName,
        username: username ?? this.username,
        avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
        email: email,
        bio: bio ?? this.bio,
        bioSupported: bioSupported,
      );
}

/// Nível e XP (mesmos limiares da tela anterior).
class ProfileProgression {
  final int xpTotal;

  /// Posição no ranking público; 0 = fora do top 200 ou ranking oculto.
  final int rankPosition;

  const ProfileProgression({this.xpTotal = 0, this.rankPosition = 0});

  static const thresholds = {1: 0, 2: 1000, 3: 2500, 4: 5000, 5: 10000};

  int get level {
    var level = 1;
    for (final e in thresholds.entries) {
      if (xpTotal >= e.value) level = e.key;
    }
    return level;
  }

  int get levelStartXp => thresholds[level] ?? 0;
  int get nextLevelXp => thresholds[level + 1] ?? (levelStartXp + 10000);

  double get progress {
    final span = nextLevelXp - levelStartXp;
    if (span <= 0) return 1;
    return ((xpTotal - levelStartXp) / span).clamp(0.0, 1.0);
  }
}

class ProfileAchievement {
  final String name;
  final String? iconName;
  final String? category;
  final bool unlocked;

  const ProfileAchievement({
    required this.name,
    this.iconName,
    this.category,
    this.unlocked = false,
  });
}

class ProfileWorkoutTotals {
  final int workouts;
  final int totalSeconds;
  const ProfileWorkoutTotals({this.workouts = 0, this.totalSeconds = 0});
  int get hours => totalSeconds ~/ 3600;
}

/// Streak atual + melhor streak, calculados sobre o mesmo conjunto de dias.
class StreakSummary {
  final int current;
  final int best;

  /// `true` quando o histórico consultado bateu o limite de leitura: o melhor
  /// valor real pode ser maior ("pelo menos N").
  final bool bestIsLowerBound;

  /// Últimos 7 dias, do mais antigo (índice 0) até hoje (índice 6).
  final List<bool> lastSevenDays;

  /// Dia da semana (1 = segunda … 7 = domingo) de cada posição de
  /// [lastSevenDays].
  final List<int> lastSevenWeekdays;

  const StreakSummary({
    this.current = 0,
    this.best = 0,
    this.bestIsLowerBound = false,
    this.lastSevenDays = const [false, false, false, false, false, false, false],
    this.lastSevenWeekdays = const [1, 2, 3, 4, 5, 6, 7],
  });
}

enum FollowListKind { followers, following }

class FollowEntry {
  final String userId;
  final String? username;
  /// Nome público: apelido quando o usuário definiu um, senão o nome
  /// completo (decidido no servidor por `follow_list`).
  final String? fullName;

  /// Só vem quando a foto é pública (`photo_visibility = 'public'`).
  final String? avatarUrl;

  /// Momento do follow; junto com [userId] é o cursor da próxima página.
  final DateTime? followedAt;

  const FollowEntry({
    required this.userId,
    this.username,
    this.fullName,
    this.avatarUrl,
    this.followedAt,
  });

  String get displayName =>
      (fullName?.trim().isNotEmpty ?? false) ? fullName!.trim() : (username ?? '');
}
