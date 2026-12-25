/// Usuário autenticado — entidade de domínio, sem dependência de Supabase.
class AuthUser {
  final String id;
  final String? email;
  final String? fullName;
  final bool emailConfirmed;

  /// Provedor do login ('email', 'apple', 'google'…), usado na
  /// reautenticação antes de ações sensíveis (exclusão de conta).
  final String? provider;

  const AuthUser({
    required this.id,
    this.email,
    this.fullName,
    this.emailConfirmed = false,
    this.provider,
  });
}
