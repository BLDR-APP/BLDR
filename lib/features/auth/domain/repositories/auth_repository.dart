import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_v2_outcomes.dart';

/// Contrato de autenticação do app.
///
/// A implementação (data/) fala com o Supabase; o domínio só conhece
/// [AuthUser], [Result] e este contrato.
abstract class AuthRepository {
  /// Usuário logado no momento, ou `null`.
  AuthUser? get currentUser;

  bool get isAuthenticated;

  /// Emite o usuário a cada mudança de sessão (login, logout, refresh).
  Stream<AuthUser?> get authStateChanges;

  Future<Result<AuthUser>> signIn({
    required String email,
    required String password,
  });

  /// Cadastro com e-mail/senha. Retorna o usuário criado (pode estar com
  /// e-mail ainda não confirmado).
  Future<Result<AuthUser>> signUp({
    required String email,
    required String password,
    required String fullName,
    String? emailRedirectTo,
    Map<String, dynamic>? additionalData,
  });

  Future<Result<void>> signOut();

  Future<Result<void>> signInWithApple();

  Future<Result<void>> signInWithGoogle();

  Future<Result<void>> resendConfirmationEmail({
    required String email,
    required String emailRedirectTo,
  });

  /// Confirma o cadastro com o código de 6 dígitos do e-mail de confirmação
  /// (OTP nativo do Supabase, tipo `email` — `signup` está deprecated).
  /// Abre a sessão do usuário.
  Future<Result<AuthUser>> verifySignupOtp({
    required String email,
    required String token,
  });

  /// Envia código OTP de 6 dígitos para redefinição de senha.
  Future<Result<void>> sendPasswordResetOtp(String email);

  /// Verifica o OTP e abre sessão de recuperação.
  Future<Result<AuthUser>> verifyPasswordResetOtp({
    required String email,
    required String token,
  });

  /// Troca a senha do usuário autenticado.
  Future<Result<void>> updatePassword(String newPassword);

  /// Exclui a conta via edge function e encerra a sessão.
  Future<Result<void>> deleteAccount();

  /// E-mail lembrado do último login por e-mail/senha (só o e-mail; nunca
  /// senha). Limpo no logout explícito.
  Future<String?> rememberedEmail();

  /// Aplica, no máximo uma vez, o username opcional escolhido no cadastro
  /// (metadado `requested_username`). Nunca sobrescreve um username já
  /// definido; validação de formato e unicidade no servidor.
  Future<Result<UsernameClaimOutcome>> claimRequestedUsername();

  /// Obtém um authorization_code Apple novo para revogação, sem trocar a
  /// sessão (conta com Apple vinculado cujo login principal é outro).
  Future<Result<void>> prepareAppleRevocation();

  /// Revoga o Sign in with Apple do usuário logado com o código da
  /// reautenticação/autorização recente. Nunca lança; nunca bloqueia a
  /// exclusão.
  Future<AppleRevocationStatus> revokeAppleAuthorization();
}
