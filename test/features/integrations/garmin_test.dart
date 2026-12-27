import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/features/integrations/data/datasources/garmin_datasource.dart';
import 'package:bldr_fitness/features/integrations/data/repositories/garmin_repository_impl.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/garmin_usecases.dart';

class FakeGarminDatasource implements GarminDatasource {
  final Map<String, Object> responses; // action → Map ou Exception
  final calls = <String, Map<String, dynamic>>{};
  FakeGarminDatasource(this.responses);

  @override
  Future<Map<String, dynamic>> call(String action,
      [Map<String, dynamic> extra = const {}]) async {
    calls[action] = extra;
    final r = responses[action];
    if (r is Exception) throw r;
    return Map<String, dynamic>.from(r as Map);
  }

  @override
  String? get userId => 'u1';
  final summaries = <Map<String, dynamic>>[];
  Map<String, dynamic>? consentRow;
  final rows = <String, Map<String, dynamic>?>{};
  @override
  Future<List<Map<String, dynamic>>> healthSummaries(
          String userId, String fromDate, String toDate) async =>
      summaries;
  @override
  Future<Map<String, dynamic>?> aiConsent(String userId,
          {String purpose = 'havok_personalized_inference'}) async =>
      purpose == 'havok_personalized_inference' ? consentRow : rows[purpose];
  @override
  Future<void> upsertAiConsent(String userId,
      {required bool granted,
      required String policyVersion,
      String purpose = 'havok_personalized_inference'}) async {
    final row = {
      'policy_version': policyVersion,
      'granted_at': '2026-12-26T00:00:00Z',
      'revoked_at': granted ? null : '2026-12-26T01:00:00Z',
    };
    if (purpose == 'havok_personalized_inference') {
      consentRow = row;
    } else {
      rows[purpose] = row;
    }
  }
}

void main() {
  group('garminCallbackResult (CSRF)', () {
    const ok = 'bldr://garmin/callback?result=connected&state=s';
    test('aceita só bldr://garmin com state igual', () {
      expect(garminCallbackResult(ok, 's'), GarminCallbackResult.connected);
      expect(garminCallbackResult(ok, 'x'), isNull);
      expect(
          garminCallbackResult(
              'bldr://whoop/callback?result=connected&state=s', 's'),
          isNull);
      expect(
          garminCallbackResult('bldr://garmin/callback?state=s', 's'), isNull);
    });
    test('mapeia cancelamento, expiração, conflito e falha', () {
      for (final r in GarminCallbackResult.values) {
        expect(
            garminCallbackResult(
                'bldr://garmin/callback?result=${r.name}&state=s', 's'),
            r);
      }
      expect(garminCallbackResult('bldr://garmin/callback?result=invalid', 's'),
          GarminCallbackResult.failed);
      expect(garminCallbackMessage(GarminCallbackResult.connected), isNull);
      expect(garminCallbackMessage(GarminCallbackResult.expired),
          contains('expirada'));
      expect(garminCallbackMessage(null), isNotNull);
    });
    test('o retorno não carrega code nem token', () {
      expect(garminCallbackResult('bldr://garmin/callback?code=c&state=s', 's'),
          isNull);
    });
  });

  group('GarminStatus', () {
    test('lê o estado real da função', () {
      final s = GarminStatus.fromJson({
        'configured': true,
        'connected': true,
        'status': 'reauth_required',
        'permissions': ['ACTIVITY_EXPORT', 1],
      });
      expect(s.connected, isTrue);
      expect(s.reauthRequired, isTrue);
      expect(s.permissions, ['ACTIVITY_EXPORT']);
    });
  });

  group('GarminRepositoryImpl', () {
    test('função não configurada (503) → indisponível, não erro', () async {
      final repo = GarminRepositoryImpl(FakeGarminDatasource({
        'status': const FunctionException(status: 503),
      }));
      final r = await GetGarminStatus(repo)();
      expect(r.valueOrNull?.configured, isFalse);
      expect(r.valueOrNull?.connected, isFalse);
    });

    test('start devolve URL e state; exchange envia code e state', () async {
      final ds = FakeGarminDatasource({
        'start': {
          'authorize_url': 'https://connect.garmin.com/oauth2Confirm?x=1',
          'state': 'st'
        },
        'exchange': {'connected': true},
      });
      final repo = GarminRepositoryImpl(ds);
      final a = (await StartGarminConnection(repo)()).valueOrNull!;
      expect(a.state, 'st');
      expect(a.authorizeUrl.host, 'connect.garmin.com');
      final done =
          await CompleteGarminConnection(repo)(code: 'c', state: a.state);
      expect(done.failureOrNull, isNull);
      expect(ds.calls['exchange'], {'code': 'c', 'state': 'st'});
    });

    test('erro da função vira Failure com a mensagem pt-BR dela', () async {
      final repo = GarminRepositoryImpl(FakeGarminDatasource({
        'disconnect': const FunctionException(status: 502, details: {
          'error':
              'Não foi possível revogar o acesso na Garmin. Tente novamente.'
        }),
      }));
      final r = await DisconnectGarmin(repo)();
      expect(r.failureOrNull?.message, contains('revogar'));
    });
  });

  group('Garmin → HAVOK interno: consentimento separado', () {
    test('conceder interno não concede IA externa (e vice-versa)', () async {
      final ds = FakeGarminDatasource({});
      final repo = GarminRepositoryImpl(ds);
      await SetGarminInternalConsent(repo)(granted: true);
      expect((await GetGarminInternalConsent(repo)()).valueOrNull?.active,
          isTrue);
      expect((await GetGarminAiConsent(repo)()).valueOrNull, isNull);
      expect(ds.rows['havok_internal_analytics']?['policy_version'],
          garminInternalPolicyVersion);
    });

    test('revogação do interno é efetiva', () async {
      final ds = FakeGarminDatasource({});
      final repo = GarminRepositoryImpl(ds);
      await SetGarminInternalConsent(repo)(granted: true);
      await SetGarminInternalConsent(repo)(granted: false);
      expect((await GetGarminInternalConsent(repo)()).valueOrNull?.active,
          isFalse);
    });
  });
}
