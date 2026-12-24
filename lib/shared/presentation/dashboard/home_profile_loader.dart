import 'package:bldr_fitness/models/user_profile.dart';
import 'package:bldr_fitness/services/user_service.dart';

/// Chave SWR do perfil na Home (dashboard + saudação compartilham).
const homeProfileKey = 'home/profile';

/// Busca o perfil para a Home. Sem perfil → erro (a tela cai no e-mail).
Future<UserProfile> fetchHomeProfile() async {
  final profile = await UserService.instance
      .getCurrentUserProfile()
      .timeout(const Duration(seconds: 8));
  if (profile == null) throw StateError('perfil indisponível');
  return profile;
}
