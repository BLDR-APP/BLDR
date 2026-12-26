import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_v2_outcomes.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';

/// Use cases de autenticação — um por operação de negócio.
///
/// Cada classe é registrada no get_it e chamada pela UI como função:
/// `final result = await getIt<SignIn>()(email: ..., password: ...);`

class GetCurrentUser {
  final AuthRepository _repository;
  const GetCurrentUser(this._repository);

  AuthUser? call() => _repository.currentUser;
}

class SignIn {
  final AuthRepository _repository;
  const SignIn(this._repository);

  Future<Result<AuthUser>> call({
    required String email,
    required String password,
  }) =>
      _repository.signIn(email: email, password: password);
}

class SignUp {
  final AuthRepository _repository;
  const SignUp(this._repository);

  Future<Result<AuthUser>> call({
    required String email,
    required String password,
    required String fullName,
    String? emailRedirectTo,
    Map<String, dynamic>? additionalData,
  }) =>
      _repository.signUp(
        email: email,
        password: password,
        fullName: fullName,
        emailRedirectTo: emailRedirectTo,
        additionalData: additionalData,
      );
}

class SignOut {
  final AuthRepository _repository;
  const SignOut(this._repository);

  Future<Result<void>> call() => _repository.signOut();
}

class SignInWithApple {
  final AuthRepository _repository;
  const SignInWithApple(this._repository);

  Future<Result<void>> call() => _repository.signInWithApple();
}

class SignInWithGoogle {
  final AuthRepository _repository;
  const SignInWithGoogle(this._repository);

  Future<Result<void>> call() => _repository.signInWithGoogle();
}

class ResendConfirmationEmail {
  final AuthRepository _repository;
  const ResendConfirmationEmail(this._repository);

  Future<Result<void>> call({
    required String email,
    required String emailRedirectTo,
  }) =>
      _repository.resendConfirmationEmail(
        email: email,
        emailRedirectTo: emailRedirectTo,
      );
}

class VerifySignupOtp {
  final AuthRepository _repository;
  VerifySignupOtp(this._repository);

  Future<Result<AuthUser>> call({
    required String email,
    required String token,
  }) =>
      _repository.verifySignupOtp(email: email.trim(), token: token.trim());
}

class SendPasswordResetOtp {
  final AuthRepository _repository;
  const SendPasswordResetOtp(this._repository);

  Future<Result<void>> call(String email) =>
      _repository.sendPasswordResetOtp(email);
}

class VerifyPasswordResetOtp {
  final AuthRepository _repository;
  const VerifyPasswordResetOtp(this._repository);

  Future<Result<AuthUser>> call({
    required String email,
    required String token,
  }) =>
      _repository.verifyPasswordResetOtp(email: email, token: token);
}

class UpdatePassword {
  final AuthRepository _repository;
  const UpdatePassword(this._repository);

  Future<Result<void>> call(String newPassword) =>
      _repository.updatePassword(newPassword);
}

/// Exclui a conta. Se a conta tem identidade Apple, tenta antes revogar o
/// Sign in with Apple (best-effort: nunca bloqueia a exclusão). Devolve o
/// status da revogação para a tela orientar a revogação manual (TN3194).
class DeleteAccount {
  final AuthRepository _repository;
  const DeleteAccount(this._repository);

  Future<Result<AppleRevocationStatus>> call() async {
    final hasApple = _repository.currentUser?.hasAppleIdentity ?? false;
    final revocation = hasApple
        ? await _repository.revokeAppleAuthorization()
        : AppleRevocationStatus.notApplicable;
    final deleted = await _repository.deleteAccount();
    final failure = deleted.failureOrNull;
    if (failure != null) return Result.failure(failure);
    return Result.success(revocation);
  }
}

/// Obtém autorização Apple para revogação (conta com Apple vinculado e
/// reautenticada por outro método). Cancelar não impede a exclusão.
class PrepareAppleRevocation {
  final AuthRepository _repository;
  const PrepareAppleRevocation(this._repository);

  Future<Result<void>> call() => _repository.prepareAppleRevocation();
}

/// Aplica o username pedido no cadastro (idempotente).
class ClaimRequestedUsername {
  final AuthRepository _repository;
  const ClaimRequestedUsername(this._repository);

  Future<Result<UsernameClaimOutcome>> call() async {
    if (_repository.currentUser?.requestedUsername == null) {
      return const Result.success(UsernameClaimOutcome.none);
    }
    return _repository.claimRequestedUsername();
  }
}

/// E-mail lembrado para pré-preencher o login.
class GetRememberedEmail {
  final AuthRepository _repository;
  const GetRememberedEmail(this._repository);

  Future<String?> call() => _repository.rememberedEmail();
}
