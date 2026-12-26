import 'package:bldr_fitness/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:bldr_fitness/services/progress_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _Service implements ProgressService {
  final List<Map<String, dynamic>> rows;
  _Service(this.rows);

  @override
  Future<List<Map<String, dynamic>>> getUserMeasurements({
    String? userId,
    String? measurementType,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  }) async =>
      rows;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('measurements descarta linha com value nulo em vez de convertê-la em 0',
      () async {
    final repo = ProgressRepositoryImpl(_Service([
      {
        'measurement_type': 'weight',
        'value': null,
        'unit': 'kg',
        'measured_at': '2026-02-05T00:00:00Z'
      },
      {
        'measurement_type': 'weight',
        'value': 80,
        'unit': 'kg',
        'measured_at': '2026-01-05T00:00:00Z'
      },
      {
        'measurement_type': 'weight',
        'value': 0,
        'unit': 'kg',
        'measured_at': '2026-01-06T00:00:00Z'
      },
    ]));
    final result = await repo.measurements();
    final values = result.valueOrNull!.map((m) => m.value).toList();
    expect(values, [80.0, 0.0]); // zero real é preservado
  });
}
