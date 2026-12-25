/// Estado REAL da conexão Garmin, vindo de `garmin-auth` (action status).
/// `configured = false` enquanto os secrets do Garmin Developer Portal não
/// estão no Supabase: a UI mostra "Em breve", nunca uma conexão simulada.
class GarminStatus {
  final bool configured;
  final bool connected;
  final bool reauthRequired;
  final List<String> permissions;

  const GarminStatus({
    required this.configured,
    required this.connected,
    this.reauthRequired = false,
    this.permissions = const [],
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
      );
}

/// Início do OAuth2 PKCE: URL de autorização + state guardado no servidor.
class GarminAuthorization {
  final Uri authorizeUrl;
  final String state;
  const GarminAuthorization(this.authorizeUrl, this.state);
}

/// Callback `bldr://garmin/callback?code=…&state=…`. Retorna o `code` só se o
/// state bater (CSRF); senão null.
String? garminCallbackCode(String callbackUrl, String expectedState) {
  final uri = Uri.tryParse(callbackUrl);
  if (uri == null || uri.scheme != 'bldr' || uri.host != 'garmin') return null;
  final state = uri.queryParameters['state'];
  final code = uri.queryParameters['code'];
  if (state == null || state != expectedState) return null;
  if (code == null || code.isEmpty) return null;
  return code;
}
