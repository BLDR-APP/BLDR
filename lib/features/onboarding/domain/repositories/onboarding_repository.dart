import 'package:bldr_fitness/core/errors/result.dart';

abstract class OnboardingRepository {
  /// Gera o plano semanal via HAVOK (edge function gerar-plano-havok).
  /// Payload schemaless — mesmo padrão de HavokRepository.
  Future<Result<Map<String, dynamic>>> generatePlan(
      Map<String, dynamic> onboardingData);

  /// Retorna o `onboarding_data` do perfil do usuário atual.
  Future<Result<Map<String, dynamic>>> getOnboardingData();

  /// Grava as metas nutricionais calculadas/geradas em `onboarding_data`
  /// (a mesma fonte que `NutritionGoalsRepository.getGoals` já lê —
  /// BACKLOG_FUNCIONAL.md B4).
  Future<Result<void>> saveNutritionGoals({
    required int calories,
    required int protein,
    required int carbs,
    required int fat,
  });

  /// Onboarding V2: grava `onboarding_data` (valores canônicos),
  /// `onboarding_completed = true` e, quando houver meta de peso,
  /// `target_weight_kg` (o card "Peso alvo" da Home lê essa coluna).
  /// Chamado ANTES do plano/Paywall: fechar o app depois não reinicia o
  /// onboarding.
  Future<Result<void>> completeOnboarding(
    Map<String, dynamic> onboardingData, {
    double? targetWeightKg,
  });
}
