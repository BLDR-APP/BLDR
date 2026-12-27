import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_evolution.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_schedule.dart';
import 'package:bldr_fitness/features/sports/domain/repositories/sports_repository.dart';

/// Histórico unificado (Suas atividades, Rotas, Hub). Remove duplicidades
/// pela chave tabela+id e ordena do mais recente.
class GetSportActivities {
  final SportsRepository _repo;
  const GetSportActivities(this._repo);

  /// Janela máxima: 1 ano (Evolução 1A + período anterior de comparação).
  static const int maxDays = 730;

  Future<Result<List<SportActivity>>> call({int days = 365, DateTime? now}) async {
    final n = now ?? DateTime.now();
    final d = days.clamp(1, maxDays);
    final r = await _repo.activities(since: n.subtract(Duration(days: d)));
    return r.map(dedupeAndSort);
  }

  static List<SportActivity> dedupeAndSort(List<SportActivity> list) {
    final seen = <String>{};
    final out = <SportActivity>[];
    for (final a in list) {
      if (seen.add(a.key)) out.add(a);
    }
    out.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return out;
  }
}

class GetSportEvolution {
  final GetSportActivities _activities;
  const GetSportEvolution(this._activities);

  Future<Result<SportEvolution>> call(EvolutionPeriod period, {DateTime? now}) async {
    final n = now ?? DateTime.now();
    final r = await _activities(days: period.days * 2 + 1, now: n);
    return r.map((list) => EvolutionCalculator.compute(list, period, n));
  }
}

class SaveGpsActivity {
  final SportsRepository _repo;
  const SaveGpsActivity(this._repo);

  Future<Result<void>> call(GpsActivityInput input) {
    if (!input.kind.isGps) {
      return Future.value(const Result.failure(
          ValidationFailure('Modalidade inválida para atividade com GPS.')));
    }
    if (input.durationSeconds <= 0 || input.distanceMeters < 0) {
      return Future.value(const Result.failure(
          ValidationFailure('Atividade sem duração não pode ser salva.')));
    }
    return _repo.saveGpsActivity(input);
  }
}

class SaveRoundSession {
  final SportsRepository _repo;
  const SaveRoundSession(this._repo);

  Future<Result<void>> call(RoundSessionInput input) {
    if (input.roundsCompleted < 0 ||
        input.roundsCompleted > input.roundsPlanned ||
        input.totalSec <= 0) {
      return Future.value(const Result.failure(
          ValidationFailure('Sessão do Round Timer inválida.')));
    }
    return _repo.saveRoundSession(input);
  }
}

class DeleteSportActivity {
  final SportsRepository _repo;
  const DeleteSportActivity(this._repo);
  Future<Result<void>> call(SportActivity a) => _repo.deleteActivity(a);
}

// ── Agenda ───────────────────────────────────────────────────────────────

class GetSportSchedule {
  final SportsRepository _repo;
  const GetSportSchedule(this._repo);

  /// Itens do mês de [month] (fuso local), ordenados por horário.
  Future<Result<List<ScheduledSport>>> call(DateTime month) async {
    final from = DateTime(month.year, month.month);
    final to = DateTime(month.year, month.month + 1);
    final r = await _repo.schedule(from: from, to: to);
    return r.map((l) => [...l]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt)));
  }
}

class SaveSportSchedule {
  final SportsRepository _repo;
  const SaveSportSchedule(this._repo);

  /// Cria ([id] nulo) ou edita. Falha de validação → [ValidationFailure]
  /// com o código em `cause` para a UI traduzir.
  Future<Result<ScheduledSport>> call(ScheduleInput input,
      {String? id, DateTime? now}) {
    final err = input.validate(now ?? DateTime.now());
    if (err != null) {
      return Future.value(Result.failure(ValidationFailure(err.name, cause: err)));
    }
    final n = input.normalized();
    return id == null ? _repo.createSchedule(n) : _repo.updateSchedule(id, n);
  }
}

class SetSportScheduleStatus {
  final SportsRepository _repo;
  const SetSportScheduleStatus(this._repo);
  Future<Result<void>> call(String id, ScheduleStatus s) =>
      _repo.setScheduleStatus(id, s);
}

class DeleteSportSchedule {
  final SportsRepository _repo;
  const DeleteSportSchedule(this._repo);
  Future<Result<void>> call(String id) => _repo.deleteSchedule(id);
}

// ── Rotas favoritas ──────────────────────────────────────────────────────

class GetFavoriteRouteIds {
  final SportsRepository _repo;
  const GetFavoriteRouteIds(this._repo);
  Future<Result<Set<String>>> call() => _repo.favoriteRouteIds();
}

class SetRouteFavorite {
  final SportsRepository _repo;
  const SetRouteFavorite(this._repo);
  Future<Result<void>> call(String activityId, bool favorite) =>
      _repo.setRouteFavorite(activityId, favorite);
}
