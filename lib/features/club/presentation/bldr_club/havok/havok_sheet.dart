import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_havok_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_v2.dart';
import 'package:bldr_fitness/features/club/domain/usecases/havok_v2_usecases.dart';
import 'package:bldr_fitness/features/nutrition/domain/services/iqd_calculator.dart';
import 'package:bldr_fitness/features/subscription/presentation/paywall/club_paywall_sheet.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted_placeholders.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/resolve_club_access.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_markdown.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_garmin_insight_card.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_suggestions.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_thinking_signals.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_action.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_thread.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_memory_sheet.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_action_controller.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/workout_detail_screen.dart';
import 'package:bldr_fitness/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:bldr_fitness/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:bldr_fitness/features/progress/domain/usecases/progress_usecases.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/whoop_usecases.dart';
import 'package:bldr_fitness/features/workouts/domain/usecases/workout_usecases.dart';
import 'package:bldr_fitness/core/providers/locale_provider.dart';
import 'package:provider/provider.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// Rótulos legíveis por `originScreen` — usados na saudação, nos divisores
/// de sessão (HAVOK_SPEC.md §4.4) e para escolher as sugestões contextuais.
const Map<String, String> kHavokOriginLabels = {
  'dashboard': 'Dashboard',
  'workouts': 'Treinos',
  'nutrition': 'Nutrição',
  'progress': 'Progresso',
  'weekly_plan': 'Meu Plano',
  'club_treinos': 'Club · Treinos',
  'club_esportes': 'Club · Esportes',
  'club_comunidade': 'Club · Comunidade',
};

/// Sugestões iniciais por `originScreen` (localizadas). O Dashboard tem a
/// 3ª sugestão, de Nutrição.
List<String> havokInitialSuggestions(String originScreen, AppLocalizations l) =>
    switch (originScreen) {
      'nutrition' => [l.havok3_sugg_nutrition_1, l.havok3_sugg_nutrition_2],
      'progress' => [l.havok3_sugg_progress_1, l.havok3_sugg_progress_2],
      'weekly_plan' => [l.havok3_sugg_plan_1, l.havok3_sugg_plan_2],
      'workouts' => [l.havok3_sugg_workouts_1, l.havok3_sugg_workouts_2],
      'club_treinos' => [
          l.havok3_sugg_club_workouts_1,
          l.havok3_sugg_club_workouts_2
        ],
      'club_esportes' => [
          l.havok3_sugg_club_sports_1,
          l.havok3_sugg_club_sports_2
        ],
      'club_comunidade' => [
          l.havok3_sugg_club_community_1,
          l.havok3_sugg_club_community_2
        ],
      _ => [
          l.havok3_sugg_dashboard_1,
          l.havok3_sugg_dashboard_2,
          l.havok3_sugg_dashboard_3,
        ],
    };

/// Estado da resposta em andamento (56:22 Pensando → 56:131 Digitando).
enum HavokReplyPhase { idle, thinking, typing }

/// Abre o HAVOK v2 (Figma 63:29) sobre a tela atual. [startWithPhoto] abre
/// direto a escolha de foto (botão "Foto / IA" da Nutrição) — mesmo fluxo e
/// mesma contagem diária do servidor.
Future<void> showHavokSheet(BuildContext context,
    {required String originScreen, bool startWithPhoto = false}) {
  // Moldura própria do mockup 63:29 (fundo #060606, borda dourada, raio 42),
  // que diverge do BldrV2Sheet; o mockup vence (CLAUDE.md §Precedência).
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        HavokSheet(originScreen: originScreen, startWithPhoto: startWithPhoto),
  );
}

class HavokSheet extends StatefulWidget {
  final String originScreen;
  final bool startWithPhoto;

  const HavokSheet(
      {super.key, required this.originScreen, this.startWithPhoto = false});

  @override
  State<HavokSheet> createState() => _HavokSheetState();
}

/// Foto pronta para envio (já comprimida).
class _PendingImage {
  final Uint8List bytes;
  final String base64;
  const _PendingImage(this.bytes, this.base64);
}

class _HavokSheetState extends State<HavokSheet> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _speech = SpeechToText();

  bool _loading = true;
  bool _sending = false;
  HavokThread? _thread;
  List<HavokMessage> _messages = [];

  /// null = sugestões iniciais da tela de origem (localizadas no build).
  List<String>? _followUps;
  List<String> get _suggestions =>
      _followUps ??
      havokInitialSuggestions(
          widget.originScreen, AppLocalizations.of(context));

  HavokReplyPhase _phase = HavokReplyPhase.idle;
  HavokThinkingSignals _signals = HavokThinkingSignals.empty;
  int _sendRun = 0;
  String? _revealId;
  int _revealLen = 0;
  Timer? _revealTimer;
  final Map<String, int> _stoppedAt = {};

  /// Sinais analisados por resposta desta sessão (selo "Contexto analisado").
  final Map<String, List<HavokSignalKind>> _contextKinds = {};
  String? _error;

  /// Servidor decide o limite (429); aqui só refletimos.
  bool _isClub = false;
  int _dailyCount = 0;
  int _dailyLimit = HavokQuota.freeLimit;

  List<HavokV2ContextMetric> _metrics = const [];
  _PendingImage? _pendingImage;
  final Map<String, Uint8List> _sentImages = {};
  final Map<String, String> _loggedMeals = {};
  bool _speechReady = false;
  bool _listening = false;

  bool get _atLimit => !_isClub && _dailyCount >= _dailyLimit;
  int get _remaining => (_dailyLimit - _dailyCount).clamp(0, _dailyLimit);

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    _speech.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _startNewConversation() async {
    final result = await getIt<StartNewHavokThread>()(widget.originScreen);
    final thread = result.valueOrNull;
    if (!mounted) return;
    if (thread == null) {
      context.toast
          .error(AppLocalizations.of(context).havok_new_conversation_error);
      return;
    }
    setState(() {
      _thread = thread;
      _messages = [];
      _followUps = null;
    });
  }

  Future<void> _init() async {
    try {
      final results = await Future.wait([
        getIt<ResolveClubAccess>()(),
        getIt<GetHavokDailyCount>()(),
        getIt<GetOrCreateTodayThread>()(widget.originScreen),
      ]);

      final hasClubAccess =
          (results[0] as dynamic).valueOrNull as bool? ?? false;
      final count = (results[1] as dynamic).valueOrNull as int? ?? 0;
      final thread = (results[2] as dynamic).valueOrNull;

      if (thread == null) {
        throw Exception((results[2] as dynamic).failureOrNull?.message);
      }

      final messagesResult = await getIt<GetThreadMessages>()(thread.id);
      final messages = messagesResult.valueOrNull ?? [];

      if (mounted) {
        setState(() {
          _isClub = hasClubAccess;
          _dailyCount = count;
          _thread = thread;
          _messages = messages;
          _loading = false;
        });
        _scrollToEnd();
      }
      _loadLiveContext();
      if (widget.startWithPhoto && mounted && !_atLimit) _pickPhoto();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = AppLocalizations.of(context).havok_error_open;
          _loading = false;
        });
      }
    }
  }

  /// Live Context Card (63:68): kcal restantes, proteína que falta e IQD de
  /// hoje — dados reais já calculados pelos use cases da Nutrição.
  Future<void> _loadLiveContext() async {
    try {
      final l = AppLocalizations.of(context);
      final now = DateTime.now();
      final userId = getIt<GetCurrentUser>()()?.id;
      if (userId == null) return;
      final results = await Future.wait([
        getIt<GetDailySummary>()(now),
        getIt<GetNutritionGoals>()(userId),
        getIt<GetIqdWeeklyComparison>()(now, userId: userId),
      ]);
      final summary = (results[0] as dynamic).valueOrNull;
      final goals = (results[1] as dynamic).valueOrNull;
      final iqd = (results[2] as dynamic).valueOrNull as IqdWeeklyComparison?;
      if (!mounted || summary == null || goals == null) return;
      final kcalLeft =
          ((goals.calories as num) - (summary.totals.calories as num))
              .clamp(0, 99999)
              .round();
      final protLeft =
          ((goals.protein as num) - (summary.totals.protein as num))
              .clamp(0, 9999)
              .round();
      final metrics = <HavokV2ContextMetric>[
        HavokV2ContextMetric(
            l.havok2_ctx_remaining, l.havok2_ctx_kcal('$kcalLeft'),
            highlight: true),
        HavokV2ContextMetric(
            l.havok2_ctx_protein,
            protLeft > 0
                ? l.havok2_ctx_protein_left('$protLeft')
                : l.havok2_ctx_protein_done),
        if (iqd != null)
          HavokV2ContextMetric(
              l.havok2_ctx_iqd,
              l.havok2_ctx_iqd_value(
                  '${iqd.score.round()}',
                  switch (iqd.band) {
                    IqdBand.veryGood => l.nutri2_iqd_very_good,
                    IqdBand.regular => l.nutri2_iqd_regular,
                    IqdBand.poor => l.nutri2_iqd_poor,
                  })),
      ];
      setState(() => _metrics = metrics);
    } catch (_) {
      // Card é contexto opcional: sem dado, o HAVOK segue sem ele.
    }
  }

  /// Contexto real do usuário, montado com use cases já existentes
  /// (HAVOK_SPEC.md §2 — a camada 1 é SELECT, sem lógica nova). Passado
  /// direto para a edge function via body.context.
  Future<Map<String, dynamic>> _buildContext() async {
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));

    final Map<String, dynamic> ctx = {};

    try {
      final weekResult =
          await getIt<GetWeekCompletedWorkouts>()(weekStart, weekEnd);
      final week = weekResult.valueOrNull;
      final completed = (week?.personal.length ?? 0) + (week?.club.length ?? 0);
      ctx['workouts'] = {'completedThisWeek': completed};

      final planResult = await getIt<GetWeeklyPlanConfig>()();
      final plan = planResult.valueOrNull;
      ctx['planAdherence'] = {
        'plannedThisWeek': plan?.frequencyDays ?? 0,
        'completedThisWeek': completed,
      };
    } catch (_) {}

    try {
      final userId = getIt<GetCurrentUser>()()?.id;
      final summaryResult = await getIt<GetDailySummary>()(now);
      final summary = summaryResult.valueOrNull;
      final goalsResult =
          userId == null ? null : await getIt<GetNutritionGoals>()(userId);
      final goals = goalsResult?.valueOrNull;
      if (summary != null && goals != null && goals.protein > 0) {
        ctx['nutrition'] = {
          'date': now.toIso8601String().split('T').first,
          'caloriesConsumed': summary.totals.calories,
          'protein': summary.totals.protein,
          'carbs': summary.totals.carbs,
          'fat': summary.totals.fat,
          'calorieGoal': goals.calories,
          'proteinGoal': goals.protein,
          'carbsGoal': goals.carbs,
          'fatGoal': goals.fat,
          'generatedAt': DateTime.now().toUtc().toIso8601String(),
        };
      }
    } catch (_) {}

    try {
      final weightResult =
          await getIt<GetMeasurements>()(measurementType: 'weight', limit: 1);
      final weights = weightResult.valueOrNull ?? [];
      if (weights.isNotEmpty) {
        ctx['weight'] = {'latestKg': weights.first.value};
      }
    } catch (_) {}

    // BACKLOG_FUNCIONAL.md B7 — fonte única de streak (GetCurrentStreak),
    // somando user_workouts + club_user_workouts.
    try {
      final streakResult = await getIt<GetCurrentStreak>()();
      final streak = streakResult.valueOrNull;
      if (streak != null) {
        ctx['streak'] = {'days': streak, 'at_risk': await _isStreakAtRisk()};
      }
    } catch (_) {}

    // Dados Whoop do dia — só quando conectado e com dado local.
    try {
      final whoopResult = await getIt<GetTodayWhoopData>()();
      final whoop = whoopResult.valueOrNull;
      if (whoop != null) {
        ctx['whoop'] = {
          'recovery': whoop.recoveryScore,
          'strain': whoop.strainScore,
          'sleep': whoop.sleepScore,
          'hrv': whoop.hrvRmssd,
        };
      }
    } catch (_) {}

    try {
      final locale = context.read<LocaleProvider>().locale.languageCode;
      ctx['locale'] = locale;
    } catch (_) {}

    try {
      final profileResult = await getIt<GetOnboardingContext>()();
      final profile = profileResult.valueOrNull;
      if (profile != null && profile.isNotEmpty) {
        ctx['perfil_usuario'] = {
          if (profile['main_goal'] != null) 'objetivo': profile['main_goal'],
          if (profile['experience_level'] != null)
            'nivel': profile['experience_level'],
          if (profile['workout_frequency_days'] != null)
            'dias_treino_semana': profile['workout_frequency_days'],
          if (profile['injuries'] is List &&
              (profile['injuries'] as List).isNotEmpty)
            'lesoes': profile['injuries'],
          if (profile['muscle_focus'] is List &&
              (profile['muscle_focus'] as List).isNotEmpty)
            'foco_muscular': profile['muscle_focus'],
          if (profile['workout_environment'] != null)
            'ambiente': profile['workout_environment'],
          if (profile['gender'] != null) 'sexo': profile['gender'],
          if (profile['age'] != null) 'idade': profile['age'],
        };
      }
    } catch (_) {}

    return ctx;
  }

  /// true se o treino mais recente (pessoal ou Club) não foi hoje.
  Future<bool> _isStreakAtRisk() async {
    final lastResult = await getIt<GetConsolidatedWorkoutHistory>()(
        completedOnly: true, limit: 1);
    final last = lastResult.valueOrNull?.firstOrNull;
    final lastDate = last?.completedAt?.toLocal();
    if (lastDate == null) return true;
    final today = DateTime.now();
    return !(lastDate.year == today.year &&
        lastDate.month == today.month &&
        lastDate.day == today.day);
  }

  Future<void> _send({String? preset}) async {
    final l = AppLocalizations.of(context);
    final thread = _thread;
    final image = _pendingImage;
    var text = (preset ?? _inputController.text).trim();
    if (thread == null || _sending || _atLimit) return;
    if (text.isEmpty && image == null) return;
    if (_listening) await _stopListening();
    if (text.isEmpty) {
      text = widget.originScreen == 'nutrition'
          ? l.havok2_photo_meal_default
          : l.havok2_photo_default;
    }

    final run = ++_sendRun;
    final localId = 'local-${DateTime.now().microsecondsSinceEpoch}';
    setState(() {
      _sending = true;
      // Continuar conversa some na hora: só vale abaixo da última resposta.
      _followUps = const [];
      _phase = HavokReplyPhase.thinking;
      _signals = HavokThinkingSignals.empty;
      _pendingImage = null;
      if (image != null) _sentImages[localId] = image.bytes;
      _messages = [
        ..._messages,
        HavokMessage(
          id: localId,
          threadId: thread.id,
          role: 'user',
          content: text,
          createdAt: DateTime.now(),
        ),
      ];
    });
    _inputController.clear();
    _scrollToEnd();

    var typing = false;
    try {
      final payload = await _buildContext();
      if (!mounted || run != _sendRun) return;
      // Pensando (56:22): só sinais que existem no contexto enviado.
      setState(() => _signals = havokThinkingSignals(payload, l));
      _scrollToEnd();
      final result = await getIt<SendHavokMessage>()(
        threadId: thread.id,
        userMessage: text,
        originScreen: widget.originScreen,
        context: payload,
        image: image == null
            ? null
            : HavokImageAttachment(
                mediaType: 'image/jpeg', base64: image.base64),
      );
      final failure = result.failureOrNull;
      if (failure is HavokDailyLimitFailure) {
        if (!mounted || run != _sendRun) return;
        // O servidor recusou: a mensagem não foi gravada nem contada.
        setState(() {
          _messages = _messages.where((m) => m.id != localId).toList();
          _sentImages.remove(localId);
          _pendingImage = image;
          _dailyLimit = failure.quota.limit;
          _dailyCount = failure.quota.used;
        });
        _inputController.text = preset == null ? text : '';
        return;
      }
      final reply = result.valueOrNull;
      if (reply == null) throw Exception(failure?.message);
      if (!mounted) return;
      final quota = reply.quota;
      void applyQuota() {
        if (quota != null) {
          _isClub = _isClub || quota.unlimited;
          _dailyLimit = quota.limit;
          if (!quota.unlimited) _dailyCount = quota.used;
        } else {
          _dailyCount += 1;
        }
      }

      // Parado durante o Pensando: a resposta é descartada nesta tela (o
      // servidor já a gravou; ela aparece ao reabrir a conversa).
      if (run != _sendRun) {
        setState(applyQuota);
        return;
      }

      final followUps = reply.responseData?['followUpSuggestions'];
      typing = true;
      setState(() {
        _messages = [..._messages, reply];
        _contextKinds[reply.id] = _signals.kinds;
        applyQuota();
        // QA 01 / HAVOK-06: sempre substitui — resposta sem sugestões
        // limpa as antigas, que não valem para o novo contexto.
        _followUps = followUps is List
            ? followUps
                .whereType<String>()
                .where((item) => item.trim().isNotEmpty)
                .take(4)
                .toList()
            : const <String>[];
      });
      _startReveal(reply);
      if (reply.artifactType == 'recipe') _loadLiveContext();
    } catch (e) {
      if (mounted && run == _sendRun) context.toast.error(l.havok2_error);
    } finally {
      if (mounted && run == _sendRun && !typing) {
        setState(() {
          _sending = false;
          _phase = HavokReplyPhase.idle;
        });
      }
    }
  }

  /// Digitando (56:131): revela a resposta aos poucos (no máx. ~2,5 s).
  void _startReveal(HavokMessage reply) {
    _revealTimer?.cancel();
    final total = reply.content.length;
    if (total == 0) {
      _finishReveal();
      return;
    }
    final step = (total / 150).ceil().clamp(1, total);
    setState(() {
      _phase = HavokReplyPhase.typing;
      _revealId = reply.id;
      _revealLen = 0;
    });
    _revealTimer = Timer.periodic(const Duration(milliseconds: 16), (t) {
      if (!mounted) return t.cancel();
      final next = (_revealLen + step).clamp(0, total);
      if (next >= total) {
        _finishReveal();
      } else {
        setState(() => _revealLen = next);
        if (next % (step * 20) < step) _scrollToEnd();
      }
    });
  }

  void _finishReveal() {
    _revealTimer?.cancel();
    _revealTimer = null;
    if (!mounted) return;
    setState(() {
      _revealId = null;
      _sending = false;
      _phase = HavokReplyPhase.idle;
    });
    _scrollToEnd();
  }

  /// "Parar" (□): no Pensando, deixa de esperar a resposta atual; no
  /// Digitando, mantém só o texto já mostrado. Libera o campo nos dois.
  void _stop() {
    switch (_phase) {
      case HavokReplyPhase.thinking:
        _sendRun++;
        setState(() {
          _sending = false;
          _phase = HavokReplyPhase.idle;
          _signals = HavokThinkingSignals.empty;
        });
      case HavokReplyPhase.typing:
        final id = _revealId;
        if (id != null) _stoppedAt[id] = _revealLen;
        _finishReveal();
      case HavokReplyPhase.idle:
        break;
    }
  }

  // ── Câmera ────────────────────────────────────────────────────────────────

  Future<void> _pickPhoto() async {
    final l = AppLocalizations.of(context);
    final source = await BldrV2Sheet.show<ImageSource>(
      context,
      title: l.havok2_photo_title,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Builder(
          builder: (ctx) => BldrV2SheetOption(
              icon: TablerIcons.camera,
              label: l.havok2_photo_camera,
              onTap: () => Navigator.pop(ctx, ImageSource.camera)),
        ),
        const SizedBox(height: 10),
        Builder(
          builder: (ctx) => BldrV2SheetOption(
              icon: TablerIcons.photo,
              label: l.havok2_photo_gallery,
              onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
        ),
      ]),
    );
    if (source == null || !mounted) return;
    try {
      final file = await ImagePicker().pickImage(
          source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 85);
      if (file == null) return;
      final raw = await file.readAsBytes();
      // Compressão antes do envio: ≤ 1280 px, JPEG 70 (limite do servidor
      // ~1,5 MB).
      final bytes = await FlutterImageCompress.compressWithList(raw,
          minWidth: 1280, minHeight: 1280, quality: 70);
      if (bytes.isEmpty || bytes.length > 1500000) {
        throw const FormatException('image');
      }
      if (!mounted) return;
      setState(() => _pendingImage = _PendingImage(bytes, base64Encode(bytes)));
    } catch (_) {
      if (mounted) context.toast.error(l.havok2_image_error);
    }
  }

  // ── Microfone (speech_to_text) ─────────────────────────────────────────────

  Future<void> _toggleMic() async {
    if (_listening) return _stopListening();
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    try {
      _speechReady = _speechReady ||
          await _speech.initialize(onStatus: (s) {
            if (!mounted) return;
            if (s == 'done' || s == 'notListening') {
              setState(() => _listening = false);
            }
          });
      if (!_speechReady) throw StateError('speech');
      final base = _inputController.text.trim();
      await _speech.listen(
        localeId: switch (lang) {
          'en' => 'en_US',
          'it' => 'it_IT',
          _ => 'pt_BR'
        },
        listenOptions: SpeechListenOptions(partialResults: true),
        onResult: (r) {
          final heard = r.recognizedWords;
          _inputController.text = base.isEmpty ? heard : '$base $heard';
          _inputController.selection =
              TextSelection.collapsed(offset: _inputController.text.length);
        },
      );
      if (mounted) setState(() => _listening = true);
    } catch (_) {
      if (mounted) {
        setState(() => _listening = false);
        context.toast.error(l.havok2_mic_unavailable);
      }
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    if (mounted) setState(() => _listening = false);
  }

  // ── Receita → diário (6 refeições) ─────────────────────────────────────────

  String _mealLabel(AppLocalizations l, String key) => switch (key) {
        'breakfast' => l.nutrition_breakfast,
        'snack' => l.nutrition_snack,
        'lunch' => l.nutrition_lunch,
        'pre_workout' => l.nutrition_pre_workout,
        'post_workout' => l.nutrition_post_workout,
        _ => l.nutrition_dinner,
      };

  Future<void> _registerRecipe(HavokMessage message, HavokRecipe recipe) async {
    final l = AppLocalizations.of(context);
    final suggested =
        HavokMealWindow.suggested(DateTime.now(), recipeSlot: recipe.mealSlot);
    String fmt(double v) => v.round().toString();
    final chosen = await BldrV2Sheet.show<String>(
      context,
      title: l.havok2_meal_title,
      subtitle: l.havok2_meal_sub(
          recipe.title, fmt(recipe.kcal), fmt(recipe.protein)),
      child: _MealPicker(
        initial: suggested,
        suggested: suggested,
        labelOf: (k) => _mealLabel(l, k),
        hoursOf: (k) {
          final r = HavokMealWindow.range(k);
          return r == null
              ? null
              : l.havok2_meal_hours(r.start.toString().padLeft(2, '0'),
                  r.end.toString().padLeft(2, '0'));
        },
        suggestedLabel: l.havok2_meal_suggested,
        confirmLabel: (k) => l.havok2_meal_confirm(_mealLabel(l, k)),
      ),
    );
    if (chosen == null || !mounted) return;
    final result =
        await getIt<LogHavokRecipe>()(recipe: recipe, mealSlot: chosen);
    if (!mounted) return;
    if (result.isFailure) {
      context.toast.error(l.havok2_save_error);
      return;
    }
    setState(() => _loggedMeals[message.id] = chosen);
    context.toast.success(l.havok2_logged(_mealLabel(l, chosen)));
    _loadLiveContext();
  }

  Future<void> _openPaywall() =>
      ClubPaywallSheet.show(context, onSubscribed: () {
        if (mounted) setState(() => _isClub = true);
      });

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.93,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollCtrl) {
        // Linha dourada só na curva superior (não desce pelas laterais).
        return BldrV2TopEdgePanel(
          color: BldrHavokChatColorsV2.sheetBg,
          borderColor: BldrHavokChatColorsV2.sheetBorder,
          child: Padding(
            padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
            child: Column(
              children: [
                _buildHandle(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                  child: _buildHeader(),
                ),
                Expanded(
                  child: Stack(children: [
                    Positioned.fill(child: _buildBody()),
                    // 69:114: degradê sutil sob o divisor quando rolado.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _scrollController,
                          builder: (_, __) {
                            final scrolled = _scrollController.hasClients &&
                                _scrollController.positions.length == 1 &&
                                _scrollController.offset > 4;
                            return AnimatedOpacity(
                              key: const ValueKey('havok-top-fade'),
                              opacity: scrolled ? 1 : 0,
                              duration: const Duration(milliseconds: 150),
                              child: Container(
                                height: 34,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      BldrHavokChatColorsV2.fadeTop,
                                      BldrHavokChatColorsV2.fadeEnd,
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ]),
                ),
                _buildBottom(mediaQuery),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHandle() => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Container(
          width: 38,
          height: 4,
          decoration: BoxDecoration(
            color: BldrHavokChatColorsV2.contextSep,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );

  Widget _buildHeader() {
    final l = AppLocalizations.of(context);
    return HavokV2Header(
      busy: _phase == HavokReplyPhase.thinking,
      status: switch (_phase) {
        HavokReplyPhase.thinking => l.havok3_status_thinking,
        HavokReplyPhase.typing => l.havok3_status_typing,
        HavokReplyPhase.idle => l.havok2_status_context(
            kHavokOriginLabels[widget.originScreen] ?? widget.originScreen),
      },
      newChatLabel: l.havok2_new_chat,
      memoryLabel: l.havok2_memory,
      // F1: nova conversa intencional (histórico e memórias preservados).
      onNewChat: (_sending || _loading || _messages.isEmpty)
          ? null
          : _startNewConversation,
      onMemory: () => showHavokMemorySheet(context),
    );
  }

  static const _promptIcons = [
    TablerIcons.barbell,
    TablerIcons.activity_heartbeat,
    TablerIcons.trending_up,
  ];

  List<String> _startPrompts(AppLocalizations l) =>
      widget.originScreen == 'nutrition'
          ? [
              l.havok2_prompt_nutri_1,
              l.havok2_prompt_nutri_2,
              l.havok2_prompt_nutri_3
            ]
          : havokInitialSuggestions(widget.originScreen, l);

  Widget _buildBody() {
    final l = AppLocalizations.of(context);
    if (_loading) {
      return const BldrRedacted(
          loading: true,
          child: BldrRedactedRows(
              count: 5,
              leading: BldrRedactedLeading.avatar,
              leadingSize: 40,
              padding: EdgeInsets.all(24),
              scrollable: true));
    }
    if (_error != null) {
      return Center(child: Text(_error!, style: BldrText.description));
    }

    if (_messages.isEmpty) {
      final prompts = _startPrompts(l);
      return ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        children: [
          HavokV2Hero(title: l.havok2_hero_title, subtitle: l.havok2_hero_sub),
          if (_metrics.isNotEmpty) ...[
            const SizedBox(height: 28),
            HavokV2ContextCard(metrics: _metrics),
          ],
          const SizedBox(height: 28),
          HavokV2SectionLabel(l.havok2_suggestions),
          const SizedBox(height: 10),
          for (var i = 0; i < prompts.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            HavokV2PromptCard(
              icon: _promptIcons[i % _promptIcons.length],
              text: prompts[i],
              active: i == 0,
              onTap: _atLimit ? null : () => _send(preset: prompts[i]),
            ),
          ],
        ],
      );
    }

    final thread = _thread;
    final showOriginDivider = thread != null &&
        thread.originScreen != null &&
        thread.originScreen != widget.originScreen;

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
      children: [
        for (final m in _messages)
          if (!m.isUser && m.id == _revealId)
            _typingBlock(l, m)
          else ...[
            m.isUser
                ? HavokV2UserBubble(text: m.content, image: _sentImages[m.id])
                : _answerBlock(l, m),
            // Garmin → BAE → HAVOK interno: resumo determinístico do servidor
            // (nunca passou pelo modelo).
            if (!m.isUser && m.responseData?['garminInsight'] is Map)
              HavokGarminInsightCard(
                  data: Map<String, dynamic>.from(
                      m.responseData!['garminInsight'] as Map)),
            if (!m.isUser && m.responseData?['insights'] is List)
              HavokInsightCards(
                  key: ValueKey('havok-insights-${m.id}'),
                  insights:
                      List<dynamic>.from(m.responseData!['insights'] as List)),
            // B6 — artifact_data sobrevive a reload da thread; o card abre o
            // treino gerado na tela com os botões reais (B5 resolvido).
            if (!m.isUser &&
                m.artifactType == 'workout' &&
                m.artifactData != null)
              _WorkoutArtifactCard(
                workoutData: m.artifactData!,
                responseData: m.responseData,
              ),
            if (!m.isUser &&
                m.artifactType == 'recipe' &&
                m.artifactData != null)
              _recipeCard(l, m),
            if (!m.isUser &&
                m.artifactType == 'nutrition_plan' &&
                m.artifactData != null)
              _DraftArtifactCard(
                type: m.artifactType!,
                data: m.artifactData!,
              ),
          ],
        if (showOriginDivider)
          _SessionDivider(
              label:
                  'Agora em ${kHavokOriginLabels[widget.originScreen] ?? widget.originScreen}'),
        if (_phase == HavokReplyPhase.thinking) _thinkingBlock(l),
        const SizedBox(height: 8),
        if (!_sending && !_atLimit)
          HavokSuggestions(
            label: l.havok4_continue,
            suggestions: _suggestions,
            onSelected: (s) => _send(preset: s),
          ),
        const SizedBox(height: 12),
      ],
    );
  }

  /// Resposta finalizada (69:44): mesmo cabeçalho e selo do Digitando, texto
  /// sem bolha em largura total — sem salto ao terminar de digitar.
  Widget _answerBlock(AppLocalizations l, HavokMessage m) {
    final stop = _stoppedAt[m.id];
    final text = stop == null ? m.content : m.content.substring(0, stop);
    final kinds = _contextKinds[m.id];
    return Padding(
      key: ValueKey('havok-answer-${m.id}'),
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HavokV2AgentHeader(time: _relativeTime(l, m.createdAt)),
          if (kinds != null) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: HavokV2ContextPill(text: havokContextPillText(kinds, l)),
            ),
          ],
          const SizedBox(height: 14),
          BldrMarkdownText(text, style: havokV2AnswerStyle()),
        ],
      ),
    );
  }

  String _relativeTime(AppLocalizations l, DateTime at) {
    final diff = DateTime.now().difference(at.toLocal());
    if (diff.inMinutes < 1) return l.havok4_now;
    if (diff.inMinutes < 60) return l.havok4_min_ago(diff.inMinutes);
    final t = at.toLocal();
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  /// Pensando (56:22): cabeçalho, card de sinais reais e linhas suaves.
  Widget _thinkingBlock(AppLocalizations l) => Padding(
        key: const ValueKey('havok-thinking'),
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HavokV2AgentHeader(state: l.havok3_thinking),
            const SizedBox(height: 14),
            HavokV2ThinkingCard(
              title: l.havok3_cross_title,
              signals: _signals.rows,
              activeLabel: _signals.rows.isEmpty
                  ? l.havok3_cross_reading
                  : l.havok3_cross_preparing,
            ),
            const SizedBox(height: 18),
            const HavokV2ShimmerBars(),
          ],
        ),
      );

  /// Digitando (56:131): selo de contexto, texto progressivo e cursor.
  Widget _typingBlock(AppLocalizations l, HavokMessage m) {
    final hasCards = m.artifactData != null ||
        m.responseData?['insights'] is List ||
        m.responseData?['garminInsight'] is Map;
    return Padding(
      key: const ValueKey('havok-typing'),
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HavokV2AgentHeader(state: l.havok3_typing),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: HavokV2ContextPill(
                text: havokContextPillText(_signals.kinds, l)),
          ),
          const SizedBox(height: 14),
          HavokV2TypedText(
              text: m.content
                  .substring(0, _revealLen.clamp(0, m.content.length))),
          if (hasCards) ...[
            const SizedBox(height: 14),
            HavokV2PreparingCard(title: l.havok3_preparing_cards),
          ],
        ],
      ),
    );
  }

  Widget _recipeCard(AppLocalizations l, HavokMessage m) {
    final recipe = HavokRecipe.fromArtifact(m.artifactData);
    // Rascunho antigo sem macros completos: card de rascunho legado.
    if (recipe == null) {
      return _DraftArtifactCard(type: 'recipe', data: m.artifactData!);
    }
    final logged = _loggedMeals[m.id];
    return HavokV2RecipeCard(
      recipe: recipe,
      labels: HavokV2RecipeLabels(
        badgePrefix: recipe.fromPhoto
            ? l.havok2_recipe_photo_badge
            : l.havok2_recipe_badge,
        kcal: l.havok2_kcal,
        protein: l.havok2_protein,
        carbs: l.havok2_carbs,
        fat: l.havok2_fat,
        register: l.havok2_register,
        loggedIn:
            logged == null ? null : l.havok2_logged(_mealLabel(l, logged)),
      ),
      onRegister: () => _registerRecipe(m, recipe),
    );
  }

  Widget _buildBottom(MediaQueryData mq) {
    final l = AppLocalizations.of(context);
    final bottomPad = mq.viewInsets.bottom > 0 ? 10.0 : mq.padding.bottom + 10;
    if (_loading) return SizedBox(height: bottomPad);
    if (_atLimit) {
      return Padding(
        padding: EdgeInsets.fromLTRB(24, 8, 24, bottomPad),
        child: HavokV2LimitCard(
          title: l.havok2_limit_title(
              _dailyCount.clamp(0, _dailyLimit), _dailyLimit),
          body: l.havok2_limit_body(_dailyLimit),
          cta: l.havok2_unlock,
          onCta: _openPaywall,
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_isClub) ...[
            HavokV2FreeCounter(
              text: l.havok2_free_counter(_remaining, _dailyLimit),
              ctaLabel: l.havok2_club_cta,
              onCta: _openPaywall,
            ),
            const SizedBox(height: 12),
          ],
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _inputController,
            builder: (_, value, __) => HavokV2Composer(
              controller: _inputController,
              hint: switch (_phase) {
                HavokReplyPhase.thinking => l.havok3_hint_thinking,
                HavokReplyPhase.typing => l.havok3_hint_typing,
                HavokReplyPhase.idle =>
                  _listening ? l.havok2_hint_listening : l.havok2_hint,
              },
              onStop: _phase == HavokReplyPhase.idle ? null : _stop,
              stopLabel: l.havok3_stop,
              cameraLabel: l.havok2_camera,
              micLabel: l.havok2_mic,
              sendLabel: l.havok2_send,
              listening: _listening,
              enabled: !_sending,
              canSend: value.text.trim().isNotEmpty || _pendingImage != null,
              attachment: _pendingImage?.bytes,
              onRemoveAttachment: () => setState(() => _pendingImage = null),
              onCamera: _pickPhoto,
              onMic: _toggleMic,
              onSend: _send,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.havok_disclaimer,
            textAlign: TextAlign.center,
            style: BldrTextV2.scale(BldrTextV2.s11, FontWeight.w400,
                BldrHavokChatColorsV2.disclaimer),
          ),
        ],
      ),
    );
  }
}

/// Grade 2 × 3 das 6 refeições + CTA de confirmação (frame 63:261).
class _MealPicker extends StatefulWidget {
  final String initial;
  final String suggested;
  final String Function(String) labelOf;
  final String? Function(String) hoursOf;
  final String suggestedLabel;
  final String Function(String) confirmLabel;
  const _MealPicker({
    required this.initial,
    required this.suggested,
    required this.labelOf,
    required this.hoursOf,
    required this.suggestedLabel,
    required this.confirmLabel,
  });

  @override
  State<_MealPicker> createState() => _MealPickerState();
}

class _MealPickerState extends State<_MealPicker> {
  late String _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    const keys = HavokMealWindow.keys;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var row = 0; row < 3; row++) ...[
          if (row > 0) const SizedBox(height: 10),
          Row(children: [
            for (var col = 0; col < 2; col++) ...[
              if (col > 0) const SizedBox(width: 10),
              Expanded(
                child: HavokV2MealTile(
                  label: widget.labelOf(keys[row * 2 + col]),
                  hours: widget.hoursOf(keys[row * 2 + col]),
                  selected: _selected == keys[row * 2 + col],
                  suggestedLabel: keys[row * 2 + col] == widget.suggested
                      ? widget.suggestedLabel
                      : widget.hoursOf(keys[row * 2 + col]),
                  onTap: () => setState(() => _selected = keys[row * 2 + col]),
                ),
              ),
            ],
          ]),
        ],
        const SizedBox(height: 20),
        HavokV2OutlineCta(
          label: widget.confirmLabel(_selected),
          onTap: () => Navigator.pop(context, _selected),
        ),
      ],
    );
  }
}

class _SessionDivider extends StatelessWidget {
  final String label;

  const _SessionDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          const Expanded(child: Divider(color: BldrColors.borderSubtle)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(label,
                style:
                    const TextStyle(color: BldrColors.textMuted, fontSize: 10)),
          ),
          const Expanded(child: Divider(color: BldrColors.borderSubtle)),
        ],
      ),
    );
  }
}

class HavokInsightCards extends StatelessWidget {
  final List<dynamic> insights;

  const HavokInsightCards({super.key, required this.insights});

  static final _zero = RegExp(r'^\s*0(?![\d.,])');

  static IconData _icon(String title) {
    final t = title.toLowerCase();
    if (RegExp('plan|piano|semana|week').hasMatch(t)) {
      return TablerIcons.calendar;
    }
    if (RegExp('trein|workout|allenam|sess|ativ|activ|recup|recov')
        .hasMatch(t)) {
      return TablerIcons.activity_heartbeat;
    }
    return TablerIcons.sparkles;
  }

  /// Contagem zerada ("0 sessões", 0) vira texto amigável localizado.
  static HavokV2InsightData toData(
      Map<String, dynamic> item, AppLocalizations l) {
    final title = item['title']?.toString() ?? 'Insight';
    final raw = item['value'];
    final value = raw?.toString() ?? '--';
    final icon = _icon(title);
    final isZero = (raw is num && raw == 0) || _zero.hasMatch(value);
    if (isZero) {
      final workouts =
          RegExp('trein|workout|allenam|sess', caseSensitive: false)
              .hasMatch('$title $value');
      return HavokV2InsightData(
        icon: icon,
        label: title,
        value: workouts ? l.havok4_zero_workouts : l.havok4_zero_generic,
        period: l.havok4_zero_sub,
      );
    }
    return HavokV2InsightData(
      icon: icon,
      label: title,
      value: value,
      delta: item['delta']?.toString(),
      period: item['period']?.toString(),
      highlight: item['highlight'] == true || icon == TablerIcons.calendar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = insights
        .take(4)
        .whereType<Map>()
        .map((raw) => toData(Map<String, dynamic>.from(raw), l))
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: HavokV2InsightGrid(items: items),
    );
  }
}

/// Recipe and nutrition-plan artifacts are drafts. They are intentionally
/// visual-only here: a user action must be confirmed before any existing
/// nutrition use case is called.
class _DraftArtifactCard extends StatelessWidget {
  final String type;
  final Map<String, dynamic> data;

  const _DraftArtifactCard({required this.type, required this.data});

  @override
  Widget build(BuildContext context) {
    final recipe = type == 'recipe';
    final title = (data['nome'] ??
            data['name'] ??
            (recipe ? 'Receita sugerida' : 'Plano alimentar sugerido'))
        .toString();
    final ingredients = data['ingredientes'] ?? data['ingredients'];
    final meals = data['meals'];
    final subtitle = recipe
        ? '${ingredients is List ? ingredients.length : 0} ingredientes'
        : '${meals is List ? meals.length : 0} refeições planejadas';
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: BldrGlassCard(
        borderColor: BldrColors.goldBorder,
        child: Row(
          children: [
            Icon(recipe ? Icons.restaurant_menu : Icons.menu_book_outlined,
                color: BldrColors.goldBright),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: BldrText.cardTitle),
                  Text('$subtitle · revise antes de salvar',
                      style: BldrText.description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkoutArtifactCard extends StatelessWidget {
  final Map<String, dynamic> workoutData;
  final Map<String, dynamic>? responseData;

  const _WorkoutArtifactCard({
    required this.workoutData,
    this.responseData,
  });

  @override
  Widget build(BuildContext context) {
    final name = (workoutData['nome'] ?? workoutData['name'] as String?)
                ?.toString()
                .trim()
                .isNotEmpty ==
            true
        ? (workoutData['nome'] ?? workoutData['name']).toString()
        : 'Treino gerado';
    final exerciseCount =
        ((workoutData['exercicios'] ?? workoutData['exercises']) as List?)
                ?.length ??
            0;
    final canonical = workoutData['canonical'] == true &&
        ((workoutData['exercicios'] ?? workoutData['exercises']) as List?)
                ?.every(
                    (item) => item is Map && item['exercise_id'] is String) ==
            true;
    final actions = const HavokActionController()
        .supportedActions(responseData, hasCanonicalWorkout: canonical);

    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: BldrGlassCard(
        borderColor: BldrColors.goldBorder,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => WorkoutDetailScreen(workoutData: workoutData)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(TablerIcons.barbell,
                    color: BldrColors.goldBright, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: BldrText.cardTitle),
                      Text(
                          AppLocalizations.of(context)
                              .havok_workout_exercises_tap(exerciseCount),
                          style: BldrText.meta),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right,
                    color: BldrColors.textMuted, size: 18),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: actions
                    .map((action) => BldrChip(
                          label: action.label,
                          onTap: () => _confirmAction(context, action),
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAction(
      BuildContext context, HavokActionProposal action) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: BldrColors.surface,
        title: const Text('Confirmar ação', style: BldrText.sectionTitle),
        content: Text(
            '${action.label} será preparado para você confirmar no treino.',
            style: BldrText.body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Continuar')),
        ],
      ),
    );
    if (accepted != true || !context.mounted) return;
    final actionWorkout =
        const HavokActionController().workoutForAction(workoutData, action);
    if (actionWorkout == null) return;
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WorkoutDetailScreen(workoutData: actionWorkout),
        ));
  }
}
