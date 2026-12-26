/// Usuário autenticado — entidade de domínio, sem dependência de Supabase.
class AuthUser {
  final String id;
  final String? email;
  final String? fullName;
  final bool emailConfirmed;

  /// Provedor do login ('email', 'apple', 'google'…), usado na
  /// reautenticação antes de ações sensíveis (exclusão de conta).
  final String? provider;

  /// Conta tem identidade Apple (principal ou vinculada) — decide a
  /// revogação do Sign in with Apple na exclusão.
  final bool hasAppleIdentity;

  /// Username opcional pedido no cadastro e ainda não aplicado (metadado
  /// do próprio usuário — dado não confiável, validado no servidor).
  final String? requestedUsername;

  const AuthUser({
    required this.id,
    this.email,
    this.fullName,
    this.emailConfirmed = false,
    this.provider,
    this.hasAppleIdentity = false,
    this.requestedUsername,
  });
}
