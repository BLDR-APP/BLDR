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

/// Um dia Garmin normalizado (`garmin_health_summaries` agrupado por
/// `calendar_date`). Campo null = sem dado (nunca 0). Nomes e significado
/// Garmin: Body Battery, estresse Garmin e Sleep Score não equivalem a
/// métricas WHOOP.
class GarminDailyMetrics {
  final String date; // YYYY-MM-DD (calendarDate)
  final int? restingHeartRateBpm;
  final int? sleepScore;
  final int? sleepDurationMinutes;
  final int? bodyBattery;
  final int? averageStressLevel;
  final int? maxStressLevel;
  final int? steps;

  const GarminDailyMetrics({
    required this.date,
    this.restingHeartRateBpm,
    this.sleepScore,
    this.sleepDurationMinutes,
    this.bodyBattery,
    this.averageStressLevel,
    this.maxStressLevel,
    this.steps,
  });

  bool get isEmpty =>
      restingHeartRateBpm == null &&
      sleepScore == null &&
      sleepDurationMinutes == null &&
      bodyBattery == null &&
      averageStressLevel == null &&
      maxStressLevel == null &&
      steps == null;
}

/// Espelho de `garminDaysFromRows` (TS, gerar-resposta-havok/analytics/
/// garmin.ts). Linhas de outro usuário são descartadas.
List<GarminDailyMetrics> garminDaysFromRows(
    Iterable<Map<String, dynamic>> rows, String userId) {
  int? n(Object? v) => v is num && v.isFinite ? v.round() : null;
  final byDate = <String, Map<String, int?>>{};
  for (final row in rows) {
    if (row['user_id'] != userId) continue;
    final date = row['calendar_date'];
    if (date is! String) continue;
    final d = byDate.putIfAbsent(date, () => {});
    final m = row['metrics'] is Map
        ? Map<String, dynamic>.from(row['metrics'] as Map)
        : const <String, dynamic>{};
    switch (row['summary_type']) {
      case 'dailies':
        d['rhr'] = n(m['restingHeartRateInBeatsPerMinute']);
        d['avgStress'] = n(m['averageStressLevel']);
        d['maxStress'] = n(m['maxStressLevel']);
        d['steps'] = n(m['steps']);
      case 'sleeps':
        d['sleepScore'] = n(m['overallSleepScore']);
        final s = m['sleepDurationInSeconds'];
        d['sleepMin'] = s is num && s.isFinite ? (s / 60).round() : null;
      case 'stressDetails':
        final bb = m['bodyBattery'];
        d['bb'] = bb is Map ? n(bb['value']) : null;
    }
  }
  final dates = byDate.keys.toList()..sort();
  return [
    for (final date in dates)
      GarminDailyMetrics(
        date: date,
        restingHeartRateBpm: byDate[date]!['rhr'],
        sleepScore: byDate[date]!['sleepScore'],
        sleepDurationMinutes: byDate[date]!['sleepMin'],
        bodyBattery: byDate[date]!['bb'],
        averageStressLevel: byDate[date]!['avgStress'],
        maxStressLevel: byDate[date]!['maxStress'],
        steps: byDate[date]!['steps'],
      ),
  ];
}

/// Último valor conhecido de cada métrica do card (dia mais recente com o
/// dado). Nunca combina com outro provedor.
class GarminLatestMetrics {
  final int? bodyBattery;
  final int? restingHeartRateBpm;
  final int? sleepScore;
  const GarminLatestMetrics(
      {this.bodyBattery, this.restingHeartRateBpm, this.sleepScore});
  bool get isEmpty =>
      bodyBattery == null && restingHeartRateBpm == null && sleepScore == null;
  bool get isPartial =>
      !isEmpty &&
      (bodyBattery == null || restingHeartRateBpm == null || sleepScore == null);

  factory GarminLatestMetrics.from(List<GarminDailyMetrics> days) {
    int? last(int? Function(GarminDailyMetrics d) pick) {
      for (final d in days.reversed) {
        final v = pick(d);
        if (v != null) return v;
      }
      return null;
    }

    return GarminLatestMetrics(
      bodyBattery: last((d) => d.bodyBattery),
      restingHeartRateBpm: last((d) => d.restingHeartRateBpm),
      sleepScore: last((d) => d.sleepScore),
    );
  }
}

/// Versão do texto de consentimento de IA (AI Transparency Statement,
/// FRM-0952 §15.10). Precisa ser igual ao secret GARMIN_AI_POLICY_VERSION;
/// mudou o texto → nova versão → consentimento anterior deixa de valer.
const garminAiPolicyVersion = '2026-12-26';

/// Versão do texto do consentimento de processamento INTERNO (HAVOK + BAE,
/// sem IA externa). Deve bater com `GARMIN_INTERNAL_POLICY_VERSION`.
const garminInternalPolicyVersion = '2026-12-26';

/// Finalidades de consentimento Garmin — linhas separadas em
/// `wearable_ai_consents`; uma nunca implica a outra.
enum GarminConsentPurpose {
  /// Inferência por fornecedor externo de IA (bloqueada por contrato).
  externalAi('havok_personalized_inference', garminAiPolicyVersion),

  /// Cálculo pelo BLDR Analytics Engine e exibição no HAVOK, sem IA externa.
  internalAnalytics('havok_internal_analytics', garminInternalPolicyVersion);

  final String value;
  final String policyVersion;
  const GarminConsentPurpose(this.value, this.policyVersion);
}

/// Consentimento específico para o HAVOK usar dados Garmin. Conectar a
/// Garmin NÃO é consentimento para IA.
class GarminAiConsent {
  final String policyVersion;
  final DateTime grantedAt;
  final DateTime? revokedAt;
  final String expectedVersion;
  const GarminAiConsent(
      {required this.policyVersion,
      required this.grantedAt,
      this.revokedAt,
      this.expectedVersion = garminAiPolicyVersion});

  bool get active => revokedAt == null && policyVersion == expectedVersion;

  static GarminAiConsent? fromRow(Map<String, dynamic>? row,
      {String expectedVersion = garminAiPolicyVersion}) {
    if (row == null) return null;
    final granted = DateTime.tryParse('${row['granted_at']}');
    final version = row['policy_version'];
    if (granted == null || version is! String) return null;
    return GarminAiConsent(
      expectedVersion: expectedVersion,
      policyVersion: version,
      grantedAt: granted,
      revokedAt: row['revoked_at'] == null
          ? null
          : DateTime.tryParse('${row['revoked_at']}'),
    );
  }
}
