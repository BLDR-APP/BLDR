import 'dart:typed_data';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/club/domain/repositories/club_workout_repository.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/profile_hub_repository.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/user_timezone_repository.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_session.dart';
import 'package:bldr_fitness/features/workouts/domain/repositories/workout_session_repository.dart';

WorkoutSession sessionAt(String id, DateTime completedAt, {int seconds = 3600}) =>
    WorkoutSession(
      id: id,
      name: 'Treino',
      startedAt: completedAt.subtract(Duration(seconds: seconds)),
      completedAt: completedAt,
      totalDurationSeconds: seconds,
    );

class FakePersonal implements WorkoutSessionRepository {
  final List<WorkoutSession> sessions;
  Failure? failure;
  FakePersonal(this.sessions);

  @override
  Future<Result<List<WorkoutSession>>> history({
    String? userId,
    bool completedOnly = false,
    int limit = 20,
  }) async {
    if (failure != null) return Result.failure(failure!);
    return Result.success(sessions.take(limit).toList());
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeClub implements ClubWorkoutRepository {
  final List<WorkoutSession> sessions;
  FakeClub(this.sessions);

  @override
  Future<Result<List<WorkoutSession>>> userWorkouts({
    bool completedOnly = false,
    int limit = 20,
  }) async =>
      Result.success(sessions.take(limit).toList());

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeTimezone implements UserTimezoneRepository {
  final String? tz;
  FakeTimezone(this.tz);
  @override
  Future<Result<String?>> getTimezone(String userId) async => Result.success(tz);
  @override
  Future<Result<void>> syncTimezone(String userId, String timezone) async =>
      const Result.success(null);
}

class FakeProfileHubRepository implements ProfileHubRepository {
  ProfileIdentity identityValue;
  Failure? identityFailure;
  Failure? updateFailure;
  Set<String> takenUsernames;
  ProfileProgression progressionValue;
  List<ProfileAchievement> achievementList;
  Map<FollowListKind, Result<List<FollowEntry>>> follows;
  Duration latency;
  final List<Map<String, String?>> updates = [];
  int uploads = 0;
  final List<String?> followCalls = [];
  int removals = 0;

  FakeProfileHubRepository({
    this.identityValue = const ProfileIdentity(
      id: 'u1',
      fullName: 'Gabriel Lima',
      username: 'gabriel',
      bio: 'Performance, treino e evolução.',
    ),
    this.identityFailure,
    this.updateFailure,
    this.takenUsernames = const {'ocupado'},
    this.progressionValue =
        const ProfileProgression(xpTotal: 12666, rankPosition: 8),
    this.achievementList = const [
      ProfileAchievement(name: 'Iniciante', unlocked: true),
      ProfileAchievement(name: 'Consistente', unlocked: true),
      ProfileAchievement(name: 'Veterano', unlocked: true),
      ProfileAchievement(name: 'Centurião'),
    ],
    Map<FollowListKind, Result<List<FollowEntry>>>? follows,
    this.latency = Duration.zero,
  }) : follows = follows ??
            {
              FollowListKind.followers: const Result.success([
                FollowEntry(userId: 'a', username: 'ana', fullName: 'Ana Souza'),
                FollowEntry(userId: 'b', username: 'bruno', fullName: 'Bruno'),
              ]),
              FollowListKind.following: const Result.success([]),
            };

  Future<void> _wait() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  @override
  Future<Result<ProfileIdentity>> identity() async {
    await _wait();
    if (identityFailure != null) return Result.failure(identityFailure!);
    return Result.success(identityValue);
  }

  @override
  Future<Result<ProfileIdentity>> updateIdentity({
    required String fullName,
    String? username,
    String? bio,
  }) async {
    await _wait();
    updates.add({'fullName': fullName, 'username': username, 'bio': bio});
    if (updateFailure != null) return Result.failure(updateFailure!);
    identityValue = ProfileIdentity(
      id: identityValue.id,
      fullName: fullName,
      username: username ?? identityValue.username,
      avatarUrl: identityValue.avatarUrl,
      bio: identityValue.bioSupported ? bio : null,
      bioSupported: identityValue.bioSupported,
    );
    return Result.success(identityValue);
  }

  @override
  Future<Result<bool>> isUsernameAvailable(String username) async =>
      Result.success(!takenUsernames.contains(username));

  @override
  Future<Result<String>> uploadAvatar(Uint8List bytes, String extension) async {
    uploads++;
    return const Result.success('https://example.test/a.png');
  }

  @override
  Future<Result<void>> removeAvatar() async {
    removals++;
    return const Result.success(null);
  }

  @override
  Future<Result<ProfileProgression>> progression(String userId) async {
    await _wait();
    return Result.success(progressionValue);
  }

  @override
  Future<Result<List<ProfileAchievement>>> achievements(String userId) async {
    await _wait();
    return Result.success(achievementList);
  }

  @override
  Future<Result<List<FollowEntry>>> followList(String userId, FollowListKind kind,
      {int limit = kFollowPageSize, FollowEntry? after}) async {
    await _wait();
    followCalls.add(after?.userId);
    final r = follows[kind]!;
    final all = r.valueOrNull;
    if (all == null) return r;
    final start = after == null
        ? 0
        : all.indexWhere((e) => e.userId == after.userId) + 1;
    return Result.success(all.skip(start).take(limit).toList());
  }
}
