import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Acesso cru ao Supabase Auth. Única classe da feature que conhece o SDK.
///
/// Não trata erros — exceções sobem para o repository, que as converte
/// em [Failure].
class SupabaseAuthDatasource {
  final SupabaseClient _client;

  SupabaseAuthDatasource(this._client, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  // authorization_code Apple, só em memória (BL-19/BL-35). Ligado ao UID
  // da sessão que o obteve; uso único, 4 min (a Apple aceita 5). Limpo no
  // logout, na troca de conta e em falha de login. Nunca logado.
  String? _appleCode;
  DateTime? _appleCodeAt;
  String? _appleCodeUserId;
  static const appleCodeMaxAge = Duration(minutes: 4);

  void _bindAppleCode(String? code) {
    final uid = _client.auth.currentUser?.id;
    if (code == null || code.isEmpty || uid == null) {
      clearAppleAuthorizationCode();
      return;
    }
    _appleCode = code;
    _appleCodeAt = _clock();
    _appleCodeUserId = uid;
  }

  void clearAppleAuthorizationCode() {
    _appleCode = null;
    _appleCodeAt = null;
    _appleCodeUserId = null;
  }

  /// Entrega (e descarta) o código Apple se ainda estiver válido E tiver
  /// sido obtido pela mesma conta que está logada agora.
  String? takeFreshAppleAuthorizationCode() {
    final code = _appleCode, at = _appleCodeAt, owner = _appleCodeUserId;
    clearAppleAuthorizationCode();
    if (code == null || at == null || owner == null) return null;
    if (_client.auth.currentUser?.id != owner) return null;
    return _clock().difference(at) <= appleCodeMaxAge ? code : null;
  }

  /// Revoga o Sign in with Apple do usuário logado (edge function
  /// `apple-revoke-token`). Devolve true só se a Apple confirmou; lança
  /// em erro HTTP (quem chama trata como revogação manual).
  Future<bool> revokeAppleCredentials(String authorizationCode) async {
    final res = await _client.functions.invoke('apple-revoke-token',
        body: {'authorization_code': authorizationCode});
    final data = res.data;
    return data is Map && data['revoked'] == true;
  }

  /// Autorização Apple só para revogação (sem nonce e sem trocar a sessão):
  /// conta com Apple vinculado reautenticada por senha (C3.3). O servidor
  /// confere que o Apple ID do código é o vinculado à conta.
  Future<void> requestAppleAuthorizationForRevocation() async {
    clearAppleAuthorizationCode();
    final credential =
        await SignInWithApple.getAppleIDCredential(scopes: const []);
    _bindAppleCode(credential.authorizationCode);
  }

  /// Aplica o username pedido no cadastro. Preferência: RPC
  /// `claim_requested_username` (servidor lê o metadado do JWT, valida
  /// formato e unicidade, nunca sobrescreve). Sem a RPC (migration ainda
  /// não aplicada), caminho equivalente pelo cliente sob RLS: grava só se o
  /// perfil não tiver username; a constraint UNIQUE decide conflitos.
  /// Resultado terminal → remove o metadado (idempotência).
  Future<String> claimRequestedUsername() async {
    String outcome;
    try {
      final r = await _client.rpc('claim_requested_username');
      outcome = r is String ? r : 'none';
      if (outcome != 'pending' && outcome != 'none') {
        await _clearRequestedUsername();
      }
      return outcome;
    } on PostgrestException catch (e) {
      if (!_isMissingFunction(e)) rethrow;
    }
    return _claimRequestedUsernameClientSide();
  }

  Future<void> _clearRequestedUsername() => _client.auth
      .updateUser(UserAttributes(data: {'requested_username': null}));

  static final _usernamePattern = RegExp(r'^[a-z0-9._]{3,30}$');

  Future<String> _claimRequestedUsernameClientSide() async {
    final user = _client.auth.currentUser;
    if (user == null || user.emailConfirmedAt == null) return 'none';
    final raw = user.userMetadata?['requested_username'];
    if (raw is! String || raw.isEmpty) return 'none';
    final requested = raw.trim().toLowerCase();
    String outcome;
    if (!_usernamePattern.hasMatch(requested)) {
      outcome = 'invalid';
    } else {
      final row = await _client
          .from('user_profiles')
          .select('username')
          .eq('id', user.id)
          .maybeSingle();
      // Em produção o perfil nasce no fim do onboarding (não há trigger em
      // auth.users): sem perfil, o pedido fica pendente e é reaplicado
      // depois — nunca descartado.
      if (row == null) return 'pending';
      final current = row['username'];
      if (current is String && current.isNotEmpty) {
        outcome = 'already_set';
      } else {
        try {
          final updated = await _client
              .from('user_profiles')
              .update({'username': requested})
              .eq('id', user.id)
              .isFilter('username', null)
              .select('id');
          outcome = updated.isEmpty ? 'already_set' : 'applied';
        } on PostgrestException catch (e) {
          if (e.code != '23505') rethrow;
          outcome = 'taken';
        }
      }
    }
    // Pedido resolvido (aplicado, preservado ou descartado com aviso):
    // remove o metadado para não reaplicar depois.
    await _clearRequestedUsername();
    return outcome;
  }

  static bool _isMissingFunction(PostgrestException e) =>
      e.code == 'PGRST202' || e.code == '42883';

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) =>
      _client.auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String? emailRedirectTo,
    Map<String, dynamic>? additionalData,
  }) =>
      _client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: emailRedirectTo,
        data: {'full_name': fullName, ...?additionalData},
      );

  Future<void> signOut() async {
    clearAppleAuthorizationCode();
    await _client.auth.signOut();
  }

  Future<void> resendConfirmationEmail({
    required String email,
    required String emailRedirectTo,
  }) =>
      _client.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: emailRedirectTo,
      );

  Future<AuthResponse> verifySignupOtp({
    required String email,
    required String token,
  }) =>
      // `OtpType.email`: tipo recomendado para código de e-mail (doc Dart
      // do Supabase marca `signup` como deprecated). Confirma o cadastro
      // pendente do mesmo jeito; o link legado do e-mail segue válido.
      _client.auth.verifyOTP(email: email, token: token, type: OtpType.email);

  Future<void> sendPasswordResetOtp(String email) =>
      _client.auth.signInWithOtp(email: email, shouldCreateUser: false);

  Future<AuthResponse> verifyPasswordResetOtp({
    required String email,
    required String token,
  }) =>
      _client.auth.verifyOTP(email: email, token: token, type: OtpType.email);

  Future<UserResponse> updatePassword(String newPassword) =>
      _client.auth.updateUser(UserAttributes(password: newPassword));

  Future<void> deleteAccountViaEdgeFunction() async {
    final response =
        await _client.functions.invoke('delete-user-account');
    if (response.status != 200) {
      throw Exception(
          'Erro ao excluir a conta: ${response.data?['error'] ?? response.status}');
    }
  }

  /// Fluxo nativo do Sign in with Apple (Face ID / Touch ID) com nonce.
  Future<void> signInWithApple() async {
    final rawNonce = _generateNonce();
    final hashedNonce = _sha256(rawNonce);

    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    clearAppleAuthorizationCode();
    final idToken = credential.identityToken;
    if (idToken == null) {
      throw Exception('Apple Sign-In failed: Missing ID token.');
    }

    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );
    // Só depois do login: o código fica ligado à conta que entrou.
    _bindAppleCode(credential.authorizationCode);

    // A Apple só envia o nome no primeiro login; nas sessões seguintes chega
    // null e o nome já gravado é preservado.
    final fullName = [credential.givenName, credential.familyName]
        .where((s) => s != null && s.isNotEmpty)
        .join(' ')
        .trim();
    if (fullName.isNotEmpty) {
      await _client.auth.updateUser(
        UserAttributes(data: {'full_name': fullName}),
      );
    }
  }

  Future<void> signInWithGoogle() => _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'bldr://login-callback',
        authScreenLaunchMode: LaunchMode.externalApplication,
      );

  String _generateNonce([int length = 32]) {
    final random = Random.secure();
    return List.generate(length, (_) => random.nextInt(256))
        .map((i) => i.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  String _sha256(String input) =>
      sha256.convert(utf8.encode(input)).toString();
}
