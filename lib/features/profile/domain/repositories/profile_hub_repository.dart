import 'dart:typed_data';

import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';

abstract class ProfileHubRepository {
  Future<Result<ProfileIdentity>> identity();

  Future<Result<ProfileIdentity>> updateIdentity({
    required String fullName,
    String? username,
    String? bio,
  });

  Future<Result<bool>> isUsernameAvailable(String username);

  Future<Result<String>> uploadAvatar(Uint8List bytes, String extension);

  Future<Result<void>> removeAvatar();

  Future<Result<ProfileProgression>> progression(String userId);

  Future<Result<List<ProfileAchievement>>> achievements(String userId);

  /// Lista de seguidores/seguindo pela RPC `follow_list` (mesma regra de
  /// bloqueio de `follow_counts`).
  Future<Result<List<FollowEntry>>> followList(
    String userId,
    FollowListKind kind, {
    int limit = 100,
  });
}
