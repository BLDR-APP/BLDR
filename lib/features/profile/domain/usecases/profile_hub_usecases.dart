import 'dart:typed_data';

import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/club/domain/repositories/club_workout_repository.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/profile_hub_repository.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/user_timezone_repository.dart';
import 'package:bldr_fitness/features/workouts/domain/repositories/workout_session_repository.dart';

/// Limite da bio (constraint `user_profiles_bio_length`). O mockup mostra 120;
/// 160 é divergência aprovada.
const int kProfileBioMaxLength = 160;

class GetProfileIdentity {
  final ProfileHubRepository _repo;
  const GetProfileIdentity(this._repo);
  Future<Result<ProfileIdentity>> call() => _repo.identity();
}

class UpdateProfileIdentity {
  final ProfileHubRepository _repo;
  const UpdateProfileIdentity(this._repo);

  static final _username = RegExp(r'^[a-z0-9._]{3,30}$');

  Future<Result<ProfileIdentity>> call({
    required String fullName,
    String? username,
    String? bio,
  }) async {
    final name = fullName.trim();
    if (name.length < 2) {
      return const Result.failure(
          ValidationFailure('Informe um nome com pelo menos 2 letras.'));
    }
    final user = username?.trim().toLowerCase();
    if (user != null && user.isNotEmpty && !_username.hasMatch(user)) {
      return const Result.failure(ValidationFailure(
          'Username: 3 a 30 caracteres, letras minúsculas, números, ponto ou _.'));
    }
    final cleanBio = bio?.trim();
    if (cleanBio != null && cleanBio.characters.length > kProfileBioMaxLength) {
      return const Result.failure(ValidationFailure(
          'A bio pode ter no máximo $kProfileBioMaxLength caracteres.'));
    }
    return _repo.updateIdentity(
      fullName: name,
      username: (user?.isEmpty ?? true) ? null : user,
      bio: cleanBio,
    );
  }
}

extension on String {
  // Conta grafemas aproximando por runas (emojis compostos contam > 1, como
  // `char_length` do Postgres conta code points).
  Iterable<int> get characters => runes;
}

class CheckUsernameAvailability {
  final ProfileHubRepository _repo;
  const CheckUsernameAvailability(this._repo);
  Future<Result<bool>> call(String username) =>
      _repo.isUsernameAvailable(username.trim().toLowerCase());
}

class UploadProfileAvatar {
  final ProfileHubRepository _repo;
  const UploadProfileAvatar(this._repo);
  Future<Result<String>> call(Uint8List bytes, String extension) =>
      _repo.uploadAvatar(bytes, extension);
}

class RemoveProfileAvatar {
  final ProfileHubRepository _repo;
  const RemoveProfileAvatar(this._repo);
  Future<Result<void>> call() => _repo.removeAvatar();
}

class GetProfileProgression {
  final ProfileHubRepository _repo;
  const GetProfileProgression(this._repo);
  Future<Result<ProfileProgression>> call(String userId) =>
      _repo.progression(userId);
}

class GetProfileAchievements {
  final ProfileHubRepository _repo;
  const GetProfileAchievements(this._repo);
  Future<Result<List<ProfileAchievement>>> call(String userId) =>
      _repo.achievements(userId);
}

class GetFollowList {
  final ProfileHubRepository _repo;
  const GetFollowList(this._repo);
  Future<Result<List<FollowEntry>>> call(String userId, FollowListKind kind,
          {FollowEntry? after}) =>
      _repo.followList(userId, kind, after: after);
}

/// Streak atual e melhor streak com **os mesmos critérios** de
/// `GetCurrentStreak`: treinos concluídos (pessoal + Club), dia no fuso do
/// usuário (padrão UTC), dias consecutivos. A atual conta de hoje para trás.
/// A melhor é a maior sequência no histórico lido.
class GetStreakSummary {
  final WorkoutSessionRepository _personal;
  final ClubWorkoutRepository _club;
  final UserTimezoneRepository? _timezoneRepository;
  final String? Function()? _userId;
  final DateTime Function() _now;

  /// Limite de leitura por fonte. Acima disso o melhor valor vira "pelo menos".
  static const int historyLimit = 1000;

  GetStreakSummary(
    this._personal,
    this._club, {
    UserTimezoneRepository? timezoneRepository,
    String? Function()? userId,
    DateTime Function()? now,
  })  : _timezoneRepository = timezoneRepository,
        _userId = userId,
        _now = now ?? DateTime.now;

  Future<Result<StreakSummary>> call() async {
    final personal =
        await _personal.history(completedOnly: true, limit: historyLimit);
    final pf = personal.failureOrNull;
    if (pf != null) return Result.failure(pf);
    final club = await _club.userWorkouts(completedOnly: true, limit: historyLimit);
    final cf = club.failureOrNull;
    if (cf != null) return Result.failure(cf);

    final timezone = await _resolveTimezone();
    final days = <DateTime>{};
    for (final w in [...personal.valueOrNull!, ...club.valueOrNull!]) {
      final d = _localDay(w.completedAt, timezone);
      if (d != null) days.add(d);
    }
    final today = _localDay(_now().toUtc(), timezone)!;
    final truncated = personal.valueOrNull!.length >= historyLimit ||
        club.valueOrNull!.length >= historyLimit;
    return Result.success(
        StreakRules.summarize(days, today, bestIsLowerBound: truncated));
  }

  Future<String> _resolveTimezone() async {
    final userId = _userId?.call();
    if (_timezoneRepository == null || userId == null) return 'UTC';
    final result = await _timezoneRepository.getTimezone(userId);
    final value = result.valueOrNull?.trim();
    return value?.contains('/') == true ? value! : 'UTC';
  }

  DateTime? _localDay(DateTime? timestamp, String timezone) {
    if (timestamp == null) return null;
    tz_data.initializeTimeZones();
    try {
      final local =
          tz.TZDateTime.from(timestamp.toUtc(), tz.getLocation(timezone));
      return DateTime(local.year, local.month, local.day);
    } catch (_) {
      final utc = timestamp.toUtc();
      return DateTime(utc.year, utc.month, utc.day);
    }
  }
}

/// Regras puras de sequência sobre dias-calendário locais (sem hora).
abstract final class StreakRules {
  static StreakSummary summarize(Set<DateTime> days, DateTime today,
      {bool bestIsLowerBound = false}) {
    final norm = {for (final d in days) DateTime(d.year, d.month, d.day)};
    final t = DateTime(today.year, today.month, today.day);

    var current = 0;
    var cursor = t;
    while (norm.contains(cursor)) {
      current++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    var best = 0;
    for (final d in norm) {
      final prev = DateTime(d.year, d.month, d.day - 1);
      if (norm.contains(prev)) continue; // não é início de sequência
      var len = 1;
      var next = DateTime(d.year, d.month, d.day + 1);
      while (norm.contains(next)) {
        len++;
        next = DateTime(next.year, next.month, next.day + 1);
      }
      if (len > best) best = len;
    }

    final last7 = <bool>[];
    final weekdays = <int>[];
    for (var i = 6; i >= 0; i--) {
      final d = DateTime(t.year, t.month, t.day - i);
      last7.add(norm.contains(d));
      weekdays.add(d.weekday);
    }

    return StreakSummary(
      current: current,
      best: best < current ? current : best,
      bestIsLowerBound: bestIsLowerBound,
      lastSevenDays: last7,
      lastSevenWeekdays: weekdays,
    );
  }
}
