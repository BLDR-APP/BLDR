/// Regras de validação das telas de autenticação.
///
/// Espelham as regras que o app JÁ aplicava antes do redesign (sign_up_form
/// e login_form_widget): e-mail com a mesma expressão, senha de cadastro com
/// 8+ caracteres, 1 maiúscula e 1 número, nome com 2+ letras. O login não
/// valida a força da senha — contas antigas entram com a senha que tinham.
/// Username segue a regra do perfil (`UpdateProfileIdentity`).
abstract final class AuthValidators {
  static final _email = RegExp(r'^[\w\-\.\+]+@([\w-]+\.)+[\w-]{2,}$');
  static final _upper = RegExp(r'[A-Z]');
  static final _digit = RegExp(r'[0-9]');
  static final username = RegExp(r'^[a-z0-9._]{3,30}$');
  static final _otp = RegExp(r'^\d{6}$');

  static const int passwordMinLength = 8;
  static const int otpLength = 6;

  static bool isEmail(String value) => _email.hasMatch(value.trim());

  static bool isName(String value) => value.trim().length >= 2;

  /// Username opcional: vazio é válido; preenchido segue a regra do perfil.
  static bool isUsernameOrEmpty(String value) {
    final v = normalizeUsername(value);
    return v.isEmpty || username.hasMatch(v);
  }

  static String normalizeUsername(String value) {
    var v = value.trim().toLowerCase();
    if (v.startsWith('@')) v = v.substring(1);
    return v;
  }

  static bool hasMinLength(String p) => p.length >= passwordMinLength;
  static bool hasUppercase(String p) => _upper.hasMatch(p);
  static bool hasDigit(String p) => _digit.hasMatch(p);

  /// Senha nova (cadastro e redefinição).
  static bool isStrongPassword(String p) =>
      hasMinLength(p) && hasUppercase(p) && hasDigit(p);

  static bool isOtp(String value) => _otp.hasMatch(value);

  /// "pedro@email.com" → "ped•••@email.com" (Figma 18:16 / 18:18).
  static String maskEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 0) return email;
    final local = email.substring(0, at);
    final keep = local.length <= 3 ? 1 : 3;
    return '${local.substring(0, keep)}•••${email.substring(at)}';
  }
}
