import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bldr_fitness/theme/app_theme.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/core/toast/toast_controller.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart';
import 'package:bldr_fitness/features/community/domain/entities/community_social_profile.dart';
import 'package:bldr_fitness/features/community/domain/repositories/community_feed_repository.dart';
import 'package:bldr_fitness/features/profile/domain/entities/privacy_settings.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/privacy_usecases.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/profile_hub_usecases.dart';
import 'package:bldr_fitness/features/progress/domain/entities/body_measurement.dart';
import 'package:bldr_fitness/features/progress/domain/usecases/progress_usecases.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/resolve_club_access.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_session.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

import 'profile_fakes.dart';

/// Harness dos testes de interface do Profile & Settings V2.
///
/// Screenshots (prefixo `auto_`):
/// `PROFILE_SHOTS=docs/profile/checkpoints TZ=UTC flutter test test/features/profile`
/// grava em `<PROFILE_SHOTS>/<fase>/auto_<nome>.png`.

class FakeGetCurrentUser implements GetCurrentUser {
  @override
  AuthUser? call() => const AuthUser(id: 'u1', email: 'atleta@example.test');
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeCommunity implements CommunityFeedRepository {
  CommunityFollowCounts counts;
  FakeCommunity({this.counts = const CommunityFollowCounts(followers: 184, following: 90)});
  @override
  Future<Result<CommunityFollowCounts>> fetchFollowCounts(String userId) async =>
      Result.success(counts);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeGetMeasurements implements GetMeasurements {
  @override
  Future<Result<List<BodyMeasurement>>> call({
    String? measurementType,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
  }) async =>
      Result.success([
        for (final v in [75.0, 75.7, 75.6, 76.3, 76.2, 76.9, 76.6, 76.8])
          BodyMeasurement(measurementType: 'weight', value: v),
      ]);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeGetMeasurementProgress implements GetMeasurementProgress {
  @override
  Future<Result<MeasurementProgress>> call({
    required String measurementType,
    int daysPeriod = 30,
  }) async =>
      const Result.success(MeasurementProgress(
          hasData: true, latestValue: 75.0, change: -1.8));
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeResolveClubAccess implements ResolveClubAccess {
  @override
  Future<Result<bool>> call() async => const Result.success(true);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeGetPrivacy implements GetPrivacySettings {
  @override
  Future<Result<PrivacySettings>> call(String userId) async =>
      const Result.success(PrivacySettings.defaults);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

List<WorkoutSession> demoSessions() {
  final now = DateTime.now().toUtc();
  DateTime ago(int n) => DateTime.utc(now.year, now.month, now.day - n, 12);
  return [
    for (var i = 0; i < 12; i++) sessionAt('s$i', ago(i), seconds: 3600 * 9),
    for (var i = 20; i < 41; i++) sessionAt('o$i', ago(i), seconds: 3600 * 9),
    for (var i = 50; i < 53; i++) sessionAt('x$i', ago(i), seconds: 3600 * 9),
  ];
}

ToastController? profileToasts;

void disposeProfileToasts() {
  profileToasts?.dispose();
  profileToasts = null;
}

void registerProfile(FakeProfileHubRepository repo,
    {List<WorkoutSession>? sessions, FakeCommunity? community, void Function()? extra}) {
  getIt.reset(dispose: false);
  disposeProfileToasts();
  profileToasts = ToastController(gap: Duration.zero);
  getIt.registerSingleton<ToastController>(profileToasts!);
  getIt.registerSingleton<SwrCache>(SwrCache());
  final personal = FakePersonal(sessions ?? demoSessions());
  final club = FakeClub(const []);
  getIt.registerSingleton<GetCurrentUser>(FakeGetCurrentUser());
  getIt.registerSingleton<CommunityFeedRepository>(community ?? FakeCommunity());
  getIt.registerSingleton(GetProfileIdentity(repo));
  getIt.registerSingleton(UpdateProfileIdentity(repo));
  getIt.registerSingleton(CheckUsernameAvailability(repo));
  getIt.registerSingleton(UploadProfileAvatar(repo));
  getIt.registerSingleton(RemoveProfileAvatar(repo));
  getIt.registerSingleton(GetProfileProgression(repo));
  getIt.registerSingleton(GetProfileAchievements(repo));
  getIt.registerSingleton(GetFollowList(repo));
  getIt.registerSingleton(GetStreakSummary(personal, club));
  getIt.registerSingleton(GetConsolidatedWorkoutHistory(personal, club));
  getIt.registerSingleton<GetMeasurements>(FakeGetMeasurements());
  getIt.registerSingleton<GetMeasurementProgress>(FakeGetMeasurementProgress());
  getIt.registerSingleton<ResolveClubAccess>(FakeResolveClubAccess());
  getIt.registerSingleton<GetPrivacySettings>(FakeGetPrivacy());
  extra?.call();
}

Future<void> loadProfileFonts() async {
  final inter = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter-$w.ttf'));
  }
  await inter.load();
  final tabler = FontLoader('packages/flutter_tabler_icons/tabler-icons')
    ..addFont(rootBundle
        .load('packages/flutter_tabler_icons/assets/fonts/tabler-icons.ttf'));
  await tabler.load();
}

final profileShotKey = GlobalKey();

Widget profileApp(Widget child, {double scale = 1, Locale locale = const Locale('pt')}) =>
    RepaintBoundary(
      key: profileShotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // Inputs com o tema REAL do app (pega campo-dentro-de-campo).
        theme: ThemeData.dark()
            .copyWith(inputDecorationTheme: AppTheme.darkInputDecorationTheme()),
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            textScaler: TextScaler.linear(scale),
            padding: const EdgeInsets.only(top: 59, bottom: 34),
          ),
          child: w!,
        ),
        home: child,
      ),
    );

Future<void> pumpProfile(WidgetTester tester, Widget screen,
    {double width = 440, double height = 956, double scale = 1}) async {
  tester.view.physicalSize = Size(width, height) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(profileApp(screen, scale: scale));
}

/// Pumps fixos (o shimmer do Redacted nunca "assenta").
Future<void> settleProfile(WidgetTester tester, {int frames = 15}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> profileShot(WidgetTester tester, String phase, String name) async {
  final root = Platform.environment['PROFILE_SHOTS'];
  if (root == null) return;
  await tester.runAsync(() async {
    final ro = profileShotKey.currentContext!.findRenderObject()!
        as RenderRepaintBoundary;
    final img = await ro.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('$root/$phase')..createSync(recursive: true);
    await File('${dir.path}/auto_$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
  });
}

const profileConfigs = [
  (440.0, 1.0, '440'),
  (320.0, 1.0, '320'),
  (440.0, 1.3, '440_ts13'),
  (320.0, 1.3, '320_ts13'),
];
