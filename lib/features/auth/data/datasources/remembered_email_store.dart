import 'package:shared_preferences/shared_preferences.dart';

/// Chave histórica do "Lembrar-me" (mesma do login anterior à V2, para
/// usuários existentes continuarem com o e-mail pré-preenchido).
const String kRememberMeEmailKey = 'rememberMeEmail';

/// Guarda SÓ o e-mail do último login por e-mail/senha (C2). Nunca senha.
/// Best-effort: falha de armazenamento nunca quebra login ou logout.
class RememberedEmailStore {
  const RememberedEmailStore();

  Future<String?> read() async {
    try {
      final v = (await SharedPreferences.getInstance())
          .getString(kRememberMeEmailKey);
      return (v == null || v.isEmpty) ? null : v;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(String email) async {
    try {
      await (await SharedPreferences.getInstance())
          .setString(kRememberMeEmailKey, email.trim());
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      await (await SharedPreferences.getInstance()).remove(kRememberMeEmailKey);
    } catch (_) {}
  }
}
