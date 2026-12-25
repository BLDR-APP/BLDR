import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/profile/data/datasources/supabase_profile_hub_datasource.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/profile_hub_repository.dart';

class ProfileHubRepositoryImpl implements ProfileHubRepository {
  final SupabaseProfileHubDatasource _ds;
  ProfileHubRepositoryImpl(this._ds);

  bool _bioSupported = true;

  static ProfileIdentity _identity(Map<String, dynamic> r) => ProfileIdentity(
        id: r['id'] as String,
        fullName: (r['full_name'] as String?) ?? '',
        username: r['username'] as String?,
        avatarUrl: r['avatar_url'] as String?,
        email: r['email'] as String?,
        bio: r['bio'] as String?,
        bioSupported: r['bio_supported'] == true,
      );

  @override
  Future<Result<ProfileIdentity>> identity() async {
    try {
      final row = await _ds.identity();
      _bioSupported = row['bio_supported'] == true;
      return Result.success(_identity(row));
    } catch (e) {
      return Result.failure(
          ServerFailure('Não foi possível carregar seu perfil.', cause: e));
    }
  }

  @override
  Future<Result<ProfileIdentity>> updateIdentity({
    required String fullName,
    String? username,
    String? bio,
  }) async {
    final updates = <String, dynamic>{'full_name': fullName};
    if (username != null) updates['username'] = username;
    final withBio = _bioSupported && bio != null;
    if (withBio) updates['bio'] = bio.isEmpty ? null : bio;
    try {
      final row = await _ds.updateIdentity(updates, withBio: _bioSupported);
      return Result.success(_identity(row));
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        return Result.failure(
            ValidationFailure('Este username já está em uso.', cause: e));
      }
      if (e.code == '23514') {
        return Result.failure(ValidationFailure(
            'A bio passou do limite de caracteres.', cause: e));
      }
      if (SupabaseProfileHubDatasource.isMissingColumn(e)) {
        _bioSupported = false;
        return Result.failure(ServerFailure(
            'A bio ainda não está disponível. Tente de novo mais tarde.',
            cause: e));
      }
      return Result.failure(
          ServerFailure('Não foi possível salvar seu perfil.', cause: e));
    } catch (e) {
      return Result.failure(
          NetworkFailure('Sem conexão. Suas alterações não foram salvas.', e));
    }
  }

  @override
  Future<Result<bool>> isUsernameAvailable(String username) async {
    try {
      return Result.success(await _ds.isUsernameAvailable(username));
    } catch (e) {
      return Result.failure(ServerFailure(
          'Não foi possível verificar o username.', cause: e));
    }
  }

  @override
  Future<Result<String>> uploadAvatar(Uint8List bytes, String extension) async {
    try {
      return Result.success(await _ds.uploadAvatar(bytes, extension));
    } catch (e) {
      return Result.failure(
          ServerFailure('Não foi possível enviar a foto.', cause: e));
    }
  }

  @override
  Future<Result<void>> removeAvatar() async {
    try {
      await _ds.removeAvatar();
      return const Result.success(null);
    } catch (e) {
      return Result.failure(
          ServerFailure('Não foi possível remover a foto.', cause: e));
    }
  }

  @override
  Future<Result<ProfileProgression>> progression(String userId) async {
    try {
      final results = await Future.wait([_ds.ranking(userId), _ds.rankingTop()]);
      final mine = results[0] as Map<String, dynamic>?;
      final top = results[1] as List<dynamic>;
      var pos = 0;
      for (var i = 0; i < top.length; i++) {
        if ((top[i] as Map)['user_id'] == userId) {
          pos = i + 1;
          break;
        }
      }
      return Result.success(ProfileProgression(
        xpTotal: (mine?['xp_total'] as num?)?.toInt() ?? 0,
        rankPosition: pos,
      ));
    } catch (e) {
      return Result.failure(
          ServerFailure('Não foi possível carregar seu nível.', cause: e));
    }
  }

  @override
  Future<Result<List<ProfileAchievement>>> achievements(String userId) async {
    try {
      final results = await Future.wait(
          [_ds.achievementCatalog(), _ds.unlockedAchievements(userId)]);
      final unlocked = {
        for (final r in results[1]) (r as Map)['achievement_name'] as String
      };
      return Result.success([
        for (final r in results[0])
          ProfileAchievement(
            name: (r as Map)['name'] as String,
            iconName: r['icon_name'] as String?,
            category: r['category'] as String?,
            unlocked: unlocked.contains(r['name']),
          ),
      ]);
    } catch (e) {
      return Result.failure(
          ServerFailure('Não foi possível carregar as conquistas.', cause: e));
    }
  }

  @override
  Future<Result<List<FollowEntry>>> followList(
    String userId,
    FollowListKind kind, {
    int limit = kFollowPageSize,
    FollowEntry? after,
  }) async {
    if (after != null && after.followedAt == null) {
      return const Result.success([]);
    }
    try {
      final rows = await _ds.followList(
          userId, kind == FollowListKind.followers ? 'followers' : 'following', limit,
          beforeAt: after?.followedAt, beforeId: after?.userId);
      return Result.success([
        for (final r in rows)
          FollowEntry(
            userId: (r as Map)['user_id'] as String,
            username: r['username'] as String?,
            fullName: r['display_name'] as String?,
            avatarUrl: r['avatar_url'] as String?,
            followedAt: DateTime.tryParse('${r['followed_at'] ?? ''}'),
          ),
      ]);
    } on PostgrestException catch (e) {
      // RPC ainda não aplicada (PGRST202 / 42883).
      if (e.code == 'PGRST202' || e.code == '42883') {
        return Result.failure(ServerFailure(
            'A lista ainda não está disponível.', cause: e));
      }
      return Result.failure(
          ServerFailure('Não foi possível carregar a lista.', cause: e));
    } catch (e) {
      return Result.failure(
          NetworkFailure('Sem conexão para carregar a lista.', e));
    }
  }
}
