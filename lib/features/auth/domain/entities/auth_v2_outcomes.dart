/// Resultado da aplicação do username pedido no cadastro (C1).
enum UsernameClaimOutcome {
  /// Nada pendente (sem username pedido).
  none,

  /// Username aplicado ao perfil.
  applied,

  /// O perfil já tinha username — preservado, pedido descartado.
  alreadySet,

  /// Em uso por outra conta — pedido descartado, usuário avisado.
  taken,

  /// Formato inválido — pedido descartado, usuário avisado.
  invalid,

  /// Perfil ainda não existe (nasce no onboarding) ou falha transitória:
  /// pedido mantido para a próxima tentativa.
  pending,
}

/// Resultado da revogação do Sign in with Apple na exclusão (BL-19/BL-35).
enum AppleRevocationStatus {
  /// Conta sem identidade Apple: nada a revogar.
  notApplicable,

  /// Revogada pela Apple.
  revoked,

  /// Conta Apple, mas sem código válido, credenciais não configuradas,
  /// identidade divergente ou falha da Apple: orientar revogação manual.
  manualRequired,
}
