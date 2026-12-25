import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';

enum ReauthMethod { password, apple, google }

/// Método de reautenticação = provedor do login atual.
ReauthMethod reauthMethodFor(String? provider) => switch (provider) {
      'apple' => ReauthMethod.apple,
      'google' => ReauthMethod.google,
      _ => ReauthMethod.password,
    };

/// Reautentica o usuário atual (sessão nova com `amr` recente, exigida pelo
/// backend da exclusão). Se o login trouxer OUTRA conta, encerra a sessão e
/// falha — a ação sensível nunca roda sobre a conta errada.
class ReauthenticateUser {
  final AuthRepository _repo;
  const ReauthenticateUser(this._repo);

  Future<Result<void>> call({
    required String expectedUserId,
    required ReauthMethod method,
    String? email,
    String? password,
  }) async {
    final Result<Object?> r = switch (method) {
      ReauthMethod.password => (email == null || (password ?? '').isEmpty)
          ? const Result.failure(ValidationFailure('Digite sua senha.'))
          : await _repo.signIn(email: email, password: password!),
      ReauthMethod.apple => await _repo.signInWithApple(),
      ReauthMethod.google => await _repo.signInWithGoogle(),
    };
    final failure = r.failureOrNull;
    if (failure != null) {
      return Result.failure(method == ReauthMethod.password &&
              failure is! ValidationFailure
          ? const AuthFailure('Senha incorreta. Tente novamente.')
          : failure);
    }
    if (_repo.currentUser?.id != expectedUserId) {
      await _repo.signOut();
      return const Result.failure(AuthFailure(
          'Entre com a mesma conta que você quer excluir.'));
    }
    return const Result.success(null);
  }
}
