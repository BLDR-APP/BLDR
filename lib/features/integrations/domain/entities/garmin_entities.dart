/// Estado REAL da conexão Garmin, vindo de `garmin-auth` (action status).
/// `configured = false` enquanto os secrets do Garmin Developer Portal não
/// estão no Supabase: a UI mostra "Em breve", nunca uma conexão simulada.
class GarminStatus {
  final bool configured;
  final bool connected;
  final bool reauthRequired;
  final List<String> permissions;

  /// Momento do último PUSH com dados recebido pelo backend (null = nunca,
  /// ou backend anterior à Rev 2.1). Nunca é "atualizado hoje" inventado.
  final DateTime? lastDataAt;

  const GarminStatus({
    required this.configured,
    required this.connected,
    this.reauthRequired = false,
    this.permissions = const [],
    this.lastDataAt,
  });

  static const unavailable = GarminStatus(configured: false, connected: false);

  factory GarminStatus.fromJson(Map<String, dynamic> json) => GarminStatus(
        configured: json['configured'] == true,
        connected: json['connected'] == true,
        reauthRequired: json['status'] == 'reauth_required',
        permissions: [
          for (final p in (json['permissions'] as List? ?? const []))
            if (p is String) p,
        ],
        lastDataAt: json['last_data_at'] is String
            ? DateTime.tryParse(json['last_data_at'] as String)
            : null,
      );
}

/// Início do OAuth2 PKCE: URL de autorização + state guardado no servidor.
class GarminAuthorization {
  final Uri authorizeUrl;
  final String state;
  const GarminAuthorization(this.authorizeUrl, this.state);
}

/// Resultado devolvido por `garmin-oauth-callback` (redirect HTTPS da
/// Garmin → 302 para `bldr://garmin/callback?result=…&state=…`). O code e os
/// tokens ficam só no servidor.
enum GarminCallbackResult { connected, denied, expired, conflict, failed }

/// Lê o retorno; null se não for do Garmin ou se o state não bater (CSRF).
GarminCallbackResult? garminCallbackResult(
    String callbackUrl, String expectedState) {
  final uri = Uri.tryParse(callbackUrl);
  if (uri == null || uri.scheme != 'bldr' || uri.host != 'garmin') return null;
  final result = uri.queryParameters['result'];
  if (result == 'invalid') return GarminCallbackResult.failed;
  if (uri.queryParameters['state'] != expectedState) return null;
  for (final r in GarminCallbackResult.values) {
    if (r.name == result) return r;
  }
  return null;
}

/// Mensagem pt-BR pronta para a UI; null quando conectou.
String? garminCallbackMessage(GarminCallbackResult? r) => switch (r) {
      GarminCallbackResult.connected => null,
      GarminCallbackResult.denied =>
        'A Garmin não autorizou a conexão. Tente novamente.',
      GarminCallbackResult.expired =>
        'Sessão de conexão expirada. Tente novamente.',
      GarminCallbackResult.conflict =>
        'Esta conta Garmin já está conectada a outro usuário BLDR.',
      GarminCallbackResult.failed =>
        'Não foi possível concluir a conexão Garmin. Tente novamente.',
      null => 'Autorização Garmin não concluída.',
    };
