import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
    Locale('pt')
  ];

  /// No description provided for @common_continue_btn.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get common_continue_btn;

  /// No description provided for @common_finish_btn.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get common_finish_btn;

  /// No description provided for @common_back_btn.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get common_back_btn;

  /// No description provided for @common_next_btn.
  ///
  /// In pt, this message translates to:
  /// **'Avançar'**
  String get common_next_btn;

  /// No description provided for @common_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get common_cancel;

  /// No description provided for @common_ok.
  ///
  /// In pt, this message translates to:
  /// **'OK'**
  String get common_ok;

  /// No description provided for @common_resend.
  ///
  /// In pt, this message translates to:
  /// **'Reenviar'**
  String get common_resend;

  /// No description provided for @common_or.
  ///
  /// In pt, this message translates to:
  /// **'ou'**
  String get common_or;

  /// No description provided for @common_retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar Novamente'**
  String get common_retry;

  /// No description provided for @common_start_btn.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get common_start_btn;

  /// No description provided for @common_got_it_btn.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get common_got_it_btn;

  /// No description provided for @login_title.
  ///
  /// In pt, this message translates to:
  /// **'Bem-Vindo!'**
  String get login_title;

  /// No description provided for @login_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Faça login para continuar sua jornada fitness'**
  String get login_subtitle;

  /// No description provided for @login_email_label.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get login_email_label;

  /// No description provided for @login_email_hint.
  ///
  /// In pt, this message translates to:
  /// **'Insira seu endereço de e-mail'**
  String get login_email_hint;

  /// No description provided for @login_email_required_error.
  ///
  /// In pt, this message translates to:
  /// **'E-mail é obrigatório'**
  String get login_email_required_error;

  /// No description provided for @login_email_invalid_error.
  ///
  /// In pt, this message translates to:
  /// **'Insira um endereço de e-mail válido'**
  String get login_email_invalid_error;

  /// No description provided for @login_password_label.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get login_password_label;

  /// No description provided for @login_password_hint.
  ///
  /// In pt, this message translates to:
  /// **'Insira sua senha'**
  String get login_password_hint;

  /// No description provided for @login_password_required_error.
  ///
  /// In pt, this message translates to:
  /// **'Senha é obrigatória'**
  String get login_password_required_error;

  /// No description provided for @login_remember_me.
  ///
  /// In pt, this message translates to:
  /// **'Lembrar-me'**
  String get login_remember_me;

  /// No description provided for @login_forgot_password.
  ///
  /// In pt, this message translates to:
  /// **'Esqueceu a senha?'**
  String get login_forgot_password;

  /// No description provided for @login_btn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get login_btn;

  /// No description provided for @login_apple_btn.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com a Apple'**
  String get login_apple_btn;

  /// No description provided for @login_google_btn.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com o Google'**
  String get login_google_btn;

  /// No description provided for @login_no_account.
  ///
  /// In pt, this message translates to:
  /// **'Não possui uma conta? '**
  String get login_no_account;

  /// No description provided for @login_create_account_link.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get login_create_account_link;

  /// No description provided for @login_email_not_confirmed_title.
  ///
  /// In pt, this message translates to:
  /// **'E-mail não confirmado'**
  String get login_email_not_confirmed_title;

  /// No description provided for @login_email_not_confirmed_body.
  ///
  /// In pt, this message translates to:
  /// **'Você precisa confirmar seu e-mail antes de fazer login. Verifique sua caixa de entrada e clique no link de confirmação.'**
  String get login_email_not_confirmed_body;

  /// No description provided for @login_email_confirmation_resent.
  ///
  /// In pt, this message translates to:
  /// **'E-mail de confirmação reenviado'**
  String get login_email_confirmation_resent;

  /// No description provided for @login_resend_email_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao reenviar e-mail: {message}'**
  String login_resend_email_error(String message);

  /// No description provided for @login_recover_password_title.
  ///
  /// In pt, this message translates to:
  /// **'Recuperar Senha'**
  String get login_recover_password_title;

  /// No description provided for @login_recover_password_body.
  ///
  /// In pt, this message translates to:
  /// **'Insira seu e-mail para receber um código de 6 dígitos.'**
  String get login_recover_password_body;

  /// No description provided for @login_enter_email_hint.
  ///
  /// In pt, this message translates to:
  /// **'Insira seu e-mail'**
  String get login_enter_email_hint;

  /// No description provided for @login_enter_email_error.
  ///
  /// In pt, this message translates to:
  /// **'Por favor, insira um e-mail.'**
  String get login_enter_email_error;

  /// No description provided for @login_send_code_btn.
  ///
  /// In pt, this message translates to:
  /// **'Enviar Código'**
  String get login_send_code_btn;

  /// No description provided for @login_send_code_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao enviar código: {message}'**
  String login_send_code_error(String message);

  /// No description provided for @login_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha no login: {message}'**
  String login_error(String message);

  /// No description provided for @signup_title.
  ///
  /// In pt, this message translates to:
  /// **'Criar Conta'**
  String get signup_title;

  /// No description provided for @signup_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Junte-se à BLDR e comece sua jornada fitness com treinos personalizados e acompanhamento nutricional.'**
  String get signup_subtitle;

  /// No description provided for @signup_form_title.
  ///
  /// In pt, this message translates to:
  /// **'Juntar-se ao BLDR'**
  String get signup_form_title;

  /// No description provided for @signup_form_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Começe sua transformação fitness hoje'**
  String get signup_form_subtitle;

  /// No description provided for @signup_full_name_label.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo'**
  String get signup_full_name_label;

  /// No description provided for @signup_full_name_hint.
  ///
  /// In pt, this message translates to:
  /// **'Insira seu nome completo'**
  String get signup_full_name_hint;

  /// No description provided for @signup_full_name_required_error.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo é obrigatório'**
  String get signup_full_name_required_error;

  /// No description provided for @signup_full_name_min_length_error.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo deve ter pelo menos 2 caractéres'**
  String get signup_full_name_min_length_error;

  /// No description provided for @signup_password_min_length_error.
  ///
  /// In pt, this message translates to:
  /// **'Senha deverá conter 8 caractéres'**
  String get signup_password_min_length_error;

  /// No description provided for @signup_password_uppercase_error.
  ///
  /// In pt, this message translates to:
  /// **'Senha deverá conter pelo menos um caractére em maiúsculo'**
  String get signup_password_uppercase_error;

  /// No description provided for @signup_password_number_error.
  ///
  /// In pt, this message translates to:
  /// **'Senha deverá conter pelo menos um número'**
  String get signup_password_number_error;

  /// No description provided for @signup_confirm_password_label.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar Senha'**
  String get signup_confirm_password_label;

  /// No description provided for @signup_confirm_password_hint.
  ///
  /// In pt, this message translates to:
  /// **'Confirme sua senha'**
  String get signup_confirm_password_hint;

  /// No description provided for @signup_confirm_password_required_error.
  ///
  /// In pt, this message translates to:
  /// **'Por favor confirme sua senha'**
  String get signup_confirm_password_required_error;

  /// No description provided for @signup_passwords_mismatch_error.
  ///
  /// In pt, this message translates to:
  /// **'Senhas não coincidem'**
  String get signup_passwords_mismatch_error;

  /// No description provided for @signup_agree_terms_prefix.
  ///
  /// In pt, this message translates to:
  /// **'Eu concordo com os '**
  String get signup_agree_terms_prefix;

  /// No description provided for @signup_terms_of_service.
  ///
  /// In pt, this message translates to:
  /// **'Termos de Serviço'**
  String get signup_terms_of_service;

  /// No description provided for @signup_privacy_policy.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get signup_privacy_policy;

  /// No description provided for @signup_must_agree_terms_error.
  ///
  /// In pt, this message translates to:
  /// **'Por favor concorde com os Termos de Serviço'**
  String get signup_must_agree_terms_error;

  /// No description provided for @signup_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro no cadastro: {message}'**
  String signup_error(String message);

  /// No description provided for @signup_create_account_btn.
  ///
  /// In pt, this message translates to:
  /// **'Criar Conta'**
  String get signup_create_account_btn;

  /// No description provided for @signup_already_have_account.
  ///
  /// In pt, this message translates to:
  /// **'Já possui uma conta? '**
  String get signup_already_have_account;

  /// No description provided for @signup_confirm_email_title.
  ///
  /// In pt, this message translates to:
  /// **'Confirme seu E-mail'**
  String get signup_confirm_email_title;

  /// No description provided for @signup_confirm_email_sent_to.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos um e-mail de confirmação para:'**
  String get signup_confirm_email_sent_to;

  /// No description provided for @signup_confirm_email_instruction.
  ///
  /// In pt, this message translates to:
  /// **'Clique no link do e-mail para confirmar sua conta e continuar.'**
  String get signup_confirm_email_instruction;

  /// No description provided for @signup_resend_email_btn.
  ///
  /// In pt, this message translates to:
  /// **'Reenviar E-mail'**
  String get signup_resend_email_btn;

  /// No description provided for @signup_back_to_login_btn.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao Login'**
  String get signup_back_to_login_btn;

  /// No description provided for @wait_confirm_email_body.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos um link de confirmação para o seu endereço de e-mail. Por favor, clique no link para ativar sua conta.'**
  String get wait_confirm_email_body;

  /// No description provided for @wait_confirm_no_email_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível encontrar o e-mail do usuário.'**
  String get wait_confirm_no_email_error;

  /// No description provided for @wait_confirm_email_resent_success.
  ///
  /// In pt, this message translates to:
  /// **'E-mail de confirmação reenviado com sucesso!'**
  String get wait_confirm_email_resent_success;

  /// No description provided for @wait_confirm_back_to_login_btn.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para o Login'**
  String get wait_confirm_back_to_login_btn;

  /// No description provided for @otp_title.
  ///
  /// In pt, this message translates to:
  /// **'Verificar Código'**
  String get otp_title;

  /// No description provided for @otp_heading.
  ///
  /// In pt, this message translates to:
  /// **'Digite o Código'**
  String get otp_heading;

  /// No description provided for @otp_body.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos um código de 6 dígitos para o seu e-mail:'**
  String get otp_body;

  /// No description provided for @otp_validator_error.
  ///
  /// In pt, this message translates to:
  /// **'Digite o código de 6 dígitos'**
  String get otp_validator_error;

  /// No description provided for @otp_verify_btn.
  ///
  /// In pt, this message translates to:
  /// **'Verificar e Continuar'**
  String get otp_verify_btn;

  /// No description provided for @otp_invalid_code_error.
  ///
  /// In pt, this message translates to:
  /// **'Código inválido ou expirado. Tente novamente.'**
  String get otp_invalid_code_error;

  /// No description provided for @new_password_title.
  ///
  /// In pt, this message translates to:
  /// **'Criar Nova Senha'**
  String get new_password_title;

  /// No description provided for @new_password_heading.
  ///
  /// In pt, this message translates to:
  /// **'Defina sua Nova Senha'**
  String get new_password_heading;

  /// No description provided for @new_password_body.
  ///
  /// In pt, this message translates to:
  /// **'Por favor, insira uma nova senha forte para sua conta.'**
  String get new_password_body;

  /// No description provided for @new_password_field_label.
  ///
  /// In pt, this message translates to:
  /// **'Nova Senha'**
  String get new_password_field_label;

  /// No description provided for @new_password_field_hint.
  ///
  /// In pt, this message translates to:
  /// **'Insira sua nova senha'**
  String get new_password_field_hint;

  /// No description provided for @new_password_min_length_error.
  ///
  /// In pt, this message translates to:
  /// **'Senha deverá conter pelo menos 8 caracteres'**
  String get new_password_min_length_error;

  /// No description provided for @new_password_confirm_label.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar Nova Senha'**
  String get new_password_confirm_label;

  /// No description provided for @new_password_confirm_hint.
  ///
  /// In pt, this message translates to:
  /// **'Confirme sua nova senha'**
  String get new_password_confirm_hint;

  /// No description provided for @new_password_passwords_mismatch_error.
  ///
  /// In pt, this message translates to:
  /// **'As senhas não coincidem'**
  String get new_password_passwords_mismatch_error;

  /// No description provided for @new_password_save_btn.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Nova Senha'**
  String get new_password_save_btn;

  /// No description provided for @new_password_success.
  ///
  /// In pt, this message translates to:
  /// **'Senha atualizada com sucesso!'**
  String get new_password_success;

  /// No description provided for @new_password_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao atualizar senha: {message}'**
  String new_password_error(String message);

  /// No description provided for @new_password_confirm_required_error.
  ///
  /// In pt, this message translates to:
  /// **'Por favor, confirme sua senha'**
  String get new_password_confirm_required_error;

  /// No description provided for @onboarding_step_indicator.
  ///
  /// In pt, this message translates to:
  /// **'Passo {step} de {total}'**
  String onboarding_step_indicator(int step, int total);

  /// No description provided for @onboarding_exit_dialog_title.
  ///
  /// In pt, this message translates to:
  /// **'Sair da Configuração?'**
  String get onboarding_exit_dialog_title;

  /// No description provided for @onboarding_exit_dialog_body.
  ///
  /// In pt, this message translates to:
  /// **'Seu progresso será perdido.'**
  String get onboarding_exit_dialog_body;

  /// No description provided for @onboarding_exit_dialog_exit_btn.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get onboarding_exit_dialog_exit_btn;

  /// No description provided for @onboarding_completion_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao concluir configuração: {error}'**
  String onboarding_completion_error(String error);

  /// No description provided for @onboarding_welcome_title.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao BLDR.'**
  String get onboarding_welcome_title;

  /// No description provided for @onboarding_welcome_body.
  ///
  /// In pt, this message translates to:
  /// **'Vamos configurar seu plano 100% personalizado com a IA HAVOK.'**
  String get onboarding_welcome_body;

  /// No description provided for @onboarding_welcome_bullet_nutrition.
  ///
  /// In pt, this message translates to:
  /// **'Plano de nutrição personalizado'**
  String get onboarding_welcome_bullet_nutrition;

  /// No description provided for @onboarding_welcome_bullet_workout.
  ///
  /// In pt, this message translates to:
  /// **'Treino gerado pelo HAVOK'**
  String get onboarding_welcome_bullet_workout;

  /// No description provided for @onboarding_welcome_bullet_adjustments.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes contínuos conforme sua evolução'**
  String get onboarding_welcome_bullet_adjustments;

  /// No description provided for @onboarding_welcome_duration_hint.
  ///
  /// In pt, this message translates to:
  /// **'Isso levará apenas alguns minutos.'**
  String get onboarding_welcome_duration_hint;

  /// No description provided for @onboarding_goal_title.
  ///
  /// In pt, this message translates to:
  /// **'Qual é a sua meta principal?'**
  String get onboarding_goal_title;

  /// No description provided for @onboarding_goal_body.
  ///
  /// In pt, this message translates to:
  /// **'Isso definirá a direção do seu plano de nutrição.'**
  String get onboarding_goal_body;

  /// No description provided for @onboarding_pace_title.
  ///
  /// In pt, this message translates to:
  /// **'Em qual ritmo você prefere ir?'**
  String get onboarding_pace_title;

  /// No description provided for @onboarding_pace_body.
  ///
  /// In pt, this message translates to:
  /// **'Ritmo agressivo traz resultados mais rápidos, mas exige mais disciplina.'**
  String get onboarding_pace_body;

  /// No description provided for @onboarding_profile_title.
  ///
  /// In pt, this message translates to:
  /// **'Sobre você'**
  String get onboarding_profile_title;

  /// No description provided for @onboarding_profile_body.
  ///
  /// In pt, this message translates to:
  /// **'Essencial para calcular suas metas de nutrição.'**
  String get onboarding_profile_body;

  /// No description provided for @onboarding_profile_age.
  ///
  /// In pt, this message translates to:
  /// **'Idade'**
  String get onboarding_profile_age;

  /// No description provided for @onboarding_profile_height.
  ///
  /// In pt, this message translates to:
  /// **'Altura'**
  String get onboarding_profile_height;

  /// No description provided for @onboarding_profile_weight.
  ///
  /// In pt, this message translates to:
  /// **'Peso'**
  String get onboarding_profile_weight;

  /// No description provided for @onboarding_activity_title.
  ///
  /// In pt, this message translates to:
  /// **'Como é o seu dia-a-dia?'**
  String get onboarding_activity_title;

  /// No description provided for @onboarding_activity_body.
  ///
  /// In pt, this message translates to:
  /// **'Excluindo treinos e esportes — define seu NEAT.'**
  String get onboarding_activity_body;

  /// No description provided for @onboarding_workout_config_title.
  ///
  /// In pt, this message translates to:
  /// **'Configurando seu treino'**
  String get onboarding_workout_config_title;

  /// No description provided for @onboarding_workout_config_body.
  ///
  /// In pt, this message translates to:
  /// **'Essas informações guiam a IA HAVOK na criação do seu plano.'**
  String get onboarding_workout_config_body;

  /// No description provided for @onboarding_experience_section_title.
  ///
  /// In pt, this message translates to:
  /// **'Nível de experiência'**
  String get onboarding_experience_section_title;

  /// No description provided for @onboarding_freq_days_label.
  ///
  /// In pt, this message translates to:
  /// **'Dias por semana'**
  String get onboarding_freq_days_label;

  /// No description provided for @onboarding_duration_section_title.
  ///
  /// In pt, this message translates to:
  /// **'Tempo médio por sessão'**
  String get onboarding_duration_section_title;

  /// No description provided for @onboarding_environment_title.
  ///
  /// In pt, this message translates to:
  /// **'Onde você vai treinar?'**
  String get onboarding_environment_title;

  /// No description provided for @onboarding_environment_body.
  ///
  /// In pt, this message translates to:
  /// **'Isso dirá ao HAVOK quais exercícios incluir.'**
  String get onboarding_environment_body;

  /// No description provided for @onboarding_equipment_title.
  ///
  /// In pt, this message translates to:
  /// **'Quais equipamentos você tem?'**
  String get onboarding_equipment_title;

  /// No description provided for @onboarding_equipment_body.
  ///
  /// In pt, this message translates to:
  /// **'Selecione todos que se aplicam.'**
  String get onboarding_equipment_body;

  /// No description provided for @onboarding_activities_title.
  ///
  /// In pt, this message translates to:
  /// **'Atividades e foco muscular'**
  String get onboarding_activities_title;

  /// No description provided for @onboarding_activities_body.
  ///
  /// In pt, this message translates to:
  /// **'Quais atividades você pratica e onde quer focar.'**
  String get onboarding_activities_body;

  /// No description provided for @onboarding_activities_section_title.
  ///
  /// In pt, this message translates to:
  /// **'Atividades físicas'**
  String get onboarding_activities_section_title;

  /// No description provided for @onboarding_muscles_section_title.
  ///
  /// In pt, this message translates to:
  /// **'Grupos musculares'**
  String get onboarding_muscles_section_title;

  /// No description provided for @onboarding_muscles_body.
  ///
  /// In pt, this message translates to:
  /// **'Selecione os músculos que quer priorizar.'**
  String get onboarding_muscles_body;

  /// No description provided for @onboarding_split_injuries_title.
  ///
  /// In pt, this message translates to:
  /// **'Divisão e lesões'**
  String get onboarding_split_injuries_title;

  /// No description provided for @onboarding_split_injuries_body.
  ///
  /// In pt, this message translates to:
  /// **'Últimas informações para o HAVOK montar seu treino.'**
  String get onboarding_split_injuries_body;

  /// No description provided for @onboarding_split_section_title.
  ///
  /// In pt, this message translates to:
  /// **'Divisão de treino'**
  String get onboarding_split_section_title;

  /// No description provided for @onboarding_split_body.
  ///
  /// In pt, this message translates to:
  /// **'Se não souber, deixe o HAVOK decidir.'**
  String get onboarding_split_body;

  /// No description provided for @onboarding_injuries_section_title.
  ///
  /// In pt, this message translates to:
  /// **'Lesões ou limitações'**
  String get onboarding_injuries_section_title;

  /// No description provided for @onboarding_injuries_body.
  ///
  /// In pt, this message translates to:
  /// **'O HAVOK evitará exercícios que prejudiquem sua recuperação.'**
  String get onboarding_injuries_body;

  /// No description provided for @onboarding_injury_other_hint.
  ///
  /// In pt, this message translates to:
  /// **'Descreva sua lesão...'**
  String get onboarding_injury_other_hint;

  /// No description provided for @onboarding_summary_title.
  ///
  /// In pt, this message translates to:
  /// **'Tudo pronto!'**
  String get onboarding_summary_title;

  /// No description provided for @onboarding_summary_body.
  ///
  /// In pt, this message translates to:
  /// **'Seu plano personalizado foi calculado.'**
  String get onboarding_summary_body;

  /// No description provided for @onboarding_summary_nutrition_section.
  ///
  /// In pt, this message translates to:
  /// **'Nutrição'**
  String get onboarding_summary_nutrition_section;

  /// No description provided for @onboarding_summary_tdee.
  ///
  /// In pt, this message translates to:
  /// **'TDEE: {tdee} kcal/dia'**
  String onboarding_summary_tdee(String tdee);

  /// No description provided for @onboarding_calorie_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'Meta calórica'**
  String get onboarding_calorie_goal_label;

  /// No description provided for @onboarding_protein_label.
  ///
  /// In pt, this message translates to:
  /// **'Proteína'**
  String get onboarding_protein_label;

  /// No description provided for @onboarding_summary_carbs_label.
  ///
  /// In pt, this message translates to:
  /// **'Carboidrato'**
  String get onboarding_summary_carbs_label;

  /// No description provided for @onboarding_summary_fat_label.
  ///
  /// In pt, this message translates to:
  /// **'Gordura'**
  String get onboarding_summary_fat_label;

  /// No description provided for @onboarding_summary_hydration_label.
  ///
  /// In pt, this message translates to:
  /// **'Hidratação'**
  String get onboarding_summary_hydration_label;

  /// No description provided for @onboarding_summary_workout_section.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get onboarding_summary_workout_section;

  /// No description provided for @onboarding_summary_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'Meta'**
  String get onboarding_summary_goal_label;

  /// No description provided for @onboarding_summary_level_label.
  ///
  /// In pt, this message translates to:
  /// **'Nível'**
  String get onboarding_summary_level_label;

  /// No description provided for @onboarding_summary_frequency_label.
  ///
  /// In pt, this message translates to:
  /// **'Frequência'**
  String get onboarding_summary_frequency_label;

  /// No description provided for @onboarding_summary_duration_label.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get onboarding_summary_duration_label;

  /// No description provided for @onboarding_summary_environment_label.
  ///
  /// In pt, this message translates to:
  /// **'Ambiente'**
  String get onboarding_summary_environment_label;

  /// No description provided for @onboarding_summary_split_label.
  ///
  /// In pt, this message translates to:
  /// **'Split'**
  String get onboarding_summary_split_label;

  /// No description provided for @onboarding_summary_focus_label.
  ///
  /// In pt, this message translates to:
  /// **'Foco'**
  String get onboarding_summary_focus_label;

  /// No description provided for @onboarding_summary_confirm_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ao confirmar, o HAVOK gerará seu plano de treino personalizado.'**
  String get onboarding_summary_confirm_hint;

  /// No description provided for @onboarding_tdee_info_title.
  ///
  /// In pt, this message translates to:
  /// **'O que é TDEE?'**
  String get onboarding_tdee_info_title;

  /// No description provided for @onboarding_tdee_info_body.
  ///
  /// In pt, this message translates to:
  /// **'TDEE (Total Daily Energy Expenditure) é a quantidade de calorias que seu corpo gasta por dia. Usamos isso como base para calcular suas metas.'**
  String get onboarding_tdee_info_body;

  /// No description provided for @onboarding_completion_generating_title.
  ///
  /// In pt, this message translates to:
  /// **'Montando sua semana'**
  String get onboarding_completion_generating_title;

  /// No description provided for @onboarding_completion_generating_body.
  ///
  /// In pt, this message translates to:
  /// **'Estou usando o que você me contou para desenhar seu primeiro plano.'**
  String get onboarding_completion_generating_body;

  /// No description provided for @onboarding_completion_ready_title.
  ///
  /// In pt, this message translates to:
  /// **'Sua semana está pronta'**
  String get onboarding_completion_ready_title;

  /// No description provided for @onboarding_completion_plan_fallback_desc.
  ///
  /// In pt, this message translates to:
  /// **'Plano personalizado pelo HAVOK'**
  String get onboarding_completion_plan_fallback_desc;

  /// No description provided for @onboarding_completion_starts_today_label.
  ///
  /// In pt, this message translates to:
  /// **'Começa hoje'**
  String get onboarding_completion_starts_today_label;

  /// No description provided for @onboarding_rest_day.
  ///
  /// In pt, this message translates to:
  /// **'Descanso'**
  String get onboarding_rest_day;

  /// No description provided for @onboarding_completion_adjust_hint.
  ///
  /// In pt, this message translates to:
  /// **'Pode ajustar tudo depois em Treinos e Configurações.'**
  String get onboarding_completion_adjust_hint;

  /// No description provided for @onboarding_completion_regenerate_btn.
  ///
  /// In pt, this message translates to:
  /// **'Quero outra divisão'**
  String get onboarding_completion_regenerate_btn;

  /// No description provided for @onboarding_completion_fallback_title.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui gerar agora.'**
  String get onboarding_completion_fallback_title;

  /// No description provided for @onboarding_completion_fallback_body_with_plan.
  ///
  /// In pt, this message translates to:
  /// **'Criei um plano base para você começar — ajuste quando quiser.'**
  String get onboarding_completion_fallback_body_with_plan;

  /// No description provided for @onboarding_completion_fallback_body_no_plan.
  ///
  /// In pt, this message translates to:
  /// **'Tente novamente em instantes — você pode montar seu treino manualmente em Treinos.'**
  String get onboarding_completion_fallback_body_no_plan;

  /// No description provided for @onboarding_completion_today_workout_label.
  ///
  /// In pt, this message translates to:
  /// **'Treino de hoje'**
  String get onboarding_completion_today_workout_label;

  /// No description provided for @onboarding_summary_review_title.
  ///
  /// In pt, this message translates to:
  /// **'Revise suas Escolhas'**
  String get onboarding_summary_review_title;

  /// No description provided for @onboarding_summary_perfect_body.
  ///
  /// In pt, this message translates to:
  /// **'Perfeito! Usaremos essas informações para criar a sua experiência fitness personalizada!'**
  String get onboarding_summary_perfect_body;

  /// No description provided for @onboarding_summary_edit_btn.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get onboarding_summary_edit_btn;

  /// No description provided for @common_loading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando…'**
  String get common_loading;

  /// No description provided for @dashboard_greeting_morning.
  ///
  /// In pt, this message translates to:
  /// **'Bom Dia'**
  String get dashboard_greeting_morning;

  /// No description provided for @dashboard_greeting_afternoon.
  ///
  /// In pt, this message translates to:
  /// **'Boa Tarde'**
  String get dashboard_greeting_afternoon;

  /// No description provided for @dashboard_greeting_evening.
  ///
  /// In pt, this message translates to:
  /// **'Boa Noite'**
  String get dashboard_greeting_evening;

  /// No description provided for @dashboard_guest_user.
  ///
  /// In pt, this message translates to:
  /// **'Convidado'**
  String get dashboard_guest_user;

  /// No description provided for @dashboard_streak_label.
  ///
  /// In pt, this message translates to:
  /// **'Streak'**
  String get dashboard_streak_label;

  /// No description provided for @dashboard_workouts_month_label.
  ///
  /// In pt, this message translates to:
  /// **'Treinos/mês'**
  String get dashboard_workouts_month_label;

  /// No description provided for @dashboard_total_time_label.
  ///
  /// In pt, this message translates to:
  /// **'Tempo total'**
  String get dashboard_total_time_label;

  /// No description provided for @dashboard_achievements_label.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get dashboard_achievements_label;

  /// No description provided for @dashboard_streak_value.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} dia} other{{count} dias}}'**
  String dashboard_streak_value(int count);

  /// No description provided for @dashboard_continue_workout_label.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get dashboard_continue_workout_label;

  /// No description provided for @dashboard_delete_paused_title.
  ///
  /// In pt, this message translates to:
  /// **'Excluir treino pausado?'**
  String get dashboard_delete_paused_title;

  /// No description provided for @dashboard_delete_paused_body.
  ///
  /// In pt, this message translates to:
  /// **'Deseja excluir este treino pausado? O progresso não será recuperado.'**
  String get dashboard_delete_paused_body;

  /// No description provided for @dashboard_delete_btn.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get dashboard_delete_btn;

  /// No description provided for @dashboard_workout_today_title.
  ///
  /// In pt, this message translates to:
  /// **'Treino de hoje'**
  String get dashboard_workout_today_title;

  /// No description provided for @dashboard_workout_load_error_title.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os treinos'**
  String get dashboard_workout_load_error_title;

  /// No description provided for @dashboard_workout_load_error_body.
  ///
  /// In pt, this message translates to:
  /// **'Verifique sua conexão e tente novamente'**
  String get dashboard_workout_load_error_body;

  /// No description provided for @dashboard_welcome_title.
  ///
  /// In pt, this message translates to:
  /// **'Bem vindo ao BLDR'**
  String get dashboard_welcome_title;

  /// No description provided for @dashboard_welcome_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre para acompanhar seus treinos'**
  String get dashboard_welcome_subtitle;

  /// No description provided for @dashboard_login_btn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get dashboard_login_btn;

  /// No description provided for @dashboard_workout_in_progress.
  ///
  /// In pt, this message translates to:
  /// **'Treino em andamento'**
  String get dashboard_workout_in_progress;

  /// No description provided for @dashboard_finish_workout_btn.
  ///
  /// In pt, this message translates to:
  /// **'Finalizar treino'**
  String get dashboard_finish_workout_btn;

  /// No description provided for @dashboard_workout_ready.
  ///
  /// In pt, this message translates to:
  /// **'Pronto para treinar?'**
  String get dashboard_workout_ready;

  /// No description provided for @dashboard_workout_havok_generated.
  ///
  /// In pt, this message translates to:
  /// **'Gerado pelo HAVOK no seu onboarding'**
  String get dashboard_workout_havok_generated;

  /// No description provided for @dashboard_workout_next_session.
  ///
  /// In pt, this message translates to:
  /// **'Começar próxima sessão'**
  String get dashboard_workout_next_session;

  /// No description provided for @dashboard_workout_start_btn.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar treino'**
  String get dashboard_workout_start_btn;

  /// No description provided for @dashboard_finish_workout_dialog_title.
  ///
  /// In pt, this message translates to:
  /// **'Finalizar Treino'**
  String get dashboard_finish_workout_dialog_title;

  /// No description provided for @dashboard_finish_workout_dialog_body.
  ///
  /// In pt, this message translates to:
  /// **'Você tem certeza que quer completar seu treino atual?'**
  String get dashboard_finish_workout_dialog_body;

  /// No description provided for @dashboard_complete_workout_btn.
  ///
  /// In pt, this message translates to:
  /// **'Completar'**
  String get dashboard_complete_workout_btn;

  /// No description provided for @dashboard_workout_completed_success.
  ///
  /// In pt, this message translates to:
  /// **'Treino finalizado com sucesso!'**
  String get dashboard_workout_completed_success;

  /// No description provided for @dashboard_workout_done_label.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get dashboard_workout_done_label;

  /// No description provided for @dashboard_done_duration_label.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get dashboard_done_duration_label;

  /// No description provided for @dashboard_done_sets_label.
  ///
  /// In pt, this message translates to:
  /// **'Séries'**
  String get dashboard_done_sets_label;

  /// No description provided for @dashboard_done_volume_label.
  ///
  /// In pt, this message translates to:
  /// **'Volume'**
  String get dashboard_done_volume_label;

  /// No description provided for @dashboard_finish_workout_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao finalizar treino: {error}'**
  String dashboard_finish_workout_error(String error);

  /// No description provided for @dashboard_no_workouts_available.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum treino disponível no momento'**
  String get dashboard_no_workouts_available;

  /// No description provided for @dashboard_weight_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'Peso alvo'**
  String get dashboard_weight_goal_label;

  /// No description provided for @dashboard_goal_target.
  ///
  /// In pt, this message translates to:
  /// **'meta {value} {unit}'**
  String dashboard_goal_target(String value, String unit);

  /// No description provided for @dashboard_goal_empty_title.
  ///
  /// In pt, this message translates to:
  /// **'Defina seu objetivo'**
  String get dashboard_goal_empty_title;

  /// No description provided for @dashboard_goal_empty_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Crie uma meta na aba Progresso'**
  String get dashboard_goal_empty_subtitle;

  /// No description provided for @dashboard_calories_label.
  ///
  /// In pt, this message translates to:
  /// **'Calorias'**
  String get dashboard_calories_label;

  /// No description provided for @dashboard_calories_of_target.
  ///
  /// In pt, this message translates to:
  /// **'de {target} kcal'**
  String dashboard_calories_of_target(int target);

  /// No description provided for @dashboard_macros_label.
  ///
  /// In pt, this message translates to:
  /// **'Macros'**
  String get dashboard_macros_label;

  /// No description provided for @dashboard_macro_protein_abbrev.
  ///
  /// In pt, this message translates to:
  /// **'P'**
  String get dashboard_macro_protein_abbrev;

  /// No description provided for @dashboard_macro_carbs_abbrev.
  ///
  /// In pt, this message translates to:
  /// **'C'**
  String get dashboard_macro_carbs_abbrev;

  /// No description provided for @dashboard_macro_fat_abbrev.
  ///
  /// In pt, this message translates to:
  /// **'G'**
  String get dashboard_macro_fat_abbrev;

  /// No description provided for @dashboard_seven_days.
  ///
  /// In pt, this message translates to:
  /// **'7 dias'**
  String get dashboard_seven_days;

  /// No description provided for @dashboard_workouts_count.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} treino} other{{count} treinos}}'**
  String dashboard_workouts_count(int count);

  /// No description provided for @dashboard_havok_insight_title.
  ///
  /// In pt, this message translates to:
  /// **'Sua semana em um relance'**
  String get dashboard_havok_insight_title;

  /// No description provided for @dashboard_havok_insight_body.
  ///
  /// In pt, this message translates to:
  /// **'Em breve o HAVOK vai comentar sua aderência ao plano, proteína e streak diretamente aqui.'**
  String get dashboard_havok_insight_body;

  /// No description provided for @dashboard_havok_insight_action_btn.
  ///
  /// In pt, this message translates to:
  /// **'Ver progresso'**
  String get dashboard_havok_insight_action_btn;

  /// No description provided for @dashboard_level_label.
  ///
  /// In pt, this message translates to:
  /// **'Nível {level}'**
  String dashboard_level_label(String level);

  /// No description provided for @dashboard_partners_title.
  ///
  /// In pt, this message translates to:
  /// **'Parceiros'**
  String get dashboard_partners_title;

  /// No description provided for @dashboard_partner_view_offer_btn.
  ///
  /// In pt, this message translates to:
  /// **'Ver oferta'**
  String get dashboard_partner_view_offer_btn;

  /// No description provided for @dashboard_partner_copy_coupon_btn.
  ///
  /// In pt, this message translates to:
  /// **'Copiar cupom'**
  String get dashboard_partner_copy_coupon_btn;

  /// No description provided for @dashboard_partners_view_all_btn.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos'**
  String get dashboard_partners_view_all_btn;

  /// No description provided for @dashboard_partner_coupon_copied.
  ///
  /// In pt, this message translates to:
  /// **'Cupom \"{coupon}\" copiado!'**
  String dashboard_partner_coupon_copied(String coupon);

  /// No description provided for @dashboard_quick_log_title.
  ///
  /// In pt, this message translates to:
  /// **'Registro Rápido'**
  String get dashboard_quick_log_title;

  /// No description provided for @dashboard_quick_log_meal.
  ///
  /// In pt, this message translates to:
  /// **'Registrar Refeição'**
  String get dashboard_quick_log_meal;

  /// No description provided for @dashboard_quick_log_workout.
  ///
  /// In pt, this message translates to:
  /// **'Registrar Exercício'**
  String get dashboard_quick_log_workout;

  /// No description provided for @dashboard_quick_log_weight.
  ///
  /// In pt, this message translates to:
  /// **'Registrar Peso'**
  String get dashboard_quick_log_weight;

  /// No description provided for @dashboard_quick_log_water.
  ///
  /// In pt, this message translates to:
  /// **'Registrar Água'**
  String get dashboard_quick_log_water;

  /// No description provided for @whoop_card_connect_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Conecte seu Whoop para ver Sleep, Recovery e Strain.'**
  String get whoop_card_connect_subtitle;

  /// No description provided for @whoop_card_connect_btn.
  ///
  /// In pt, this message translates to:
  /// **'Conectar'**
  String get whoop_card_connect_btn;

  /// No description provided for @whoop_card_today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get whoop_card_today;

  /// No description provided for @whoop_card_sleep_label.
  ///
  /// In pt, this message translates to:
  /// **'SONO'**
  String get whoop_card_sleep_label;

  /// No description provided for @whoop_card_recovery_label.
  ///
  /// In pt, this message translates to:
  /// **'RECOVERY'**
  String get whoop_card_recovery_label;

  /// No description provided for @whoop_card_strain_label.
  ///
  /// In pt, this message translates to:
  /// **'STRAIN'**
  String get whoop_card_strain_label;

  /// No description provided for @whoop_card_recovery_tip_low.
  ///
  /// In pt, this message translates to:
  /// **'Recovery baixo — priorize descanso hoje.'**
  String get whoop_card_recovery_tip_low;

  /// No description provided for @whoop_card_recovery_tip_med.
  ///
  /// In pt, this message translates to:
  /// **'Recovery moderado — treino leve ou técnico.'**
  String get whoop_card_recovery_tip_med;

  /// No description provided for @whoop_card_recovery_tip_high.
  ///
  /// In pt, this message translates to:
  /// **'Recovery alto — dia ideal para esforço intenso.'**
  String get whoop_card_recovery_tip_high;

  /// No description provided for @nav_tab_dashboard.
  ///
  /// In pt, this message translates to:
  /// **'Dashboard'**
  String get nav_tab_dashboard;

  /// No description provided for @nav_tab_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get nav_tab_workouts;

  /// No description provided for @nav_tab_community.
  ///
  /// In pt, this message translates to:
  /// **'Comunidade'**
  String get nav_tab_community;

  /// No description provided for @nav_tab_nutrition.
  ///
  /// In pt, this message translates to:
  /// **'Nutrição'**
  String get nav_tab_nutrition;

  /// No description provided for @nav_tab_profile.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get nav_tab_profile;

  /// No description provided for @nav_club_label.
  ///
  /// In pt, this message translates to:
  /// **'BLDR Club'**
  String get nav_club_label;

  /// No description provided for @component_workout_start_btn.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar'**
  String get component_workout_start_btn;

  /// No description provided for @component_series_label.
  ///
  /// In pt, this message translates to:
  /// **'Série {index}'**
  String component_series_label(int index);

  /// No description provided for @component_current_badge.
  ///
  /// In pt, this message translates to:
  /// **'Atual'**
  String get component_current_badge;

  /// No description provided for @component_kcal_label.
  ///
  /// In pt, this message translates to:
  /// **'{calories} kcal'**
  String component_kcal_label(int calories);

  /// No description provided for @component_macro_detail.
  ///
  /// In pt, this message translates to:
  /// **'P {protein}g · C {carbs}g · G {fat}g · {portion}'**
  String component_macro_detail(
      String protein, String carbs, String fat, String portion);

  /// No description provided for @common_delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get common_delete;

  /// No description provided for @workouts_title.
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get workouts_title;

  /// No description provided for @workouts_search_hint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar treino…'**
  String get workouts_search_hint;

  /// No description provided for @workouts_today_hero_label.
  ///
  /// In pt, this message translates to:
  /// **'Treino de hoje'**
  String get workouts_today_hero_label;

  /// No description provided for @workouts_today_with_label.
  ///
  /// In pt, this message translates to:
  /// **'Hoje · {label}'**
  String workouts_today_with_label(String label);

  /// No description provided for @workouts_today_hero_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver o plano completo da semana'**
  String get workouts_today_hero_subtitle;

  /// No description provided for @workouts_continue_title.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get workouts_continue_title;

  /// No description provided for @workouts_active_banner_text.
  ///
  /// In pt, this message translates to:
  /// **'Treino em andamento — continuar'**
  String get workouts_active_banner_text;

  /// No description provided for @workouts_my_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Meus treinos'**
  String get workouts_my_workouts;

  /// No description provided for @workouts_created_by_me.
  ///
  /// In pt, this message translates to:
  /// **'Criados por mim'**
  String get workouts_created_by_me;

  /// No description provided for @workouts_from_my_trainer.
  ///
  /// In pt, this message translates to:
  /// **'Do meu personal'**
  String get workouts_from_my_trainer;

  /// No description provided for @workouts_empty_state.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum treino criado ainda'**
  String get workouts_empty_state;

  /// No description provided for @workouts_empty_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Crie seu primeiro treino personalizado'**
  String get workouts_empty_subtitle;

  /// No description provided for @workouts_create_btn.
  ///
  /// In pt, this message translates to:
  /// **'Criar treino'**
  String get workouts_create_btn;

  /// No description provided for @workouts_from_photo_btn.
  ///
  /// In pt, this message translates to:
  /// **'A partir de foto'**
  String get workouts_from_photo_btn;

  /// No description provided for @workouts_photo_camera.
  ///
  /// In pt, this message translates to:
  /// **'Câmera'**
  String get workouts_photo_camera;

  /// No description provided for @workouts_photo_gallery.
  ///
  /// In pt, this message translates to:
  /// **'Galeria'**
  String get workouts_photo_gallery;

  /// No description provided for @workouts_photo_no_exercises.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível identificar exercícios na imagem. Tente outra foto.'**
  String get workouts_photo_no_exercises;

  /// No description provided for @workouts_photo_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao analisar foto: {error}'**
  String workouts_photo_error(String error);

  /// No description provided for @workouts_trainer_empty_state.
  ///
  /// In pt, this message translates to:
  /// **'Treinos do personal — em desenvolvimento'**
  String get workouts_trainer_empty_state;

  /// No description provided for @workouts_trainer_empty_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Em breve você poderá receber treinos direcionados pelo seu personal trainer.'**
  String get workouts_trainer_empty_subtitle;

  /// No description provided for @workouts_bldr_library.
  ///
  /// In pt, this message translates to:
  /// **'Biblioteca BLDR'**
  String get workouts_bldr_library;

  /// No description provided for @workouts_see_less.
  ///
  /// In pt, this message translates to:
  /// **'Ver menos'**
  String get workouts_see_less;

  /// No description provided for @workouts_see_all.
  ///
  /// In pt, this message translates to:
  /// **'Ver tudo'**
  String get workouts_see_all;

  /// No description provided for @workouts_bldr_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum treino BLDR disponível'**
  String get workouts_bldr_empty;

  /// No description provided for @workouts_start_workout_btn.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar treino'**
  String get workouts_start_workout_btn;

  /// No description provided for @workouts_exercises_header.
  ///
  /// In pt, this message translates to:
  /// **'Exercícios'**
  String get workouts_exercises_header;

  /// No description provided for @workouts_exercises_count.
  ///
  /// In pt, this message translates to:
  /// **'{exercises} · {sets} séries'**
  String workouts_exercises_count(int exercises, int sets);

  /// No description provided for @workouts_sets.
  ///
  /// In pt, this message translates to:
  /// **'{count} séries'**
  String workouts_sets(int count);

  /// No description provided for @workouts_reps.
  ///
  /// In pt, this message translates to:
  /// **'{count} reps'**
  String workouts_reps(int count);

  /// No description provided for @workouts_no_exercises.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum exercício'**
  String get workouts_no_exercises;

  /// No description provided for @workouts_technique_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Técnica não disponível para este exercício.'**
  String get workouts_technique_unavailable;

  /// No description provided for @workouts_delete_title.
  ///
  /// In pt, this message translates to:
  /// **'Excluir treino'**
  String get workouts_delete_title;

  /// No description provided for @workouts_delete_body.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir \"{name}\"?\nEsta ação não pode ser desfeita.'**
  String workouts_delete_body(String name);

  /// No description provided for @workouts_deleted_snackbar.
  ///
  /// In pt, this message translates to:
  /// **'\"{name}\" excluído'**
  String workouts_deleted_snackbar(String name);

  /// No description provided for @workouts_delete_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao excluir: {error}'**
  String workouts_delete_error(String error);

  /// No description provided for @workouts_start_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao iniciar treino'**
  String get workouts_start_error;

  /// No description provided for @workouts_difficulty_label.
  ///
  /// In pt, this message translates to:
  /// **'Nível {level}'**
  String workouts_difficulty_label(int level);

  /// No description provided for @plan_current_week.
  ///
  /// In pt, this message translates to:
  /// **'Semana atual'**
  String get plan_current_week;

  /// No description provided for @plan_see_plan.
  ///
  /// In pt, this message translates to:
  /// **'Ver plano →'**
  String get plan_see_plan;

  /// No description provided for @plan_workout_done.
  ///
  /// In pt, this message translates to:
  /// **'Treino realizado'**
  String get plan_workout_done;

  /// No description provided for @plan_workout_not_done.
  ///
  /// In pt, this message translates to:
  /// **'Treino não feito'**
  String get plan_workout_not_done;

  /// No description provided for @plan_no_record.
  ///
  /// In pt, this message translates to:
  /// **'Sem registro para este dia.'**
  String get plan_no_record;

  /// No description provided for @plan_view_week_btn.
  ///
  /// In pt, this message translates to:
  /// **'Ver plano da semana'**
  String get plan_view_week_btn;

  /// No description provided for @plan_title.
  ///
  /// In pt, this message translates to:
  /// **'Meu plano'**
  String get plan_title;

  /// No description provided for @plan_change_btn.
  ///
  /// In pt, this message translates to:
  /// **'Alterar'**
  String get plan_change_btn;

  /// No description provided for @plan_of_total_workouts.
  ///
  /// In pt, this message translates to:
  /// **'de {total} treinos'**
  String plan_of_total_workouts(int total);

  /// No description provided for @plan_workouts_count.
  ///
  /// In pt, this message translates to:
  /// **'{count} treinos'**
  String plan_workouts_count(int count);

  /// No description provided for @plan_remaining.
  ///
  /// In pt, this message translates to:
  /// **'{count} restantes nesta semana'**
  String plan_remaining(int count);

  /// No description provided for @plan_streak_singular.
  ///
  /// In pt, this message translates to:
  /// **'dia seguido'**
  String get plan_streak_singular;

  /// No description provided for @plan_streak_plural.
  ///
  /// In pt, this message translates to:
  /// **'dias seguidos'**
  String get plan_streak_plural;

  /// No description provided for @plan_xp_week.
  ///
  /// In pt, this message translates to:
  /// **'XP esta semana'**
  String get plan_xp_week;

  /// No description provided for @plan_xp_earned.
  ///
  /// In pt, this message translates to:
  /// **'+{xp} XP'**
  String plan_xp_earned(int xp);

  /// No description provided for @plan_edit_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Editar plano semanal'**
  String get plan_edit_sheet_title;

  /// No description provided for @plan_split_section.
  ///
  /// In pt, this message translates to:
  /// **'Divisão de treinos'**
  String get plan_split_section;

  /// No description provided for @plan_days_section.
  ///
  /// In pt, this message translates to:
  /// **'Dias da semana'**
  String get plan_days_section;

  /// No description provided for @plan_training_rest_summary.
  ///
  /// In pt, this message translates to:
  /// **'{training} treino · {rest} descanso'**
  String plan_training_rest_summary(int training, int rest);

  /// No description provided for @plan_days_toggle_hint.
  ///
  /// In pt, this message translates to:
  /// **'Toque em um dia para alternar entre treino e descanso'**
  String get plan_days_toggle_hint;

  /// No description provided for @plan_save_btn.
  ///
  /// In pt, this message translates to:
  /// **'Salvar alterações'**
  String get plan_save_btn;

  /// No description provided for @plan_save_success.
  ///
  /// In pt, this message translates to:
  /// **'Plano atualizado com sucesso!'**
  String get plan_save_success;

  /// No description provided for @plan_save_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao salvar: {error}'**
  String plan_save_error(String error);

  /// No description provided for @plan_pro_title.
  ///
  /// In pt, this message translates to:
  /// **'Desbloqueie o plano premium'**
  String get plan_pro_title;

  /// No description provided for @plan_pro_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Personalize cada dia da sua semana'**
  String get plan_pro_subtitle;

  /// No description provided for @plan_see_plans_btn.
  ///
  /// In pt, this message translates to:
  /// **'Ver planos'**
  String get plan_see_plans_btn;

  /// No description provided for @plan_pro_feature_1.
  ///
  /// In pt, this message translates to:
  /// **'Escolher treino específico por dia'**
  String get plan_pro_feature_1;

  /// No description provided for @plan_pro_feature_2.
  ///
  /// In pt, this message translates to:
  /// **'Alterar o plano livremente'**
  String get plan_pro_feature_2;

  /// No description provided for @plan_pro_feature_3.
  ///
  /// In pt, this message translates to:
  /// **'Usar treinos personalizados no plano'**
  String get plan_pro_feature_3;

  /// No description provided for @plan_pro_feature_4.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização com Apple Watch'**
  String get plan_pro_feature_4;

  /// No description provided for @plan_pro_feature_5.
  ///
  /// In pt, this message translates to:
  /// **'Analytics avançados de progresso'**
  String get plan_pro_feature_5;

  /// No description provided for @plan_do_now_btn.
  ///
  /// In pt, this message translates to:
  /// **'Fazer agora'**
  String get plan_do_now_btn;

  /// No description provided for @plan_today_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Treino de hoje'**
  String get plan_today_sheet_title;

  /// No description provided for @plan_next_workout.
  ///
  /// In pt, this message translates to:
  /// **'Ver treino'**
  String get plan_next_workout;

  /// No description provided for @plan_rest_day.
  ///
  /// In pt, this message translates to:
  /// **'Descanso'**
  String get plan_rest_day;

  /// No description provided for @plan_not_done.
  ///
  /// In pt, this message translates to:
  /// **'Não feito'**
  String get plan_not_done;

  /// No description provided for @plan_extra_badge.
  ///
  /// In pt, this message translates to:
  /// **'Extra'**
  String get plan_extra_badge;

  /// No description provided for @plan_extras_label.
  ///
  /// In pt, this message translates to:
  /// **'Extras'**
  String get plan_extras_label;

  /// No description provided for @plan_delete_record_btn.
  ///
  /// In pt, this message translates to:
  /// **'Excluir registro'**
  String get plan_delete_record_btn;

  /// No description provided for @plan_delete_record_title.
  ///
  /// In pt, this message translates to:
  /// **'Excluir registro?'**
  String get plan_delete_record_title;

  /// No description provided for @plan_delete_record_body.
  ///
  /// In pt, this message translates to:
  /// **'Deseja excluir este registro de treino? Esta ação não pode ser desfeita.'**
  String get plan_delete_record_body;

  /// No description provided for @plan_delete_record_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao excluir registro.'**
  String get plan_delete_record_error;

  /// No description provided for @plan_edit_btn.
  ///
  /// In pt, this message translates to:
  /// **'Editar plano'**
  String get plan_edit_btn;

  /// No description provided for @plan_register_extra_btn.
  ///
  /// In pt, this message translates to:
  /// **'Registrar extra'**
  String get plan_register_extra_btn;

  /// No description provided for @plan_extra_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Registrar atividade extra'**
  String get plan_extra_sheet_title;

  /// No description provided for @plan_extra_sheet_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Atividade fora do plano · +50 XP'**
  String get plan_extra_sheet_subtitle;

  /// No description provided for @plan_extra_type_label.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de atividade'**
  String get plan_extra_type_label;

  /// No description provided for @plan_extra_duration_label.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get plan_extra_duration_label;

  /// No description provided for @plan_extra_notes_label.
  ///
  /// In pt, this message translates to:
  /// **'Notas (opcional)'**
  String get plan_extra_notes_label;

  /// No description provided for @plan_extra_notes_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: partida de futebol com amigos'**
  String get plan_extra_notes_hint;

  /// No description provided for @plan_extra_register_btn.
  ///
  /// In pt, this message translates to:
  /// **'Registrar + 50 XP'**
  String get plan_extra_register_btn;

  /// No description provided for @plan_extra_register_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao registrar: {error}'**
  String plan_extra_register_error(String error);

  /// No description provided for @plan_extra_register_success.
  ///
  /// In pt, this message translates to:
  /// **'Atividade registrada! +50 XP'**
  String get plan_extra_register_success;

  /// No description provided for @plan_paywall_muscle_message.
  ///
  /// In pt, this message translates to:
  /// **'Desbloqueie a análise muscular completa — BLDR CLUB'**
  String get plan_paywall_muscle_message;

  /// No description provided for @plan_paywall_muscle_btn.
  ///
  /// In pt, this message translates to:
  /// **'Conhecer o BLDR Club'**
  String get plan_paywall_muscle_btn;

  /// No description provided for @workout_stop_title.
  ///
  /// In pt, this message translates to:
  /// **'Concluir treino agora?'**
  String get workout_stop_title;

  /// No description provided for @workout_stop_body.
  ///
  /// In pt, this message translates to:
  /// **'A sessão será concluída com o progresso registrado até aqui.'**
  String get workout_stop_body;

  /// No description provided for @workout_stop_btn.
  ///
  /// In pt, this message translates to:
  /// **'Concluir agora'**
  String get workout_stop_btn;

  /// No description provided for @workout_stop_label.
  ///
  /// In pt, this message translates to:
  /// **'Concluir treino'**
  String get workout_stop_label;

  /// No description provided for @workout_in_progress.
  ///
  /// In pt, this message translates to:
  /// **'EM ANDAMENTO'**
  String get workout_in_progress;

  /// No description provided for @workout_time_label.
  ///
  /// In pt, this message translates to:
  /// **'TEMPO'**
  String get workout_time_label;

  /// No description provided for @workout_set_label.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIE'**
  String get workout_set_label;

  /// No description provided for @workout_exercise_of.
  ///
  /// In pt, this message translates to:
  /// **'Exercício {current} de {total}'**
  String workout_exercise_of(int current, int total);

  /// No description provided for @workout_percent_done.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% concluído'**
  String workout_percent_done(int percent);

  /// No description provided for @workout_see_technique.
  ///
  /// In pt, this message translates to:
  /// **'Ver técnica'**
  String get workout_see_technique;

  /// No description provided for @workout_paywall_muscle_message.
  ///
  /// In pt, this message translates to:
  /// **'Veja quais músculos secundários você está ativando — BLDR Club'**
  String get workout_paywall_muscle_message;

  /// No description provided for @workout_technique_fallback.
  ///
  /// In pt, this message translates to:
  /// **'Técnica'**
  String get workout_technique_fallback;

  /// No description provided for @workout_execution_label.
  ///
  /// In pt, this message translates to:
  /// **'Execução'**
  String get workout_execution_label;

  /// No description provided for @workout_no_instructions.
  ///
  /// In pt, this message translates to:
  /// **'Sem instruções disponíveis.'**
  String get workout_no_instructions;

  /// No description provided for @workout_load_kg.
  ///
  /// In pt, this message translates to:
  /// **'Carga (kg)'**
  String get workout_load_kg;

  /// No description provided for @workout_decrease_load.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir carga'**
  String get workout_decrease_load;

  /// No description provided for @workout_increase_load.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar carga'**
  String get workout_increase_load;

  /// No description provided for @workout_reps_label.
  ///
  /// In pt, this message translates to:
  /// **'Repetições'**
  String get workout_reps_label;

  /// No description provided for @workout_decrease_reps.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir repetições'**
  String get workout_decrease_reps;

  /// No description provided for @workout_increase_reps.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar repetições'**
  String get workout_increase_reps;

  /// No description provided for @workout_resting.
  ///
  /// In pt, this message translates to:
  /// **'DESCANSANDO'**
  String get workout_resting;

  /// No description provided for @workout_next_set.
  ///
  /// In pt, this message translates to:
  /// **'Próxima: série {set} de {total}'**
  String workout_next_set(int set, int total);

  /// No description provided for @workout_add_rest_label.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar 15 segundos ao descanso'**
  String get workout_add_rest_label;

  /// No description provided for @workout_skip_rest.
  ///
  /// In pt, this message translates to:
  /// **'Pular descanso'**
  String get workout_skip_rest;

  /// No description provided for @workout_exercises_label.
  ///
  /// In pt, this message translates to:
  /// **'Exercícios'**
  String get workout_exercises_label;

  /// No description provided for @workout_set_current.
  ///
  /// In pt, this message translates to:
  /// **'Atual'**
  String get workout_set_current;

  /// No description provided for @workout_next_up.
  ///
  /// In pt, this message translates to:
  /// **'A seguir'**
  String get workout_next_up;

  /// No description provided for @workout_skip_exercise.
  ///
  /// In pt, this message translates to:
  /// **'Pular exercício'**
  String get workout_skip_exercise;

  /// No description provided for @workout_confirm_set_btn.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar série'**
  String get workout_confirm_set_btn;

  /// No description provided for @workout_rest_edit_label.
  ///
  /// In pt, this message translates to:
  /// **'Editar tempo de descanso'**
  String get workout_rest_edit_label;

  /// No description provided for @workout_rest_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Tempo de descanso'**
  String get workout_rest_sheet_title;

  /// No description provided for @workout_confirm_btn.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get workout_confirm_btn;

  /// No description provided for @workout_finished_title.
  ///
  /// In pt, this message translates to:
  /// **'Treino Concluído!'**
  String get workout_finished_title;

  /// No description provided for @workout_stat_time.
  ///
  /// In pt, this message translates to:
  /// **'Tempo'**
  String get workout_stat_time;

  /// No description provided for @workout_stat_sets.
  ///
  /// In pt, this message translates to:
  /// **'Séries'**
  String get workout_stat_sets;

  /// No description provided for @workout_finish_btn.
  ///
  /// In pt, this message translates to:
  /// **'Finalizar'**
  String get workout_finish_btn;

  /// No description provided for @common_today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get common_today;

  /// No description provided for @common_required_field.
  ///
  /// In pt, this message translates to:
  /// **'Campo obrigatório'**
  String get common_required_field;

  /// No description provided for @common_invalid_value.
  ///
  /// In pt, this message translates to:
  /// **'Valor inválido'**
  String get common_invalid_value;

  /// No description provided for @common_unauthenticated.
  ///
  /// In pt, this message translates to:
  /// **'Usuário não autenticado.'**
  String get common_unauthenticated;

  /// No description provided for @nutrition_food_removed.
  ///
  /// In pt, this message translates to:
  /// **'Comida removida com sucesso!'**
  String get nutrition_food_removed;

  /// No description provided for @nutrition_remove_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao remover item.'**
  String get nutrition_remove_error;

  /// No description provided for @nutrition_daily_summary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo diário'**
  String get nutrition_daily_summary;

  /// No description provided for @nutrition_protein.
  ///
  /// In pt, this message translates to:
  /// **'Proteína'**
  String get nutrition_protein;

  /// No description provided for @nutrition_carbs.
  ///
  /// In pt, this message translates to:
  /// **'Carboidrato'**
  String get nutrition_carbs;

  /// No description provided for @nutrition_fat.
  ///
  /// In pt, this message translates to:
  /// **'Gordura'**
  String get nutrition_fat;

  /// No description provided for @nutrition_remaining_today.
  ///
  /// In pt, this message translates to:
  /// **'Restantes hoje'**
  String get nutrition_remaining_today;

  /// No description provided for @nutrition_goal_exceeded.
  ///
  /// In pt, this message translates to:
  /// **'Meta ultrapassada'**
  String get nutrition_goal_exceeded;

  /// No description provided for @nutrition_iqd_gauge_label.
  ///
  /// In pt, this message translates to:
  /// **'IQD · /100'**
  String get nutrition_iqd_gauge_label;

  /// No description provided for @nutrition_fiber.
  ///
  /// In pt, this message translates to:
  /// **'Fibra'**
  String get nutrition_fiber;

  /// No description provided for @nutrition_sodium.
  ///
  /// In pt, this message translates to:
  /// **'Sódio'**
  String get nutrition_sodium;

  /// No description provided for @nutrition_sugars.
  ///
  /// In pt, this message translates to:
  /// **'Açúcares'**
  String get nutrition_sugars;

  /// No description provided for @nutrition_iqd_premium_msg.
  ///
  /// In pt, this message translates to:
  /// **'Análise de qualidade (IQD)\\ndisponível no Premium'**
  String get nutrition_iqd_premium_msg;

  /// No description provided for @nutrition_iqd_premium_btn.
  ///
  /// In pt, this message translates to:
  /// **'Seja Premium'**
  String get nutrition_iqd_premium_btn;

  /// No description provided for @nutrition_meals_section.
  ///
  /// In pt, this message translates to:
  /// **'Refeições'**
  String get nutrition_meals_section;

  /// No description provided for @nutrition_photo_meal_btn.
  ///
  /// In pt, this message translates to:
  /// **'Foto do prato'**
  String get nutrition_photo_meal_btn;

  /// No description provided for @nutrition_search_btn.
  ///
  /// In pt, this message translates to:
  /// **'Buscar alimento'**
  String get nutrition_search_btn;

  /// No description provided for @nutrition_no_food.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum alimento'**
  String get nutrition_no_food;

  /// No description provided for @nutrition_add_btn.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get nutrition_add_btn;

  /// No description provided for @nutrition_unnamed_food.
  ///
  /// In pt, this message translates to:
  /// **'Alimento sem nome'**
  String get nutrition_unnamed_food;

  /// No description provided for @nutrition_item_id_missing.
  ///
  /// In pt, this message translates to:
  /// **'ID do item de comida não encontrado.'**
  String get nutrition_item_id_missing;

  /// No description provided for @nutrition_item_action_question.
  ///
  /// In pt, this message translates to:
  /// **'O que você deseja fazer com este item?'**
  String get nutrition_item_action_question;

  /// No description provided for @nutrition_edit_quantity.
  ///
  /// In pt, this message translates to:
  /// **'Editar quantidade'**
  String get nutrition_edit_quantity;

  /// No description provided for @nutrition_remove_item.
  ///
  /// In pt, this message translates to:
  /// **'Remover item'**
  String get nutrition_remove_item;

  /// No description provided for @nutrition_breakfast.
  ///
  /// In pt, this message translates to:
  /// **'Café da manhã'**
  String get nutrition_breakfast;

  /// No description provided for @nutrition_snack.
  ///
  /// In pt, this message translates to:
  /// **'Lanche'**
  String get nutrition_snack;

  /// No description provided for @nutrition_lunch.
  ///
  /// In pt, this message translates to:
  /// **'Almoço'**
  String get nutrition_lunch;

  /// No description provided for @nutrition_pre_workout.
  ///
  /// In pt, this message translates to:
  /// **'Pré-treino'**
  String get nutrition_pre_workout;

  /// No description provided for @nutrition_post_workout.
  ///
  /// In pt, this message translates to:
  /// **'Pós-treino'**
  String get nutrition_post_workout;

  /// No description provided for @nutrition_dinner.
  ///
  /// In pt, this message translates to:
  /// **'Jantar'**
  String get nutrition_dinner;

  /// No description provided for @nutrition_add_to_meal.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar em: {mealType}'**
  String nutrition_add_to_meal(String mealType);

  /// No description provided for @nutrition_search_db_hint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar comida na base...'**
  String get nutrition_search_db_hint;

  /// No description provided for @nutrition_photo_auto_label.
  ///
  /// In pt, this message translates to:
  /// **'Foto do prato — identificação automática'**
  String get nutrition_photo_auto_label;

  /// No description provided for @nutrition_coming_soon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get nutrition_coming_soon;

  /// No description provided for @nutrition_select_category.
  ///
  /// In pt, this message translates to:
  /// **'Selecione uma categoria ou pesquise acima.'**
  String get nutrition_select_category;

  /// No description provided for @nutrition_cat_meat.
  ///
  /// In pt, this message translates to:
  /// **'Carnes & Aves'**
  String get nutrition_cat_meat;

  /// No description provided for @nutrition_cat_fish.
  ///
  /// In pt, this message translates to:
  /// **'Peixes & Frutos do Mar'**
  String get nutrition_cat_fish;

  /// No description provided for @nutrition_cat_eggs.
  ///
  /// In pt, this message translates to:
  /// **'Ovos'**
  String get nutrition_cat_eggs;

  /// No description provided for @nutrition_cat_dairy.
  ///
  /// In pt, this message translates to:
  /// **'Laticínios'**
  String get nutrition_cat_dairy;

  /// No description provided for @nutrition_cat_fruits.
  ///
  /// In pt, this message translates to:
  /// **'Frutas'**
  String get nutrition_cat_fruits;

  /// No description provided for @nutrition_cat_vegetables.
  ///
  /// In pt, this message translates to:
  /// **'Legumes & Verduras'**
  String get nutrition_cat_vegetables;

  /// No description provided for @nutrition_cat_grains.
  ///
  /// In pt, this message translates to:
  /// **'Grãos & Cereais'**
  String get nutrition_cat_grains;

  /// No description provided for @nutrition_cat_fats.
  ///
  /// In pt, this message translates to:
  /// **'Gorduras & Óleos'**
  String get nutrition_cat_fats;

  /// No description provided for @nutrition_cat_nuts.
  ///
  /// In pt, this message translates to:
  /// **'Oleaginosas'**
  String get nutrition_cat_nuts;

  /// No description provided for @nutrition_cat_sweets.
  ///
  /// In pt, this message translates to:
  /// **'Doces & Sobremesas'**
  String get nutrition_cat_sweets;

  /// No description provided for @nutrition_cat_drinks.
  ///
  /// In pt, this message translates to:
  /// **'Bebidas'**
  String get nutrition_cat_drinks;

  /// No description provided for @nutrition_cat_fastfood.
  ///
  /// In pt, this message translates to:
  /// **'Fast Food'**
  String get nutrition_cat_fastfood;

  /// No description provided for @nutrition_cat_processed.
  ///
  /// In pt, this message translates to:
  /// **'Industrializados'**
  String get nutrition_cat_processed;

  /// No description provided for @nutrition_cat_readymeals.
  ///
  /// In pt, this message translates to:
  /// **'Refeições Prontas'**
  String get nutrition_cat_readymeals;

  /// No description provided for @nutrition_cat_sauces.
  ///
  /// In pt, this message translates to:
  /// **'Molhos & Temperos'**
  String get nutrition_cat_sauces;

  /// No description provided for @nutrition_cat_supplements.
  ///
  /// In pt, this message translates to:
  /// **'Suplementos'**
  String get nutrition_cat_supplements;

  /// No description provided for @hydration_title.
  ///
  /// In pt, this message translates to:
  /// **'Hidratação'**
  String get hydration_title;

  /// No description provided for @hydration_loading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando...'**
  String get hydration_loading;

  /// No description provided for @hydration_consumed.
  ///
  /// In pt, this message translates to:
  /// **'Água consumida'**
  String get hydration_consumed;

  /// No description provided for @hydration_remaining.
  ///
  /// In pt, this message translates to:
  /// **'{value}L restantes'**
  String hydration_remaining(String value);

  /// No description provided for @hydration_total_today.
  ///
  /// In pt, this message translates to:
  /// **'Total hoje'**
  String get hydration_total_today;

  /// No description provided for @hydration_entries.
  ///
  /// In pt, this message translates to:
  /// **'Entradas'**
  String get hydration_entries;

  /// No description provided for @hydration_goal_percent.
  ///
  /// In pt, this message translates to:
  /// **'% da meta'**
  String get hydration_goal_percent;

  /// No description provided for @hydration_custom_amount.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade personalizada'**
  String get hydration_custom_amount;

  /// No description provided for @hydration_remove_last.
  ///
  /// In pt, this message translates to:
  /// **'Remover última entrada'**
  String get hydration_remove_last;

  /// No description provided for @hydration_log_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao registrar água'**
  String get hydration_log_error;

  /// No description provided for @hydration_add_btn.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get hydration_add_btn;

  /// No description provided for @hydration_no_data.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não registrou água hoje.'**
  String get hydration_no_data;

  /// No description provided for @hydration_remove_title.
  ///
  /// In pt, this message translates to:
  /// **'Remover água'**
  String get hydration_remove_title;

  /// No description provided for @hydration_too_small.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade muito pequena para remover por aqui.'**
  String get hydration_too_small;

  /// No description provided for @hydration_removed.
  ///
  /// In pt, this message translates to:
  /// **'Removido: {amount}ml'**
  String hydration_removed(int amount);

  /// No description provided for @hydration_remove_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao remover água'**
  String get hydration_remove_error;

  /// No description provided for @nutrition_search_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro na busca.'**
  String get nutrition_search_error;

  /// No description provided for @nutrition_search_type_prompt.
  ///
  /// In pt, this message translates to:
  /// **'Digite para buscar alimentos.'**
  String get nutrition_search_type_prompt;

  /// No description provided for @nutrition_no_results.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum resultado encontrado.'**
  String get nutrition_no_results;

  /// No description provided for @nutrition_img_not_implemented.
  ///
  /// In pt, this message translates to:
  /// **'Reconhecimento por imagem ainda não implementado'**
  String get nutrition_img_not_implemented;

  /// No description provided for @nutrition_search_food_title.
  ///
  /// In pt, this message translates to:
  /// **'Buscar Alimento'**
  String get nutrition_search_food_title;

  /// No description provided for @nutrition_search_hint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar alimentos...'**
  String get nutrition_search_hint;

  /// No description provided for @nutrition_popular_foods.
  ///
  /// In pt, this message translates to:
  /// **'Alimentos Populares'**
  String get nutrition_popular_foods;

  /// No description provided for @nutrition_search_results_count.
  ///
  /// In pt, this message translates to:
  /// **'Resultados da Busca ({count})'**
  String nutrition_search_results_count(int count);

  /// No description provided for @nutrition_scan_title.
  ///
  /// In pt, this message translates to:
  /// **'Escanear Código'**
  String get nutrition_scan_title;

  /// No description provided for @nutrition_scan_hint.
  ///
  /// In pt, this message translates to:
  /// **'Aponte a câmera para o código de barras'**
  String get nutrition_scan_hint;

  /// No description provided for @nutrition_scan_auto.
  ///
  /// In pt, this message translates to:
  /// **'O código será detectado automaticamente'**
  String get nutrition_scan_auto;

  /// No description provided for @nutrition_scan_flash.
  ///
  /// In pt, this message translates to:
  /// **'Flash'**
  String get nutrition_scan_flash;

  /// No description provided for @nutrition_scan_camera_label.
  ///
  /// In pt, this message translates to:
  /// **'Câmera'**
  String get nutrition_scan_camera_label;

  /// No description provided for @nutrition_tab_recent.
  ///
  /// In pt, this message translates to:
  /// **'Recentes'**
  String get nutrition_tab_recent;

  /// No description provided for @nutrition_tab_favorites.
  ///
  /// In pt, this message translates to:
  /// **'Favoritos'**
  String get nutrition_tab_favorites;

  /// No description provided for @nutrition_tab_manual.
  ///
  /// In pt, this message translates to:
  /// **'Manual'**
  String get nutrition_tab_manual;

  /// No description provided for @nutrition_category_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum alimento encontrado para esta categoria.'**
  String get nutrition_category_empty;

  /// No description provided for @nutrition_recent_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum alimento recente.'**
  String get nutrition_recent_empty;

  /// No description provided for @nutrition_favorites_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum favorito salvo ainda.'**
  String get nutrition_favorites_empty;

  /// No description provided for @nutrition_favorites_hint.
  ///
  /// In pt, this message translates to:
  /// **'Use \"Manual\" e marque \"Salvar nos favoritos\".'**
  String get nutrition_favorites_hint;

  /// No description provided for @nutrition_iqd_impact_label.
  ///
  /// In pt, this message translates to:
  /// **'Impacto no IQD'**
  String get nutrition_iqd_impact_label;

  /// No description provided for @nutrition_saving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando...'**
  String get nutrition_saving;

  /// No description provided for @nutrition_add_meal_btn.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar {mealType}'**
  String nutrition_add_meal_btn(String mealType);

  /// No description provided for @nutrition_food_name_label.
  ///
  /// In pt, this message translates to:
  /// **'Nome da comida'**
  String get nutrition_food_name_label;

  /// No description provided for @nutrition_essential_label.
  ///
  /// In pt, this message translates to:
  /// **'Essencial'**
  String get nutrition_essential_label;

  /// No description provided for @nutrition_calories.
  ///
  /// In pt, this message translates to:
  /// **'Calorias'**
  String get nutrition_calories;

  /// No description provided for @nutrition_carbs_short.
  ///
  /// In pt, this message translates to:
  /// **'Carbo'**
  String get nutrition_carbs_short;

  /// No description provided for @nutrition_iqd_quality_data.
  ///
  /// In pt, this message translates to:
  /// **'Dados de qualidade (IQD)'**
  String get nutrition_iqd_quality_data;

  /// No description provided for @nutrition_fibers.
  ///
  /// In pt, this message translates to:
  /// **'Fibras'**
  String get nutrition_fibers;

  /// No description provided for @nutrition_save_favorites.
  ///
  /// In pt, this message translates to:
  /// **'Salvar nos favoritos'**
  String get nutrition_save_favorites;

  /// No description provided for @nutrition_set_portion.
  ///
  /// In pt, this message translates to:
  /// **'Definir porção'**
  String get nutrition_set_portion;

  /// No description provided for @nutrition_grams.
  ///
  /// In pt, this message translates to:
  /// **'Gramas'**
  String get nutrition_grams;

  /// No description provided for @nutrition_food_label.
  ///
  /// In pt, this message translates to:
  /// **'Alimento'**
  String get nutrition_food_label;

  /// No description provided for @nutrition_unit.
  ///
  /// In pt, this message translates to:
  /// **'Unidade'**
  String get nutrition_unit;

  /// No description provided for @nutrition_unit_weight_label.
  ///
  /// In pt, this message translates to:
  /// **'Peso de 1 unidade:'**
  String get nutrition_unit_weight_label;

  /// No description provided for @nutrition_unit_short.
  ///
  /// In pt, this message translates to:
  /// **'Unid.'**
  String get nutrition_unit_short;

  /// No description provided for @nutrition_quantity_label.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade:'**
  String get nutrition_quantity_label;

  /// No description provided for @nutrition_update_quantity.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar quantidade'**
  String get nutrition_update_quantity;

  /// No description provided for @nutrition_add_food_btn.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar comida'**
  String get nutrition_add_food_btn;

  /// No description provided for @nutrition_favorites_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os favoritos.'**
  String get nutrition_favorites_load_error;

  /// No description provided for @nutrition_fill_one_macro.
  ///
  /// In pt, this message translates to:
  /// **'Preencha pelo menos um valor nutricional.'**
  String get nutrition_fill_one_macro;

  /// No description provided for @nutrition_create_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao criar item.'**
  String get nutrition_create_error;

  /// No description provided for @nutrition_save_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao salvar: {error}'**
  String nutrition_save_error(String error);

  /// No description provided for @nutrition_item_updated.
  ///
  /// In pt, this message translates to:
  /// **'Item atualizado com sucesso!'**
  String get nutrition_item_updated;

  /// No description provided for @nutrition_food_added.
  ///
  /// In pt, this message translates to:
  /// **'Comida adicionada com sucesso!'**
  String get nutrition_food_added;

  /// No description provided for @nutrition_fail.
  ///
  /// In pt, this message translates to:
  /// **'Falha: {error}'**
  String nutrition_fail(String error);

  /// No description provided for @nutrition_scan_hint_qr.
  ///
  /// In pt, this message translates to:
  /// **'Aponte para o código de barras/QR do alimento'**
  String get nutrition_scan_hint_qr;

  /// No description provided for @progress_title.
  ///
  /// In pt, this message translates to:
  /// **'Progresso'**
  String get progress_title;

  /// No description provided for @progress_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao carregar dados do progresso'**
  String get progress_load_error;

  /// No description provided for @progress_period_7d.
  ///
  /// In pt, this message translates to:
  /// **'Últimos 7 dias'**
  String get progress_period_7d;

  /// No description provided for @progress_period_30d.
  ///
  /// In pt, this message translates to:
  /// **'Últimos 30 dias'**
  String get progress_period_30d;

  /// No description provided for @progress_period_3m.
  ///
  /// In pt, this message translates to:
  /// **'Últimos 3 meses'**
  String get progress_period_3m;

  /// No description provided for @progress_period_1y.
  ///
  /// In pt, this message translates to:
  /// **'Último ano'**
  String get progress_period_1y;

  /// No description provided for @progress_tab_general.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get progress_tab_general;

  /// No description provided for @progress_tab_body.
  ///
  /// In pt, this message translates to:
  /// **'Corpo'**
  String get progress_tab_body;

  /// No description provided for @progress_tab_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get progress_tab_workouts;

  /// No description provided for @progress_tab_nutrition.
  ///
  /// In pt, this message translates to:
  /// **'Nutri'**
  String get progress_tab_nutrition;

  /// No description provided for @progress_loading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando dados...'**
  String get progress_loading;

  /// No description provided for @progress_export_compiling.
  ///
  /// In pt, this message translates to:
  /// **'Compilando relatório completo (Corpo, Treino, Nutri)...'**
  String get progress_export_compiling;

  /// No description provided for @progress_no_data_period.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados neste período.'**
  String get progress_no_data_period;

  /// No description provided for @progress_export_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao gerar relatório.'**
  String get progress_export_error;

  /// No description provided for @achievements_title.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get achievements_title;

  /// No description provided for @achievements_unlocked_of_total.
  ///
  /// In pt, this message translates to:
  /// **'{unlocked} de {total} desbloqueadas'**
  String achievements_unlocked_of_total(int unlocked, int total);

  /// No description provided for @achievements_category_first_steps.
  ///
  /// In pt, this message translates to:
  /// **'Primeiros Passos'**
  String get achievements_category_first_steps;

  /// No description provided for @achievements_category_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get achievements_category_workouts;

  /// No description provided for @achievements_category_strength.
  ///
  /// In pt, this message translates to:
  /// **'Força'**
  String get achievements_category_strength;

  /// No description provided for @achievements_category_milestones.
  ///
  /// In pt, this message translates to:
  /// **'Marcos'**
  String get achievements_category_milestones;

  /// No description provided for @achievements_category_nutrition.
  ///
  /// In pt, this message translates to:
  /// **'Nutrição'**
  String get achievements_category_nutrition;

  /// No description provided for @goals_create_dialog_title.
  ///
  /// In pt, this message translates to:
  /// **'Criar novo objetivo'**
  String get goals_create_dialog_title;

  /// No description provided for @goals_title_field.
  ///
  /// In pt, this message translates to:
  /// **'Título do objetivo'**
  String get goals_title_field;

  /// No description provided for @goals_description_field.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get goals_description_field;

  /// No description provided for @goals_target_value_field.
  ///
  /// In pt, this message translates to:
  /// **'Objetivo (valor alvo)'**
  String get goals_target_value_field;

  /// No description provided for @goals_unit_field.
  ///
  /// In pt, this message translates to:
  /// **'Unidade'**
  String get goals_unit_field;

  /// No description provided for @goals_category_field.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get goals_category_field;

  /// No description provided for @goals_category_weight.
  ///
  /// In pt, this message translates to:
  /// **'Peso'**
  String get goals_category_weight;

  /// No description provided for @goals_category_workout.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get goals_category_workout;

  /// No description provided for @goals_category_strength.
  ///
  /// In pt, this message translates to:
  /// **'Força'**
  String get goals_category_strength;

  /// No description provided for @goals_category_endurance.
  ///
  /// In pt, this message translates to:
  /// **'Resistência'**
  String get goals_category_endurance;

  /// No description provided for @goals_category_general.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get goals_category_general;

  /// No description provided for @goals_set_deadline.
  ///
  /// In pt, this message translates to:
  /// **'Definir prazo (opcional)'**
  String get goals_set_deadline;

  /// No description provided for @goals_deadline_set.
  ///
  /// In pt, this message translates to:
  /// **'Prazo: {date}'**
  String goals_deadline_set(String date);

  /// No description provided for @goals_fill_required.
  ///
  /// In pt, this message translates to:
  /// **'Preencha título, objetivo e unidade'**
  String get goals_fill_required;

  /// No description provided for @goals_create_btn.
  ///
  /// In pt, this message translates to:
  /// **'Criar objetivo'**
  String get goals_create_btn;

  /// No description provided for @goals_create_success.
  ///
  /// In pt, this message translates to:
  /// **'Objetivo criado com sucesso!'**
  String get goals_create_success;

  /// No description provided for @goals_section_title.
  ///
  /// In pt, this message translates to:
  /// **'Objetivos'**
  String get goals_section_title;

  /// No description provided for @goals_create_first_btn.
  ///
  /// In pt, this message translates to:
  /// **'Criar primeiro objetivo'**
  String get goals_create_first_btn;

  /// No description provided for @goals_empty_title.
  ///
  /// In pt, this message translates to:
  /// **'Sem objetivos ativos'**
  String get goals_empty_title;

  /// No description provided for @goals_empty_instruction.
  ///
  /// In pt, this message translates to:
  /// **'Crie objetivos para acompanhar sua jornada'**
  String get goals_empty_instruction;

  /// No description provided for @goals_update_progress_title.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar progresso'**
  String get goals_update_progress_title;

  /// No description provided for @goals_update_progress_btn.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar progresso'**
  String get goals_update_progress_btn;

  /// No description provided for @goals_current_value_field.
  ///
  /// In pt, this message translates to:
  /// **'Valor atual ({unit})'**
  String goals_current_value_field(String unit);

  /// No description provided for @goals_update_btn.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get goals_update_btn;

  /// No description provided for @goals_update_success.
  ///
  /// In pt, this message translates to:
  /// **'Progresso atualizado com sucesso!'**
  String get goals_update_success;

  /// No description provided for @goals_more_options.
  ///
  /// In pt, this message translates to:
  /// **'Mais opções'**
  String get goals_more_options;

  /// No description provided for @goals_pause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar objetivo'**
  String get goals_pause;

  /// No description provided for @goals_paused.
  ///
  /// In pt, this message translates to:
  /// **'Objetivo pausado'**
  String get goals_paused;

  /// No description provided for @goals_delete.
  ///
  /// In pt, this message translates to:
  /// **'Deletar objetivo'**
  String get goals_delete;

  /// No description provided for @goals_deleted.
  ///
  /// In pt, this message translates to:
  /// **'Objetivo deletado'**
  String get goals_deleted;

  /// No description provided for @goals_overdue.
  ///
  /// In pt, this message translates to:
  /// **'Atrasado'**
  String get goals_overdue;

  /// No description provided for @goals_due_today.
  ///
  /// In pt, this message translates to:
  /// **'Vence hoje'**
  String get goals_due_today;

  /// No description provided for @goals_days_remaining.
  ///
  /// In pt, this message translates to:
  /// **'{days}d restantes'**
  String goals_days_remaining(int days);

  /// No description provided for @photo_progress_title.
  ///
  /// In pt, this message translates to:
  /// **'Foto do progresso'**
  String get photo_progress_title;

  /// No description provided for @photo_add_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto'**
  String get photo_add_sheet_title;

  /// No description provided for @photo_option_camera.
  ///
  /// In pt, this message translates to:
  /// **'Câmera'**
  String get photo_option_camera;

  /// No description provided for @photo_option_gallery.
  ///
  /// In pt, this message translates to:
  /// **'Galeria'**
  String get photo_option_gallery;

  /// No description provided for @photo_permission_title.
  ///
  /// In pt, this message translates to:
  /// **'Permissão necessária'**
  String get photo_permission_title;

  /// No description provided for @photo_delete_title.
  ///
  /// In pt, this message translates to:
  /// **'Remover foto?'**
  String get photo_delete_title;

  /// No description provided for @photo_delete_message.
  ///
  /// In pt, this message translates to:
  /// **'Isso não pode ser desfeito.'**
  String get photo_delete_message;

  /// No description provided for @photo_delete_btn.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get photo_delete_btn;

  /// No description provided for @photo_deleted.
  ///
  /// In pt, this message translates to:
  /// **'Foto removida.'**
  String get photo_deleted;

  /// No description provided for @photo_comparison_title.
  ///
  /// In pt, this message translates to:
  /// **'Comparação do progresso'**
  String get photo_comparison_title;

  /// No description provided for @photo_comparison_before.
  ///
  /// In pt, this message translates to:
  /// **'Antes'**
  String get photo_comparison_before;

  /// No description provided for @photo_comparison_after.
  ///
  /// In pt, this message translates to:
  /// **'Depois'**
  String get photo_comparison_after;

  /// No description provided for @photo_close_btn.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get photo_close_btn;

  /// No description provided for @photo_swap_btn.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get photo_swap_btn;

  /// No description provided for @photo_empty_title.
  ///
  /// In pt, this message translates to:
  /// **'Sem fotos ainda'**
  String get photo_empty_title;

  /// No description provided for @photo_empty_instruction.
  ///
  /// In pt, this message translates to:
  /// **'Tire fotos para acompanhar sua transformação'**
  String get photo_empty_instruction;

  /// No description provided for @photo_compare_btn.
  ///
  /// In pt, this message translates to:
  /// **'Comparar progresso'**
  String get photo_compare_btn;

  /// No description provided for @photo_tips_title.
  ///
  /// In pt, this message translates to:
  /// **'Dicas'**
  String get photo_tips_title;

  /// No description provided for @photo_tips_content.
  ///
  /// In pt, this message translates to:
  /// **'• Tire fotos na mesma luz e pose\n• Utilize roupas similares para consistência\n• Tire de frente, lado e de costas\n• Programe fotos semanais'**
  String get photo_tips_content;

  /// No description provided for @photo_saved.
  ///
  /// In pt, this message translates to:
  /// **'Foto salva com sucesso!'**
  String get photo_saved;

  /// No description provided for @photo_need_two.
  ///
  /// In pt, this message translates to:
  /// **'Adicione ao menos 2 fotos para comparar'**
  String get photo_need_two;

  /// No description provided for @photo_add_semantics.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto'**
  String get photo_add_semantics;

  /// No description provided for @progress_overview_title.
  ///
  /// In pt, this message translates to:
  /// **'Resumo do progresso'**
  String get progress_overview_title;

  /// No description provided for @progress_overview_period.
  ///
  /// In pt, this message translates to:
  /// **'Últimos {days} dias'**
  String progress_overview_period(int days);

  /// No description provided for @progress_stat_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get progress_stat_workouts;

  /// No description provided for @progress_stat_time.
  ///
  /// In pt, this message translates to:
  /// **'Tempo'**
  String get progress_stat_time;

  /// No description provided for @progress_stat_time_unit.
  ///
  /// In pt, this message translates to:
  /// **'horas'**
  String get progress_stat_time_unit;

  /// No description provided for @progress_stat_badges.
  ///
  /// In pt, this message translates to:
  /// **'Badges'**
  String get progress_stat_badges;

  /// No description provided for @progress_stat_badges_unit.
  ///
  /// In pt, this message translates to:
  /// **'desbloqueadas'**
  String get progress_stat_badges_unit;

  /// No description provided for @progress_stat_streak.
  ///
  /// In pt, this message translates to:
  /// **'Streak'**
  String get progress_stat_streak;

  /// No description provided for @progress_stat_streak_unit.
  ///
  /// In pt, this message translates to:
  /// **'dias'**
  String get progress_stat_streak_unit;

  /// No description provided for @progress_stat_total.
  ///
  /// In pt, this message translates to:
  /// **'total'**
  String get progress_stat_total;

  /// No description provided for @measurements_label_weight.
  ///
  /// In pt, this message translates to:
  /// **'Peso'**
  String get measurements_label_weight;

  /// No description provided for @measurements_label_body_fat.
  ///
  /// In pt, this message translates to:
  /// **'Gordura Corporal'**
  String get measurements_label_body_fat;

  /// No description provided for @measurements_label_muscle_mass.
  ///
  /// In pt, this message translates to:
  /// **'Massa Muscular'**
  String get measurements_label_muscle_mass;

  /// No description provided for @measurements_add_dialog_title.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar {label}'**
  String measurements_add_dialog_title(String label);

  /// No description provided for @measurements_value_field.
  ///
  /// In pt, this message translates to:
  /// **'Valor ({unit})'**
  String measurements_value_field(String unit);

  /// No description provided for @measurements_notes_field.
  ///
  /// In pt, this message translates to:
  /// **'Notas (opcional)'**
  String get measurements_notes_field;

  /// No description provided for @measurements_save_success.
  ///
  /// In pt, this message translates to:
  /// **'Dado salvo com sucesso'**
  String get measurements_save_success;

  /// No description provided for @measurements_save_error.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao salvar dado'**
  String get measurements_save_error;

  /// No description provided for @measurements_empty_title.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados de {label} ainda'**
  String measurements_empty_title(String label);

  /// No description provided for @measurements_empty_instruction.
  ///
  /// In pt, this message translates to:
  /// **'Registre um valor para acompanhar a evolução'**
  String get measurements_empty_instruction;

  /// No description provided for @measurements_current_label.
  ///
  /// In pt, this message translates to:
  /// **'Atual · {label}'**
  String measurements_current_label(String label);

  /// No description provided for @measurements_recent_title.
  ///
  /// In pt, this message translates to:
  /// **'Últimos registros'**
  String get measurements_recent_title;

  /// No description provided for @measurements_register_btn.
  ///
  /// In pt, this message translates to:
  /// **'Registrar {label}'**
  String measurements_register_btn(String label);

  /// No description provided for @measurements_time_days_ago.
  ///
  /// In pt, this message translates to:
  /// **'{days}d atrás'**
  String measurements_time_days_ago(int days);

  /// No description provided for @measurements_time_hours_ago.
  ///
  /// In pt, this message translates to:
  /// **'{hours}h atrás'**
  String measurements_time_hours_ago(int hours);

  /// No description provided for @measurements_time_minutes_ago.
  ///
  /// In pt, this message translates to:
  /// **'{minutes}m atrás'**
  String measurements_time_minutes_ago(int minutes);

  /// No description provided for @measurements_time_now.
  ///
  /// In pt, this message translates to:
  /// **'Agora'**
  String get measurements_time_now;

  /// No description provided for @export_title.
  ///
  /// In pt, this message translates to:
  /// **'Exportar Progresso'**
  String get export_title;

  /// No description provided for @export_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha como deseja visualizar seus dados'**
  String get export_subtitle;

  /// No description provided for @export_pdf_title.
  ///
  /// In pt, this message translates to:
  /// **'Relatório Oficial (PDF)'**
  String get export_pdf_title;

  /// No description provided for @export_pdf_desc.
  ///
  /// In pt, this message translates to:
  /// **'Documento formatado com histórico e design da marca'**
  String get export_pdf_desc;

  /// No description provided for @export_csv_title.
  ///
  /// In pt, this message translates to:
  /// **'Planilha de Dados (CSV)'**
  String get export_csv_title;

  /// No description provided for @export_csv_desc.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo bruto para análise externa ou backup'**
  String get export_csv_desc;

  /// No description provided for @export_share_title.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar Resumo'**
  String get export_share_title;

  /// No description provided for @export_share_desc.
  ///
  /// In pt, this message translates to:
  /// **'Texto rápido para WhatsApp ou Redes Sociais'**
  String get export_share_desc;

  /// No description provided for @workout_progress_consistency.
  ///
  /// In pt, this message translates to:
  /// **'Consistência'**
  String get workout_progress_consistency;

  /// No description provided for @workout_progress_less.
  ///
  /// In pt, this message translates to:
  /// **'Menos'**
  String get workout_progress_less;

  /// No description provided for @workout_progress_more.
  ///
  /// In pt, this message translates to:
  /// **'Mais'**
  String get workout_progress_more;

  /// No description provided for @workout_progress_tooltip.
  ///
  /// In pt, this message translates to:
  /// **'{count} treinos em {date}'**
  String workout_progress_tooltip(int count, String date);

  /// No description provided for @workout_progress_completed.
  ///
  /// In pt, this message translates to:
  /// **'Completos'**
  String get workout_progress_completed;

  /// No description provided for @workout_progress_avg_duration.
  ///
  /// In pt, this message translates to:
  /// **'Duração média'**
  String get workout_progress_avg_duration;

  /// No description provided for @workout_progress_total_time.
  ///
  /// In pt, this message translates to:
  /// **'Tempo total'**
  String get workout_progress_total_time;

  /// No description provided for @workout_progress_recent_title.
  ///
  /// In pt, this message translates to:
  /// **'Treinos recentes'**
  String get workout_progress_recent_title;

  /// No description provided for @workout_progress_empty.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem treinos'**
  String get workout_progress_empty;

  /// No description provided for @workout_progress_today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get workout_progress_today;

  /// No description provided for @workout_progress_yesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get workout_progress_yesterday;

  /// No description provided for @workout_progress_days_ago.
  ///
  /// In pt, this message translates to:
  /// **'{days}d atrás'**
  String workout_progress_days_ago(int days);

  /// No description provided for @workout_progress_recently.
  ///
  /// In pt, this message translates to:
  /// **'Recentemente'**
  String get workout_progress_recently;

  /// No description provided for @nutrition_analytics_avg_daily.
  ///
  /// In pt, this message translates to:
  /// **'Média diária'**
  String get nutrition_analytics_avg_daily;

  /// No description provided for @nutrition_analytics_days_on_target.
  ///
  /// In pt, this message translates to:
  /// **'Dias na meta'**
  String get nutrition_analytics_days_on_target;

  /// No description provided for @nutrition_analytics_adherence_title.
  ///
  /// In pt, this message translates to:
  /// **'Aderência à dieta'**
  String get nutrition_analytics_adherence_title;

  /// No description provided for @nutrition_analytics_calorie_goal.
  ///
  /// In pt, this message translates to:
  /// **'Meta de calorias'**
  String get nutrition_analytics_calorie_goal;

  /// No description provided for @nutrition_analytics_no_recent_data.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados recentes'**
  String get nutrition_analytics_no_recent_data;

  /// No description provided for @nutrition_analytics_log_meals_hint.
  ///
  /// In pt, this message translates to:
  /// **'Registre suas refeições para ver o gráfico'**
  String get nutrition_analytics_log_meals_hint;

  /// No description provided for @nutrition_analytics_calorie_history.
  ///
  /// In pt, this message translates to:
  /// **'Histórico de calorias'**
  String get nutrition_analytics_calorie_history;

  /// No description provided for @nutrition_analytics_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'Meta'**
  String get nutrition_analytics_goal_label;

  /// No description provided for @nutrition_analytics_macros_title.
  ///
  /// In pt, this message translates to:
  /// **'Macros no período'**
  String get nutrition_analytics_macros_title;

  /// No description provided for @nutrition_analytics_no_meals.
  ///
  /// In pt, this message translates to:
  /// **'Sem refeições registradas no período'**
  String get nutrition_analytics_no_meals;

  /// No description provided for @nutrition_analytics_iqd_title.
  ///
  /// In pt, this message translates to:
  /// **'Evolução do IQD'**
  String get nutrition_analytics_iqd_title;

  /// No description provided for @nutrition_analytics_iqd_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Índice de qualidade da dieta'**
  String get nutrition_analytics_iqd_subtitle;

  /// No description provided for @nutrition_analytics_no_iqd.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados suficientes para o IQD'**
  String get nutrition_analytics_no_iqd;

  /// No description provided for @nutrition_analytics_meals_title.
  ///
  /// In pt, this message translates to:
  /// **'Refeições — últimos 7 dias'**
  String get nutrition_analytics_meals_title;

  /// No description provided for @nutrition_analytics_no_meals_7d.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma refeição registrada nos últimos 7 dias'**
  String get nutrition_analytics_no_meals_7d;

  /// No description provided for @nutrition_analytics_today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get nutrition_analytics_today;

  /// No description provided for @nutrition_analytics_protein.
  ///
  /// In pt, this message translates to:
  /// **'Proteína'**
  String get nutrition_analytics_protein;

  /// No description provided for @nutrition_analytics_carbs.
  ///
  /// In pt, this message translates to:
  /// **'Carboidrato'**
  String get nutrition_analytics_carbs;

  /// No description provided for @nutrition_analytics_fat.
  ///
  /// In pt, this message translates to:
  /// **'Gordura'**
  String get nutrition_analytics_fat;

  /// No description provided for @nutrition_analytics_pct_of_goal.
  ///
  /// In pt, this message translates to:
  /// **'% da meta'**
  String get nutrition_analytics_pct_of_goal;

  /// No description provided for @nutrition_meal_type_cafe.
  ///
  /// In pt, this message translates to:
  /// **'Café da manhã'**
  String get nutrition_meal_type_cafe;

  /// No description provided for @nutrition_meal_type_almoco.
  ///
  /// In pt, this message translates to:
  /// **'Almoço'**
  String get nutrition_meal_type_almoco;

  /// No description provided for @nutrition_meal_type_lanche.
  ///
  /// In pt, this message translates to:
  /// **'Lanche'**
  String get nutrition_meal_type_lanche;

  /// No description provided for @nutrition_meal_type_jantar.
  ///
  /// In pt, this message translates to:
  /// **'Jantar'**
  String get nutrition_meal_type_jantar;

  /// No description provided for @nutrition_meal_type_outro.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get nutrition_meal_type_outro;

  /// No description provided for @profile_title.
  ///
  /// In pt, this message translates to:
  /// **'Meu perfil'**
  String get profile_title;

  /// No description provided for @profile_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar perfil'**
  String get profile_error;

  /// No description provided for @profile_plan_choose_title.
  ///
  /// In pt, this message translates to:
  /// **'Escolha seu Plano'**
  String get profile_plan_choose_title;

  /// No description provided for @profile_plan_choose_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Desbloqueie todo o potencial do BLDR'**
  String get profile_plan_choose_subtitle;

  /// No description provided for @profile_plan_popular_badge.
  ///
  /// In pt, this message translates to:
  /// **'POPULAR'**
  String get profile_plan_popular_badge;

  /// No description provided for @profile_plan_annual_prefix.
  ///
  /// In pt, this message translates to:
  /// **'ou {price}'**
  String profile_plan_annual_prefix(String price);

  /// No description provided for @profile_plan_current.
  ///
  /// In pt, this message translates to:
  /// **'Plano Atual'**
  String get profile_plan_current;

  /// No description provided for @profile_plan_choose_btn.
  ///
  /// In pt, this message translates to:
  /// **'Escolher Plano'**
  String get profile_plan_choose_btn;

  /// No description provided for @profile_plan_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar planos: {error}'**
  String profile_plan_load_error(String error);

  /// No description provided for @profile_photo_change_title.
  ///
  /// In pt, this message translates to:
  /// **'Alterar foto de perfil'**
  String get profile_photo_change_title;

  /// No description provided for @profile_photo_remove_btn.
  ///
  /// In pt, this message translates to:
  /// **'Remover Foto'**
  String get profile_photo_remove_btn;

  /// No description provided for @profile_measurements_title.
  ///
  /// In pt, this message translates to:
  /// **'Medidas Corporais'**
  String get profile_measurements_title;

  /// No description provided for @profile_measurements_height.
  ///
  /// In pt, this message translates to:
  /// **'Altura (cm)'**
  String get profile_measurements_height;

  /// No description provided for @profile_measurements_target_weight.
  ///
  /// In pt, this message translates to:
  /// **'Peso Alvo (kg)'**
  String get profile_measurements_target_weight;

  /// No description provided for @profile_measurements_saved.
  ///
  /// In pt, this message translates to:
  /// **'Medidas salvas!'**
  String get profile_measurements_saved;

  /// No description provided for @profile_cancel_subscription_title.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar Assinatura'**
  String get profile_cancel_subscription_title;

  /// No description provided for @profile_cancel_subscription_before.
  ///
  /// In pt, this message translates to:
  /// **'Estamos implementando o cancelamento automático via app de sua assinatura.\n\nSe deseja mesmo cancelar, entre em contato em '**
  String get profile_cancel_subscription_before;

  /// No description provided for @profile_cancel_subscription_after.
  ///
  /// In pt, this message translates to:
  /// **' que iremos realizar o seu cancelamento.\n\nDesde já agradeçemos a compreensão e sentiremos sua falta na comunidade BLDR CLUB.'**
  String get profile_cancel_subscription_after;

  /// No description provided for @profile_permission_title.
  ///
  /// In pt, this message translates to:
  /// **'Permissão Necessária'**
  String get profile_permission_title;

  /// No description provided for @profile_permission_body.
  ///
  /// In pt, this message translates to:
  /// **'As notificações foram bloqueadas nas configurações do dispositivo. Para reativá-las, acesse as configurações do app.'**
  String get profile_permission_body;

  /// No description provided for @profile_open_settings_btn.
  ///
  /// In pt, this message translates to:
  /// **'Abrir Configurações'**
  String get profile_open_settings_btn;

  /// No description provided for @profile_updated.
  ///
  /// In pt, this message translates to:
  /// **'Perfil atualizado com sucesso!'**
  String get profile_updated;

  /// No description provided for @profile_update_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao atualizar perfil: {error}'**
  String profile_update_error(String error);

  /// No description provided for @profile_photo_updated.
  ///
  /// In pt, this message translates to:
  /// **'Foto de perfil atualizada!'**
  String get profile_photo_updated;

  /// No description provided for @profile_photo_update_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao atualizar foto: {error}'**
  String profile_photo_update_error(String error);

  /// No description provided for @profile_photo_removed.
  ///
  /// In pt, this message translates to:
  /// **'Foto de perfil removida!'**
  String get profile_photo_removed;

  /// No description provided for @profile_photo_remove_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao remover foto: {error}'**
  String profile_photo_remove_error(String error);

  /// No description provided for @profile_camera_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao usar a câmera: {error}'**
  String profile_camera_error(String error);

  /// No description provided for @profile_gallery_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao escolher imagem: {error}'**
  String profile_gallery_error(String error);

  /// No description provided for @profile_notifications_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao atualizar notificações: {error}'**
  String profile_notifications_error(String error);

  /// No description provided for @profile_plan_free.
  ///
  /// In pt, this message translates to:
  /// **'Plano Gratuito'**
  String get profile_plan_free;

  /// No description provided for @profile_plan_premium.
  ///
  /// In pt, this message translates to:
  /// **'Plano Premium'**
  String get profile_plan_premium;

  /// No description provided for @profile_xp_bar_level.
  ///
  /// In pt, this message translates to:
  /// **'Nível {level} · {xp} XP'**
  String profile_xp_bar_level(int level, int xp);

  /// No description provided for @profile_xp_bar_next_level.
  ///
  /// In pt, this message translates to:
  /// **'Nível {nextLevel} em {xpNext} XP'**
  String profile_xp_bar_next_level(int nextLevel, int xpNext);

  /// No description provided for @profile_xp_bar_to_next.
  ///
  /// In pt, this message translates to:
  /// **'+{toNext} XP para subir de nível'**
  String profile_xp_bar_to_next(int toNext);

  /// No description provided for @profile_stat_total_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos totais'**
  String get profile_stat_total_workouts;

  /// No description provided for @profile_stat_hours_trained.
  ///
  /// In pt, this message translates to:
  /// **'Horas treinadas'**
  String get profile_stat_hours_trained;

  /// No description provided for @profile_stat_current_streak.
  ///
  /// In pt, this message translates to:
  /// **'Streak atual'**
  String get profile_stat_current_streak;

  /// No description provided for @profile_stat_achievements.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get profile_stat_achievements;

  /// No description provided for @profile_duels_title.
  ///
  /// In pt, this message translates to:
  /// **'Duelos'**
  String get profile_duels_title;

  /// No description provided for @profile_duels_wins.
  ///
  /// In pt, this message translates to:
  /// **'Vitórias'**
  String get profile_duels_wins;

  /// No description provided for @profile_duels_losses.
  ///
  /// In pt, this message translates to:
  /// **'Derrotas'**
  String get profile_duels_losses;

  /// No description provided for @profile_duels_win_rate.
  ///
  /// In pt, this message translates to:
  /// **'Aproveit.'**
  String get profile_duels_win_rate;

  /// No description provided for @profile_badges_section.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get profile_badges_section;

  /// No description provided for @profile_next_achievement.
  ///
  /// In pt, this message translates to:
  /// **'Próxima conquista'**
  String get profile_next_achievement;

  /// No description provided for @profile_achievement_almost.
  ///
  /// In pt, this message translates to:
  /// **'Quase lá!'**
  String get profile_achievement_almost;

  /// No description provided for @profile_achievement_do_workout_singular.
  ///
  /// In pt, this message translates to:
  /// **'Faça mais {n} treino'**
  String profile_achievement_do_workout_singular(int n);

  /// No description provided for @profile_achievement_do_workout_plural.
  ///
  /// In pt, this message translates to:
  /// **'Faça mais {n} treinos'**
  String profile_achievement_do_workout_plural(int n);

  /// No description provided for @profile_achievement_maintain_streak_singular.
  ///
  /// In pt, this message translates to:
  /// **'Mantenha o streak por mais {n} dia'**
  String profile_achievement_maintain_streak_singular(int n);

  /// No description provided for @profile_achievement_maintain_streak_plural.
  ///
  /// In pt, this message translates to:
  /// **'Mantenha o streak por mais {n} dias'**
  String profile_achievement_maintain_streak_plural(int n);

  /// No description provided for @profile_achievement_calorie_goal_singular.
  ///
  /// In pt, this message translates to:
  /// **'Atinja sua meta calórica por mais {n} dia'**
  String profile_achievement_calorie_goal_singular(int n);

  /// No description provided for @profile_achievement_calorie_goal_plural.
  ///
  /// In pt, this message translates to:
  /// **'Atinja sua meta calórica por mais {n} dias'**
  String profile_achievement_calorie_goal_plural(int n);

  /// No description provided for @profile_achievement_log_meal_singular.
  ///
  /// In pt, this message translates to:
  /// **'Registre mais {n} refeição'**
  String profile_achievement_log_meal_singular(int n);

  /// No description provided for @profile_achievement_log_meal_plural.
  ///
  /// In pt, this message translates to:
  /// **'Registre mais {n} refeições'**
  String profile_achievement_log_meal_plural(int n);

  /// No description provided for @profile_achievement_earn_xp.
  ///
  /// In pt, this message translates to:
  /// **'Ganhe mais {n} XP'**
  String profile_achievement_earn_xp(int n);

  /// No description provided for @profile_achievement_reach_level.
  ///
  /// In pt, this message translates to:
  /// **'Alcance o nível {n} no Club'**
  String profile_achievement_reach_level(int n);

  /// No description provided for @profile_achievement_complete_workout_singular.
  ///
  /// In pt, this message translates to:
  /// **'Complete mais {n} treino'**
  String profile_achievement_complete_workout_singular(int n);

  /// No description provided for @profile_achievement_complete_workout_plural.
  ///
  /// In pt, this message translates to:
  /// **'Complete mais {n} treinos'**
  String profile_achievement_complete_workout_plural(int n);

  /// No description provided for @profile_achievement_keep_going.
  ///
  /// In pt, this message translates to:
  /// **'Continue progredindo!'**
  String get profile_achievement_keep_going;

  /// No description provided for @profile_weight_card_title.
  ///
  /// In pt, this message translates to:
  /// **'Peso · últimos 30 dias'**
  String get profile_weight_card_title;

  /// No description provided for @profile_see_all.
  ///
  /// In pt, this message translates to:
  /// **'Ver tudo →'**
  String get profile_see_all;

  /// No description provided for @profile_progress_section.
  ///
  /// In pt, this message translates to:
  /// **'Seu progresso'**
  String get profile_progress_section;

  /// No description provided for @profile_stat_total_time.
  ///
  /// In pt, this message translates to:
  /// **'Tempo total'**
  String get profile_stat_total_time;

  /// No description provided for @profile_rank_position.
  ///
  /// In pt, this message translates to:
  /// **'#{position} no ranking'**
  String profile_rank_position(int position);

  /// No description provided for @profile_sign_in_message.
  ///
  /// In pt, this message translates to:
  /// **'Confira meu perfil do BLDR!\n\nJunte-se à comunidade BLDR CLUB!'**
  String get profile_sign_in_message;

  /// No description provided for @profile_notifications_enabled.
  ///
  /// In pt, this message translates to:
  /// **'Ativado'**
  String get profile_notifications_enabled;

  /// No description provided for @profile_notifications_disabled.
  ///
  /// In pt, this message translates to:
  /// **'Desativado'**
  String get profile_notifications_disabled;

  /// No description provided for @settings_title.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settings_title;

  /// No description provided for @settings_section_account.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get settings_section_account;

  /// No description provided for @settings_edit_profile.
  ///
  /// In pt, this message translates to:
  /// **'Editar perfil'**
  String get settings_edit_profile;

  /// No description provided for @settings_edit_profile_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Nome, e-mail, telefone'**
  String get settings_edit_profile_subtitle;

  /// No description provided for @settings_share_profile.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar perfil'**
  String get settings_share_profile;

  /// No description provided for @settings_section_plan.
  ///
  /// In pt, this message translates to:
  /// **'Plano e assinatura'**
  String get settings_section_plan;

  /// No description provided for @settings_current_plan_row.
  ///
  /// In pt, this message translates to:
  /// **'Plano atual'**
  String get settings_current_plan_row;

  /// No description provided for @settings_manage_subscription.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar assinatura'**
  String get settings_manage_subscription;

  /// No description provided for @settings_manage_subscription_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento, faturas, cancelar'**
  String get settings_manage_subscription_subtitle;

  /// No description provided for @settings_section_workout.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get settings_section_workout;

  /// No description provided for @settings_workout_preferences.
  ///
  /// In pt, this message translates to:
  /// **'Preferências de treino'**
  String get settings_workout_preferences;

  /// No description provided for @settings_workout_preferences_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar suas preferências iniciais'**
  String get settings_workout_preferences_subtitle;

  /// No description provided for @settings_goals_row.
  ///
  /// In pt, this message translates to:
  /// **'Metas'**
  String get settings_goals_row;

  /// No description provided for @settings_goals_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Peso, calorias, macros'**
  String get settings_goals_subtitle;

  /// No description provided for @settings_section_app.
  ///
  /// In pt, this message translates to:
  /// **'Aplicativo'**
  String get settings_section_app;

  /// No description provided for @settings_notifications_row.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get settings_notifications_row;

  /// No description provided for @settings_notifications_enabled.
  ///
  /// In pt, this message translates to:
  /// **'Ativado'**
  String get settings_notifications_enabled;

  /// No description provided for @settings_notifications_disabled.
  ///
  /// In pt, this message translates to:
  /// **'Desativado'**
  String get settings_notifications_disabled;

  /// No description provided for @settings_language_row.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get settings_language_row;

  /// No description provided for @settings_language_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Português, English, Italiano'**
  String get settings_language_subtitle;

  /// No description provided for @settings_privacy_row.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get settings_privacy_row;

  /// No description provided for @settings_privacy_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Visibilidade no ranking e feed'**
  String get settings_privacy_subtitle;

  /// No description provided for @settings_section_integrations.
  ///
  /// In pt, this message translates to:
  /// **'Integrações'**
  String get settings_section_integrations;

  /// No description provided for @settings_whoop_synced.
  ///
  /// In pt, this message translates to:
  /// **'Recovery, Strain e Sleep sincronizados'**
  String get settings_whoop_synced;

  /// No description provided for @settings_whoop_connected_badge.
  ///
  /// In pt, this message translates to:
  /// **'Conectado'**
  String get settings_whoop_connected_badge;

  /// No description provided for @settings_whoop_disconnect_btn.
  ///
  /// In pt, this message translates to:
  /// **'Desconectar'**
  String get settings_whoop_disconnect_btn;

  /// No description provided for @settings_whoop_connect_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Conecte seu Whoop'**
  String get settings_whoop_connect_subtitle;

  /// No description provided for @settings_apple_health.
  ///
  /// In pt, this message translates to:
  /// **'Apple Saúde'**
  String get settings_apple_health;

  /// No description provided for @settings_soon_badge.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get settings_soon_badge;

  /// No description provided for @settings_watchables.
  ///
  /// In pt, this message translates to:
  /// **'Relógios e wearables'**
  String get settings_watchables;

  /// No description provided for @settings_section_support.
  ///
  /// In pt, this message translates to:
  /// **'Suporte'**
  String get settings_section_support;

  /// No description provided for @settings_help_center.
  ///
  /// In pt, this message translates to:
  /// **'Central de ajuda'**
  String get settings_help_center;

  /// No description provided for @settings_terms.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso'**
  String get settings_terms;

  /// No description provided for @settings_privacy_policy_row.
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get settings_privacy_policy_row;

  /// No description provided for @settings_section_about.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get settings_section_about;

  /// No description provided for @settings_version_row.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get settings_version_row;

  /// No description provided for @settings_copyright.
  ///
  /// In pt, this message translates to:
  /// **'© {year} BLDR Fitness. Todos os direitos reservados.'**
  String settings_copyright(int year);

  /// No description provided for @settings_sign_out_row.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta'**
  String get settings_sign_out_row;

  /// No description provided for @settings_delete_account_row.
  ///
  /// In pt, this message translates to:
  /// **'Excluir conta'**
  String get settings_delete_account_row;

  /// No description provided for @settings_version_footer.
  ///
  /// In pt, this message translates to:
  /// **'BLDR · versão {version}'**
  String settings_version_footer(String version);

  /// No description provided for @settings_manage_sub_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar assinatura'**
  String get settings_manage_sub_sheet_title;

  /// No description provided for @settings_upgrade_btn.
  ///
  /// In pt, this message translates to:
  /// **'Fazer upgrade'**
  String get settings_upgrade_btn;

  /// No description provided for @settings_upgrade_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Desbloquear recursos premium'**
  String get settings_upgrade_subtitle;

  /// No description provided for @settings_cancel_sub_btn.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar assinatura'**
  String get settings_cancel_sub_btn;

  /// No description provided for @settings_cancel_sub_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar sua assinatura BLDR CLUB'**
  String get settings_cancel_sub_subtitle;

  /// No description provided for @settings_sign_out_dialog_title.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get settings_sign_out_dialog_title;

  /// No description provided for @settings_sign_out_dialog_message.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja sair?'**
  String get settings_sign_out_dialog_message;

  /// No description provided for @settings_sign_out_dialog_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get settings_sign_out_dialog_confirm;

  /// No description provided for @settings_sign_out_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao sair: {error}'**
  String settings_sign_out_error(String error);

  /// No description provided for @settings_delete_account_dialog_title.
  ///
  /// In pt, this message translates to:
  /// **'Excluir Conta'**
  String get settings_delete_account_dialog_title;

  /// No description provided for @settings_delete_account_dialog_message.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir sua conta?\n\nTodos os seus dados e sua assinatura serão removidos permanentemente. Esta ação não pode ser desfeita.'**
  String get settings_delete_account_dialog_message;

  /// No description provided for @settings_delete_account_dialog_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Sim, Excluir'**
  String get settings_delete_account_dialog_confirm;

  /// No description provided for @settings_delete_account_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao excluir conta: {error}'**
  String settings_delete_account_error(String error);

  /// No description provided for @settings_cancel_sub_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar planos: {error}'**
  String settings_cancel_sub_error(String error);

  /// No description provided for @goals_screen_title.
  ///
  /// In pt, this message translates to:
  /// **'Metas'**
  String get goals_screen_title;

  /// No description provided for @goals_macros_exceed.
  ///
  /// In pt, this message translates to:
  /// **'Soma dos macros excede a meta calórica.'**
  String get goals_macros_exceed;

  /// No description provided for @goals_saved.
  ///
  /// In pt, this message translates to:
  /// **'Metas salvas com sucesso!'**
  String get goals_saved;

  /// No description provided for @goals_section_weight.
  ///
  /// In pt, this message translates to:
  /// **'PESO'**
  String get goals_section_weight;

  /// No description provided for @goals_current_weight_label.
  ///
  /// In pt, this message translates to:
  /// **'Peso atual'**
  String get goals_current_weight_label;

  /// No description provided for @goals_editable_in_progress.
  ///
  /// In pt, this message translates to:
  /// **'Editável em Progresso'**
  String get goals_editable_in_progress;

  /// No description provided for @goals_target_weight_label.
  ///
  /// In pt, this message translates to:
  /// **'Peso alvo'**
  String get goals_target_weight_label;

  /// No description provided for @goals_pace_title.
  ///
  /// In pt, this message translates to:
  /// **'Ritmo'**
  String get goals_pace_title;

  /// No description provided for @goals_pace_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Velocidade do progresso em relação ao alvo'**
  String get goals_pace_subtitle;

  /// No description provided for @goals_section_nutrition.
  ///
  /// In pt, this message translates to:
  /// **'NUTRIÇÃO'**
  String get goals_section_nutrition;

  /// No description provided for @goals_calorie_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'Meta calórica diária'**
  String get goals_calorie_goal_label;

  /// No description provided for @goals_calorie_calculated.
  ///
  /// In pt, this message translates to:
  /// **'Calculado pelo HAVOK'**
  String get goals_calorie_calculated;

  /// No description provided for @goals_use_calculated.
  ///
  /// In pt, this message translates to:
  /// **'Usar calculado'**
  String get goals_use_calculated;

  /// No description provided for @goals_customize.
  ///
  /// In pt, this message translates to:
  /// **'Personalizar'**
  String get goals_customize;

  /// No description provided for @goals_macros_title.
  ///
  /// In pt, this message translates to:
  /// **'Macronutrientes'**
  String get goals_macros_title;

  /// No description provided for @goals_macro_protein.
  ///
  /// In pt, this message translates to:
  /// **'Proteína'**
  String get goals_macro_protein;

  /// No description provided for @goals_macro_carbs.
  ///
  /// In pt, this message translates to:
  /// **'Carboidrato'**
  String get goals_macro_carbs;

  /// No description provided for @goals_macro_fat.
  ///
  /// In pt, this message translates to:
  /// **'Gordura'**
  String get goals_macro_fat;

  /// No description provided for @goals_macro_pct_calories.
  ///
  /// In pt, this message translates to:
  /// **'{pct}% das calorias'**
  String goals_macro_pct_calories(String pct);

  /// No description provided for @goals_footer_note.
  ///
  /// In pt, this message translates to:
  /// **'Alterações afetam Dashboard, Nutrição e o contexto do HAVOK.'**
  String get goals_footer_note;

  /// No description provided for @goals_save_btn.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get goals_save_btn;

  /// No description provided for @privacy_title.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get privacy_title;

  /// No description provided for @privacy_nickname_required.
  ///
  /// In pt, this message translates to:
  /// **'Informe um apelido ou use o nome real.'**
  String get privacy_nickname_required;

  /// No description provided for @privacy_saved.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade atualizada.'**
  String get privacy_saved;

  /// No description provided for @privacy_section_identity.
  ///
  /// In pt, this message translates to:
  /// **'IDENTIDADE NO RANKING E FEED'**
  String get privacy_section_identity;

  /// No description provided for @privacy_name_toggle_title.
  ///
  /// In pt, this message translates to:
  /// **'Nome no ranking e feed'**
  String get privacy_name_toggle_title;

  /// No description provided for @privacy_name_active_label.
  ///
  /// In pt, this message translates to:
  /// **'Apelido'**
  String get privacy_name_active_label;

  /// No description provided for @privacy_name_inactive_label.
  ///
  /// In pt, this message translates to:
  /// **'Nome real'**
  String get privacy_name_inactive_label;

  /// No description provided for @privacy_name_inactive_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Nome real (padrão)'**
  String get privacy_name_inactive_subtitle;

  /// No description provided for @privacy_nickname_hint.
  ///
  /// In pt, this message translates to:
  /// **'Apelido (máx. 20 chars)'**
  String get privacy_nickname_hint;

  /// No description provided for @privacy_photo_toggle_title.
  ///
  /// In pt, this message translates to:
  /// **'Foto de perfil visível'**
  String get privacy_photo_toggle_title;

  /// No description provided for @privacy_photo_active_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Visível para todos'**
  String get privacy_photo_active_subtitle;

  /// No description provided for @privacy_photo_inactive_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Só para membros do squad'**
  String get privacy_photo_inactive_subtitle;

  /// No description provided for @privacy_photo_active_label.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get privacy_photo_active_label;

  /// No description provided for @privacy_photo_inactive_label.
  ///
  /// In pt, this message translates to:
  /// **'Squad'**
  String get privacy_photo_inactive_label;

  /// No description provided for @privacy_section_feed.
  ///
  /// In pt, this message translates to:
  /// **'FEED DE ATIVIDADE'**
  String get privacy_section_feed;

  /// No description provided for @privacy_feed_toggle_title.
  ///
  /// In pt, this message translates to:
  /// **'Aparecer no feed da comunidade'**
  String get privacy_feed_toggle_title;

  /// No description provided for @privacy_feed_active_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Suas atividades aparecem no feed'**
  String get privacy_feed_active_subtitle;

  /// No description provided for @privacy_feed_inactive_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Atividades não aparecem para outros'**
  String get privacy_feed_inactive_subtitle;

  /// No description provided for @privacy_yes.
  ///
  /// In pt, this message translates to:
  /// **'Sim'**
  String get privacy_yes;

  /// No description provided for @privacy_no.
  ///
  /// In pt, this message translates to:
  /// **'Não'**
  String get privacy_no;

  /// No description provided for @privacy_reactions_toggle_title.
  ///
  /// In pt, this message translates to:
  /// **'Permitir reações'**
  String get privacy_reactions_toggle_title;

  /// No description provided for @privacy_reactions_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Outros podem reagir às suas atividades'**
  String get privacy_reactions_subtitle;

  /// No description provided for @privacy_section_ranking.
  ///
  /// In pt, this message translates to:
  /// **'RANKING'**
  String get privacy_section_ranking;

  /// No description provided for @privacy_ranking_toggle_title.
  ///
  /// In pt, this message translates to:
  /// **'Participar do ranking público'**
  String get privacy_ranking_toggle_title;

  /// No description provided for @privacy_ranking_active_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Aparece no ranking geral'**
  String get privacy_ranking_active_subtitle;

  /// No description provided for @privacy_ranking_inactive_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Oculto no ranking geral (squad não afetado)'**
  String get privacy_ranking_inactive_subtitle;

  /// No description provided for @privacy_legal_text.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados são processados conforme nossa Política de Privacidade.'**
  String get privacy_legal_text;

  /// No description provided for @privacy_legal_link.
  ///
  /// In pt, this message translates to:
  /// **'Ver política →'**
  String get privacy_legal_link;

  /// No description provided for @privacy_save_btn.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get privacy_save_btn;

  /// No description provided for @language_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Idioma do app'**
  String get language_sheet_title;

  /// No description provided for @language_havok_note.
  ///
  /// In pt, this message translates to:
  /// **'O conteúdo gerado pelo HAVOK também será no idioma selecionado.'**
  String get language_havok_note;

  /// No description provided for @language_pt_region.
  ///
  /// In pt, this message translates to:
  /// **'Brasil'**
  String get language_pt_region;

  /// No description provided for @language_en_region.
  ///
  /// In pt, this message translates to:
  /// **'United States'**
  String get language_en_region;

  /// No description provided for @language_it_region.
  ///
  /// In pt, this message translates to:
  /// **'Italia'**
  String get language_it_region;

  /// No description provided for @language_soon_badge.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get language_soon_badge;

  /// No description provided for @edit_profile_dialog_title.
  ///
  /// In pt, this message translates to:
  /// **'Editar Perfil'**
  String get edit_profile_dialog_title;

  /// No description provided for @edit_profile_name_label.
  ///
  /// In pt, this message translates to:
  /// **'Nome Completo'**
  String get edit_profile_name_label;

  /// No description provided for @edit_profile_email_label.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get edit_profile_email_label;

  /// No description provided for @edit_profile_email_tooltip.
  ///
  /// In pt, this message translates to:
  /// **'Email não pode ser alterado'**
  String get edit_profile_email_tooltip;

  /// No description provided for @edit_profile_phone_label.
  ///
  /// In pt, this message translates to:
  /// **'Telefone (opcional)'**
  String get edit_profile_phone_label;

  /// No description provided for @edit_profile_name_required.
  ///
  /// In pt, this message translates to:
  /// **'Nome é obrigatório'**
  String get edit_profile_name_required;

  /// No description provided for @edit_profile_save_btn.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get edit_profile_save_btn;

  /// No description provided for @edit_profile_cancel_btn.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get edit_profile_cancel_btn;

  /// No description provided for @common_save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get common_save;

  /// No description provided for @photo_camera_permission_body.
  ///
  /// In pt, this message translates to:
  /// **'Habilite a câmera nas configurações para registrar seu progresso.'**
  String get photo_camera_permission_body;

  /// No description provided for @photo_gallery_permission_body.
  ///
  /// In pt, this message translates to:
  /// **'Habilite o acesso às fotos nas configurações.'**
  String get photo_gallery_permission_body;

  /// No description provided for @goals_create_semantics.
  ///
  /// In pt, this message translates to:
  /// **'Criar objetivo'**
  String get goals_create_semantics;

  /// No description provided for @club_events_title.
  ///
  /// In pt, this message translates to:
  /// **'Eventos'**
  String get club_events_title;

  /// No description provided for @club_announcements_title.
  ///
  /// In pt, this message translates to:
  /// **'Anúncios'**
  String get club_announcements_title;

  /// No description provided for @club_workouts_title.
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get club_workouts_title;

  /// No description provided for @club_workouts_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Biblioteca · Programas'**
  String get club_workouts_subtitle;

  /// No description provided for @club_sports_title.
  ///
  /// In pt, this message translates to:
  /// **'Esportes'**
  String get club_sports_title;

  /// No description provided for @club_sports_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Run · Protocolos'**
  String get club_sports_subtitle;

  /// No description provided for @club_community_title.
  ///
  /// In pt, this message translates to:
  /// **'Comunidade'**
  String get club_community_title;

  /// No description provided for @club_community_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Feed · Desafios'**
  String get club_community_subtitle;

  /// No description provided for @club_competition_title.
  ///
  /// In pt, this message translates to:
  /// **'Competição'**
  String get club_competition_title;

  /// No description provided for @club_competition_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Squads · Operações'**
  String get club_competition_subtitle;

  /// No description provided for @club_weekly_operation.
  ///
  /// In pt, this message translates to:
  /// **'OPERAÇÃO DA SEMANA'**
  String get club_weekly_operation;

  /// No description provided for @club_operation_completed.
  ///
  /// In pt, this message translates to:
  /// **'CONCLUÍDA ✓'**
  String get club_operation_completed;

  /// No description provided for @club_operation_progress.
  ///
  /// In pt, this message translates to:
  /// **'{current} de {goal} {unit}'**
  String club_operation_progress(Object current, Object goal, String unit);

  /// No description provided for @club_operation_xp_reward.
  ///
  /// In pt, this message translates to:
  /// **'+{xp} XP ao completar'**
  String club_operation_xp_reward(Object xp);

  /// No description provided for @club_level.
  ///
  /// In pt, this message translates to:
  /// **'Nível {level}'**
  String club_level(Object level);

  /// No description provided for @club_ranking_badge.
  ///
  /// In pt, this message translates to:
  /// **'#{position} no ranking'**
  String club_ranking_badge(Object position);

  /// No description provided for @club_xp_progress.
  ///
  /// In pt, this message translates to:
  /// **'{current} / {total} XP'**
  String club_xp_progress(Object current, Object total);

  /// No description provided for @havok_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK'**
  String get havok_sheet_title;

  /// No description provided for @havok_sheet_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'SEU TREINADOR BLDR'**
  String get havok_sheet_subtitle;

  /// No description provided for @havok_input_placeholder.
  ///
  /// In pt, this message translates to:
  /// **'Pergunte ao HAVOK…'**
  String get havok_input_placeholder;

  /// No description provided for @havok_disclaimer.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK é uma IA e pode errar. Não substitui orientação médica ou nutricional.'**
  String get havok_disclaimer;

  /// No description provided for @havok_error_open.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui abrir a conversa.'**
  String get havok_error_open;

  /// No description provided for @havok_no_reply.
  ///
  /// In pt, this message translates to:
  /// **'O HAVOK não respondeu. Tente de novo.'**
  String get havok_no_reply;

  /// No description provided for @havok_workout_exercises_tap.
  ///
  /// In pt, this message translates to:
  /// **'{count} exercícios · toque para ver'**
  String havok_workout_exercises_tap(Object count);

  /// No description provided for @club_competition_hub_title.
  ///
  /// In pt, this message translates to:
  /// **'CENTRAL DE OPERAÇÕES'**
  String get club_competition_hub_title;

  /// No description provided for @club_create_operation.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR\nOPERAÇÃO'**
  String get club_create_operation;

  /// No description provided for @club_be_the_leader.
  ///
  /// In pt, this message translates to:
  /// **'Seja o líder.'**
  String get club_be_the_leader;

  /// No description provided for @club_join_now.
  ///
  /// In pt, this message translates to:
  /// **'ALISTAR-SE\nAGORA'**
  String get club_join_now;

  /// No description provided for @club_enter_code.
  ///
  /// In pt, this message translates to:
  /// **'Cole o código.'**
  String get club_enter_code;

  /// No description provided for @club_game_modes_header.
  ///
  /// In pt, this message translates to:
  /// **'MODOS DE JOGO'**
  String get club_game_modes_header;

  /// No description provided for @club_game_mode_survivor.
  ///
  /// In pt, this message translates to:
  /// **'SURVIVOR'**
  String get club_game_mode_survivor;

  /// No description provided for @club_game_mode_alfa.
  ///
  /// In pt, this message translates to:
  /// **'ALFA'**
  String get club_game_mode_alfa;

  /// No description provided for @club_game_mode_roadrunner.
  ///
  /// In pt, this message translates to:
  /// **'ROADRUNNER'**
  String get club_game_mode_roadrunner;

  /// No description provided for @club_game_mode_hustle.
  ///
  /// In pt, this message translates to:
  /// **'HUSTLE'**
  String get club_game_mode_hustle;

  /// No description provided for @club_survivor_description.
  ///
  /// In pt, this message translates to:
  /// **'Quem ficar 2 dias sem treinar é eliminado automaticamente.'**
  String get club_survivor_description;

  /// No description provided for @club_alfa_description.
  ///
  /// In pt, this message translates to:
  /// **'Ganha quem acumular mais XP total — todos os treinos contam.'**
  String get club_alfa_description;

  /// No description provided for @club_roadrunner_description.
  ///
  /// In pt, this message translates to:
  /// **'Vence quem acumular a maior distância em corridas.'**
  String get club_roadrunner_description;

  /// No description provided for @club_hustle_description.
  ///
  /// In pt, this message translates to:
  /// **'Não importa o treino, importa ir. Ganha quem treinar mais dias.'**
  String get club_hustle_description;

  /// No description provided for @club_my_active_squads.
  ///
  /// In pt, this message translates to:
  /// **'MEUS SQUADS ATIVOS'**
  String get club_my_active_squads;

  /// No description provided for @club_no_active_operation.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma operação ativa.'**
  String get club_no_active_operation;

  /// No description provided for @club_community_tab.
  ///
  /// In pt, this message translates to:
  /// **'Comunidade'**
  String get club_community_tab;

  /// No description provided for @club_challenges_tab.
  ///
  /// In pt, this message translates to:
  /// **'Desafios'**
  String get club_challenges_tab;

  /// No description provided for @club_ranking_week.
  ///
  /// In pt, this message translates to:
  /// **'Ranking da semana'**
  String get club_ranking_week;

  /// No description provided for @club_see_all.
  ///
  /// In pt, this message translates to:
  /// **'Ver tudo ›'**
  String get club_see_all;

  /// No description provided for @club_my_duels.
  ///
  /// In pt, this message translates to:
  /// **'SEUS DUELOS'**
  String get club_my_duels;

  /// No description provided for @club_collective_challenges.
  ///
  /// In pt, this message translates to:
  /// **'DESAFIOS COLETIVOS'**
  String get club_collective_challenges;

  /// No description provided for @club_create.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get club_create;

  /// No description provided for @club_duel_history.
  ///
  /// In pt, this message translates to:
  /// **'HISTÓRICO DE DUELOS'**
  String get club_duel_history;

  /// No description provided for @club_no_active_duel.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum duelo ativo'**
  String get club_no_active_duel;

  /// No description provided for @club_go_to_ranking.
  ///
  /// In pt, this message translates to:
  /// **'Vá ao Ranking e desafie alguém!'**
  String get club_go_to_ranking;

  /// No description provided for @club_no_collective_challenge.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum desafio coletivo ativo'**
  String get club_no_collective_challenge;

  /// No description provided for @club_create_first_challenge.
  ///
  /// In pt, this message translates to:
  /// **'Toque em \"Criar\" e seja o primeiro!'**
  String get club_create_first_challenge;

  /// No description provided for @club_no_ended_duel.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum duelo encerrado ainda.'**
  String get club_no_ended_duel;

  /// No description provided for @club_recent_activity.
  ///
  /// In pt, this message translates to:
  /// **'Atividade recente'**
  String get club_recent_activity;

  /// No description provided for @club_no_recent_activity.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma atividade recente.'**
  String get club_no_recent_activity;

  /// No description provided for @club_your_position.
  ///
  /// In pt, this message translates to:
  /// **'Sua posição'**
  String get club_your_position;

  /// No description provided for @club_xp_to_next_position.
  ///
  /// In pt, this message translates to:
  /// **'+{xp} XP para o #{pos}'**
  String club_xp_to_next_position(Object xp, Object pos);

  /// No description provided for @club_morale_sent.
  ///
  /// In pt, this message translates to:
  /// **'Você mandou moral para {name}! 👊🔥'**
  String club_morale_sent(String name);

  /// No description provided for @ranking_duel_accepted.
  ///
  /// In pt, this message translates to:
  /// **'Desafio ACEITO! A guerra começou. 🔥'**
  String get ranking_duel_accepted;

  /// No description provided for @ranking_duel_refused.
  ///
  /// In pt, this message translates to:
  /// **'Desafio recusado.'**
  String get ranking_duel_refused;

  /// No description provided for @ranking_win_snackbar.
  ///
  /// In pt, this message translates to:
  /// **'PARABÉNS! Você venceu o duelo! 🏆'**
  String get ranking_win_snackbar;

  /// No description provided for @ranking_you_suffix.
  ///
  /// In pt, this message translates to:
  /// **' (Você)'**
  String get ranking_you_suffix;

  /// No description provided for @ranking_you_label.
  ///
  /// In pt, this message translates to:
  /// **'VOCÊ'**
  String get ranking_you_label;

  /// No description provided for @ranking_rival_label.
  ///
  /// In pt, this message translates to:
  /// **'RIVAL'**
  String get ranking_rival_label;

  /// No description provided for @ranking_vs.
  ///
  /// In pt, this message translates to:
  /// **'VS'**
  String get ranking_vs;

  /// No description provided for @ranking_challenge_received.
  ///
  /// In pt, this message translates to:
  /// **'DESAFIO RECEBIDO'**
  String get ranking_challenge_received;

  /// No description provided for @ranking_challenge_prompt.
  ///
  /// In pt, this message translates to:
  /// **' te chamou para o duelo!\nVai encarar ou correr?'**
  String get ranking_challenge_prompt;

  /// No description provided for @ranking_refuse_btn.
  ///
  /// In pt, this message translates to:
  /// **'Recusar'**
  String get ranking_refuse_btn;

  /// No description provided for @ranking_accept_btn.
  ///
  /// In pt, this message translates to:
  /// **'ACEITAR'**
  String get ranking_accept_btn;

  /// No description provided for @ranking_yourself_msg.
  ///
  /// In pt, this message translates to:
  /// **'Esse é você, campeão! Continue focando. 🔥'**
  String get ranking_yourself_msg;

  /// No description provided for @ranking_duel_title.
  ///
  /// In pt, this message translates to:
  /// **'⚔️ INICIAR DUELO'**
  String get ranking_duel_title;

  /// No description provided for @ranking_duel_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem bater a meta primeiro vence'**
  String get ranking_duel_subtitle;

  /// No description provided for @ranking_xp_goal.
  ///
  /// In pt, this message translates to:
  /// **'META EM XP'**
  String get ranking_xp_goal;

  /// No description provided for @ranking_deadline.
  ///
  /// In pt, this message translates to:
  /// **'PRAZO'**
  String get ranking_deadline;

  /// No description provided for @ranking_winner_label.
  ///
  /// In pt, this message translates to:
  /// **'Vencedor'**
  String get ranking_winner_label;

  /// No description provided for @ranking_deadline_label.
  ///
  /// In pt, this message translates to:
  /// **'Prazo'**
  String get ranking_deadline_label;

  /// No description provided for @ranking_badge_label.
  ///
  /// In pt, this message translates to:
  /// **'Badge'**
  String get ranking_badge_label;

  /// No description provided for @ranking_duelista.
  ///
  /// In pt, this message translates to:
  /// **'Duelista'**
  String get ranking_duelista;

  /// No description provided for @ranking_duel_sent.
  ///
  /// In pt, this message translates to:
  /// **'⚔️ Duelo de {xp} XP enviado para {name}!'**
  String ranking_duel_sent(Object xp, String name);

  /// No description provided for @ranking_duel_send_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao enviar desafio.'**
  String get ranking_duel_send_error;

  /// No description provided for @ranking_who_bets.
  ///
  /// In pt, this message translates to:
  /// **'Quem bater {xp} xp primeiro em {prazo} vence'**
  String ranking_who_bets(Object xp, String prazo);

  /// No description provided for @ranking_start_duel_btn.
  ///
  /// In pt, this message translates to:
  /// **'INICIAR DUELO DE {xp} XP'**
  String ranking_start_duel_btn(Object xp);

  /// No description provided for @havok_loading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando...'**
  String get havok_loading;

  /// No description provided for @havok_hello.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {name}'**
  String havok_hello(String name);

  /// No description provided for @havok_tagline.
  ///
  /// In pt, this message translates to:
  /// **'Pronto para superar seus limites?'**
  String get havok_tagline;

  /// No description provided for @havok_generate_training.
  ///
  /// In pt, this message translates to:
  /// **'GERAÇÃO DE TREINO'**
  String get havok_generate_training;

  /// No description provided for @havok_generate_btn.
  ///
  /// In pt, this message translates to:
  /// **'GERAR TREINO HAVOK'**
  String get havok_generate_btn;

  /// No description provided for @havok_error_generate.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao gerar treino. Tente novamente.'**
  String get havok_error_generate;

  /// No description provided for @havok_guest.
  ///
  /// In pt, this message translates to:
  /// **'Visitante'**
  String get havok_guest;

  /// No description provided for @havok_user_default.
  ///
  /// In pt, this message translates to:
  /// **'Usuário'**
  String get havok_user_default;

  /// No description provided for @havok_loading_step1.
  ///
  /// In pt, this message translates to:
  /// **'Buscando informações do seu perfil...'**
  String get havok_loading_step1;

  /// No description provided for @havok_loading_step2.
  ///
  /// In pt, this message translates to:
  /// **'Gerando seu treino personalizado...'**
  String get havok_loading_step2;

  /// No description provided for @havok_loading_step3.
  ///
  /// In pt, this message translates to:
  /// **'Tudo pronto!'**
  String get havok_loading_step3;

  /// No description provided for @free_workout_title.
  ///
  /// In pt, this message translates to:
  /// **'TREINO LIVRE'**
  String get free_workout_title;

  /// No description provided for @free_workout_describe.
  ///
  /// In pt, this message translates to:
  /// **'Descreva o treino que você quer'**
  String get free_workout_describe;

  /// No description provided for @free_workout_hint.
  ///
  /// In pt, this message translates to:
  /// **'Digite seu comando aqui...'**
  String get free_workout_hint;

  /// No description provided for @free_workout_btn.
  ///
  /// In pt, this message translates to:
  /// **'GERAR COM HAVOK'**
  String get free_workout_btn;

  /// No description provided for @workout_library_title.
  ///
  /// In pt, this message translates to:
  /// **'BIBLIOTECA HAVOK'**
  String get workout_library_title;

  /// No description provided for @workout_library_empty.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não gerou nenhum treino.'**
  String get workout_library_empty;

  /// No description provided for @workout_library_go_hub.
  ///
  /// In pt, this message translates to:
  /// **'Vá para o Hub do HAVOK para criar o seu.'**
  String get workout_library_go_hub;

  /// No description provided for @workout_library_error.
  ///
  /// In pt, this message translates to:
  /// **'Ocorreu um erro ao buscar seus treinos.'**
  String get workout_library_error;

  /// No description provided for @workout_detail_save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar na biblioteca'**
  String get workout_detail_save;

  /// No description provided for @workout_detail_saved.
  ///
  /// In pt, this message translates to:
  /// **'Salvo ✓'**
  String get workout_detail_saved;

  /// No description provided for @workout_detail_start_now.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar agora'**
  String get workout_detail_start_now;

  /// No description provided for @workout_detail_add_plan.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar ao plano'**
  String get workout_detail_add_plan;

  /// No description provided for @workout_detail_which_day.
  ///
  /// In pt, this message translates to:
  /// **'Em qual dia da semana?'**
  String get workout_detail_which_day;

  /// No description provided for @club_my_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Meus treinos'**
  String get club_my_workouts;

  /// No description provided for @club_created_by_me.
  ///
  /// In pt, this message translates to:
  /// **'Criados por mim'**
  String get club_created_by_me;

  /// No description provided for @club_from_trainer.
  ///
  /// In pt, this message translates to:
  /// **'Do meu personal'**
  String get club_from_trainer;

  /// No description provided for @club_start_workout_btn.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar treino'**
  String get club_start_workout_btn;

  /// No description provided for @club_no_workout_created.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum treino criado ainda'**
  String get club_no_workout_created;

  /// No description provided for @club_create_first_workout.
  ///
  /// In pt, this message translates to:
  /// **'Crie seu primeiro treino personalizado'**
  String get club_create_first_workout;

  /// No description provided for @club_trainer_programs_soon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get club_trainer_programs_soon;

  /// No description provided for @club_trainer_programs_soon_desc.
  ///
  /// In pt, this message translates to:
  /// **'Em breve você poderá receber treinos\ndirecionados pelo seu personal trainer.'**
  String get club_trainer_programs_soon_desc;

  /// No description provided for @club_programs_title.
  ///
  /// In pt, this message translates to:
  /// **'Programas Club'**
  String get club_programs_title;

  /// No description provided for @club_programs_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sequências estruturadas · Exclusivo BLDR CLUB'**
  String get club_programs_subtitle;

  /// No description provided for @club_see_all_arrow.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos →'**
  String get club_see_all_arrow;

  /// No description provided for @club_no_workout_found.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum treino encontrado.'**
  String get club_no_workout_found;

  /// No description provided for @club_fail_start.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao iniciar treino'**
  String get club_fail_start;

  /// No description provided for @club_create_workout.
  ///
  /// In pt, this message translates to:
  /// **'Criar treino'**
  String get club_create_workout;

  /// No description provided for @club_from_photo.
  ///
  /// In pt, this message translates to:
  /// **'A partir de foto'**
  String get club_from_photo;

  /// No description provided for @club_trainer_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos do personal'**
  String get club_trainer_workouts;

  /// No description provided for @club_programs_soon.
  ///
  /// In pt, this message translates to:
  /// **'Programas em breve'**
  String get club_programs_soon;

  /// No description provided for @club_cardio_saved.
  ///
  /// In pt, this message translates to:
  /// **'Sessão de cardio salva! 🔥'**
  String get club_cardio_saved;

  /// No description provided for @club_camera.
  ///
  /// In pt, this message translates to:
  /// **'Câmera'**
  String get club_camera;

  /// No description provided for @club_gallery.
  ///
  /// In pt, this message translates to:
  /// **'Galeria'**
  String get club_gallery;

  /// No description provided for @club_no_exercise_in_photo.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível identificar exercícios na imagem. Tente outra foto.'**
  String get club_no_exercise_in_photo;

  /// No description provided for @club_analyzing_photo.
  ///
  /// In pt, this message translates to:
  /// **'Analisando ficha…'**
  String get club_analyzing_photo;

  /// No description provided for @club_start_btn.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar'**
  String get club_start_btn;

  /// No description provided for @notifications_title.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get notifications_title;

  /// No description provided for @notifications_mark_read.
  ///
  /// In pt, this message translates to:
  /// **'Marcar lidas'**
  String get notifications_mark_read;

  /// No description provided for @notifications_empty.
  ///
  /// In pt, this message translates to:
  /// **'Sem notificações'**
  String get notifications_empty;

  /// No description provided for @notifications_up_to_date.
  ///
  /// In pt, this message translates to:
  /// **'Você está em dia com tudo!'**
  String get notifications_up_to_date;

  /// No description provided for @notifications_now.
  ///
  /// In pt, this message translates to:
  /// **'Agora'**
  String get notifications_now;

  /// No description provided for @notifications_today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get notifications_today;

  /// No description provided for @notifications_yesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get notifications_yesterday;

  /// No description provided for @notifications_this_week.
  ///
  /// In pt, this message translates to:
  /// **'Esta semana'**
  String get notifications_this_week;

  /// No description provided for @notifications_older.
  ///
  /// In pt, this message translates to:
  /// **'Mais antigo'**
  String get notifications_older;

  /// No description provided for @notifications_general.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get notifications_general;

  /// No description provided for @notifications_see_duel.
  ///
  /// In pt, this message translates to:
  /// **'Ver duelo'**
  String get notifications_see_duel;

  /// No description provided for @notifications_see_ranking.
  ///
  /// In pt, this message translates to:
  /// **'Ver ranking'**
  String get notifications_see_ranking;

  /// No description provided for @notifications_see_challenge.
  ///
  /// In pt, this message translates to:
  /// **'Ver desafio'**
  String get notifications_see_challenge;

  /// No description provided for @sports_title.
  ///
  /// In pt, this message translates to:
  /// **'Esportes & Performance'**
  String get sports_title;

  /// No description provided for @sports_active_protocols.
  ///
  /// In pt, this message translates to:
  /// **'Protocolos ativos'**
  String get sports_active_protocols;

  /// No description provided for @sports_trackers.
  ///
  /// In pt, this message translates to:
  /// **'Trackers'**
  String get sports_trackers;

  /// No description provided for @sports_round_timer.
  ///
  /// In pt, this message translates to:
  /// **'Round Timer'**
  String get sports_round_timer;

  /// No description provided for @sports_round_timer_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Boxe · MMA · Jiu Jitsu · Muay Thai'**
  String get sports_round_timer_subtitle;

  /// No description provided for @sports_match_tracker.
  ///
  /// In pt, this message translates to:
  /// **'Match Tracker'**
  String get sports_match_tracker;

  /// No description provided for @sports_match_tracker_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Tênis · Padel · Beach Tennis'**
  String get sports_match_tracker_subtitle;

  /// No description provided for @sports_detected.
  ///
  /// In pt, this message translates to:
  /// **'Esportes detectados'**
  String get sports_detected;

  /// No description provided for @sports_other.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get sports_other;

  /// No description provided for @sports_recommended.
  ///
  /// In pt, this message translates to:
  /// **'Recomendado para você'**
  String get sports_recommended;

  /// No description provided for @sports_challenge_havok.
  ///
  /// In pt, this message translates to:
  /// **'Desafie o HAVOK'**
  String get sports_challenge_havok;

  /// No description provided for @sports_generate_workout.
  ///
  /// In pt, this message translates to:
  /// **'Gerar ficha de treino'**
  String get sports_generate_workout;

  /// No description provided for @sports_select_sport.
  ///
  /// In pt, this message translates to:
  /// **'Selecione um esporte ou digite outro'**
  String get sports_select_sport;

  /// No description provided for @sports_other_sport_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ou digite outro esporte…'**
  String get sports_other_sport_hint;

  /// No description provided for @sports_generate_strategy.
  ///
  /// In pt, this message translates to:
  /// **'Gerar estratégia'**
  String get sports_generate_strategy;

  /// No description provided for @sports_havok_processing.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK processando…'**
  String get sports_havok_processing;

  /// No description provided for @sports_creating_strategy.
  ///
  /// In pt, this message translates to:
  /// **'Criando estratégia de performance personalizada.'**
  String get sports_creating_strategy;

  /// No description provided for @sports_weekly.
  ///
  /// In pt, this message translates to:
  /// **'Sua semana'**
  String get sports_weekly;

  /// No description provided for @sports_day_of.
  ///
  /// In pt, this message translates to:
  /// **'Dia {current} de {total}'**
  String sports_day_of(Object current, Object total);

  /// No description provided for @sports_active_time.
  ///
  /// In pt, this message translates to:
  /// **'Tempo ativo: {time}'**
  String sports_active_time(String time);

  /// No description provided for @sports_corridas_sync.
  ///
  /// In pt, this message translates to:
  /// **'Corridas sincronizadas · outros só neste dispositivo'**
  String get sports_corridas_sync;

  /// No description provided for @profile_retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get profile_retry;

  /// No description provided for @profile_duel.
  ///
  /// In pt, this message translates to:
  /// **'Desafiar para duelo'**
  String get profile_duel;

  /// No description provided for @profile_react.
  ///
  /// In pt, this message translates to:
  /// **'👊 Reagir'**
  String get profile_react;

  /// No description provided for @profile_react_sent.
  ///
  /// In pt, this message translates to:
  /// **'👊 Reação enviada!'**
  String get profile_react_sent;

  /// No description provided for @profile_ranking_position.
  ///
  /// In pt, this message translates to:
  /// **'#{pos} Ranking'**
  String profile_ranking_position(Object pos);

  /// No description provided for @profile_workouts_label.
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get profile_workouts_label;

  /// No description provided for @profile_streak_label.
  ///
  /// In pt, this message translates to:
  /// **'Streak'**
  String get profile_streak_label;

  /// No description provided for @profile_duels_label.
  ///
  /// In pt, this message translates to:
  /// **'Duelos'**
  String get profile_duels_label;

  /// No description provided for @profile_wins.
  ///
  /// In pt, this message translates to:
  /// **'Vitórias'**
  String get profile_wins;

  /// No description provided for @profile_losses.
  ///
  /// In pt, this message translates to:
  /// **'Derrotas'**
  String get profile_losses;

  /// No description provided for @profile_winrate.
  ///
  /// In pt, this message translates to:
  /// **'Aproveit.'**
  String get profile_winrate;

  /// No description provided for @profile_achievements.
  ///
  /// In pt, this message translates to:
  /// **'CONQUISTAS'**
  String get profile_achievements;

  /// No description provided for @profile_activity.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADE RECENTE'**
  String get profile_activity;

  /// No description provided for @profile_athlete_bldr.
  ///
  /// In pt, this message translates to:
  /// **'Atleta BLDR'**
  String get profile_athlete_bldr;

  /// No description provided for @profile_athlete.
  ///
  /// In pt, this message translates to:
  /// **'Atleta'**
  String get profile_athlete;

  /// No description provided for @profile_level.
  ///
  /// In pt, this message translates to:
  /// **'Nível {level}'**
  String profile_level(Object level);

  /// No description provided for @profile_xp_to_next.
  ///
  /// In pt, this message translates to:
  /// **'Nível {next} em {xp} XP'**
  String profile_xp_to_next(Object next, Object xp);

  /// No description provided for @join_squad_title.
  ///
  /// In pt, this message translates to:
  /// **'Entrar em Operação'**
  String get join_squad_title;

  /// No description provided for @join_squad_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Cole o código de convite (Ex: K9X-2M1).'**
  String get join_squad_subtitle;

  /// No description provided for @join_squad_code_label.
  ///
  /// In pt, this message translates to:
  /// **'CÓDIGO DE ACESSO'**
  String get join_squad_code_label;

  /// No description provided for @join_squad_btn.
  ///
  /// In pt, this message translates to:
  /// **'JUNTAR-SE AGORA'**
  String get join_squad_btn;

  /// No description provided for @join_squad_not_found.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum Squad encontrado com este código.'**
  String get join_squad_not_found;

  /// No description provided for @join_squad_already_member.
  ///
  /// In pt, this message translates to:
  /// **'Você já é membro deste Squad!'**
  String get join_squad_already_member;

  /// No description provided for @join_squad_welcome.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao Squad {name}! 👊'**
  String join_squad_welcome(String name);

  /// No description provided for @squad_settings_saved.
  ///
  /// In pt, this message translates to:
  /// **'Configurações salvas! ✅'**
  String get squad_settings_saved;

  /// No description provided for @squad_settings_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao salvar.'**
  String get squad_settings_error;

  /// No description provided for @squad_now_private.
  ///
  /// In pt, this message translates to:
  /// **'Squad agora é PRIVADO 🔒'**
  String get squad_now_private;

  /// No description provided for @squad_now_public.
  ///
  /// In pt, this message translates to:
  /// **'Squad agora é PÚBLICO 🌍'**
  String get squad_now_public;

  /// No description provided for @squad_edit_title.
  ///
  /// In pt, this message translates to:
  /// **'Editar Operação'**
  String get squad_edit_title;

  /// No description provided for @squad_name_label.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Squad'**
  String get squad_name_label;

  /// No description provided for @squad_mission_label.
  ///
  /// In pt, this message translates to:
  /// **'Missão (Descrição)'**
  String get squad_mission_label;

  /// No description provided for @squad_cancel.
  ///
  /// In pt, this message translates to:
  /// **'CANCELAR'**
  String get squad_cancel;

  /// No description provided for @squad_save.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR'**
  String get squad_save;

  /// No description provided for @squad_daily_mission.
  ///
  /// In pt, this message translates to:
  /// **'Missão Diária'**
  String get squad_daily_mission;

  /// No description provided for @squad_daily_challenge.
  ///
  /// In pt, this message translates to:
  /// **'Desafio do Dia'**
  String get squad_daily_challenge;

  /// No description provided for @squad_define.
  ///
  /// In pt, this message translates to:
  /// **'DEFINIR'**
  String get squad_define;

  /// No description provided for @squad_score_limits.
  ///
  /// In pt, this message translates to:
  /// **'Limites de Pontuação'**
  String get squad_score_limits;

  /// No description provided for @squad_score_limits_desc.
  ///
  /// In pt, this message translates to:
  /// **'Limite máximo de XP que um usuário pode ganhar por dia para evitar fraudes.'**
  String get squad_score_limits_desc;

  /// No description provided for @paywall_title.
  ///
  /// In pt, this message translates to:
  /// **'Treine no seu limite, não no dos outros'**
  String get paywall_title;

  /// No description provided for @paywall_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Desbloqueie o BLDR Club: treinos, desafios e comunidade num só lugar.'**
  String get paywall_subtitle;

  /// No description provided for @paywall_trial_badge.
  ///
  /// In pt, this message translates to:
  /// **'{days} DIAS GRÁTIS'**
  String paywall_trial_badge(String days);

  /// No description provided for @paywall_save_percent.
  ///
  /// In pt, this message translates to:
  /// **'ECONOMIZE {percent}%'**
  String paywall_save_percent(String percent);

  /// No description provided for @paywall_plan_weekly.
  ///
  /// In pt, this message translates to:
  /// **'Semanal'**
  String get paywall_plan_weekly;

  /// No description provided for @paywall_plan_weekly_badge.
  ///
  /// In pt, this message translates to:
  /// **'MAIS FLEXÍVEL'**
  String get paywall_plan_weekly_badge;

  /// No description provided for @paywall_per_week.
  ///
  /// In pt, this message translates to:
  /// **'/semana'**
  String get paywall_per_week;

  /// No description provided for @paywall_best_value.
  ///
  /// In pt, this message translates to:
  /// **'MELHOR VALOR'**
  String get paywall_best_value;

  /// No description provided for @paywall_plan_monthly.
  ///
  /// In pt, this message translates to:
  /// **'Mensal'**
  String get paywall_plan_monthly;

  /// No description provided for @paywall_plan_annual.
  ///
  /// In pt, this message translates to:
  /// **'Anual'**
  String get paywall_plan_annual;

  /// No description provided for @paywall_monthly_equiv.
  ///
  /// In pt, this message translates to:
  /// **'equivale a {price}/mês'**
  String paywall_monthly_equiv(String price);

  /// No description provided for @paywall_benefits_title.
  ///
  /// In pt, this message translates to:
  /// **'Incluso em todos os planos'**
  String get paywall_benefits_title;

  /// No description provided for @paywall_subscribe_weekly_btn.
  ///
  /// In pt, this message translates to:
  /// **'Assinar plano semanal'**
  String get paywall_subscribe_weekly_btn;

  /// No description provided for @paywall_subscribe_annual_btn.
  ///
  /// In pt, this message translates to:
  /// **'Assinar plano anual'**
  String get paywall_subscribe_annual_btn;

  /// No description provided for @paywall_start_trial_btn.
  ///
  /// In pt, this message translates to:
  /// **'Começar {days} dias grátis'**
  String paywall_start_trial_btn(String days);

  /// No description provided for @paywall_subscribe_monthly_btn.
  ///
  /// In pt, this message translates to:
  /// **'Assinar plano mensal'**
  String get paywall_subscribe_monthly_btn;

  /// No description provided for @paywall_processing.
  ///
  /// In pt, this message translates to:
  /// **'Processando…'**
  String get paywall_processing;

  /// No description provided for @paywall_redeem.
  ///
  /// In pt, this message translates to:
  /// **'Resgatar código'**
  String get paywall_redeem;

  /// No description provided for @paywall_restore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar compras'**
  String get paywall_restore;

  /// No description provided for @paywall_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os planos agora. Tente novamente em instantes.'**
  String get paywall_load_error;

  /// No description provided for @paywall_billing_title.
  ///
  /// In pt, this message translates to:
  /// **'Dados de cobrança'**
  String get paywall_billing_title;

  /// No description provided for @paywall_billing_name_label.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo'**
  String get paywall_billing_name_label;

  /// No description provided for @paywall_billing_email_label.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get paywall_billing_email_label;

  /// No description provided for @checkout_screen_title.
  ///
  /// In pt, this message translates to:
  /// **'Checkout BLDR'**
  String get checkout_screen_title;

  /// No description provided for @checkout_choose_plan_title.
  ///
  /// In pt, this message translates to:
  /// **'Escolha seu Plano'**
  String get checkout_choose_plan_title;

  /// No description provided for @checkout_choose_plan_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Selecione o plano que mais se adequa aos seus objetivos'**
  String get checkout_choose_plan_subtitle;

  /// No description provided for @checkout_billing_info_title.
  ///
  /// In pt, this message translates to:
  /// **'Informações de Cobrança'**
  String get checkout_billing_info_title;

  /// No description provided for @checkout_billing_info_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Preencha seus dados para continuar'**
  String get checkout_billing_info_subtitle;

  /// No description provided for @checkout_name_label.
  ///
  /// In pt, this message translates to:
  /// **'Nome Completo'**
  String get checkout_name_label;

  /// No description provided for @checkout_email_label.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get checkout_email_label;

  /// No description provided for @checkout_continue_payment_btn.
  ///
  /// In pt, this message translates to:
  /// **'Continuar para Pagamento'**
  String get checkout_continue_payment_btn;

  /// No description provided for @checkout_payment_title.
  ///
  /// In pt, this message translates to:
  /// **'Finalizar Pagamento'**
  String get checkout_payment_title;

  /// No description provided for @checkout_payment_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Confirme os dados e finalize sua assinatura'**
  String get checkout_payment_subtitle;

  /// No description provided for @checkout_order_summary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo do Pedido'**
  String get checkout_order_summary;

  /// No description provided for @checkout_billing_annual.
  ///
  /// In pt, this message translates to:
  /// **'Cobrança anual'**
  String get checkout_billing_annual;

  /// No description provided for @checkout_billing_monthly.
  ///
  /// In pt, this message translates to:
  /// **'Cobrança mensal'**
  String get checkout_billing_monthly;

  /// No description provided for @checkout_coupon_title.
  ///
  /// In pt, this message translates to:
  /// **'Cupom de Desconto (Opcional)'**
  String get checkout_coupon_title;

  /// No description provided for @checkout_coupon_label.
  ///
  /// In pt, this message translates to:
  /// **'Código do cupom'**
  String get checkout_coupon_label;

  /// No description provided for @checkout_coupon_apply_btn.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar'**
  String get checkout_coupon_apply_btn;

  /// No description provided for @checkout_coupon_applied.
  ///
  /// In pt, this message translates to:
  /// **'Cupom \"{code}\" aplicado!'**
  String checkout_coupon_applied(String code);

  /// No description provided for @checkout_apple_payment_title.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento via App Store'**
  String get checkout_apple_payment_title;

  /// No description provided for @checkout_apple_payment_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'A cobrança será feita na sua conta Apple.'**
  String get checkout_apple_payment_subtitle;

  /// No description provided for @checkout_subscribe_btn.
  ///
  /// In pt, this message translates to:
  /// **'Assinar'**
  String get checkout_subscribe_btn;

  /// No description provided for @checkout_redeem_btn.
  ///
  /// In pt, this message translates to:
  /// **'Resgatar código de oferta'**
  String get checkout_redeem_btn;

  /// No description provided for @checkout_privacy_policy.
  ///
  /// In pt, this message translates to:
  /// **'Política de Privacidade'**
  String get checkout_privacy_policy;

  /// No description provided for @checkout_terms_of_use.
  ///
  /// In pt, this message translates to:
  /// **'Termos de Uso (EULA)'**
  String get checkout_terms_of_use;

  /// No description provided for @checkout_success_title.
  ///
  /// In pt, this message translates to:
  /// **'Sucesso!'**
  String get checkout_success_title;

  /// No description provided for @checkout_success_default_message.
  ///
  /// In pt, this message translates to:
  /// **'Sua assinatura foi ativada com sucesso!'**
  String get checkout_success_default_message;

  /// No description provided for @checkout_success_active_message.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura ativada com sucesso!'**
  String get checkout_success_active_message;

  /// No description provided for @checkout_apple_success_message.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura realizada com sucesso!'**
  String get checkout_apple_success_message;

  /// No description provided for @checkout_success_plan.
  ///
  /// In pt, this message translates to:
  /// **'Plano: {name}'**
  String checkout_success_plan(String name);

  /// No description provided for @checkout_field_required.
  ///
  /// In pt, this message translates to:
  /// **'Por favor, preencha o campo {field}'**
  String checkout_field_required(String field);

  /// No description provided for @checkout_email_invalid.
  ///
  /// In pt, this message translates to:
  /// **'Por favor, insira um email válido'**
  String get checkout_email_invalid;

  /// No description provided for @checkout_card_info_title.
  ///
  /// In pt, this message translates to:
  /// **'Informações do Cartão'**
  String get checkout_card_info_title;

  /// No description provided for @checkout_card_data_label.
  ///
  /// In pt, this message translates to:
  /// **'Dados do Cartão'**
  String get checkout_card_data_label;

  /// No description provided for @checkout_card_helper.
  ///
  /// In pt, this message translates to:
  /// **'Digite o número, validade e CVV do seu cartão'**
  String get checkout_card_helper;

  /// No description provided for @checkout_processing.
  ///
  /// In pt, this message translates to:
  /// **'Processando...'**
  String get checkout_processing;

  /// No description provided for @checkout_finalize_btn.
  ///
  /// In pt, this message translates to:
  /// **'Finalizar Pagamento'**
  String get checkout_finalize_btn;

  /// No description provided for @checkout_toggle_save_badge.
  ///
  /// In pt, this message translates to:
  /// **'ECONOMIZE'**
  String get checkout_toggle_save_badge;

  /// No description provided for @checkout_plan_popular_badge.
  ///
  /// In pt, this message translates to:
  /// **'POPULAR'**
  String get checkout_plan_popular_badge;

  /// No description provided for @checkout_trial_badge.
  ///
  /// In pt, this message translates to:
  /// **'🎉 7 DIAS GRÁTIS INCLUÍDOS'**
  String get checkout_trial_badge;

  /// No description provided for @checkout_savings_amount.
  ///
  /// In pt, this message translates to:
  /// **'Economize {amount}'**
  String checkout_savings_amount(String amount);

  /// No description provided for @splash_tagline.
  ///
  /// In pt, this message translates to:
  /// **'CONSTRUA SUA MELHOR VERSÃO'**
  String get splash_tagline;

  /// No description provided for @splash_connection_error_title.
  ///
  /// In pt, this message translates to:
  /// **'Erro de Conexão'**
  String get splash_connection_error_title;

  /// No description provided for @splash_init_error_msg.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao inicializar o app. Tente novamente.'**
  String get splash_init_error_msg;

  /// No description provided for @splash_retry_btn.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get splash_retry_btn;

  /// No description provided for @splash_connection_failed.
  ///
  /// In pt, this message translates to:
  /// **'Falha na Conexão'**
  String get splash_connection_failed;

  /// No description provided for @splash_retry_shortly.
  ///
  /// In pt, this message translates to:
  /// **'A opção de tentar novamente aparecerá em breve'**
  String get splash_retry_shortly;

  /// No description provided for @app_init_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao iniciar o aplicativo. Detalhes: {details}'**
  String app_init_error(String details);

  /// No description provided for @feedback_title.
  ///
  /// In pt, this message translates to:
  /// **'Feedback'**
  String get feedback_title;

  /// No description provided for @feedback_report_bug.
  ///
  /// In pt, this message translates to:
  /// **'Reportar bug'**
  String get feedback_report_bug;

  /// No description provided for @feedback_send_suggestion.
  ///
  /// In pt, this message translates to:
  /// **'Enviar sugestão'**
  String get feedback_send_suggestion;

  /// No description provided for @feedback_chip_bug.
  ///
  /// In pt, this message translates to:
  /// **'Bug'**
  String get feedback_chip_bug;

  /// No description provided for @feedback_chip_suggestion.
  ///
  /// In pt, this message translates to:
  /// **'Sugestão'**
  String get feedback_chip_suggestion;

  /// No description provided for @feedback_chip_complaint.
  ///
  /// In pt, this message translates to:
  /// **'Reclamação'**
  String get feedback_chip_complaint;

  /// No description provided for @feedback_chip_other.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get feedback_chip_other;

  /// No description provided for @feedback_bldr_greeting.
  ///
  /// In pt, this message translates to:
  /// **'Olá! Como posso te ajudar hoje?'**
  String get feedback_bldr_greeting;

  /// No description provided for @feedback_bldr_select_type.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o tipo de feedback para começar.'**
  String get feedback_bldr_select_type;

  /// No description provided for @feedback_bldr_bug_step1.
  ///
  /// In pt, this message translates to:
  /// **'Entendido! Descreva o bug com o máximo de detalhes possível. O que aconteceu?'**
  String get feedback_bldr_bug_step1;

  /// No description provided for @feedback_bldr_bug_step2.
  ///
  /// In pt, this message translates to:
  /// **'Quer incluir uma captura de tela? (opcional)'**
  String get feedback_bldr_bug_step2;

  /// No description provided for @feedback_bldr_suggestion_step1.
  ///
  /// In pt, this message translates to:
  /// **'Ótimo! Qual é a sua sugestão? Descreva o que você gostaria de ver no app.'**
  String get feedback_bldr_suggestion_step1;

  /// No description provided for @feedback_bldr_suggestion_step2.
  ///
  /// In pt, this message translates to:
  /// **'Quer incluir uma imagem para ilustrar? (opcional)'**
  String get feedback_bldr_suggestion_step2;

  /// No description provided for @feedback_bldr_complaint_step1.
  ///
  /// In pt, this message translates to:
  /// **'Lamentamos que você esteja tendo problemas. Descreva o que aconteceu.'**
  String get feedback_bldr_complaint_step1;

  /// No description provided for @feedback_bldr_complaint_step2.
  ///
  /// In pt, this message translates to:
  /// **'Quer incluir uma captura de tela? (opcional)'**
  String get feedback_bldr_complaint_step2;

  /// No description provided for @feedback_bldr_other_step1.
  ///
  /// In pt, this message translates to:
  /// **'Pode falar! O que você gostaria de compartilhar?'**
  String get feedback_bldr_other_step1;

  /// No description provided for @feedback_bldr_other_step2.
  ///
  /// In pt, this message translates to:
  /// **'Quer incluir uma imagem? (opcional)'**
  String get feedback_bldr_other_step2;

  /// No description provided for @feedback_bldr_sending.
  ///
  /// In pt, this message translates to:
  /// **'Enviando seu feedback...'**
  String get feedback_bldr_sending;

  /// No description provided for @feedback_bldr_success.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem enviada!'**
  String get feedback_bldr_success;

  /// No description provided for @feedback_bldr_protocol.
  ///
  /// In pt, this message translates to:
  /// **'Protocolo: #{protocolo}'**
  String feedback_bldr_protocol(String protocolo);

  /// No description provided for @feedback_bldr_thanks.
  ///
  /// In pt, this message translates to:
  /// **'Agradecemos seu feedback. Nossa equipe vai analisá-lo em breve.'**
  String get feedback_bldr_thanks;

  /// No description provided for @feedback_hint_message.
  ///
  /// In pt, this message translates to:
  /// **'Digite sua mensagem...'**
  String get feedback_hint_message;

  /// No description provided for @feedback_add_screenshot.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar imagem'**
  String get feedback_add_screenshot;

  /// No description provided for @feedback_remove_screenshot.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get feedback_remove_screenshot;

  /// No description provided for @feedback_send.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get feedback_send;

  /// No description provided for @feedback_skip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get feedback_skip;

  /// No description provided for @feedback_error_retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get feedback_error_retry;

  /// No description provided for @feedback_chars_remaining.
  ///
  /// In pt, this message translates to:
  /// **'{count} / 500'**
  String feedback_chars_remaining(int count);

  /// No description provided for @paywall_club_logo_semantics.
  ///
  /// In pt, this message translates to:
  /// **'Logo do BLDR CLUB'**
  String get paywall_club_logo_semantics;

  /// No description provided for @paywall_elevate_performance.
  ///
  /// In pt, this message translates to:
  /// **'ELEVE SUA PERFORMANCE'**
  String get paywall_elevate_performance;

  /// No description provided for @paywall_performance_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Treino, nutrição e inteligência conectados para você evoluir de verdade.'**
  String get paywall_performance_subtitle;

  /// No description provided for @paywall_choose_plan.
  ///
  /// In pt, this message translates to:
  /// **'Escolha seu plano'**
  String get paywall_choose_plan;

  /// No description provided for @paywall_weekly_description.
  ///
  /// In pt, this message translates to:
  /// **'Acesso completo por uma semana'**
  String get paywall_weekly_description;

  /// No description provided for @paywall_monthly_description.
  ///
  /// In pt, this message translates to:
  /// **'Acesso completo mês a mês'**
  String get paywall_monthly_description;

  /// No description provided for @paywall_annual_description.
  ///
  /// In pt, this message translates to:
  /// **'A melhor forma de evoluir o ano todo'**
  String get paywall_annual_description;

  /// No description provided for @paywall_per_month.
  ///
  /// In pt, this message translates to:
  /// **'por mês'**
  String get paywall_per_month;

  /// No description provided for @paywall_per_year.
  ///
  /// In pt, this message translates to:
  /// **'por ano'**
  String get paywall_per_year;

  /// No description provided for @paywall_join_cta.
  ///
  /// In pt, this message translates to:
  /// **'Assinar BLDR CLUB'**
  String get paywall_join_cta;

  /// No description provided for @paywall_selected_price_caption.
  ///
  /// In pt, this message translates to:
  /// **'{price} · Cancele quando quiser'**
  String paywall_selected_price_caption(String price);

  /// No description provided for @paywall_load_error_title.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os planos agora.'**
  String get paywall_load_error_title;

  /// No description provided for @paywall_load_error_body.
  ///
  /// In pt, this message translates to:
  /// **'Tente novamente em instantes.'**
  String get paywall_load_error_body;

  /// No description provided for @paywall_feature.
  ///
  /// In pt, this message translates to:
  /// **'RECURSO'**
  String get paywall_feature;

  /// No description provided for @paywall_free.
  ///
  /// In pt, this message translates to:
  /// **'GRÁTIS'**
  String get paywall_free;

  /// No description provided for @paywall_club.
  ///
  /// In pt, this message translates to:
  /// **'CLUB'**
  String get paywall_club;

  /// No description provided for @paywall_comparison_semantics.
  ///
  /// In pt, this message translates to:
  /// **'Comparação entre o plano grátis e o BLDR CLUB'**
  String get paywall_comparison_semantics;

  /// No description provided for @paywall_benefit_community.
  ///
  /// In pt, this message translates to:
  /// **'Comunidade BLDR'**
  String get paywall_benefit_community;

  /// No description provided for @paywall_benefit_havok.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK AI'**
  String get paywall_benefit_havok;

  /// No description provided for @paywall_benefit_photo_workout.
  ///
  /// In pt, this message translates to:
  /// **'Treino por foto'**
  String get paywall_benefit_photo_workout;

  /// No description provided for @paywall_benefit_analytics.
  ///
  /// In pt, this message translates to:
  /// **'Analytics'**
  String get paywall_benefit_analytics;

  /// No description provided for @paywall_benefit_library.
  ///
  /// In pt, this message translates to:
  /// **'Biblioteca'**
  String get paywall_benefit_library;

  /// No description provided for @paywall_benefit_nutrition.
  ///
  /// In pt, this message translates to:
  /// **'Nutrição'**
  String get paywall_benefit_nutrition;

  /// No description provided for @paywall_limited.
  ///
  /// In pt, this message translates to:
  /// **'Limitada'**
  String get paywall_limited;

  /// No description provided for @paywall_complete.
  ///
  /// In pt, this message translates to:
  /// **'Completa'**
  String get paywall_complete;

  /// No description provided for @paywall_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'—'**
  String get paywall_unavailable;

  /// No description provided for @paywall_available.
  ///
  /// In pt, this message translates to:
  /// **'Disponível'**
  String get paywall_available;

  /// No description provided for @paywall_basic.
  ///
  /// In pt, this message translates to:
  /// **'Básico'**
  String get paywall_basic;

  /// No description provided for @paywall_advanced.
  ///
  /// In pt, this message translates to:
  /// **'Avançado'**
  String get paywall_advanced;

  /// No description provided for @paywall_terms.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso'**
  String get paywall_terms;

  /// No description provided for @paywall_privacy.
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get paywall_privacy;

  /// No description provided for @bootstrap_init_failed_title.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível iniciar o BLDR.'**
  String get bootstrap_init_failed_title;

  /// No description provided for @bootstrap_init_failed_body.
  ///
  /// In pt, this message translates to:
  /// **'Verifique sua conexão e tente novamente.'**
  String get bootstrap_init_failed_body;

  /// No description provided for @paywall_sign_in_required.
  ///
  /// In pt, this message translates to:
  /// **'Entre na sua conta para continuar.'**
  String get paywall_sign_in_required;

  /// No description provided for @paywall_options_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'As opções de assinatura ainda não estão disponíveis.'**
  String get paywall_options_unavailable;

  /// No description provided for @paywall_options_retry_later.
  ///
  /// In pt, this message translates to:
  /// **'As opções de assinatura ainda não estão disponíveis. Tente novamente mais tarde.'**
  String get paywall_options_retry_later;

  /// No description provided for @paywall_option_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Esta opção de assinatura não está disponível.'**
  String get paywall_option_unavailable;

  /// No description provided for @paywall_access_confirmation_failed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível confirmar o acesso ao BLDR CLUB.'**
  String get paywall_access_confirmation_failed;

  /// No description provided for @paywall_payment_pending.
  ///
  /// In pt, this message translates to:
  /// **'Seu pagamento está pendente de confirmação pela loja.'**
  String get paywall_payment_pending;

  /// No description provided for @paywall_redeem_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'O resgate de código estará disponível quando as opções de assinatura carregarem.'**
  String get paywall_redeem_unavailable;

  /// No description provided for @paywall_restore_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'A restauração estará disponível quando as opções de assinatura carregarem.'**
  String get paywall_restore_unavailable;

  /// No description provided for @paywall_restore_after_update.
  ///
  /// In pt, this message translates to:
  /// **'A restauração estará disponível após a atualização de assinaturas.'**
  String get paywall_restore_after_update;

  /// No description provided for @havok_entry_semantics.
  ///
  /// In pt, this message translates to:
  /// **'Abrir HAVOK'**
  String get havok_entry_semantics;

  /// No description provided for @dashboard_v2_level_xp.
  ///
  /// In pt, this message translates to:
  /// **'{current} / {target}'**
  String dashboard_v2_level_xp(String current, String target);

  /// No description provided for @dashboard_v2_workout_today_label.
  ///
  /// In pt, this message translates to:
  /// **'TREINO DE HOJE'**
  String get dashboard_v2_workout_today_label;

  /// No description provided for @dashboard_v2_start_workout_cta.
  ///
  /// In pt, this message translates to:
  /// **'INICIAR TREINO'**
  String get dashboard_v2_start_workout_cta;

  /// No description provided for @dashboard_v2_exercises_count.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} exercício} other{{count} exercícios}}'**
  String dashboard_v2_exercises_count(int count);

  /// No description provided for @dashboard_v2_workout_duration.
  ///
  /// In pt, this message translates to:
  /// **'~{minutes} min'**
  String dashboard_v2_workout_duration(int minutes);

  /// No description provided for @dashboard_v2_calories_of_target.
  ///
  /// In pt, this message translates to:
  /// **'de {target} kcal'**
  String dashboard_v2_calories_of_target(String target);

  /// No description provided for @whoop_card_today_caps.
  ///
  /// In pt, this message translates to:
  /// **'HOJE'**
  String get whoop_card_today_caps;

  /// No description provided for @wearable_connect_label.
  ///
  /// In pt, this message translates to:
  /// **'SUAS INTEGRAÇÕES'**
  String get wearable_connect_label;

  /// No description provided for @wearable_connect_title_first.
  ///
  /// In pt, this message translates to:
  /// **'Conecte seu wearable'**
  String get wearable_connect_title_first;

  /// No description provided for @wearable_connect_title_other.
  ///
  /// In pt, this message translates to:
  /// **'Conecte outro dispositivo'**
  String get wearable_connect_title_other;

  /// No description provided for @wearable_connect_body.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhe sono, recuperação e atividade com os dados dos seus wearables.'**
  String get wearable_connect_body;

  /// No description provided for @wearable_connect_cta.
  ///
  /// In pt, this message translates to:
  /// **'CONECTAR DISPOSITIVO'**
  String get wearable_connect_cta;

  /// No description provided for @whoop_unavailable_title.
  ///
  /// In pt, this message translates to:
  /// **'Dados indisponíveis'**
  String get whoop_unavailable_title;

  /// No description provided for @whoop_unavailable_body.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não recebemos os dados de hoje.'**
  String get whoop_unavailable_body;

  /// No description provided for @whoop_unavailable_cta.
  ///
  /// In pt, this message translates to:
  /// **'VERIFICAR CONEXÃO'**
  String get whoop_unavailable_cta;

  /// No description provided for @garmin_body_battery.
  ///
  /// In pt, this message translates to:
  /// **'BODY BATTERY'**
  String get garmin_body_battery;

  /// No description provided for @garmin_resting_hr.
  ///
  /// In pt, this message translates to:
  /// **'FC REPOUSO'**
  String get garmin_resting_hr;

  /// No description provided for @garmin_sleep.
  ///
  /// In pt, this message translates to:
  /// **'SONO'**
  String get garmin_sleep;

  /// No description provided for @garmin_footer.
  ///
  /// In pt, this message translates to:
  /// **'Dados da Garmin · atualizados hoje'**
  String get garmin_footer;

  /// No description provided for @havok_insight_label.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK · INSIGHT'**
  String get havok_insight_label;

  /// No description provided for @havok_insight_chat_cta.
  ///
  /// In pt, this message translates to:
  /// **'CONVERSAR COM HAVOK'**
  String get havok_insight_chat_cta;

  /// No description provided for @havok_insight_dismiss_semantics.
  ///
  /// In pt, this message translates to:
  /// **'Dispensar insight'**
  String get havok_insight_dismiss_semantics;

  /// No description provided for @wearable_stack_position.
  ///
  /// In pt, this message translates to:
  /// **'Cartão {index} de {total}'**
  String wearable_stack_position(int index, int total);

  /// No description provided for @dashboard_rest_title.
  ///
  /// In pt, this message translates to:
  /// **'Dia de descanso'**
  String get dashboard_rest_title;

  /// No description provided for @dashboard_rest_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Hoje é dia de recuperar e voltar mais forte.'**
  String get dashboard_rest_subtitle;

  /// No description provided for @dashboard_rest_meta.
  ///
  /// In pt, this message translates to:
  /// **'Recuperação faz parte da evolução'**
  String get dashboard_rest_meta;

  /// No description provided for @dashboard_rest_cta.
  ///
  /// In pt, this message translates to:
  /// **'VER MEU PLANO'**
  String get dashboard_rest_cta;

  /// No description provided for @dashboard_noplan_title.
  ///
  /// In pt, this message translates to:
  /// **'Sem treino planejado'**
  String get dashboard_noplan_title;

  /// No description provided for @dashboard_noplan_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Organize sua semana para começar.'**
  String get dashboard_noplan_subtitle;

  /// No description provided for @dashboard_noplan_meta.
  ///
  /// In pt, this message translates to:
  /// **'Seu próximo treino começa aqui'**
  String get dashboard_noplan_meta;

  /// No description provided for @dashboard_noplan_cta.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR MEU PLANO'**
  String get dashboard_noplan_cta;

  /// No description provided for @dashboard_v2_in_progress_label.
  ///
  /// In pt, this message translates to:
  /// **'TREINO EM ANDAMENTO'**
  String get dashboard_v2_in_progress_label;

  /// No description provided for @dashboard_v2_done_label.
  ///
  /// In pt, this message translates to:
  /// **'TREINO CONCLUÍDO'**
  String get dashboard_v2_done_label;

  /// No description provided for @dashboard_v2_resume_cta.
  ///
  /// In pt, this message translates to:
  /// **'RETOMAR TREINO'**
  String get dashboard_v2_resume_cta;

  /// No description provided for @dashboard_v2_exercises_progress.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} exercícios'**
  String dashboard_v2_exercises_progress(int done, int total);

  /// No description provided for @dashboard_v2_done_duration.
  ///
  /// In pt, this message translates to:
  /// **'DURAÇÃO'**
  String get dashboard_v2_done_duration;

  /// No description provided for @dashboard_v2_done_sets.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIES'**
  String get dashboard_v2_done_sets;

  /// No description provided for @dashboard_v2_done_volume.
  ///
  /// In pt, this message translates to:
  /// **'VOLUME'**
  String get dashboard_v2_done_volume;

  /// No description provided for @dashboard_v2_done_via_whoop.
  ///
  /// In pt, this message translates to:
  /// **'Concluído via WHOOP'**
  String get dashboard_v2_done_via_whoop;

  /// No description provided for @cw_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR TREINO'**
  String get cw_eyebrow;

  /// No description provided for @cw_title.
  ///
  /// In pt, this message translates to:
  /// **'Monte seu treino'**
  String get cw_title;

  /// No description provided for @cw_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Comece pelo básico. Você ajusta os detalhes depois.'**
  String get cw_subtitle;

  /// No description provided for @cw_name_label.
  ///
  /// In pt, this message translates to:
  /// **'NOME DO TREINO'**
  String get cw_name_label;

  /// No description provided for @cw_name_hint.
  ///
  /// In pt, this message translates to:
  /// **'Nome do treino'**
  String get cw_name_hint;

  /// No description provided for @cw_type_label.
  ///
  /// In pt, this message translates to:
  /// **'TIPO DE TREINO'**
  String get cw_type_label;

  /// No description provided for @cw_type_strength.
  ///
  /// In pt, this message translates to:
  /// **'Musculação'**
  String get cw_type_strength;

  /// No description provided for @cw_type_hiit.
  ///
  /// In pt, this message translates to:
  /// **'HIIT'**
  String get cw_type_hiit;

  /// No description provided for @cw_type_cardio.
  ///
  /// In pt, this message translates to:
  /// **'Indoor Cardio'**
  String get cw_type_cardio;

  /// No description provided for @cw_type_yoga.
  ///
  /// In pt, this message translates to:
  /// **'Yoga'**
  String get cw_type_yoga;

  /// No description provided for @cw_type_pilates.
  ///
  /// In pt, this message translates to:
  /// **'Pilates'**
  String get cw_type_pilates;

  /// No description provided for @cw_type_hyrox.
  ///
  /// In pt, this message translates to:
  /// **'Hyrox'**
  String get cw_type_hyrox;

  /// No description provided for @cw_soon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get cw_soon;

  /// No description provided for @cw_add_exercises.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR EXERCÍCIOS'**
  String get cw_add_exercises;

  /// No description provided for @cw_setup_hint.
  ///
  /// In pt, this message translates to:
  /// **'Você configura séries, repetições e descanso após selecionar os exercícios.'**
  String get cw_setup_hint;

  /// No description provided for @cw_build_title.
  ///
  /// In pt, this message translates to:
  /// **'Montar treino'**
  String get cw_build_title;

  /// No description provided for @cw_build_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'{name} · MUSCULAÇÃO'**
  String cw_build_eyebrow(String name);

  /// No description provided for @cw_selected_count.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} selecionado} other{{count} selecionados}}'**
  String cw_selected_count(int count);

  /// No description provided for @cw_create.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR'**
  String get cw_create;

  /// No description provided for @cw_hud_exercises.
  ///
  /// In pt, this message translates to:
  /// **'EXERCÍCIOS'**
  String get cw_hud_exercises;

  /// No description provided for @cw_hud_sets.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIES'**
  String get cw_hud_sets;

  /// No description provided for @cw_hud_minutes.
  ///
  /// In pt, this message translates to:
  /// **'MINUTOS'**
  String get cw_hud_minutes;

  /// No description provided for @cw_hud_avg_rest.
  ///
  /// In pt, this message translates to:
  /// **'DESC. MÉDIO'**
  String get cw_hud_avg_rest;

  /// No description provided for @cw_hud_helper.
  ///
  /// In pt, this message translates to:
  /// **'Atualiza conforme exercícios e preferências'**
  String get cw_hud_helper;

  /// No description provided for @cw_selected_header.
  ///
  /// In pt, this message translates to:
  /// **'SELECIONADOS'**
  String get cw_selected_header;

  /// No description provided for @cw_selected_hint.
  ///
  /// In pt, this message translates to:
  /// **'toque nos valores para editar'**
  String get cw_selected_hint;

  /// No description provided for @cw_value_sets.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIES'**
  String get cw_value_sets;

  /// No description provided for @cw_value_reps.
  ///
  /// In pt, this message translates to:
  /// **'REPS'**
  String get cw_value_reps;

  /// No description provided for @cw_value_rest.
  ///
  /// In pt, this message translates to:
  /// **'DESC.'**
  String get cw_value_rest;

  /// No description provided for @cw_personalize.
  ///
  /// In pt, this message translates to:
  /// **'PERSONALIZAR SÉRIES'**
  String get cw_personalize;

  /// No description provided for @cw_advanced_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ajuste carga e repetições individualmente'**
  String get cw_advanced_hint;

  /// No description provided for @cw_add_set.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR SÉRIE'**
  String get cw_add_set;

  /// No description provided for @cw_add_exercise.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR EXERCÍCIO'**
  String get cw_add_exercise;

  /// No description provided for @cw_add_exercise_hint.
  ///
  /// In pt, this message translates to:
  /// **'Busque e selecione exercícios na biblioteca'**
  String get cw_add_exercise_hint;

  /// No description provided for @cw_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar exercícios'**
  String get cw_sheet_title;

  /// No description provided for @cw_search_hint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar exercício'**
  String get cw_search_hint;

  /// No description provided for @cw_all_exercises.
  ///
  /// In pt, this message translates to:
  /// **'TODOS OS EXERCÍCIOS'**
  String get cw_all_exercises;

  /// No description provided for @cw_exercise_count.
  ///
  /// In pt, this message translates to:
  /// **'{count} exercícios'**
  String cw_exercise_count(int count);

  /// No description provided for @cw_add_n.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{ADICIONAR {count} EXERCÍCIO} other{ADICIONAR {count} EXERCÍCIOS}}'**
  String cw_add_n(int count);

  /// No description provided for @cw_filter_all.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get cw_filter_all;

  /// No description provided for @cw_filter_back.
  ///
  /// In pt, this message translates to:
  /// **'Costas'**
  String get cw_filter_back;

  /// No description provided for @cw_filter_biceps.
  ///
  /// In pt, this message translates to:
  /// **'Bíceps'**
  String get cw_filter_biceps;

  /// No description provided for @cw_filter_chest.
  ///
  /// In pt, this message translates to:
  /// **'Peito'**
  String get cw_filter_chest;

  /// No description provided for @cw_filter_shoulders.
  ///
  /// In pt, this message translates to:
  /// **'Ombros'**
  String get cw_filter_shoulders;

  /// No description provided for @cw_filter_legs.
  ///
  /// In pt, this message translates to:
  /// **'Pernas'**
  String get cw_filter_legs;

  /// No description provided for @cw_filter_triceps.
  ///
  /// In pt, this message translates to:
  /// **'Tríceps'**
  String get cw_filter_triceps;

  /// No description provided for @cw_filter_core.
  ///
  /// In pt, this message translates to:
  /// **'Core'**
  String get cw_filter_core;

  /// No description provided for @cw_filter_glutes.
  ///
  /// In pt, this message translates to:
  /// **'Glúteos'**
  String get cw_filter_glutes;

  /// No description provided for @cw_set_edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar série'**
  String get cw_set_edit;

  /// No description provided for @cw_set_remove.
  ///
  /// In pt, this message translates to:
  /// **'Remover série'**
  String get cw_set_remove;

  /// No description provided for @cw_edit_sets_title.
  ///
  /// In pt, this message translates to:
  /// **'Séries'**
  String get cw_edit_sets_title;

  /// No description provided for @cw_edit_reps_title.
  ///
  /// In pt, this message translates to:
  /// **'Repetições'**
  String get cw_edit_reps_title;

  /// No description provided for @cw_edit_rest_title.
  ///
  /// In pt, this message translates to:
  /// **'Descanso'**
  String get cw_edit_rest_title;

  /// No description provided for @cw_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get cw_confirm;

  /// No description provided for @cw_overwrite_title.
  ///
  /// In pt, this message translates to:
  /// **'Substituir séries personalizadas?'**
  String get cw_overwrite_title;

  /// No description provided for @cw_overwrite_body.
  ///
  /// In pt, this message translates to:
  /// **'As séries deste exercício têm valores diferentes. O novo valor será aplicado a todas.'**
  String get cw_overwrite_body;

  /// No description provided for @cw_overwrite_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Substituir'**
  String get cw_overwrite_confirm;

  /// No description provided for @cw_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cw_cancel;

  /// No description provided for @hub_tab_workout.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get hub_tab_workout;

  /// No description provided for @hub_tab_sports.
  ///
  /// In pt, this message translates to:
  /// **'Esportes'**
  String get hub_tab_sports;

  /// No description provided for @hub_search.
  ///
  /// In pt, this message translates to:
  /// **'Buscar'**
  String get hub_search;

  /// No description provided for @hub_today_label.
  ///
  /// In pt, this message translates to:
  /// **'Treino de Hoje'**
  String get hub_today_label;

  /// No description provided for @hub_today_hint.
  ///
  /// In pt, this message translates to:
  /// **'Toque para alterar o treino'**
  String get hub_today_hint;

  /// No description provided for @hub_start.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar treino'**
  String get hub_start;

  /// No description provided for @hub_done.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get hub_done;

  /// No description provided for @hub_done_sub.
  ///
  /// In pt, this message translates to:
  /// **'Treino concluído'**
  String get hub_done_sub;

  /// No description provided for @hub_meta.
  ///
  /// In pt, this message translates to:
  /// **'{count} exercícios • ~{minutes} min'**
  String hub_meta(int count, int minutes);

  /// No description provided for @hub_week_title.
  ///
  /// In pt, this message translates to:
  /// **'MINHA SEMANA'**
  String get hub_week_title;

  /// No description provided for @hub_week_see.
  ///
  /// In pt, this message translates to:
  /// **'Ver semana'**
  String get hub_week_see;

  /// No description provided for @hub_week_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get hub_week_workouts;

  /// No description provided for @hub_week_extras.
  ///
  /// In pt, this message translates to:
  /// **'Extras'**
  String get hub_week_extras;

  /// No description provided for @hub_week_xp.
  ///
  /// In pt, this message translates to:
  /// **'XP'**
  String get hub_week_xp;

  /// No description provided for @hub_my_workouts.
  ///
  /// In pt, this message translates to:
  /// **'MEUS TREINOS'**
  String get hub_my_workouts;

  /// No description provided for @hub_create.
  ///
  /// In pt, this message translates to:
  /// **'Criar treino'**
  String get hub_create;

  /// No description provided for @hub_from_photo.
  ///
  /// In pt, this message translates to:
  /// **'A partir de foto'**
  String get hub_from_photo;

  /// No description provided for @hub_count.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 treinos} one{{count} treino} other{{count} treinos}}'**
  String hub_count(int count);

  /// No description provided for @hub_card_stats.
  ///
  /// In pt, this message translates to:
  /// **'{count} exercícios · ~{minutes} min'**
  String hub_card_stats(int count, int minutes);

  /// No description provided for @hub_empty_title.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum treino criado ainda'**
  String get hub_empty_title;

  /// No description provided for @hub_empty_sub.
  ///
  /// In pt, this message translates to:
  /// **'Crie seu primeiro treino personalizado'**
  String get hub_empty_sub;

  /// No description provided for @hub_explore.
  ///
  /// In pt, this message translates to:
  /// **'EXPLORAR'**
  String get hub_explore;

  /// No description provided for @hub_explore_club.
  ///
  /// In pt, this message translates to:
  /// **'BLDR CLUB'**
  String get hub_explore_club;

  /// No description provided for @hub_explore_club_sub.
  ///
  /// In pt, this message translates to:
  /// **'Funcionalidades exclusivas'**
  String get hub_explore_club_sub;

  /// No description provided for @hub_explore_library.
  ///
  /// In pt, this message translates to:
  /// **'BIBLIOTECA BLDR'**
  String get hub_explore_library;

  /// No description provided for @hub_explore_library_sub.
  ///
  /// In pt, this message translates to:
  /// **'Treinos montados pela equipe BLDR'**
  String get hub_explore_library_sub;

  /// No description provided for @hub_explore_programs.
  ///
  /// In pt, this message translates to:
  /// **'Programas'**
  String get hub_explore_programs;

  /// No description provided for @hub_explore_programs_sub.
  ///
  /// In pt, this message translates to:
  /// **'Programas estruturados'**
  String get hub_explore_programs_sub;

  /// No description provided for @hub_library_button.
  ///
  /// In pt, this message translates to:
  /// **'Biblioteca de treinos'**
  String get hub_library_button;

  /// No description provided for @hub_library_tip.
  ///
  /// In pt, this message translates to:
  /// **'Explore e crie seus treinos aqui.'**
  String get hub_library_tip;

  /// No description provided for @hub_menu_library_title.
  ///
  /// In pt, this message translates to:
  /// **'BIBLIOTECA BLDR'**
  String get hub_menu_library_title;

  /// No description provided for @hub_menu_library_sub.
  ///
  /// In pt, this message translates to:
  /// **'Biblioteca de treinos criados para você. Selecione, adicione,'**
  String get hub_menu_library_sub;

  /// No description provided for @hub_menu_library_highlight.
  ///
  /// In pt, this message translates to:
  /// **'construa'**
  String get hub_menu_library_highlight;

  /// No description provided for @hub_menu_programs_title.
  ///
  /// In pt, this message translates to:
  /// **'PROGRAMAS DE TREINO'**
  String get hub_menu_programs_title;

  /// No description provided for @hub_menu_programs_sub.
  ///
  /// In pt, this message translates to:
  /// **'Sequências estruturadas de exercícios com focos específicos.'**
  String get hub_menu_programs_sub;

  /// No description provided for @hub_menu_create_title.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR TREINO'**
  String get hub_menu_create_title;

  /// No description provided for @hub_menu_create_sub.
  ///
  /// In pt, this message translates to:
  /// **'Monte seu próprio treino. Você escolhe como.'**
  String get hub_menu_create_sub;

  /// No description provided for @hub_menu_photo_title.
  ///
  /// In pt, this message translates to:
  /// **'IMPORTAR POR FOTO'**
  String get hub_menu_photo_title;

  /// No description provided for @hub_menu_photo_sub.
  ///
  /// In pt, this message translates to:
  /// **'Transforme sua ficha em um treino do BLDR.'**
  String get hub_menu_photo_sub;

  /// No description provided for @hub_card_exercises.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 exercícios} one{{count} exercício} other{{count} exercícios}}'**
  String hub_card_exercises(int count);

  /// No description provided for @hub_card_minutes.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String hub_card_minutes(int minutes);

  /// No description provided for @hub_card_options.
  ///
  /// In pt, this message translates to:
  /// **'Opções do treino'**
  String get hub_card_options;

  /// No description provided for @hub_card_edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get hub_card_edit;

  /// No description provided for @hub_empty_cta.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR TREINO'**
  String get hub_empty_cta;

  /// No description provided for @ed_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'EDITAR TREINO'**
  String get ed_eyebrow;

  /// No description provided for @ed_save.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR'**
  String get ed_save;

  /// No description provided for @ed_name_label.
  ///
  /// In pt, this message translates to:
  /// **'NOME DO TREINO'**
  String get ed_name_label;

  /// No description provided for @ed_category_label.
  ///
  /// In pt, this message translates to:
  /// **'CATEGORIA'**
  String get ed_category_label;

  /// No description provided for @ed_section.
  ///
  /// In pt, this message translates to:
  /// **'EXERCÍCIOS'**
  String get ed_section;

  /// No description provided for @ed_default.
  ///
  /// In pt, this message translates to:
  /// **'PADRÃO DO EXERCÍCIO'**
  String get ed_default;

  /// No description provided for @ed_sets_header.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIES · PERSONALIZAÇÃO OPCIONAL'**
  String get ed_sets_header;

  /// No description provided for @ed_chip_sets.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 séries} one{{count} série} other{{count} séries}}'**
  String ed_chip_sets(int count);

  /// No description provided for @ed_chip_reps.
  ///
  /// In pt, this message translates to:
  /// **'{reps} reps'**
  String ed_chip_reps(String reps);

  /// No description provided for @ed_default_rest.
  ///
  /// In pt, this message translates to:
  /// **'{rest} descanso'**
  String ed_default_rest(String rest);

  /// No description provided for @ed_remove_exercise.
  ///
  /// In pt, this message translates to:
  /// **'Remover exercício'**
  String get ed_remove_exercise;

  /// No description provided for @ed_edit_name.
  ///
  /// In pt, this message translates to:
  /// **'Editar nome'**
  String get ed_edit_name;

  /// No description provided for @ed_options.
  ///
  /// In pt, this message translates to:
  /// **'Opções do exercício'**
  String get ed_options;

  /// No description provided for @ed_cat_strength.
  ///
  /// In pt, this message translates to:
  /// **'Força'**
  String get ed_cat_strength;

  /// No description provided for @ed_cat_hiit.
  ///
  /// In pt, this message translates to:
  /// **'HIIT'**
  String get ed_cat_hiit;

  /// No description provided for @ed_cat_cardio.
  ///
  /// In pt, this message translates to:
  /// **'Cardio'**
  String get ed_cat_cardio;

  /// No description provided for @ed_cat_mobility.
  ///
  /// In pt, this message translates to:
  /// **'Mobilidade'**
  String get ed_cat_mobility;

  /// No description provided for @ed_cat_mixed.
  ///
  /// In pt, this message translates to:
  /// **'Misto'**
  String get ed_cat_mixed;

  /// No description provided for @aw_hr.
  ///
  /// In pt, this message translates to:
  /// **'FC'**
  String get aw_hr;

  /// No description provided for @aw_bpm.
  ///
  /// In pt, this message translates to:
  /// **'BPM'**
  String get aw_bpm;

  /// No description provided for @aw_kcal.
  ///
  /// In pt, this message translates to:
  /// **'KCAL'**
  String get aw_kcal;

  /// No description provided for @aw_set_of.
  ///
  /// In pt, this message translates to:
  /// **'de {total}'**
  String aw_set_of(int total);

  /// No description provided for @aw_workout.
  ///
  /// In pt, this message translates to:
  /// **'TREINO'**
  String get aw_workout;

  /// No description provided for @aw_current.
  ///
  /// In pt, this message translates to:
  /// **'EXERCÍCIO ATUAL'**
  String get aw_current;

  /// No description provided for @aw_set_badge.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIE {current}/{total}'**
  String aw_set_badge(int current, int total);

  /// No description provided for @aw_execution.
  ///
  /// In pt, this message translates to:
  /// **'EXECUÇÃO'**
  String get aw_execution;

  /// No description provided for @aw_target.
  ///
  /// In pt, this message translates to:
  /// **'ALVO  {reps} reps'**
  String aw_target(int reps);

  /// No description provided for @aw_next_set.
  ///
  /// In pt, this message translates to:
  /// **'SUA PRÓXIMA SÉRIE'**
  String get aw_next_set;

  /// No description provided for @aw_load.
  ///
  /// In pt, this message translates to:
  /// **'CARGA'**
  String get aw_load;

  /// No description provided for @aw_reps.
  ///
  /// In pt, this message translates to:
  /// **'REPS'**
  String get aw_reps;

  /// No description provided for @aw_rest.
  ///
  /// In pt, this message translates to:
  /// **'DESCANSO'**
  String get aw_rest;

  /// No description provided for @aw_add15.
  ///
  /// In pt, this message translates to:
  /// **'+15 s'**
  String get aw_add15;

  /// No description provided for @aw_confirm.
  ///
  /// In pt, this message translates to:
  /// **'CONCLUIR SÉRIE'**
  String get aw_confirm;

  /// No description provided for @aw_next.
  ///
  /// In pt, this message translates to:
  /// **'PRÓXIMO'**
  String get aw_next;

  /// No description provided for @aw_last.
  ///
  /// In pt, this message translates to:
  /// **'Fim do treino'**
  String get aw_last;

  /// No description provided for @aw_pause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar treino'**
  String get aw_pause;

  /// No description provided for @aw_sheet_load.
  ///
  /// In pt, this message translates to:
  /// **'AJUSTAR CARGA'**
  String get aw_sheet_load;

  /// No description provided for @aw_sheet_reps.
  ///
  /// In pt, this message translates to:
  /// **'AJUSTAR REPETIÇÕES'**
  String get aw_sheet_reps;

  /// No description provided for @sm_done_badge.
  ///
  /// In pt, this message translates to:
  /// **'CONCLUÍDO'**
  String get sm_done_badge;

  /// No description provided for @sm_message.
  ///
  /// In pt, this message translates to:
  /// **'Boa sessão. Aqui está o que você construiu hoje.'**
  String get sm_message;

  /// No description provided for @sm_session.
  ///
  /// In pt, this message translates to:
  /// **'RESUMO DA SESSÃO'**
  String get sm_session;

  /// No description provided for @sm_duration.
  ///
  /// In pt, this message translates to:
  /// **'DURAÇÃO'**
  String get sm_duration;

  /// No description provided for @sm_volume.
  ///
  /// In pt, this message translates to:
  /// **'VOLUME'**
  String get sm_volume;

  /// No description provided for @sm_kg.
  ///
  /// In pt, this message translates to:
  /// **'KG'**
  String get sm_kg;

  /// No description provided for @sm_sets.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIES'**
  String get sm_sets;

  /// No description provided for @sm_exercises.
  ///
  /// In pt, this message translates to:
  /// **'EXERCÍCIOS'**
  String get sm_exercises;

  /// No description provided for @sm_highlights.
  ///
  /// In pt, this message translates to:
  /// **'DESTAQUES'**
  String get sm_highlights;

  /// No description provided for @sm_new_pr.
  ///
  /// In pt, this message translates to:
  /// **'NOVO PR'**
  String get sm_new_pr;

  /// No description provided for @sm_pr_value.
  ///
  /// In pt, this message translates to:
  /// **'{exercise} · {kg} kg'**
  String sm_pr_value(String exercise, String kg);

  /// No description provided for @sm_pr_delta.
  ///
  /// In pt, this message translates to:
  /// **'+{kg} kg vs. melhor anterior'**
  String sm_pr_delta(String kg);

  /// No description provided for @sm_xp.
  ///
  /// In pt, this message translates to:
  /// **'XP GANHO'**
  String get sm_xp;

  /// No description provided for @sm_xp_hint.
  ///
  /// In pt, this message translates to:
  /// **'nesta sessão'**
  String get sm_xp_hint;

  /// No description provided for @sm_muscles.
  ///
  /// In pt, this message translates to:
  /// **'MÚSCULOS TRABALHADOS'**
  String get sm_muscles;

  /// No description provided for @sm_emphasis_back.
  ///
  /// In pt, this message translates to:
  /// **'Ênfase posterior'**
  String get sm_emphasis_back;

  /// No description provided for @sm_emphasis_front.
  ///
  /// In pt, this message translates to:
  /// **'Ênfase anterior'**
  String get sm_emphasis_front;

  /// No description provided for @sm_phrase_two.
  ///
  /// In pt, this message translates to:
  /// **'{a} e {b} concentraram a maior parte do estímulo desta sessão.'**
  String sm_phrase_two(String a, String b);

  /// No description provided for @sm_phrase_one.
  ///
  /// In pt, this message translates to:
  /// **'{a} concentrou a maior parte do estímulo desta sessão.'**
  String sm_phrase_one(String a);

  /// No description provided for @sm_level_high.
  ///
  /// In pt, this message translates to:
  /// **'ALTO'**
  String get sm_level_high;

  /// No description provided for @sm_level_moderate.
  ///
  /// In pt, this message translates to:
  /// **'MODERADO'**
  String get sm_level_moderate;

  /// No description provided for @sm_share.
  ///
  /// In pt, this message translates to:
  /// **'COMPARTILHAR TREINO'**
  String get sm_share;

  /// No description provided for @sm_finish.
  ///
  /// In pt, this message translates to:
  /// **'CONCLUIR'**
  String get sm_finish;

  /// No description provided for @sh_title.
  ///
  /// In pt, this message translates to:
  /// **'COMPARTILHAR'**
  String get sh_title;

  /// No description provided for @sh_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha como seu treino vai para o Story'**
  String get sh_subtitle;

  /// No description provided for @sh_tab_overlay.
  ///
  /// In pt, this message translates to:
  /// **'OVERLAY'**
  String get sh_tab_overlay;

  /// No description provided for @sh_tab_card.
  ///
  /// In pt, this message translates to:
  /// **'CARD'**
  String get sh_tab_card;

  /// No description provided for @sh_preview_overlay.
  ///
  /// In pt, this message translates to:
  /// **'PREVIEW DO OVERLAY'**
  String get sh_preview_overlay;

  /// No description provided for @sh_preview_card.
  ///
  /// In pt, this message translates to:
  /// **'PREVIEW DO CARD'**
  String get sh_preview_card;

  /// No description provided for @sh_transparent.
  ///
  /// In pt, this message translates to:
  /// **'FUNDO TRANSPARENTE'**
  String get sh_transparent;

  /// No description provided for @sh_transparent_note.
  ///
  /// In pt, this message translates to:
  /// **'O conteúdo acima é exportado com fundo transparente.'**
  String get sh_transparent_note;

  /// No description provided for @sh_card_hint.
  ///
  /// In pt, this message translates to:
  /// **'Exportado em 1080 × 1920'**
  String get sh_card_hint;

  /// No description provided for @sh_overlay_title.
  ///
  /// In pt, this message translates to:
  /// **'Overlay essencial'**
  String get sh_overlay_title;

  /// No description provided for @sh_overlay_body.
  ///
  /// In pt, this message translates to:
  /// **'Nome, Muscle Map e métricas. Sem card, PR ou informações redundantes.'**
  String get sh_overlay_body;

  /// No description provided for @sh_card_title.
  ///
  /// In pt, this message translates to:
  /// **'Card editorial BLDR'**
  String get sh_card_title;

  /// No description provided for @sh_card_body.
  ///
  /// In pt, this message translates to:
  /// **'Muscle Map em destaque, métricas integradas e menos linguagem de interface.'**
  String get sh_card_body;

  /// No description provided for @sh_share.
  ///
  /// In pt, this message translates to:
  /// **'COMPARTILHAR'**
  String get sh_share;

  /// No description provided for @sh_sharing.
  ///
  /// In pt, this message translates to:
  /// **'GERANDO IMAGEM…'**
  String get sh_sharing;

  /// No description provided for @sh_note.
  ///
  /// In pt, this message translates to:
  /// **'Formato otimizado para Instagram Stories'**
  String get sh_note;

  /// No description provided for @sh_publish.
  ///
  /// In pt, this message translates to:
  /// **'Publicar na comunidade'**
  String get sh_publish;

  /// No description provided for @sh_completed.
  ///
  /// In pt, this message translates to:
  /// **'WORKOUT COMPLETED'**
  String get sh_completed;

  /// No description provided for @sh_duration.
  ///
  /// In pt, this message translates to:
  /// **'DURAÇÃO'**
  String get sh_duration;

  /// No description provided for @sh_volume.
  ///
  /// In pt, this message translates to:
  /// **'VOLUME'**
  String get sh_volume;

  /// No description provided for @sh_sets.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIES'**
  String get sh_sets;

  /// No description provided for @sh_share_text.
  ///
  /// In pt, this message translates to:
  /// **'Treino concluído no BLDR'**
  String get sh_share_text;

  /// No description provided for @sh_share_error.
  ///
  /// In pt, this message translates to:
  /// **'A imagem foi gerada, mas não foi possível abrir o compartilhamento.'**
  String get sh_share_error;

  /// No description provided for @sh_export_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar a imagem. Tente novamente.'**
  String get sh_export_error;

  /// No description provided for @wk_extra_done_title.
  ///
  /// In pt, this message translates to:
  /// **'Atividade concluída'**
  String get wk_extra_done_title;

  /// No description provided for @wk_workout_done.
  ///
  /// In pt, this message translates to:
  /// **'{name} — concluído.'**
  String wk_workout_done(String name);

  /// No description provided for @wk_extra_done.
  ///
  /// In pt, this message translates to:
  /// **'{name} — concluída.'**
  String wk_extra_done(String name);

  /// No description provided for @wk_extra_also.
  ///
  /// In pt, this message translates to:
  /// **'Atividade extra também registrada.'**
  String get wk_extra_also;

  /// No description provided for @wk_workout_fallback.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get wk_workout_fallback;

  /// No description provided for @ed_set_title.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIE {n}'**
  String ed_set_title(int n);

  /// No description provided for @sm_more_prs.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{+1 PR} other{+{n} PRs}}'**
  String sm_more_prs(int n);

  /// No description provided for @sm_less_prs.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar menos'**
  String get sm_less_prs;

  /// No description provided for @wd_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'DETALHES DO TREINO'**
  String get wd_eyebrow;

  /// No description provided for @wd_duration.
  ///
  /// In pt, this message translates to:
  /// **'DURAÇÃO'**
  String get wd_duration;

  /// No description provided for @wd_exercises.
  ///
  /// In pt, this message translates to:
  /// **'EXERCÍCIOS'**
  String get wd_exercises;

  /// No description provided for @wd_volume.
  ///
  /// In pt, this message translates to:
  /// **'VOLUME'**
  String get wd_volume;

  /// No description provided for @wd_last_time.
  ///
  /// In pt, this message translates to:
  /// **'ÚLTIMA VEZ'**
  String get wd_last_time;

  /// No description provided for @wd_muscle_map.
  ///
  /// In pt, this message translates to:
  /// **'MUSCLE MAP'**
  String get wd_muscle_map;

  /// No description provided for @wd_minutes.
  ///
  /// In pt, this message translates to:
  /// **'{n} min'**
  String wd_minutes(int n);

  /// No description provided for @wd_ex_count.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{0 exercícios} one{1 exercício} other{{n} exercícios}}'**
  String wd_ex_count(int n);

  /// No description provided for @wd_sets_count.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{0 séries} one{1 série} other{{n} séries}}'**
  String wd_sets_count(int n);

  /// No description provided for @wd_reps.
  ///
  /// In pt, this message translates to:
  /// **'{range} reps'**
  String wd_reps(String range);

  /// No description provided for @wd_start.
  ///
  /// In pt, this message translates to:
  /// **'INICIAR TREINO'**
  String get wd_start;

  /// No description provided for @wd_preview_note.
  ///
  /// In pt, this message translates to:
  /// **'Visualização prévia · edição pelo menu'**
  String get wd_preview_note;

  /// No description provided for @wd_edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar treino'**
  String get wd_edit;

  /// No description provided for @wd_duplicate.
  ///
  /// In pt, this message translates to:
  /// **'Duplicar treino'**
  String get wd_duplicate;

  /// No description provided for @wd_delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir treino'**
  String get wd_delete;

  /// No description provided for @wd_delete_title.
  ///
  /// In pt, this message translates to:
  /// **'Excluir treino?'**
  String get wd_delete_title;

  /// No description provided for @wd_delete_body.
  ///
  /// In pt, this message translates to:
  /// **'O treino {name} será removido dos seus treinos. Essa ação não pode ser desfeita.'**
  String wd_delete_body(String name);

  /// No description provided for @wd_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o treino.'**
  String get wd_error;

  /// No description provided for @wd_retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get wd_retry;

  /// No description provided for @wd_empty.
  ///
  /// In pt, this message translates to:
  /// **'Este treino ainda não tem exercícios.'**
  String get wd_empty;

  /// No description provided for @wd_options.
  ///
  /// In pt, this message translates to:
  /// **'Opções do treino'**
  String get wd_options;

  /// No description provided for @ex_title.
  ///
  /// In pt, this message translates to:
  /// **'EXERCÍCIO'**
  String get ex_title;

  /// No description provided for @ex_equipment.
  ///
  /// In pt, this message translates to:
  /// **'EQUIPAMENTO'**
  String get ex_equipment;

  /// No description provided for @ex_sets.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIES'**
  String get ex_sets;

  /// No description provided for @ex_how.
  ///
  /// In pt, this message translates to:
  /// **'COMO EXECUTAR'**
  String get ex_how;

  /// No description provided for @ex_tip.
  ///
  /// In pt, this message translates to:
  /// **'DICA DE EXECUÇÃO'**
  String get ex_tip;

  /// No description provided for @ex_back.
  ///
  /// In pt, this message translates to:
  /// **'VOLTAR AO TREINO'**
  String get ex_back;

  /// No description provided for @wd_copy_name.
  ///
  /// In pt, this message translates to:
  /// **'{name} (cópia)'**
  String wd_copy_name(String name);

  /// No description provided for @wd_duplicated.
  ///
  /// In pt, this message translates to:
  /// **'Treino duplicado'**
  String get wd_duplicated;

  /// No description provided for @wd_duplicate_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível duplicar o treino.'**
  String get wd_duplicate_error;

  /// No description provided for @ms_title.
  ///
  /// In pt, this message translates to:
  /// **'MINHA SEMANA'**
  String get ms_title;

  /// No description provided for @ms_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'TOQUE OU ARRASTE PARA AJUSTAR'**
  String get ms_subtitle;

  /// No description provided for @ms_workouts_planned.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{0 treinos programados} one{1 treino programado} other{{n} treinos programados}}'**
  String ms_workouts_planned(int n);

  /// No description provided for @ms_rest_days.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{0 dias de descanso} one{1 dia de descanso} other{{n} dias de descanso}}'**
  String ms_rest_days(int n);

  /// No description provided for @ms_instruction.
  ///
  /// In pt, this message translates to:
  /// **'ARRASTE OU TOQUE EM UM TREINO PARA REORGANIZAR'**
  String get ms_instruction;

  /// No description provided for @ms_read_only.
  ///
  /// In pt, this message translates to:
  /// **'SEMANA PASSADA · SOMENTE LEITURA'**
  String get ms_read_only;

  /// No description provided for @ms_club_hint.
  ///
  /// In pt, this message translates to:
  /// **'AJUSTES SÓ DESTA SEMANA SÃO DO BLDR CLUB'**
  String get ms_club_hint;

  /// No description provided for @ms_state_today.
  ///
  /// In pt, this message translates to:
  /// **'HOJE'**
  String get ms_state_today;

  /// No description provided for @ms_state_planned.
  ///
  /// In pt, this message translates to:
  /// **'PLANEJADO'**
  String get ms_state_planned;

  /// No description provided for @ms_state_free.
  ///
  /// In pt, this message translates to:
  /// **'LIVRE'**
  String get ms_state_free;

  /// No description provided for @ms_state_done.
  ///
  /// In pt, this message translates to:
  /// **'CONCLUÍDO'**
  String get ms_state_done;

  /// No description provided for @ms_state_missed.
  ///
  /// In pt, this message translates to:
  /// **'NÃO FEITO'**
  String get ms_state_missed;

  /// No description provided for @ms_state_in_progress.
  ///
  /// In pt, this message translates to:
  /// **'EM ANDAMENTO'**
  String get ms_state_in_progress;

  /// No description provided for @ms_rest.
  ///
  /// In pt, this message translates to:
  /// **'DESCANSO'**
  String get ms_rest;

  /// No description provided for @ms_free_day.
  ///
  /// In pt, this message translates to:
  /// **'Dia livre'**
  String get ms_free_day;

  /// No description provided for @ms_add_workout.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar treino'**
  String get ms_add_workout;

  /// No description provided for @ms_management.
  ///
  /// In pt, this message translates to:
  /// **'GERENCIAMENTO'**
  String get ms_management;

  /// No description provided for @ms_edit_plan.
  ///
  /// In pt, this message translates to:
  /// **'EDITAR PLANO'**
  String get ms_edit_plan;

  /// No description provided for @ms_register_extra.
  ///
  /// In pt, this message translates to:
  /// **'REGISTRAR EXTRA'**
  String get ms_register_extra;

  /// No description provided for @ms_footer.
  ///
  /// In pt, this message translates to:
  /// **'Toque para gerenciar · segure a alça para arrastar'**
  String get ms_footer;

  /// No description provided for @ms_workout_fallback.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get ms_workout_fallback;

  /// No description provided for @ms_actions_title.
  ///
  /// In pt, this message translates to:
  /// **'Ações do dia'**
  String get ms_actions_title;

  /// No description provided for @ms_swap.
  ///
  /// In pt, this message translates to:
  /// **'Trocar treino'**
  String get ms_swap;

  /// No description provided for @ms_swap_sub.
  ///
  /// In pt, this message translates to:
  /// **'Escolher outro treino do plano'**
  String get ms_swap_sub;

  /// No description provided for @ms_move.
  ///
  /// In pt, this message translates to:
  /// **'Mover para outro dia'**
  String get ms_move;

  /// No description provided for @ms_move_sub.
  ///
  /// In pt, this message translates to:
  /// **'Reprogramar este treino'**
  String get ms_move_sub;

  /// No description provided for @ms_rest_action.
  ///
  /// In pt, this message translates to:
  /// **'Transformar em descanso'**
  String get ms_rest_action;

  /// No description provided for @ms_rest_action_sub.
  ///
  /// In pt, this message translates to:
  /// **'Retirar deste dia sem excluir o treino'**
  String get ms_rest_action_sub;

  /// No description provided for @ms_start.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar treino'**
  String get ms_start;

  /// No description provided for @ms_start_sub.
  ///
  /// In pt, this message translates to:
  /// **'Começar este treino agora'**
  String get ms_start_sub;

  /// No description provided for @ms_swap_hint.
  ///
  /// In pt, this message translates to:
  /// **'escolha um treino do plano'**
  String get ms_swap_hint;

  /// No description provided for @ms_confirm_swap.
  ///
  /// In pt, this message translates to:
  /// **'CONFIRMAR TROCA'**
  String get ms_confirm_swap;

  /// No description provided for @ms_add_title.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar treino'**
  String get ms_add_title;

  /// No description provided for @ms_confirm_add.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR TREINO'**
  String get ms_confirm_add;

  /// No description provided for @ms_move_title.
  ///
  /// In pt, this message translates to:
  /// **'Mover treino'**
  String get ms_move_title;

  /// No description provided for @ms_move_hint.
  ///
  /// In pt, this message translates to:
  /// **'selecione o dia de destino'**
  String get ms_move_hint;

  /// No description provided for @ms_dest_busy.
  ///
  /// In pt, this message translates to:
  /// **'{name} · ocupado'**
  String ms_dest_busy(String name);

  /// No description provided for @ms_dest_free.
  ///
  /// In pt, this message translates to:
  /// **'Descanso · livre'**
  String get ms_dest_free;

  /// No description provided for @ms_dest_note.
  ///
  /// In pt, this message translates to:
  /// **'Dia ocupado: os treinos trocarão de posição.'**
  String get ms_dest_note;

  /// No description provided for @ms_scope_title.
  ///
  /// In pt, this message translates to:
  /// **'APLICAR EM'**
  String get ms_scope_title;

  /// No description provided for @ms_scope_week.
  ///
  /// In pt, this message translates to:
  /// **'Só nesta semana'**
  String get ms_scope_week;

  /// No description provided for @ms_scope_all.
  ///
  /// In pt, this message translates to:
  /// **'Todas as semanas'**
  String get ms_scope_all;

  /// No description provided for @ms_no_templates.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não tem treinos. Crie um em Treinos.'**
  String get ms_no_templates;

  /// No description provided for @ms_club_section.
  ///
  /// In pt, this message translates to:
  /// **'BLDR CLUB'**
  String get ms_club_section;

  /// No description provided for @ms_saved_title.
  ///
  /// In pt, this message translates to:
  /// **'Semana atualizada'**
  String get ms_saved_title;

  /// No description provided for @ms_saved_moved.
  ///
  /// In pt, this message translates to:
  /// **'{name} movido para {day}'**
  String ms_saved_moved(String name, String day);

  /// No description provided for @ms_saved_swapped.
  ///
  /// In pt, this message translates to:
  /// **'{a} e {b} trocaram de dia'**
  String ms_saved_swapped(String a, String b);

  /// No description provided for @ms_saved_rest.
  ///
  /// In pt, this message translates to:
  /// **'{day} virou descanso'**
  String ms_saved_rest(String day);

  /// No description provided for @ms_saved_set.
  ///
  /// In pt, this message translates to:
  /// **'{name} em {day}'**
  String ms_saved_set(String name, String day);

  /// No description provided for @ms_undo.
  ///
  /// In pt, this message translates to:
  /// **'DESFAZER'**
  String get ms_undo;

  /// No description provided for @ms_save_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar. Sua semana voltou ao estado anterior.'**
  String get ms_save_error;

  /// No description provided for @ms_undo_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível desfazer.'**
  String get ms_undo_error;

  /// No description provided for @ms_soon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get ms_soon;

  /// No description provided for @ms_split_label.
  ///
  /// In pt, this message translates to:
  /// **'DIVISÃO DE TREINOS'**
  String get ms_split_label;

  /// No description provided for @ms_days_label.
  ///
  /// In pt, this message translates to:
  /// **'DIAS DA SEMANA'**
  String get ms_days_label;

  /// No description provided for @ms_days_summary.
  ///
  /// In pt, this message translates to:
  /// **'{t} treinos · {r} descansos'**
  String ms_days_summary(int t, int r);

  /// No description provided for @ms_prev_week.
  ///
  /// In pt, this message translates to:
  /// **'Semana anterior'**
  String get ms_prev_week;

  /// No description provided for @ms_next_week.
  ///
  /// In pt, this message translates to:
  /// **'Próxima semana'**
  String get ms_next_week;

  /// No description provided for @ms_weekdays_short.
  ///
  /// In pt, this message translates to:
  /// **'SEG,TER,QUA,QUI,SEX,SÁB,DOM'**
  String get ms_weekdays_short;

  /// No description provided for @ms_weekdays_long.
  ///
  /// In pt, this message translates to:
  /// **'segunda-feira,terça-feira,quarta-feira,quinta-feira,sexta-feira,sábado,domingo'**
  String get ms_weekdays_long;

  /// No description provided for @ms_weekdays_letter.
  ///
  /// In pt, this message translates to:
  /// **'S,T,Q,Q,S,S,D'**
  String get ms_weekdays_letter;

  /// No description provided for @ms_months.
  ///
  /// In pt, this message translates to:
  /// **'JANEIRO,FEVEREIRO,MARÇO,ABRIL,MAIO,JUNHO,JULHO,AGOSTO,SETEMBRO,OUTUBRO,NOVEMBRO,DEZEMBRO'**
  String get ms_months;

  /// No description provided for @ms_months_short.
  ///
  /// In pt, this message translates to:
  /// **'JAN,FEV,MAR,ABR,MAI,JUN,JUL,AGO,SET,OUT,NOV,DEZ'**
  String get ms_months_short;

  /// No description provided for @comm_shortcut_search.
  ///
  /// In pt, this message translates to:
  /// **'Buscar na comunidade'**
  String get comm_shortcut_search;

  /// No description provided for @comm_shortcut_private.
  ///
  /// In pt, this message translates to:
  /// **'Posts privados'**
  String get comm_shortcut_private;

  /// No description provided for @comm_shortcut_challenges.
  ///
  /// In pt, this message translates to:
  /// **'Desafios'**
  String get comm_shortcut_challenges;

  /// No description provided for @comm_shortcut_ranking.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get comm_shortcut_ranking;

  /// No description provided for @comm_shortcut_notifications.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get comm_shortcut_notifications;

  /// No description provided for @comm_create_post.
  ///
  /// In pt, this message translates to:
  /// **'Criar publicação'**
  String get comm_create_post;

  /// No description provided for @comm_tab_explore.
  ///
  /// In pt, this message translates to:
  /// **'Explorar'**
  String get comm_tab_explore;

  /// No description provided for @comm_tab_following.
  ///
  /// In pt, this message translates to:
  /// **'Seguindo'**
  String get comm_tab_following;

  /// No description provided for @comm_tab_squads.
  ///
  /// In pt, this message translates to:
  /// **'Squads'**
  String get comm_tab_squads;

  /// No description provided for @comm_new_posts.
  ///
  /// In pt, this message translates to:
  /// **'Novas publicações'**
  String get comm_new_posts;

  /// No description provided for @comm_follow.
  ///
  /// In pt, this message translates to:
  /// **'SEGUIR'**
  String get comm_follow;

  /// No description provided for @comm_following_btn.
  ///
  /// In pt, this message translates to:
  /// **'SEGUINDO'**
  String get comm_following_btn;

  /// No description provided for @comm_time_now.
  ///
  /// In pt, this message translates to:
  /// **'agora'**
  String get comm_time_now;

  /// No description provided for @comm_time_min.
  ///
  /// In pt, this message translates to:
  /// **'{n} min'**
  String comm_time_min(int n);

  /// No description provided for @comm_time_hour.
  ///
  /// In pt, this message translates to:
  /// **'{n} h'**
  String comm_time_hour(int n);

  /// No description provided for @comm_time_day.
  ///
  /// In pt, this message translates to:
  /// **'{n} d'**
  String comm_time_day(int n);

  /// No description provided for @comm_type_workout.
  ///
  /// In pt, this message translates to:
  /// **'TREINO CONCLUÍDO'**
  String get comm_type_workout;

  /// No description provided for @comm_type_pr.
  ///
  /// In pt, this message translates to:
  /// **'NOVO PR'**
  String get comm_type_pr;

  /// No description provided for @comm_type_streak.
  ///
  /// In pt, this message translates to:
  /// **'SEQUÊNCIA'**
  String get comm_type_streak;

  /// No description provided for @comm_type_activity.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADE'**
  String get comm_type_activity;

  /// No description provided for @comm_type_imported.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADE IMPORTADA'**
  String get comm_type_imported;

  /// No description provided for @comm_metric_volume.
  ///
  /// In pt, this message translates to:
  /// **'{value} kg volume'**
  String comm_metric_volume(String value);

  /// No description provided for @comm_metric_sets.
  ///
  /// In pt, this message translates to:
  /// **'{n} séries'**
  String comm_metric_sets(int n);

  /// No description provided for @comm_metric_prs.
  ///
  /// In pt, this message translates to:
  /// **'{n} PRs'**
  String comm_metric_prs(int n);

  /// No description provided for @comm_view_workout.
  ///
  /// In pt, this message translates to:
  /// **'Ver treino'**
  String get comm_view_workout;

  /// No description provided for @comm_label_distance.
  ///
  /// In pt, this message translates to:
  /// **'DISTÂNCIA'**
  String get comm_label_distance;

  /// No description provided for @comm_label_duration.
  ///
  /// In pt, this message translates to:
  /// **'DURAÇÃO'**
  String get comm_label_duration;

  /// No description provided for @comm_label_hr.
  ///
  /// In pt, this message translates to:
  /// **'FC MÉDIA'**
  String get comm_label_hr;

  /// No description provided for @comm_label_strain.
  ///
  /// In pt, this message translates to:
  /// **'STRAIN'**
  String get comm_label_strain;

  /// No description provided for @comm_label_load.
  ///
  /// In pt, this message translates to:
  /// **'CARGA'**
  String get comm_label_load;

  /// No description provided for @comm_label_reps.
  ///
  /// In pt, this message translates to:
  /// **'REPS'**
  String get comm_label_reps;

  /// No description provided for @comm_label_e1rm.
  ///
  /// In pt, this message translates to:
  /// **'1RM ESTIMADO'**
  String get comm_label_e1rm;

  /// No description provided for @comm_streak_title.
  ///
  /// In pt, this message translates to:
  /// **'{n} dias seguidos'**
  String comm_streak_title(int n);

  /// No description provided for @comm_activity_default.
  ///
  /// In pt, this message translates to:
  /// **'Atividade'**
  String get comm_activity_default;

  /// No description provided for @comm_empty_title.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma publicação ainda'**
  String get comm_empty_title;

  /// No description provided for @comm_empty_body.
  ///
  /// In pt, this message translates to:
  /// **'Seja o primeiro a compartilhar!'**
  String get comm_empty_body;

  /// No description provided for @comm_error_title.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar o feed'**
  String get comm_error_title;

  /// No description provided for @comm_retry.
  ///
  /// In pt, this message translates to:
  /// **'TENTAR NOVAMENTE'**
  String get comm_retry;

  /// No description provided for @comm_following_empty_title.
  ///
  /// In pt, this message translates to:
  /// **'Siga atletas'**
  String get comm_following_empty_title;

  /// No description provided for @comm_following_empty_body.
  ///
  /// In pt, this message translates to:
  /// **'Veja aqui as publicações de quem você segue.'**
  String get comm_following_empty_body;

  /// No description provided for @comm_following_empty_cta.
  ///
  /// In pt, this message translates to:
  /// **'BUSCAR ATLETAS'**
  String get comm_following_empty_cta;

  /// No description provided for @comm_my_squad.
  ///
  /// In pt, this message translates to:
  /// **'MEU SQUAD'**
  String get comm_my_squad;

  /// No description provided for @comm_my_squads.
  ///
  /// In pt, this message translates to:
  /// **'MEUS SQUADS'**
  String get comm_my_squads;

  /// No description provided for @comm_squad_meta.
  ///
  /// In pt, this message translates to:
  /// **'Modo {mode} · {members} membros'**
  String comm_squad_meta(String mode, int members);

  /// No description provided for @comm_squad_week.
  ///
  /// In pt, this message translates to:
  /// **'Semana {week}'**
  String comm_squad_week(int week);

  /// No description provided for @comm_mode_alpha.
  ///
  /// In pt, this message translates to:
  /// **'Alfa'**
  String get comm_mode_alpha;

  /// No description provided for @comm_mode_survivor.
  ///
  /// In pt, this message translates to:
  /// **'Survivor'**
  String get comm_mode_survivor;

  /// No description provided for @comm_mode_roadrunner.
  ///
  /// In pt, this message translates to:
  /// **'Roadrunner'**
  String get comm_mode_roadrunner;

  /// No description provided for @comm_mode_hustle.
  ///
  /// In pt, this message translates to:
  /// **'Hustle'**
  String get comm_mode_hustle;

  /// No description provided for @comm_squad_trained_today.
  ///
  /// In pt, this message translates to:
  /// **'TREINARAM HOJE'**
  String get comm_squad_trained_today;

  /// No description provided for @comm_squad_ranking.
  ///
  /// In pt, this message translates to:
  /// **'RANKING'**
  String get comm_squad_ranking;

  /// No description provided for @comm_activity_section.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADE RECENTE'**
  String get comm_activity_section;

  /// No description provided for @comm_activity_checkin.
  ///
  /// In pt, this message translates to:
  /// **'Fez check-in no squad.'**
  String get comm_activity_checkin;

  /// No description provided for @comm_squad_create_join.
  ///
  /// In pt, this message translates to:
  /// **'+  CRIAR OU ENTRAR EM UM SQUAD'**
  String get comm_squad_create_join;

  /// No description provided for @comm_squad_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR OU ENTRAR'**
  String get comm_squad_sheet_title;

  /// No description provided for @comm_squad_code.
  ///
  /// In pt, this message translates to:
  /// **'Tenho um código de convite'**
  String get comm_squad_code;

  /// No description provided for @comm_squad_code_sub.
  ///
  /// In pt, this message translates to:
  /// **'Entre em um Squad privado.'**
  String get comm_squad_code_sub;

  /// No description provided for @comm_squad_new.
  ///
  /// In pt, this message translates to:
  /// **'Criar novo Squad'**
  String get comm_squad_new;

  /// No description provided for @comm_squad_new_sub.
  ///
  /// In pt, this message translates to:
  /// **'Defina as regras e convide seus amigos.'**
  String get comm_squad_new_sub;

  /// No description provided for @comm_squad_empty_title.
  ///
  /// In pt, this message translates to:
  /// **'Você não está em nenhum squad'**
  String get comm_squad_empty_title;

  /// No description provided for @comm_squad_empty_body.
  ///
  /// In pt, this message translates to:
  /// **'Crie ou entre em um squad para competir com amigos.'**
  String get comm_squad_empty_body;

  /// No description provided for @comm_actions_title.
  ///
  /// In pt, this message translates to:
  /// **'Ações da publicação'**
  String get comm_actions_title;

  /// No description provided for @comm_action_delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir publicação'**
  String get comm_action_delete;

  /// No description provided for @comm_action_delete_sub.
  ///
  /// In pt, this message translates to:
  /// **'Remove a publicação, os comentários e as reações'**
  String get comm_action_delete_sub;

  /// No description provided for @comm_action_block.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear perfil'**
  String get comm_action_block;

  /// No description provided for @comm_action_block_sub.
  ///
  /// In pt, this message translates to:
  /// **'Vocês deixam de ver as publicações um do outro'**
  String get comm_action_block_sub;

  /// No description provided for @comm_action_report.
  ///
  /// In pt, this message translates to:
  /// **'Denunciar'**
  String get comm_action_report;

  /// No description provided for @comm_action_report_sub.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo impróprio ou que viola as regras'**
  String get comm_action_report_sub;

  /// No description provided for @comm_delete_title.
  ///
  /// In pt, this message translates to:
  /// **'Excluir publicação?'**
  String get comm_delete_title;

  /// No description provided for @comm_delete_msg.
  ///
  /// In pt, this message translates to:
  /// **'A publicação, seus comentários e suas reações serão removidos.'**
  String get comm_delete_msg;

  /// No description provided for @comm_delete_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get comm_delete_confirm;

  /// No description provided for @comm_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get comm_cancel;

  /// No description provided for @comm_block_title.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear {name}?'**
  String comm_block_title(String name);

  /// No description provided for @comm_block_msg.
  ///
  /// In pt, this message translates to:
  /// **'Vocês deixarão de ver as publicações um do outro na comunidade.'**
  String get comm_block_msg;

  /// No description provided for @comm_block_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear'**
  String get comm_block_confirm;

  /// No description provided for @comm_report_title.
  ///
  /// In pt, this message translates to:
  /// **'Denunciar publicação'**
  String get comm_report_title;

  /// No description provided for @comm_report_spam.
  ///
  /// In pt, this message translates to:
  /// **'Spam'**
  String get comm_report_spam;

  /// No description provided for @comm_report_spam_sub.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo repetitivo ou propaganda'**
  String get comm_report_spam_sub;

  /// No description provided for @comm_report_harassment.
  ///
  /// In pt, this message translates to:
  /// **'Assédio'**
  String get comm_report_harassment;

  /// No description provided for @comm_report_harassment_sub.
  ///
  /// In pt, this message translates to:
  /// **'Ofensas ou ataques a alguém'**
  String get comm_report_harassment_sub;

  /// No description provided for @comm_report_inappropriate.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo impróprio'**
  String get comm_report_inappropriate;

  /// No description provided for @comm_report_inappropriate_sub.
  ///
  /// In pt, this message translates to:
  /// **'Nudez, violência ou conteúdo sensível'**
  String get comm_report_inappropriate_sub;

  /// No description provided for @comm_report_false.
  ///
  /// In pt, this message translates to:
  /// **'Informação falsa'**
  String get comm_report_false;

  /// No description provided for @comm_report_false_sub.
  ///
  /// In pt, this message translates to:
  /// **'Dados ou resultados enganosos'**
  String get comm_report_false_sub;

  /// No description provided for @comm_report_other.
  ///
  /// In pt, this message translates to:
  /// **'Outro motivo'**
  String get comm_report_other;

  /// No description provided for @comm_report_other_sub.
  ///
  /// In pt, this message translates to:
  /// **'Algo que não está na lista'**
  String get comm_report_other_sub;

  /// No description provided for @comm_deleted.
  ///
  /// In pt, this message translates to:
  /// **'Publicação excluída.'**
  String get comm_deleted;

  /// No description provided for @comm_blocked.
  ///
  /// In pt, this message translates to:
  /// **'Perfil bloqueado.'**
  String get comm_blocked;

  /// No description provided for @comm_reported.
  ///
  /// In pt, this message translates to:
  /// **'Denúncia enviada para análise.'**
  String get comm_reported;

  /// No description provided for @comm_react_title.
  ///
  /// In pt, this message translates to:
  /// **'Reagir'**
  String get comm_react_title;

  /// No description provided for @comm_react_label.
  ///
  /// In pt, this message translates to:
  /// **'Reagir à publicação'**
  String get comm_react_label;

  /// No description provided for @comm_comments_label.
  ///
  /// In pt, this message translates to:
  /// **'Comentários'**
  String get comm_comments_label;

  /// No description provided for @comm_share_label.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get comm_share_label;

  /// No description provided for @comm_more_label.
  ///
  /// In pt, this message translates to:
  /// **'Mais ações'**
  String get comm_more_label;

  /// No description provided for @comm_share_text.
  ///
  /// In pt, this message translates to:
  /// **'{name} no BLDR: {detail}'**
  String comm_share_text(String name, String detail);

  /// No description provided for @comm_share_text_simple.
  ///
  /// In pt, this message translates to:
  /// **'Confira a publicação de {name} no BLDR.'**
  String comm_share_text_simple(String name);

  /// No description provided for @comm_view_activity.
  ///
  /// In pt, this message translates to:
  /// **'Ver atividade'**
  String get comm_view_activity;

  /// No description provided for @comm_view_evolution.
  ///
  /// In pt, this message translates to:
  /// **'Ver evolução'**
  String get comm_view_evolution;

  /// No description provided for @comm_action_edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar publicação'**
  String get comm_action_edit;

  /// No description provided for @comm_action_edit_sub.
  ///
  /// In pt, this message translates to:
  /// **'Altere o texto desta publicação'**
  String get comm_action_edit_sub;

  /// No description provided for @comm_edit_hint.
  ///
  /// In pt, this message translates to:
  /// **'Escreva sua legenda'**
  String get comm_edit_hint;

  /// No description provided for @comm_edit_save.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR'**
  String get comm_edit_save;

  /// No description provided for @comm_edited.
  ///
  /// In pt, this message translates to:
  /// **'Publicação atualizada.'**
  String get comm_edited;

  /// No description provided for @comm_workout_by.
  ///
  /// In pt, this message translates to:
  /// **'Treino de {handle}'**
  String comm_workout_by(String handle);

  /// No description provided for @comm_label_volume.
  ///
  /// In pt, this message translates to:
  /// **'VOLUME'**
  String get comm_label_volume;

  /// No description provided for @comm_label_sets.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIES'**
  String get comm_label_sets;

  /// No description provided for @comm_section_exercises.
  ///
  /// In pt, this message translates to:
  /// **'EXERCÍCIOS'**
  String get comm_section_exercises;

  /// No description provided for @comm_exercises_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum exercício encontrado.'**
  String get comm_exercises_empty;

  /// No description provided for @comm_copy_note.
  ///
  /// In pt, this message translates to:
  /// **'Uma cópia editável será adicionada à seção Meus Treinos.'**
  String get comm_copy_note;

  /// No description provided for @comm_copy_cta.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR AOS MEUS TREINOS'**
  String get comm_copy_cta;

  /// No description provided for @comm_copying.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONANDO…'**
  String get comm_copying;

  /// No description provided for @comm_copy_done.
  ///
  /// In pt, this message translates to:
  /// **'Treino adicionado aos Meus Treinos.'**
  String get comm_copy_done;

  /// No description provided for @comm_copy_limit.
  ///
  /// In pt, this message translates to:
  /// **'Você atingiu o limite de 3 cópias este mês. Faça upgrade para o Club.'**
  String get comm_copy_limit;

  /// No description provided for @comm_set_line.
  ///
  /// In pt, this message translates to:
  /// **'Série {n}'**
  String comm_set_line(int n);

  /// No description provided for @comm_imported_by.
  ///
  /// In pt, this message translates to:
  /// **'Importada por {handle}'**
  String comm_imported_by(String handle);

  /// No description provided for @comm_label_pace.
  ///
  /// In pt, this message translates to:
  /// **'RITMO MÉDIO'**
  String get comm_label_pace;

  /// No description provided for @comm_label_calories.
  ///
  /// In pt, this message translates to:
  /// **'CALORIAS'**
  String get comm_label_calories;

  /// No description provided for @comm_label_hr_max.
  ///
  /// In pt, this message translates to:
  /// **'FC MÁXIMA'**
  String get comm_label_hr_max;

  /// No description provided for @comm_section_details.
  ///
  /// In pt, this message translates to:
  /// **'DETALHES'**
  String get comm_section_details;

  /// No description provided for @comm_detail_source.
  ///
  /// In pt, this message translates to:
  /// **'Fonte'**
  String get comm_detail_source;

  /// No description provided for @comm_detail_start.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get comm_detail_start;

  /// No description provided for @comm_activity_note.
  ///
  /// In pt, this message translates to:
  /// **'Dados compartilhados pelo usuário a partir da atividade importada.'**
  String get comm_activity_note;

  /// No description provided for @comm_pr_by.
  ///
  /// In pt, this message translates to:
  /// **'Novo PR de {handle}'**
  String comm_pr_by(String handle);

  /// No description provided for @comm_pr_delta.
  ///
  /// In pt, this message translates to:
  /// **'{value} kg vs. PR anterior'**
  String comm_pr_delta(String value);

  /// No description provided for @comm_label_prev_pr.
  ///
  /// In pt, this message translates to:
  /// **'PR ANTERIOR'**
  String get comm_label_prev_pr;

  /// No description provided for @comm_label_evolution.
  ///
  /// In pt, this message translates to:
  /// **'EVOLUÇÃO'**
  String get comm_label_evolution;

  /// No description provided for @comm_section_recent.
  ///
  /// In pt, this message translates to:
  /// **'EVOLUÇÃO RECENTE'**
  String get comm_section_recent;

  /// No description provided for @comm_today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get comm_today;

  /// No description provided for @comm_pr_note.
  ///
  /// In pt, this message translates to:
  /// **'PR registrado no histórico de performance do atleta.'**
  String get comm_pr_note;

  /// No description provided for @comm_pr_private.
  ///
  /// In pt, this message translates to:
  /// **'O histórico deste atleta não está disponível.'**
  String get comm_pr_private;

  /// No description provided for @comm_compose_prompt.
  ///
  /// In pt, this message translates to:
  /// **'O que você quer compartilhar?'**
  String get comm_compose_prompt;

  /// No description provided for @comm_compose_workout.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get comm_compose_workout;

  /// No description provided for @comm_compose_wearable.
  ///
  /// In pt, this message translates to:
  /// **'Wearable'**
  String get comm_compose_wearable;

  /// No description provided for @comm_compose_photo.
  ///
  /// In pt, this message translates to:
  /// **'Foto'**
  String get comm_compose_photo;

  /// No description provided for @comm_visibility.
  ///
  /// In pt, this message translates to:
  /// **'Visibilidade'**
  String get comm_visibility;

  /// No description provided for @comm_vis_public.
  ///
  /// In pt, this message translates to:
  /// **'Comunidade'**
  String get comm_vis_public;

  /// No description provided for @comm_vis_public_sub.
  ///
  /// In pt, this message translates to:
  /// **'Qualquer pessoa pode ver'**
  String get comm_vis_public_sub;

  /// No description provided for @comm_vis_squad.
  ///
  /// In pt, this message translates to:
  /// **'Um squad'**
  String get comm_vis_squad;

  /// No description provided for @comm_vis_squad_sub.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um squad do qual você participa'**
  String get comm_vis_squad_sub;

  /// No description provided for @comm_vis_private.
  ///
  /// In pt, this message translates to:
  /// **'Só eu'**
  String get comm_vis_private;

  /// No description provided for @comm_vis_private_sub.
  ///
  /// In pt, this message translates to:
  /// **'Visível apenas para você'**
  String get comm_vis_private_sub;

  /// No description provided for @comm_vis_no_squad.
  ///
  /// In pt, this message translates to:
  /// **'Você não participa de nenhum squad.'**
  String get comm_vis_no_squad;

  /// No description provided for @comm_pick_squad.
  ///
  /// In pt, this message translates to:
  /// **'Escolher squad'**
  String get comm_pick_squad;

  /// No description provided for @comm_publish.
  ///
  /// In pt, this message translates to:
  /// **'PUBLICAR'**
  String get comm_publish;

  /// No description provided for @comm_change.
  ///
  /// In pt, this message translates to:
  /// **'ALTERAR'**
  String get comm_change;

  /// No description provided for @comm_workout_selected.
  ///
  /// In pt, this message translates to:
  /// **'TREINO SELECIONADO'**
  String get comm_workout_selected;

  /// No description provided for @comm_wearable_selected.
  ///
  /// In pt, this message translates to:
  /// **'{source} · SELECIONADO'**
  String comm_wearable_selected(String source);

  /// No description provided for @comm_workout_fallback.
  ///
  /// In pt, this message translates to:
  /// **'Treino concluído'**
  String get comm_workout_fallback;

  /// No description provided for @comm_include_prs.
  ///
  /// In pt, this message translates to:
  /// **'Incluir PRs na publicação'**
  String get comm_include_prs;

  /// No description provided for @comm_add_photo.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto'**
  String get comm_add_photo;

  /// No description provided for @comm_optional.
  ///
  /// In pt, this message translates to:
  /// **'Opcional'**
  String get comm_optional;

  /// No description provided for @comm_photo_attached.
  ///
  /// In pt, this message translates to:
  /// **'FOTO ANEXADA'**
  String get comm_photo_attached;

  /// No description provided for @comm_photo_one.
  ///
  /// In pt, this message translates to:
  /// **'1 foto'**
  String get comm_photo_one;

  /// No description provided for @comm_photo_swap.
  ///
  /// In pt, this message translates to:
  /// **'TROCAR'**
  String get comm_photo_swap;

  /// No description provided for @comm_photo_remove.
  ///
  /// In pt, this message translates to:
  /// **'REMOVER'**
  String get comm_photo_remove;

  /// No description provided for @comm_photo_gallery.
  ///
  /// In pt, this message translates to:
  /// **'Galeria'**
  String get comm_photo_gallery;

  /// No description provided for @comm_photo_camera.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get comm_photo_camera;

  /// No description provided for @comm_pick_workout.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar treino'**
  String get comm_pick_workout;

  /// No description provided for @comm_pick_workout_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum treino recente.'**
  String get comm_pick_workout_empty;

  /// No description provided for @comm_pick_wearable.
  ///
  /// In pt, this message translates to:
  /// **'Escolher origem'**
  String get comm_pick_wearable;

  /// No description provided for @comm_wearable_recent.
  ///
  /// In pt, this message translates to:
  /// **'Ver 10 registros recentes'**
  String get comm_wearable_recent;

  /// No description provided for @comm_wearable_soon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get comm_wearable_soon;

  /// No description provided for @comm_wearable_note.
  ///
  /// In pt, this message translates to:
  /// **'Ao selecionar uma origem, você vê os 10 treinos e atividades mais recentes registrados nela.'**
  String get comm_wearable_note;

  /// No description provided for @comm_records_title.
  ///
  /// In pt, this message translates to:
  /// **'Registros recentes'**
  String get comm_records_title;

  /// No description provided for @comm_records_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma atividade recente.'**
  String get comm_records_empty;

  /// No description provided for @comm_publish_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível publicar. Tente novamente.'**
  String get comm_publish_error;

  /// No description provided for @comm_post_title.
  ///
  /// In pt, this message translates to:
  /// **'Publicação'**
  String get comm_post_title;

  /// No description provided for @comm_section_comments.
  ///
  /// In pt, this message translates to:
  /// **'COMENTÁRIOS'**
  String get comm_section_comments;

  /// No description provided for @comm_comment_hint.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar comentário...'**
  String get comm_comment_hint;

  /// No description provided for @comm_comment_reply.
  ///
  /// In pt, this message translates to:
  /// **'Responder'**
  String get comm_comment_reply;

  /// No description provided for @comm_comment_send.
  ///
  /// In pt, this message translates to:
  /// **'Enviar comentário'**
  String get comm_comment_send;

  /// No description provided for @comm_comment_edited.
  ///
  /// In pt, this message translates to:
  /// **'editado'**
  String get comm_comment_edited;

  /// No description provided for @comm_comment_empty.
  ///
  /// In pt, this message translates to:
  /// **'Seja o primeiro a comentar.'**
  String get comm_comment_empty;

  /// No description provided for @comm_comment_edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar comentário'**
  String get comm_comment_edit;

  /// No description provided for @comm_comment_edit_sub.
  ///
  /// In pt, this message translates to:
  /// **'Altere o texto do seu comentário'**
  String get comm_comment_edit_sub;

  /// No description provided for @comm_comment_delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir comentário'**
  String get comm_comment_delete;

  /// No description provided for @comm_comment_delete_sub.
  ///
  /// In pt, this message translates to:
  /// **'Remove este comentário da publicação'**
  String get comm_comment_delete_sub;

  /// No description provided for @comm_comment_delete_msg.
  ///
  /// In pt, this message translates to:
  /// **'Este comentário será removido da publicação.'**
  String get comm_comment_delete_msg;

  /// No description provided for @comm_comment_actions.
  ///
  /// In pt, this message translates to:
  /// **'Ações do comentário'**
  String get comm_comment_actions;

  /// No description provided for @comm_reply_to.
  ///
  /// In pt, this message translates to:
  /// **'Respondendo a {handle}'**
  String comm_reply_to(String handle);

  /// No description provided for @comm_reply_hint.
  ///
  /// In pt, this message translates to:
  /// **'Escreva uma resposta...'**
  String get comm_reply_hint;

  /// No description provided for @comm_reply_send.
  ///
  /// In pt, this message translates to:
  /// **'ENVIAR'**
  String get comm_reply_send;

  /// No description provided for @comm_label_kg_volume.
  ///
  /// In pt, this message translates to:
  /// **'KG VOLUME'**
  String get comm_label_kg_volume;

  /// No description provided for @comm_label_prs.
  ///
  /// In pt, this message translates to:
  /// **'PRS'**
  String get comm_label_prs;

  /// No description provided for @comm_view_workout_cta.
  ///
  /// In pt, this message translates to:
  /// **'VER TREINO'**
  String get comm_view_workout_cta;

  /// No description provided for @comm_rank_status.
  ///
  /// In pt, this message translates to:
  /// **'#{n} RANKING'**
  String comm_rank_status(int n);

  /// No description provided for @comm_followers.
  ///
  /// In pt, this message translates to:
  /// **'{n} seguidores'**
  String comm_followers(int n);

  /// No description provided for @comm_following_count.
  ///
  /// In pt, this message translates to:
  /// **'{n} seguindo'**
  String comm_following_count(int n);

  /// No description provided for @comm_section_performance.
  ///
  /// In pt, this message translates to:
  /// **'PERFORMANCE'**
  String get comm_section_performance;

  /// No description provided for @comm_label_workouts.
  ///
  /// In pt, this message translates to:
  /// **'TREINOS'**
  String get comm_label_workouts;

  /// No description provided for @comm_section_achievements.
  ///
  /// In pt, this message translates to:
  /// **'CONQUISTAS'**
  String get comm_section_achievements;

  /// No description provided for @comm_section_posts.
  ///
  /// In pt, this message translates to:
  /// **'PUBLICAÇÕES'**
  String get comm_section_posts;

  /// No description provided for @comm_profile_no_posts.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma publicação ainda.'**
  String get comm_profile_no_posts;

  /// No description provided for @comm_profile_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar este perfil.'**
  String get comm_profile_error;

  /// No description provided for @comm_profile_actions.
  ///
  /// In pt, this message translates to:
  /// **'Ações do perfil'**
  String get comm_profile_actions;

  /// No description provided for @comm_open_profile.
  ///
  /// In pt, this message translates to:
  /// **'Abrir perfil de {name}'**
  String comm_open_profile(String name);

  /// No description provided for @comm_label_active_weeks.
  ///
  /// In pt, this message translates to:
  /// **'SEMANAS ATIVAS'**
  String get comm_label_active_weeks;

  /// No description provided for @comm_section_best_prs.
  ///
  /// In pt, this message translates to:
  /// **'MELHORES PRS'**
  String get comm_section_best_prs;

  /// No description provided for @sq_new_title.
  ///
  /// In pt, this message translates to:
  /// **'Novo Squad'**
  String get sq_new_title;

  /// No description provided for @sq_new_heading.
  ///
  /// In pt, this message translates to:
  /// **'Crie seu Squad'**
  String get sq_new_heading;

  /// No description provided for @sq_new_sub.
  ///
  /// In pt, this message translates to:
  /// **'Defina como vocês vão competir.'**
  String get sq_new_sub;

  /// No description provided for @sq_field_name.
  ///
  /// In pt, this message translates to:
  /// **'NOME DO SQUAD'**
  String get sq_field_name;

  /// No description provided for @sq_field_name_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: Tropa Élite'**
  String get sq_field_name_hint;

  /// No description provided for @sq_field_stake.
  ///
  /// In pt, this message translates to:
  /// **'APOSTA DO SQUAD · OPCIONAL'**
  String get sq_field_stake;

  /// No description provided for @sq_field_stake_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: Último colocado paga o açaí.'**
  String get sq_field_stake_hint;

  /// No description provided for @sq_field_desc.
  ///
  /// In pt, this message translates to:
  /// **'DESCRIÇÃO · OPCIONAL'**
  String get sq_field_desc;

  /// No description provided for @sq_field_desc_hint.
  ///
  /// In pt, this message translates to:
  /// **'Conte o objetivo do Squad.'**
  String get sq_field_desc_hint;

  /// No description provided for @sq_field_mode.
  ///
  /// In pt, this message translates to:
  /// **'MODO'**
  String get sq_field_mode;

  /// No description provided for @sq_field_validation.
  ///
  /// In pt, this message translates to:
  /// **'VALIDAÇÃO'**
  String get sq_field_validation;

  /// No description provided for @sq_field_duration.
  ///
  /// In pt, this message translates to:
  /// **'DURAÇÃO'**
  String get sq_field_duration;

  /// No description provided for @sq_duration_days.
  ///
  /// In pt, this message translates to:
  /// **'{n} DIAS'**
  String sq_duration_days(int n);

  /// No description provided for @sq_mode_survivor_sub.
  ///
  /// In pt, this message translates to:
  /// **'Último de pé'**
  String get sq_mode_survivor_sub;

  /// No description provided for @sq_mode_alpha_sub.
  ///
  /// In pt, this message translates to:
  /// **'XP acumulado'**
  String get sq_mode_alpha_sub;

  /// No description provided for @sq_mode_roadrunner_sub.
  ///
  /// In pt, this message translates to:
  /// **'Maior distância'**
  String get sq_mode_roadrunner_sub;

  /// No description provided for @sq_mode_hustle_sub.
  ///
  /// In pt, this message translates to:
  /// **'Dias treinados'**
  String get sq_mode_hustle_sub;

  /// No description provided for @sq_mode_survivor_info.
  ///
  /// In pt, this message translates to:
  /// **'Quem ficar sem vidas é eliminado. Validação por foto.'**
  String get sq_mode_survivor_info;

  /// No description provided for @sq_mode_alpha_info.
  ///
  /// In pt, this message translates to:
  /// **'Ganha quem somar mais XP no período.'**
  String get sq_mode_alpha_info;

  /// No description provided for @sq_mode_roadrunner_info.
  ///
  /// In pt, this message translates to:
  /// **'Ganha quem acumular mais quilômetros. Validação por check-in.'**
  String get sq_mode_roadrunner_info;

  /// No description provided for @sq_mode_hustle_info.
  ///
  /// In pt, this message translates to:
  /// **'Ganha quem treinar mais dias. Validação por check-in.'**
  String get sq_mode_hustle_info;

  /// No description provided for @sq_validation_photo.
  ///
  /// In pt, this message translates to:
  /// **'FOTO'**
  String get sq_validation_photo;

  /// No description provided for @sq_validation_photo_sub.
  ///
  /// In pt, this message translates to:
  /// **'Foto obrigatória e votação'**
  String get sq_validation_photo_sub;

  /// No description provided for @sq_validation_honor.
  ///
  /// In pt, this message translates to:
  /// **'HONRA'**
  String get sq_validation_honor;

  /// No description provided for @sq_validation_honor_sub.
  ///
  /// In pt, this message translates to:
  /// **'Check-in manual'**
  String get sq_validation_honor_sub;

  /// No description provided for @sq_create_cta.
  ///
  /// In pt, this message translates to:
  /// **'CRIAR SQUAD'**
  String get sq_create_cta;

  /// No description provided for @sq_name_required.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome para o seu Squad.'**
  String get sq_name_required;

  /// No description provided for @sq_created.
  ///
  /// In pt, this message translates to:
  /// **'Squad criado. Convide a sua equipe.'**
  String get sq_created;

  /// No description provided for @sq_create_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível criar o Squad.'**
  String get sq_create_error;

  /// No description provided for @sq_quota_create.
  ///
  /// In pt, this message translates to:
  /// **'Você tem {left} de {limit} criações restantes este mês.'**
  String sq_quota_create(int left, int limit);

  /// No description provided for @sq_quota_create_full.
  ///
  /// In pt, this message translates to:
  /// **'Você já usou as {limit} criações gratuitas deste mês. Assine o BLDR Club para criar sem limites.'**
  String sq_quota_create_full(int limit);

  /// No description provided for @sq_quota_join.
  ///
  /// In pt, this message translates to:
  /// **'Você tem {left} de {limit} participações restantes este mês.'**
  String sq_quota_join(int left, int limit);

  /// No description provided for @sq_quota_join_full.
  ///
  /// In pt, this message translates to:
  /// **'Você já usou as {limit} participações gratuitas deste mês. Assine o BLDR Club para continuar.'**
  String sq_quota_join_full(int limit);

  /// No description provided for @sq_subscribe.
  ///
  /// In pt, this message translates to:
  /// **'ASSINAR BLDR CLUB'**
  String get sq_subscribe;

  /// No description provided for @sq_join_title.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com código'**
  String get sq_join_title;

  /// No description provided for @sq_join_sub.
  ///
  /// In pt, this message translates to:
  /// **'Digite o código de convite enviado pelo administrador do Squad.'**
  String get sq_join_sub;

  /// No description provided for @sq_join_label.
  ///
  /// In pt, this message translates to:
  /// **'CÓDIGO DE CONVITE'**
  String get sq_join_label;

  /// No description provided for @sq_join_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: BLD-8K2'**
  String get sq_join_hint;

  /// No description provided for @sq_join_cta.
  ///
  /// In pt, this message translates to:
  /// **'ENTRAR NO SQUAD'**
  String get sq_join_cta;

  /// No description provided for @sq_join_not_found.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum Squad encontrado com este código.'**
  String get sq_join_not_found;

  /// No description provided for @sq_join_already.
  ///
  /// In pt, this message translates to:
  /// **'Você já é membro deste Squad.'**
  String get sq_join_already;

  /// No description provided for @sq_join_welcome.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao Squad {name}.'**
  String sq_join_welcome(String name);

  /// No description provided for @sq_join_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar no Squad.'**
  String get sq_join_error;

  /// No description provided for @sq_tab_overview.
  ///
  /// In pt, this message translates to:
  /// **'VISÃO GERAL'**
  String get sq_tab_overview;

  /// No description provided for @sq_tab_feed.
  ///
  /// In pt, this message translates to:
  /// **'FEED'**
  String get sq_tab_feed;

  /// No description provided for @sq_tab_ranking.
  ///
  /// In pt, this message translates to:
  /// **'RANKING'**
  String get sq_tab_ranking;

  /// No description provided for @sq_label_today.
  ///
  /// In pt, this message translates to:
  /// **'HOJE'**
  String get sq_label_today;

  /// No description provided for @sq_days_left.
  ///
  /// In pt, this message translates to:
  /// **'{n} dias restantes'**
  String sq_days_left(int n);

  /// No description provided for @sq_day_left.
  ///
  /// In pt, this message translates to:
  /// **'Encerra amanhã'**
  String get sq_day_left;

  /// No description provided for @sq_last_day.
  ///
  /// In pt, this message translates to:
  /// **'Último dia'**
  String get sq_last_day;

  /// No description provided for @sq_finished.
  ///
  /// In pt, this message translates to:
  /// **'Squad encerrado'**
  String get sq_finished;

  /// No description provided for @sq_goal_section.
  ///
  /// In pt, this message translates to:
  /// **'META DE HOJE'**
  String get sq_goal_section;

  /// No description provided for @sq_goal_default.
  ///
  /// In pt, this message translates to:
  /// **'Treine hoje'**
  String get sq_goal_default;

  /// No description provided for @sq_goal_sub.
  ///
  /// In pt, this message translates to:
  /// **'Seu check-in mantém a sequência do Squad.'**
  String get sq_goal_sub;

  /// No description provided for @sq_status_pending.
  ///
  /// In pt, this message translates to:
  /// **'Check-in em análise'**
  String get sq_status_pending;

  /// No description provided for @sq_status_approved.
  ///
  /// In pt, this message translates to:
  /// **'Check-in aprovado'**
  String get sq_status_approved;

  /// No description provided for @sq_status_rejected.
  ///
  /// In pt, this message translates to:
  /// **'Check-in rejeitado'**
  String get sq_status_rejected;

  /// No description provided for @sq_stake_section.
  ///
  /// In pt, this message translates to:
  /// **'APOSTA'**
  String get sq_stake_section;

  /// No description provided for @sq_about_section.
  ///
  /// In pt, this message translates to:
  /// **'SOBRE'**
  String get sq_about_section;

  /// No description provided for @sq_activity_section.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADE DO SQUAD'**
  String get sq_activity_section;

  /// No description provided for @sq_activity_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma atividade ainda.'**
  String get sq_activity_empty;

  /// No description provided for @sq_activity_checkin.
  ///
  /// In pt, this message translates to:
  /// **'fez check-in'**
  String get sq_activity_checkin;

  /// No description provided for @sq_tribunal.
  ///
  /// In pt, this message translates to:
  /// **'Tribunal'**
  String get sq_tribunal;

  /// No description provided for @sq_tribunal_sub.
  ///
  /// In pt, this message translates to:
  /// **'Provas por foto e votação dos membros'**
  String get sq_tribunal_sub;

  /// No description provided for @sq_history.
  ///
  /// In pt, this message translates to:
  /// **'Histórico do Squad'**
  String get sq_history;

  /// No description provided for @sq_history_sub.
  ///
  /// In pt, this message translates to:
  /// **'Check-ins e pontos registrados'**
  String get sq_history_sub;

  /// No description provided for @sq_feed_section.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADE RECENTE'**
  String get sq_feed_section;

  /// No description provided for @sq_feed_checkin.
  ///
  /// In pt, this message translates to:
  /// **'CHECK-IN'**
  String get sq_feed_checkin;

  /// No description provided for @sq_week.
  ///
  /// In pt, this message translates to:
  /// **'SEMANA {week}'**
  String sq_week(int week);

  /// No description provided for @sq_you.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get sq_you;

  /// No description provided for @sq_score_days.
  ///
  /// In pt, this message translates to:
  /// **'{n} dias'**
  String sq_score_days(int n);

  /// No description provided for @sq_score_points.
  ///
  /// In pt, this message translates to:
  /// **'{n} pts'**
  String sq_score_points(int n);

  /// No description provided for @sq_score_km.
  ///
  /// In pt, this message translates to:
  /// **'{value} km'**
  String sq_score_km(String value);

  /// No description provided for @sq_lives.
  ///
  /// In pt, this message translates to:
  /// **'{n} vidas'**
  String sq_lives(int n);

  /// No description provided for @sq_eliminated_section.
  ///
  /// In pt, this message translates to:
  /// **'ELIMINADOS'**
  String get sq_eliminated_section;

  /// No description provided for @sq_chat.
  ///
  /// In pt, this message translates to:
  /// **'CHAT'**
  String get sq_chat;

  /// No description provided for @sq_checkin.
  ///
  /// In pt, this message translates to:
  /// **'CHECK-IN'**
  String get sq_checkin;

  /// No description provided for @sq_checkin_closed.
  ///
  /// In pt, this message translates to:
  /// **'ENCERRADO'**
  String get sq_checkin_closed;

  /// No description provided for @sq_checkin_done.
  ///
  /// In pt, this message translates to:
  /// **'Atividade registrada no Squad.'**
  String get sq_checkin_done;

  /// No description provided for @sq_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar este Squad.'**
  String get sq_load_error;

  /// No description provided for @sq_settings_label.
  ///
  /// In pt, this message translates to:
  /// **'Configurações do Squad'**
  String get sq_settings_label;

  /// No description provided for @sq_share_label.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar Squad'**
  String get sq_share_label;

  /// No description provided for @sq_share_sub.
  ///
  /// In pt, this message translates to:
  /// **'Convide pessoas para {name}'**
  String sq_share_sub(String name);

  /// No description provided for @sq_share_invite.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar convite'**
  String get sq_share_invite;

  /// No description provided for @sq_share_invite_sub.
  ///
  /// In pt, this message translates to:
  /// **'Envie pelo seu app preferido.'**
  String get sq_share_invite_sub;

  /// No description provided for @sq_share_link.
  ///
  /// In pt, this message translates to:
  /// **'Copiar link'**
  String get sq_share_link;

  /// No description provided for @sq_share_link_sub.
  ///
  /// In pt, this message translates to:
  /// **'Link direto para o Squad.'**
  String get sq_share_link_sub;

  /// No description provided for @sq_share_code.
  ///
  /// In pt, this message translates to:
  /// **'Copiar código'**
  String get sq_share_code;

  /// No description provided for @sq_copied.
  ///
  /// In pt, this message translates to:
  /// **'Copiado.'**
  String get sq_copied;

  /// No description provided for @sq_invite_text.
  ///
  /// In pt, this message translates to:
  /// **'Entre no Squad {name} no BLDR.\n\nLink: {link}\nCódigo: {code}'**
  String sq_invite_text(String name, String link, String code);

  /// No description provided for @sq_chat_title.
  ///
  /// In pt, this message translates to:
  /// **'Chat do Squad'**
  String get sq_chat_title;

  /// No description provided for @sq_chat_info.
  ///
  /// In pt, this message translates to:
  /// **'Mensagens visíveis apenas para membros do Squad.'**
  String get sq_chat_info;

  /// No description provided for @sq_chat_hint.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem para o Squad...'**
  String get sq_chat_hint;

  /// No description provided for @sq_chat_empty.
  ///
  /// In pt, this message translates to:
  /// **'Sem mensagens ainda.'**
  String get sq_chat_empty;

  /// No description provided for @sq_chat_send.
  ///
  /// In pt, this message translates to:
  /// **'Enviar mensagem'**
  String get sq_chat_send;

  /// No description provided for @sq_chat_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar a mensagem.'**
  String get sq_chat_error;

  /// No description provided for @sq_section_general.
  ///
  /// In pt, this message translates to:
  /// **'GERAL'**
  String get sq_section_general;

  /// No description provided for @sq_section_rules.
  ///
  /// In pt, this message translates to:
  /// **'REGRAS'**
  String get sq_section_rules;

  /// No description provided for @sq_section_danger.
  ///
  /// In pt, this message translates to:
  /// **'ZONA DE PERIGO'**
  String get sq_section_danger;

  /// No description provided for @sq_info.
  ///
  /// In pt, this message translates to:
  /// **'Informações do Squad'**
  String get sq_info;

  /// No description provided for @sq_info_sub.
  ///
  /// In pt, this message translates to:
  /// **'Nome, aposta e detalhes.'**
  String get sq_info_sub;

  /// No description provided for @sq_info_sheet_sub.
  ///
  /// In pt, this message translates to:
  /// **'Edite os dados principais do grupo.'**
  String get sq_info_sheet_sub;

  /// No description provided for @sq_members.
  ///
  /// In pt, this message translates to:
  /// **'Membros'**
  String get sq_members;

  /// No description provided for @sq_members_count.
  ///
  /// In pt, this message translates to:
  /// **'{n} membros'**
  String sq_members_count(int n);

  /// No description provided for @sq_members_sub.
  ///
  /// In pt, this message translates to:
  /// **'Gerencie quem participa do Squad.'**
  String get sq_members_sub;

  /// No description provided for @sq_role_admin.
  ///
  /// In pt, this message translates to:
  /// **'Administrador'**
  String get sq_role_admin;

  /// No description provided for @sq_role_member.
  ///
  /// In pt, this message translates to:
  /// **'Membro'**
  String get sq_role_member;

  /// No description provided for @sq_role_eliminated.
  ///
  /// In pt, this message translates to:
  /// **'Eliminado'**
  String get sq_role_eliminated;

  /// No description provided for @sq_invite_members.
  ///
  /// In pt, this message translates to:
  /// **'CONVIDAR MEMBROS'**
  String get sq_invite_members;

  /// No description provided for @sq_kick.
  ///
  /// In pt, this message translates to:
  /// **'Remover do Squad'**
  String get sq_kick;

  /// No description provided for @sq_kick_sub.
  ///
  /// In pt, this message translates to:
  /// **'{name} deixa de participar.'**
  String sq_kick_sub(String name);

  /// No description provided for @sq_kick_msg.
  ///
  /// In pt, this message translates to:
  /// **'{name} perde o acesso ao feed, ao chat e ao ranking deste Squad.'**
  String sq_kick_msg(String name);

  /// No description provided for @sq_kick_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get sq_kick_confirm;

  /// No description provided for @sq_goal.
  ///
  /// In pt, this message translates to:
  /// **'Meta diária'**
  String get sq_goal;

  /// No description provided for @sq_goal_none.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma meta personalizada.'**
  String get sq_goal_none;

  /// No description provided for @sq_goal_sheet_sub.
  ///
  /// In pt, this message translates to:
  /// **'Defina uma meta opcional para o grupo.'**
  String get sq_goal_sheet_sub;

  /// No description provided for @sq_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'DESCRIÇÃO'**
  String get sq_goal_label;

  /// No description provided for @sq_goal_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: completar pelo menos um treino.'**
  String get sq_goal_hint;

  /// No description provided for @sq_goal_help.
  ///
  /// In pt, this message translates to:
  /// **'A meta aparece na Visão Geral e pode ser editada a qualquer momento.'**
  String get sq_goal_help;

  /// No description provided for @sq_goal_save.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR META'**
  String get sq_goal_save;

  /// No description provided for @sq_rules.
  ///
  /// In pt, this message translates to:
  /// **'Regras de pontuação'**
  String get sq_rules;

  /// No description provided for @sq_rules_sheet_sub.
  ///
  /// In pt, this message translates to:
  /// **'Veja como o ranking do Squad funciona.'**
  String get sq_rules_sheet_sub;

  /// No description provided for @sq_rules_label.
  ///
  /// In pt, this message translates to:
  /// **'MODO ATUAL'**
  String get sq_rules_label;

  /// No description provided for @sq_rules_note.
  ///
  /// In pt, this message translates to:
  /// **'O modo do Squad não pode ser alterado após a criação.'**
  String get sq_rules_note;

  /// No description provided for @sq_rules_ok.
  ///
  /// In pt, this message translates to:
  /// **'ENTENDI'**
  String get sq_rules_ok;

  /// No description provided for @sq_rules_alpha.
  ///
  /// In pt, this message translates to:
  /// **'Check-in +10 XP · por minuto +1 XP · por km +10 XP · atividade diferente no dia +15 XP.'**
  String get sq_rules_alpha;

  /// No description provided for @sq_rules_survivor.
  ///
  /// In pt, this message translates to:
  /// **'Cada membro começa com 2 vidas. Foto não aprovada tira 1 vida; com 0 vidas, o membro é eliminado.'**
  String get sq_rules_survivor;

  /// No description provided for @sq_rules_roadrunner.
  ///
  /// In pt, this message translates to:
  /// **'Ranking por quilômetros acumulados. Cada check-in registra seus km, no sistema de honra.'**
  String get sq_rules_roadrunner;

  /// No description provided for @sq_rules_hustle.
  ///
  /// In pt, this message translates to:
  /// **'Ranking por dias treinados. Vários treinos no mesmo dia contam 1 ponto.'**
  String get sq_rules_hustle;

  /// No description provided for @sq_xp_limit.
  ///
  /// In pt, this message translates to:
  /// **'TETO DE XP POR DIA'**
  String get sq_xp_limit;

  /// No description provided for @sq_xp_limit_hint.
  ///
  /// In pt, this message translates to:
  /// **'0 = sem limite'**
  String get sq_xp_limit_hint;

  /// No description provided for @sq_save.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR ALTERAÇÕES'**
  String get sq_save;

  /// No description provided for @sq_saved.
  ///
  /// In pt, this message translates to:
  /// **'Alterações salvas.'**
  String get sq_saved;

  /// No description provided for @sq_save_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar.'**
  String get sq_save_error;

  /// No description provided for @sq_leave.
  ///
  /// In pt, this message translates to:
  /// **'Sair do Squad'**
  String get sq_leave;

  /// No description provided for @sq_leave_sub.
  ///
  /// In pt, this message translates to:
  /// **'Você deixará de participar.'**
  String get sq_leave_sub;

  /// No description provided for @sq_leave_body.
  ///
  /// In pt, this message translates to:
  /// **'Ao sair, você perde acesso ao feed, chat e ranking deste Squad.'**
  String get sq_leave_body;

  /// No description provided for @sq_leave_note.
  ///
  /// In pt, this message translates to:
  /// **'Você poderá entrar novamente somente com convite ou código.'**
  String get sq_leave_note;

  /// No description provided for @sq_leave_cta.
  ///
  /// In pt, this message translates to:
  /// **'SAIR DO SQUAD'**
  String get sq_leave_cta;

  /// No description provided for @sq_end.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar Squad'**
  String get sq_end;

  /// No description provided for @sq_end_sub.
  ///
  /// In pt, this message translates to:
  /// **'Excluir o Squad permanentemente.'**
  String get sq_end_sub;

  /// No description provided for @sq_end_body.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar o Squad remove membros, histórico, ranking e mensagens.'**
  String get sq_end_body;

  /// No description provided for @sq_end_note.
  ///
  /// In pt, this message translates to:
  /// **'Esta ação é permanente e não pode ser desfeita.'**
  String get sq_end_note;

  /// No description provided for @sq_end_cta.
  ///
  /// In pt, this message translates to:
  /// **'ENCERRAR SQUAD'**
  String get sq_end_cta;

  /// No description provided for @sq_ended.
  ///
  /// In pt, this message translates to:
  /// **'Squad encerrado.'**
  String get sq_ended;

  /// No description provided for @chal_title.
  ///
  /// In pt, this message translates to:
  /// **'Desafios'**
  String get chal_title;

  /// No description provided for @chal_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Compita, evolua e acompanhe seu progresso.'**
  String get chal_subtitle;

  /// No description provided for @chal_create.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get chal_create;

  /// No description provided for @chal_tab_active.
  ///
  /// In pt, this message translates to:
  /// **'ATIVOS'**
  String get chal_tab_active;

  /// No description provided for @chal_tab_discover.
  ///
  /// In pt, this message translates to:
  /// **'DESCOBRIR'**
  String get chal_tab_discover;

  /// No description provided for @chal_tab_done.
  ///
  /// In pt, this message translates to:
  /// **'CONCLUÍDOS'**
  String get chal_tab_done;

  /// No description provided for @chal_sec_featured.
  ///
  /// In pt, this message translates to:
  /// **'EM DESTAQUE'**
  String get chal_sec_featured;

  /// No description provided for @chal_sec_others.
  ///
  /// In pt, this message translates to:
  /// **'OUTROS DESAFIOS'**
  String get chal_sec_others;

  /// No description provided for @chal_sec_ending.
  ///
  /// In pt, this message translates to:
  /// **'PRÓXIMOS A TERMINAR'**
  String get chal_sec_ending;

  /// No description provided for @chal_sec_recommended.
  ///
  /// In pt, this message translates to:
  /// **'RECOMENDADOS PARA VOCÊ'**
  String get chal_sec_recommended;

  /// No description provided for @chal_sec_trending.
  ///
  /// In pt, this message translates to:
  /// **'EM ALTA'**
  String get chal_sec_trending;

  /// No description provided for @chal_sec_new.
  ///
  /// In pt, this message translates to:
  /// **'NOVOS DESAFIOS'**
  String get chal_sec_new;

  /// No description provided for @chal_sec_last.
  ///
  /// In pt, this message translates to:
  /// **'ÚLTIMO RESULTADO'**
  String get chal_sec_last;

  /// No description provided for @chal_sec_history.
  ///
  /// In pt, this message translates to:
  /// **'HISTÓRICO'**
  String get chal_sec_history;

  /// No description provided for @chal_days_left.
  ///
  /// In pt, this message translates to:
  /// **'{days} dias restantes'**
  String chal_days_left(int days);

  /// No description provided for @chal_last_day.
  ///
  /// In pt, this message translates to:
  /// **'Último dia'**
  String get chal_last_day;

  /// No description provided for @chal_participants.
  ///
  /// In pt, this message translates to:
  /// **'{a} participantes'**
  String chal_participants(String a);

  /// No description provided for @chal_ends_in.
  ///
  /// In pt, this message translates to:
  /// **'Termina em {days} dias · {pct}% concluído'**
  String chal_ends_in(int days, int pct);

  /// No description provided for @chal_view.
  ///
  /// In pt, this message translates to:
  /// **'VER DESAFIO'**
  String get chal_view;

  /// No description provided for @chal_prog_xp.
  ///
  /// In pt, this message translates to:
  /// **'{a} / {b} XP'**
  String chal_prog_xp(String a, String b);

  /// No description provided for @chal_prog_workouts.
  ///
  /// In pt, this message translates to:
  /// **'{a} / {b} treinos'**
  String chal_prog_workouts(String a, String b);

  /// No description provided for @chal_prog_streak.
  ///
  /// In pt, this message translates to:
  /// **'{a} / {b} dias'**
  String chal_prog_streak(String a, String b);

  /// No description provided for @chal_goal.
  ///
  /// In pt, this message translates to:
  /// **'META · {a}'**
  String chal_goal(String a);

  /// No description provided for @chal_unit_xp.
  ///
  /// In pt, this message translates to:
  /// **'{a} XP'**
  String chal_unit_xp(String a);

  /// No description provided for @chal_unit_workouts.
  ///
  /// In pt, this message translates to:
  /// **'{a} treinos'**
  String chal_unit_workouts(String a);

  /// No description provided for @chal_unit_streak.
  ///
  /// In pt, this message translates to:
  /// **'{a} dias de streak'**
  String chal_unit_streak(String a);

  /// No description provided for @chal_duration_days.
  ///
  /// In pt, this message translates to:
  /// **'{days} dias'**
  String chal_duration_days(int days);

  /// No description provided for @chal_ended_on.
  ///
  /// In pt, this message translates to:
  /// **'Encerrado em {a}'**
  String chal_ended_on(String a);

  /// No description provided for @chal_ended.
  ///
  /// In pt, this message translates to:
  /// **'ENCERRADO'**
  String get chal_ended;

  /// No description provided for @chal_position.
  ///
  /// In pt, this message translates to:
  /// **'POSIÇÃO'**
  String get chal_position;

  /// No description provided for @chal_of_total.
  ///
  /// In pt, this message translates to:
  /// **'de {a}'**
  String chal_of_total(String a);

  /// No description provided for @chal_empty_active.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não participa de nenhum desafio.'**
  String get chal_empty_active;

  /// No description provided for @chal_empty_discover.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum desafio novo por aqui agora.'**
  String get chal_empty_discover;

  /// No description provided for @chal_empty_done.
  ///
  /// In pt, this message translates to:
  /// **'Seus desafios encerrados aparecem aqui.'**
  String get chal_empty_done;

  /// No description provided for @chal_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os desafios.'**
  String get chal_load_error;

  /// No description provided for @chal_retry.
  ///
  /// In pt, this message translates to:
  /// **'TENTAR NOVAMENTE'**
  String get chal_retry;

  /// No description provided for @chal_how.
  ///
  /// In pt, this message translates to:
  /// **'COMO FUNCIONA'**
  String get chal_how;

  /// No description provided for @chal_how_xp.
  ///
  /// In pt, this message translates to:
  /// **'Cada XP ganho durante o desafio soma para a meta do grupo.'**
  String get chal_how_xp;

  /// No description provided for @chal_how_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Cada treino concluído durante o desafio soma para a meta do grupo.'**
  String get chal_how_workouts;

  /// No description provided for @chal_how_streak.
  ///
  /// In pt, this message translates to:
  /// **'Sua maior sequência de dias treinados durante o desafio soma para a meta do grupo.'**
  String get chal_how_streak;

  /// No description provided for @chal_join.
  ///
  /// In pt, this message translates to:
  /// **'PARTICIPAR DO DESAFIO'**
  String get chal_join;

  /// No description provided for @chal_see_all.
  ///
  /// In pt, this message translates to:
  /// **'VER TUDO'**
  String get chal_see_all;

  /// No description provided for @chal_new_title.
  ///
  /// In pt, this message translates to:
  /// **'Criar desafio'**
  String get chal_new_title;

  /// No description provided for @chal_step1.
  ///
  /// In pt, this message translates to:
  /// **'1 DE 3 · DETALHES'**
  String get chal_step1;

  /// No description provided for @chal_step2.
  ///
  /// In pt, this message translates to:
  /// **'2 DE 3 · REGRAS'**
  String get chal_step2;

  /// No description provided for @chal_step3.
  ///
  /// In pt, this message translates to:
  /// **'3 DE 3 · REVISÃO'**
  String get chal_step3;

  /// No description provided for @chal_cover.
  ///
  /// In pt, this message translates to:
  /// **'IMAGEM DE CAPA'**
  String get chal_cover;

  /// No description provided for @chal_cover_add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar imagem de capa'**
  String get chal_cover_add;

  /// No description provided for @chal_cover_hint.
  ///
  /// In pt, this message translates to:
  /// **'JPG ou PNG · até 5 MB'**
  String get chal_cover_hint;

  /// No description provided for @chal_cover_big.
  ///
  /// In pt, this message translates to:
  /// **'A imagem precisa ter até 5 MB.'**
  String get chal_cover_big;

  /// No description provided for @chal_cover_note.
  ///
  /// In pt, this message translates to:
  /// **'A capa aparecerá no Hub e no detalhe do desafio.'**
  String get chal_cover_note;

  /// No description provided for @chal_name.
  ///
  /// In pt, this message translates to:
  /// **'NOME DO DESAFIO'**
  String get chal_name;

  /// No description provided for @chal_name_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: 30 dias sem falhar'**
  String get chal_name_hint;

  /// No description provided for @chal_desc.
  ///
  /// In pt, this message translates to:
  /// **'DESCRIÇÃO'**
  String get chal_desc;

  /// No description provided for @chal_desc_hint.
  ///
  /// In pt, this message translates to:
  /// **'Explique a proposta do desafio...'**
  String get chal_desc_hint;

  /// No description provided for @chal_continue.
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR'**
  String get chal_continue;

  /// No description provided for @chal_counts.
  ///
  /// In pt, this message translates to:
  /// **'O QUE CONTA?'**
  String get chal_counts;

  /// No description provided for @chal_metric_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos concluídos'**
  String get chal_metric_workouts;

  /// No description provided for @chal_metric_workouts_sub.
  ///
  /// In pt, this message translates to:
  /// **'Cada treino finalizado no BLDR'**
  String get chal_metric_workouts_sub;

  /// No description provided for @chal_metric_streak.
  ///
  /// In pt, this message translates to:
  /// **'Maior streak'**
  String get chal_metric_streak;

  /// No description provided for @chal_metric_streak_sub.
  ///
  /// In pt, this message translates to:
  /// **'Consistência por dias seguidos'**
  String get chal_metric_streak_sub;

  /// No description provided for @chal_metric_xp.
  ///
  /// In pt, this message translates to:
  /// **'XP acumulado'**
  String get chal_metric_xp;

  /// No description provided for @chal_metric_xp_sub.
  ///
  /// In pt, this message translates to:
  /// **'Todo XP ganho durante o desafio'**
  String get chal_metric_xp_sub;

  /// No description provided for @chal_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'META'**
  String get chal_goal_label;

  /// No description provided for @chal_duration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get chal_duration;

  /// No description provided for @chal_duration_upper.
  ///
  /// In pt, this message translates to:
  /// **'DURAÇÃO'**
  String get chal_duration_upper;

  /// No description provided for @chal_who.
  ///
  /// In pt, this message translates to:
  /// **'QUEM PODE PARTICIPAR?'**
  String get chal_who;

  /// No description provided for @chal_public.
  ///
  /// In pt, this message translates to:
  /// **'PÚBLICO'**
  String get chal_public;

  /// No description provided for @chal_friends_soon.
  ///
  /// In pt, this message translates to:
  /// **'AMIGOS · EM BREVE'**
  String get chal_friends_soon;

  /// No description provided for @chal_squad_soon.
  ///
  /// In pt, this message translates to:
  /// **'SQUAD · EM BREVE'**
  String get chal_squad_soon;

  /// No description provided for @chal_public_note.
  ///
  /// In pt, this message translates to:
  /// **'Desafios públicos podem aparecer em Descobrir.'**
  String get chal_public_note;

  /// No description provided for @chal_metrics_title.
  ///
  /// In pt, this message translates to:
  /// **'Métricas disponíveis'**
  String get chal_metrics_title;

  /// No description provided for @chal_metrics_list.
  ///
  /// In pt, this message translates to:
  /// **'Treinos concluídos · Maior streak · XP acumulado'**
  String get chal_metrics_list;

  /// No description provided for @chal_review_meta.
  ///
  /// In pt, this message translates to:
  /// **'{a} · {days} dias de duração'**
  String chal_review_meta(String a, int days);

  /// No description provided for @chal_before.
  ///
  /// In pt, this message translates to:
  /// **'ANTES DE PUBLICAR'**
  String get chal_before;

  /// No description provided for @chal_before_title.
  ///
  /// In pt, this message translates to:
  /// **'O desafio começa quando você publicar.'**
  String get chal_before_title;

  /// No description provided for @chal_before_body.
  ///
  /// In pt, this message translates to:
  /// **'Depois de publicar, você poderá ajustar a meta na tela do desafio. A métrica principal não muda.'**
  String get chal_before_body;

  /// No description provided for @chal_publish.
  ///
  /// In pt, this message translates to:
  /// **'PUBLICAR DESAFIO'**
  String get chal_publish;

  /// No description provided for @chal_publishing.
  ///
  /// In pt, this message translates to:
  /// **'PUBLICANDO...'**
  String get chal_publishing;

  /// No description provided for @rank_title.
  ///
  /// In pt, this message translates to:
  /// **'Ranking'**
  String get rank_title;

  /// No description provided for @rank_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Compare sua performance com a comunidade.'**
  String get rank_subtitle;

  /// No description provided for @rank_tab_global.
  ///
  /// In pt, this message translates to:
  /// **'GLOBAL'**
  String get rank_tab_global;

  /// No description provided for @rank_period.
  ///
  /// In pt, this message translates to:
  /// **'PERÍODO'**
  String get rank_period;

  /// No description provided for @rank_week.
  ///
  /// In pt, this message translates to:
  /// **'SEMANA'**
  String get rank_week;

  /// No description provided for @rank_month.
  ///
  /// In pt, this message translates to:
  /// **'MÊS'**
  String get rank_month;

  /// No description provided for @rank_all.
  ///
  /// In pt, this message translates to:
  /// **'GERAL'**
  String get rank_all;

  /// No description provided for @rank_metric.
  ///
  /// In pt, this message translates to:
  /// **'MÉTRICA'**
  String get rank_metric;

  /// No description provided for @rank_volume.
  ///
  /// In pt, this message translates to:
  /// **'VOLUME'**
  String get rank_volume;

  /// No description provided for @rank_consistency.
  ///
  /// In pt, this message translates to:
  /// **'CONSISTÊNCIA'**
  String get rank_consistency;

  /// No description provided for @rank_progression.
  ///
  /// In pt, this message translates to:
  /// **'PROGRESSÃO'**
  String get rank_progression;

  /// No description provided for @rank_mine.
  ///
  /// In pt, this message translates to:
  /// **'SUA POSIÇÃO'**
  String get rank_mine;

  /// No description provided for @rank_top3.
  ///
  /// In pt, this message translates to:
  /// **'TOP 3'**
  String get rank_top3;

  /// No description provided for @rank_list.
  ///
  /// In pt, this message translates to:
  /// **'CLASSIFICAÇÃO'**
  String get rank_list;

  /// No description provided for @rank_you.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get rank_you;

  /// No description provided for @rank_workouts.
  ///
  /// In pt, this message translates to:
  /// **'{a} treinos'**
  String rank_workouts(String a);

  /// No description provided for @rank_lock.
  ///
  /// In pt, this message translates to:
  /// **'Veja o top 50 no Club'**
  String get rank_lock;

  /// No description provided for @rank_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum dado neste período.'**
  String get rank_empty;

  /// No description provided for @rank_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o ranking.'**
  String get rank_error;

  /// No description provided for @notif_mark_all.
  ///
  /// In pt, this message translates to:
  /// **'Marcar como lidas'**
  String get notif_mark_all;

  /// No description provided for @notif_tab_all.
  ///
  /// In pt, this message translates to:
  /// **'TODAS'**
  String get notif_tab_all;

  /// No description provided for @notif_tab_social.
  ///
  /// In pt, this message translates to:
  /// **'SOCIAL'**
  String get notif_tab_social;

  /// No description provided for @notif_tab_perf.
  ///
  /// In pt, this message translates to:
  /// **'PERFORMANCE'**
  String get notif_tab_perf;

  /// No description provided for @notif_today.
  ///
  /// In pt, this message translates to:
  /// **'HOJE'**
  String get notif_today;

  /// No description provided for @notif_yesterday.
  ///
  /// In pt, this message translates to:
  /// **'ONTEM'**
  String get notif_yesterday;

  /// No description provided for @notif_week.
  ///
  /// In pt, this message translates to:
  /// **'ESTA SEMANA'**
  String get notif_week;

  /// No description provided for @notif_older.
  ///
  /// In pt, this message translates to:
  /// **'ANTERIORES'**
  String get notif_older;

  /// No description provided for @notif_yesterday_at.
  ///
  /// In pt, this message translates to:
  /// **'ontem, {a}'**
  String notif_yesterday_at(String a);

  /// No description provided for @notif_empty_tab.
  ///
  /// In pt, this message translates to:
  /// **'Nada por aqui nesta aba.'**
  String get notif_empty_tab;

  /// No description provided for @notif_confirm_workout.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar treino'**
  String get notif_confirm_workout;

  /// No description provided for @notif_welcome.
  ///
  /// In pt, this message translates to:
  /// **'Dar boas-vindas'**
  String get notif_welcome;

  /// No description provided for @priv_title.
  ///
  /// In pt, this message translates to:
  /// **'Posts privados'**
  String get priv_title;

  /// No description provided for @priv_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Visíveis somente para você'**
  String get priv_subtitle;

  /// No description provided for @priv_recent.
  ///
  /// In pt, this message translates to:
  /// **'RECENTES'**
  String get priv_recent;

  /// No description provided for @priv_about.
  ///
  /// In pt, this message translates to:
  /// **'SOBRE POSTS PRIVADOS'**
  String get priv_about;

  /// No description provided for @priv_about_body.
  ///
  /// In pt, this message translates to:
  /// **'Escolha \"Só eu\" ao criar um post para guardá-lo aqui, longe do feed.'**
  String get priv_about_body;

  /// No description provided for @priv_empty.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não publicou posts privados.'**
  String get priv_empty;

  /// No description provided for @comm_pick_workout_sub.
  ///
  /// In pt, this message translates to:
  /// **'{n} treinos mais recentes'**
  String comm_pick_workout_sub(int n);

  /// No description provided for @comm_photo_sheet_sub.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar uma foto à publicação'**
  String get comm_photo_sheet_sub;

  /// No description provided for @comm_photo_gallery_sub.
  ///
  /// In pt, this message translates to:
  /// **'Escolher uma foto existente'**
  String get comm_photo_gallery_sub;

  /// No description provided for @comm_photo_camera_sub.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a câmera'**
  String get comm_photo_camera_sub;

  /// No description provided for @comm_add_photo_record.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar foto ao registro'**
  String get comm_add_photo_record;

  /// No description provided for @comm_squad_sheet_sub.
  ///
  /// In pt, this message translates to:
  /// **'Escolha como você quer participar de um Squad.'**
  String get comm_squad_sheet_sub;

  /// No description provided for @comm_squad_cancel.
  ///
  /// In pt, this message translates to:
  /// **'CANCELAR'**
  String get comm_squad_cancel;

  /// No description provided for @toast_undo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get toast_undo;

  /// No description provided for @toast_dismiss_hint.
  ///
  /// In pt, this message translates to:
  /// **'Deslize para cima para dispensar'**
  String get toast_dismiss_hint;

  /// No description provided for @toast_offline.
  ///
  /// In pt, this message translates to:
  /// **'Você está offline'**
  String get toast_offline;

  /// No description provided for @toast_back_online.
  ///
  /// In pt, this message translates to:
  /// **'Conexão restabelecida'**
  String get toast_back_online;

  /// No description provided for @nutri2_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'NUTRIÇÃO'**
  String get nutri2_eyebrow;

  /// No description provided for @nutri2_title.
  ///
  /// In pt, this message translates to:
  /// **'Seu dia'**
  String get nutri2_title;

  /// No description provided for @nutri2_date_today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje, {date}'**
  String nutri2_date_today(String date);

  /// No description provided for @nutri2_date_yesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem, {date}'**
  String nutri2_date_yesterday(String date);

  /// No description provided for @nutri2_pill_today.
  ///
  /// In pt, this message translates to:
  /// **'HOJE'**
  String get nutri2_pill_today;

  /// No description provided for @nutri2_kcal_goal.
  ///
  /// In pt, this message translates to:
  /// **'de {goal} kcal'**
  String nutri2_kcal_goal(String goal);

  /// No description provided for @nutri2_macro_goal.
  ///
  /// In pt, this message translates to:
  /// **'de {goal}g'**
  String nutri2_macro_goal(String goal);

  /// No description provided for @nutri2_protein.
  ///
  /// In pt, this message translates to:
  /// **'Proteína'**
  String get nutri2_protein;

  /// No description provided for @nutri2_carbs.
  ///
  /// In pt, this message translates to:
  /// **'Carboidratos'**
  String get nutri2_carbs;

  /// No description provided for @nutri2_fat.
  ///
  /// In pt, this message translates to:
  /// **'Gorduras'**
  String get nutri2_fat;

  /// No description provided for @nutri2_iqd_title.
  ///
  /// In pt, this message translates to:
  /// **'ÍNDICE DE QUALIDADE DE DIETA • IQD'**
  String get nutri2_iqd_title;

  /// No description provided for @nutri2_iqd_very_good.
  ///
  /// In pt, this message translates to:
  /// **'MUITO BOM'**
  String get nutri2_iqd_very_good;

  /// No description provided for @nutri2_iqd_regular.
  ///
  /// In pt, this message translates to:
  /// **'REGULAR'**
  String get nutri2_iqd_regular;

  /// No description provided for @nutri2_iqd_poor.
  ///
  /// In pt, this message translates to:
  /// **'RUIM'**
  String get nutri2_iqd_poor;

  /// No description provided for @nutri2_iqd_delta_up.
  ///
  /// In pt, this message translates to:
  /// **'{n} pontos em relação à média da semana'**
  String nutri2_iqd_delta_up(int n);

  /// No description provided for @nutri2_iqd_delta_down.
  ///
  /// In pt, this message translates to:
  /// **'{n} pontos em relação à média da semana'**
  String nutri2_iqd_delta_down(int n);

  /// No description provided for @nutri2_iqd_delta_same.
  ///
  /// In pt, this message translates to:
  /// **'Igual à média da semana'**
  String get nutri2_iqd_delta_same;

  /// No description provided for @nutri2_iqd_locked.
  ///
  /// In pt, this message translates to:
  /// **'IQD disponível no BLDR CLUB'**
  String get nutri2_iqd_locked;

  /// No description provided for @nutri2_hydration.
  ///
  /// In pt, this message translates to:
  /// **'HIDRATAÇÃO'**
  String get nutri2_hydration;

  /// No description provided for @nutri2_water_goal.
  ///
  /// In pt, this message translates to:
  /// **'de {liters} L'**
  String nutri2_water_goal(String liters);

  /// No description provided for @nutri2_water_add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar água'**
  String get nutri2_water_add;

  /// No description provided for @nutri2_meals_today.
  ///
  /// In pt, this message translates to:
  /// **'REFEIÇÕES DE HOJE'**
  String get nutri2_meals_today;

  /// No description provided for @nutri2_meals_day.
  ///
  /// In pt, this message translates to:
  /// **'REFEIÇÕES DO DIA'**
  String get nutri2_meals_day;

  /// No description provided for @nutri2_edit_meals.
  ///
  /// In pt, this message translates to:
  /// **'Editar alimentos'**
  String get nutri2_edit_meals;

  /// No description provided for @nutri2_edit_done.
  ///
  /// In pt, this message translates to:
  /// **'Concluir edição'**
  String get nutri2_edit_done;

  /// No description provided for @nutri2_add_food.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR ALIMENTO'**
  String get nutri2_add_food;

  /// No description provided for @nutri2_add_food_a11y.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar alimento'**
  String get nutri2_add_food_a11y;

  /// No description provided for @nutri2_meal_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum alimento adicionado'**
  String get nutri2_meal_empty;

  /// No description provided for @nutri2_macro_protein.
  ///
  /// In pt, this message translates to:
  /// **'PROTEÍNA'**
  String get nutri2_macro_protein;

  /// No description provided for @nutri2_macro_carbs.
  ///
  /// In pt, this message translates to:
  /// **'CARBOIDRATOS'**
  String get nutri2_macro_carbs;

  /// No description provided for @nutri2_macro_fat.
  ///
  /// In pt, this message translates to:
  /// **'GORDURAS'**
  String get nutri2_macro_fat;

  /// No description provided for @nutri2_food_macros.
  ///
  /// In pt, this message translates to:
  /// **'{kcal} kcal   P {p}g   C {c}g   G {f}g'**
  String nutri2_food_macros(String kcal, String p, String c, String f);

  /// No description provided for @nutri2_edit_food.
  ///
  /// In pt, this message translates to:
  /// **'Editar alimento'**
  String get nutri2_edit_food;

  /// No description provided for @nutri2_remove_food.
  ///
  /// In pt, this message translates to:
  /// **'Remover alimento'**
  String get nutri2_remove_food;

  /// No description provided for @nutri2_date_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Escolher dia'**
  String get nutri2_date_sheet_title;

  /// No description provided for @nutri2_today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get nutri2_today;

  /// No description provided for @nutri2_yesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get nutri2_yesterday;

  /// No description provided for @nutri2_water_sheet_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'HIDRATAÇÃO'**
  String get nutri2_water_sheet_eyebrow;

  /// No description provided for @nutri2_water_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar água'**
  String get nutri2_water_sheet_title;

  /// No description provided for @nutri2_water_sheet_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Registre quanto você bebeu agora.'**
  String get nutri2_water_sheet_subtitle;

  /// No description provided for @nutri2_water_quick.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR RÁPIDO'**
  String get nutri2_water_quick;

  /// No description provided for @nutri2_water_custom.
  ///
  /// In pt, this message translates to:
  /// **'PERSONALIZADO'**
  String get nutri2_water_custom;

  /// No description provided for @nutri2_water_today.
  ///
  /// In pt, this message translates to:
  /// **'HOJE'**
  String get nutri2_water_today;

  /// No description provided for @nutri2_water_today_value.
  ///
  /// In pt, this message translates to:
  /// **'{value} L de {goal} L'**
  String nutri2_water_today_value(String value, String goal);

  /// No description provided for @nutri2_water_cta.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR ÁGUA'**
  String get nutri2_water_cta;

  /// No description provided for @nutri2_water_less.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir'**
  String get nutri2_water_less;

  /// No description provided for @nutri2_water_more.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar'**
  String get nutri2_water_more;

  /// No description provided for @nutri2_water_remove_title.
  ///
  /// In pt, this message translates to:
  /// **'Remover água'**
  String get nutri2_water_remove_title;

  /// No description provided for @nutri2_toast_added.
  ///
  /// In pt, this message translates to:
  /// **'Alimento adicionado ao {meal}'**
  String nutri2_toast_added(String meal);

  /// No description provided for @nutri2_toast_updated.
  ///
  /// In pt, this message translates to:
  /// **'Alimento atualizado'**
  String get nutri2_toast_updated;

  /// No description provided for @nutri2_toast_removed.
  ///
  /// In pt, this message translates to:
  /// **'Alimento removido'**
  String get nutri2_toast_removed;

  /// No description provided for @nutri2_toast_remove_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível remover o alimento'**
  String get nutri2_toast_remove_error;

  /// No description provided for @nutri2_toast_save_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar. Tente novamente.'**
  String get nutri2_toast_save_error;

  /// No description provided for @nutri2_toast_water_added.
  ///
  /// In pt, this message translates to:
  /// **'+{ml} ml de água'**
  String nutri2_toast_water_added(String ml);

  /// No description provided for @nutri2_toast_water_removed.
  ///
  /// In pt, this message translates to:
  /// **'−{ml} ml de água'**
  String nutri2_toast_water_removed(String ml);

  /// No description provided for @nutri2_toast_water_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível registrar a água'**
  String get nutri2_toast_water_error;

  /// No description provided for @nutri2_toast_goal_title.
  ///
  /// In pt, this message translates to:
  /// **'Meta diária atingida!'**
  String get nutri2_toast_goal_title;

  /// No description provided for @nutri2_toast_water_goal.
  ///
  /// In pt, this message translates to:
  /// **'Meta de hidratação atingida!'**
  String get nutri2_toast_water_goal;

  /// No description provided for @nutri2_toast_water_goal_desc.
  ///
  /// In pt, this message translates to:
  /// **'Você alcançou seu objetivo de hidratação.'**
  String get nutri2_toast_water_goal_desc;

  /// No description provided for @nutri2_toast_water_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'Hidratação diária'**
  String get nutri2_toast_water_goal_label;

  /// No description provided for @nutri2_toast_protein_goal.
  ///
  /// In pt, this message translates to:
  /// **'Meta de proteína atingida!'**
  String get nutri2_toast_protein_goal;

  /// No description provided for @nutri2_toast_protein_goal_desc.
  ///
  /// In pt, this message translates to:
  /// **'Você alcançou sua meta diária de proteína.'**
  String get nutri2_toast_protein_goal_desc;

  /// No description provided for @nutri2_toast_protein_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'Proteína diária'**
  String get nutri2_toast_protein_goal_label;

  /// No description provided for @nutri2_toast_targets_updated.
  ///
  /// In pt, this message translates to:
  /// **'Metas atualizadas'**
  String get nutri2_toast_targets_updated;

  /// No description provided for @nutri2_copy_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'NUTRIÇÃO  /  COPIAR REFEIÇÃO'**
  String get nutri2_copy_eyebrow;

  /// No description provided for @nutri2_copy_menu.
  ///
  /// In pt, this message translates to:
  /// **'Copiar refeição'**
  String get nutri2_copy_menu;

  /// No description provided for @nutri2_copy_dest_title.
  ///
  /// In pt, this message translates to:
  /// **'Escolher destino'**
  String get nutri2_copy_dest_title;

  /// No description provided for @nutri2_copy_desc.
  ///
  /// In pt, this message translates to:
  /// **'Copiar {meal} · {kcal} kcal · {count} alimentos'**
  String nutri2_copy_desc(String meal, String kcal, int count);

  /// No description provided for @nutri2_copy_date_label.
  ///
  /// In pt, this message translates to:
  /// **'DATA DE DESTINO'**
  String get nutri2_copy_date_label;

  /// No description provided for @nutri2_copy_meal_label.
  ///
  /// In pt, this message translates to:
  /// **'REFEIÇÃO DE DESTINO'**
  String get nutri2_copy_meal_label;

  /// No description provided for @nutri2_copy_continue.
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR'**
  String get nutri2_copy_continue;

  /// No description provided for @nutri2_copy_review_title.
  ///
  /// In pt, this message translates to:
  /// **'Revisar cópia'**
  String get nutri2_copy_review_title;

  /// No description provided for @nutri2_copy_list_label.
  ///
  /// In pt, this message translates to:
  /// **'ALIMENTOS A COPIAR'**
  String get nutri2_copy_list_label;

  /// No description provided for @nutri2_copy_food_meta.
  ///
  /// In pt, this message translates to:
  /// **'{grams}g · {kcal} kcal'**
  String nutri2_copy_food_meta(String grams, String kcal);

  /// No description provided for @nutri2_copy_behavior.
  ///
  /// In pt, this message translates to:
  /// **'Os alimentos serão adicionados à refeição, sem substituir os itens existentes.'**
  String get nutri2_copy_behavior;

  /// No description provided for @nutri2_copy_confirm.
  ///
  /// In pt, this message translates to:
  /// **'CONFIRMAR CÓPIA'**
  String get nutri2_copy_confirm;

  /// No description provided for @nutri2_copy_done_title.
  ///
  /// In pt, this message translates to:
  /// **'Refeição copiada'**
  String get nutri2_copy_done_title;

  /// No description provided for @nutri2_copy_done_text.
  ///
  /// In pt, this message translates to:
  /// **'{count} alimentos adicionados ao {meal}'**
  String nutri2_copy_done_text(int count, String meal);

  /// No description provided for @nutri2_copy_done_sub.
  ///
  /// In pt, this message translates to:
  /// **'Quantidades originais preservadas. Valores nutricionais atualizados.'**
  String get nutri2_copy_done_sub;

  /// No description provided for @nutri2_copy_finish.
  ///
  /// In pt, this message translates to:
  /// **'CONCLUIR'**
  String get nutri2_copy_finish;

  /// No description provided for @nutri2_close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get nutri2_close;

  /// No description provided for @nutri2_copy_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível copiar a refeição'**
  String get nutri2_copy_error;

  /// No description provided for @nutri2_add_title.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar Alimentos'**
  String get nutri2_add_title;

  /// No description provided for @nutri2_search_hint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar alimento'**
  String get nutri2_search_hint;

  /// No description provided for @nutri2_search_list_hint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar nesta lista'**
  String get nutri2_search_list_hint;

  /// No description provided for @nutri2_sc_recent_fav.
  ///
  /// In pt, this message translates to:
  /// **'REC. E FAVORITOS'**
  String get nutri2_sc_recent_fav;

  /// No description provided for @nutri2_sc_saved_meals.
  ///
  /// In pt, this message translates to:
  /// **'REFEIÇÕES SALVAS'**
  String get nutri2_sc_saved_meals;

  /// No description provided for @nutri2_sc_barcode.
  ///
  /// In pt, this message translates to:
  /// **'CÓD. BARRAS'**
  String get nutri2_sc_barcode;

  /// No description provided for @nutri2_sc_photo.
  ///
  /// In pt, this message translates to:
  /// **'FOTO / IA'**
  String get nutri2_sc_photo;

  /// No description provided for @nutri2_coming_soon.
  ///
  /// In pt, this message translates to:
  /// **'EM BREVE'**
  String get nutri2_coming_soon;

  /// No description provided for @nutri2_cat_all.
  ///
  /// In pt, this message translates to:
  /// **'TODOS'**
  String get nutri2_cat_all;

  /// No description provided for @nutri2_recent.
  ///
  /// In pt, this message translates to:
  /// **'RECENTES'**
  String get nutri2_recent;

  /// No description provided for @nutri2_view_all.
  ///
  /// In pt, this message translates to:
  /// **'VER TODOS'**
  String get nutri2_view_all;

  /// No description provided for @nutri2_results.
  ///
  /// In pt, this message translates to:
  /// **'RESULTADOS'**
  String get nutri2_results;

  /// No description provided for @nutri2_food_meta.
  ///
  /// In pt, this message translates to:
  /// **'{grams} g  ·  P {p}g  ·  C {c}g  ·  G {f}g'**
  String nutri2_food_meta(String grams, String p, String c, String f);

  /// No description provided for @nutri2_empty_list.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum alimento encontrado.'**
  String get nutri2_empty_list;

  /// No description provided for @nutri2_create_food.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar alimento'**
  String get nutri2_create_food;

  /// No description provided for @nutri2_add_food_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR ALIMENTO'**
  String get nutri2_add_food_eyebrow;

  /// No description provided for @nutri2_tab_recent.
  ///
  /// In pt, this message translates to:
  /// **'Recentes'**
  String get nutri2_tab_recent;

  /// No description provided for @nutri2_tab_favorites.
  ///
  /// In pt, this message translates to:
  /// **'Favoritos'**
  String get nutri2_tab_favorites;

  /// No description provided for @nutri2_last_foods.
  ///
  /// In pt, this message translates to:
  /// **'ÚLTIMOS ALIMENTOS'**
  String get nutri2_last_foods;

  /// No description provided for @nutri2_fav_foods.
  ///
  /// In pt, this message translates to:
  /// **'FAVORITOS'**
  String get nutri2_fav_foods;

  /// No description provided for @nutri2_qty.
  ///
  /// In pt, this message translates to:
  /// **'QUANTIDADE'**
  String get nutri2_qty;

  /// No description provided for @nutri2_portion_type.
  ///
  /// In pt, this message translates to:
  /// **'TIPO DE PORÇÃO'**
  String get nutri2_portion_type;

  /// No description provided for @nutri2_portion.
  ///
  /// In pt, this message translates to:
  /// **'PORÇÃO'**
  String get nutri2_portion;

  /// No description provided for @nutri2_unit.
  ///
  /// In pt, this message translates to:
  /// **'UNIDADE'**
  String get nutri2_unit;

  /// No description provided for @nutri2_measure.
  ///
  /// In pt, this message translates to:
  /// **'UNIDADE DE MEDIDA'**
  String get nutri2_measure;

  /// No description provided for @nutri2_measure_hint.
  ///
  /// In pt, this message translates to:
  /// **'Base de cálculo do alimento'**
  String get nutri2_measure_hint;

  /// No description provided for @nutri2_unit_weight.
  ///
  /// In pt, this message translates to:
  /// **'PESO DE 1 UNIDADE (g)'**
  String get nutri2_unit_weight;

  /// No description provided for @nutri2_nutrition_info.
  ///
  /// In pt, this message translates to:
  /// **'INFORMAÇÃO NUTRICIONAL'**
  String get nutri2_nutrition_info;

  /// No description provided for @nutri2_per_grams.
  ///
  /// In pt, this message translates to:
  /// **'por {grams} g'**
  String nutri2_per_grams(String grams);

  /// No description provided for @nutri2_p_short.
  ///
  /// In pt, this message translates to:
  /// **'PROTEÍNA'**
  String get nutri2_p_short;

  /// No description provided for @nutri2_c_short.
  ///
  /// In pt, this message translates to:
  /// **'CARBO'**
  String get nutri2_c_short;

  /// No description provided for @nutri2_f_short.
  ///
  /// In pt, this message translates to:
  /// **'GORDURA'**
  String get nutri2_f_short;

  /// No description provided for @nutri2_add_in.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR EM'**
  String get nutri2_add_in;

  /// No description provided for @nutri2_add_in_hint.
  ///
  /// In pt, this message translates to:
  /// **'Pós-treino e outras refeições disponíveis ao deslizar'**
  String get nutri2_add_in_hint;

  /// No description provided for @nutri2_add_cta.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR ALIMENTO'**
  String get nutri2_add_cta;

  /// No description provided for @nutri2_edit_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'{meal} · alimento registrado'**
  String nutri2_edit_subtitle(String meal);

  /// No description provided for @nutri2_save_changes.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR ALTERAÇÕES'**
  String get nutri2_save_changes;

  /// No description provided for @nutri2_remove_cta.
  ///
  /// In pt, this message translates to:
  /// **'REMOVER ALIMENTO'**
  String get nutri2_remove_cta;

  /// No description provided for @nutri2_remove_title.
  ///
  /// In pt, this message translates to:
  /// **'Remover alimento?'**
  String get nutri2_remove_title;

  /// No description provided for @nutri2_remove_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'{food} será removido do {meal}'**
  String nutri2_remove_subtitle(String food, String meal);

  /// No description provided for @nutri2_remove_warning.
  ///
  /// In pt, this message translates to:
  /// **'Essa ação atualizará calorias, macros e IQD do dia.'**
  String get nutri2_remove_warning;

  /// No description provided for @nutri2_cancel.
  ///
  /// In pt, this message translates to:
  /// **'CANCELAR'**
  String get nutri2_cancel;

  /// No description provided for @nutri2_create_title.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar alimento'**
  String get nutri2_create_title;

  /// No description provided for @nutri2_create_basic.
  ///
  /// In pt, this message translates to:
  /// **'Dados básicos'**
  String get nutri2_create_basic;

  /// No description provided for @nutri2_step.
  ///
  /// In pt, this message translates to:
  /// **'{n} DE 2'**
  String nutri2_step(int n);

  /// No description provided for @nutri2_create_name.
  ///
  /// In pt, this message translates to:
  /// **'NOME DO ALIMENTO'**
  String get nutri2_create_name;

  /// No description provided for @nutri2_create_name_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: Iogurte natural integral'**
  String get nutri2_create_name_hint;

  /// No description provided for @nutri2_create_brand.
  ///
  /// In pt, this message translates to:
  /// **'MARCA · OPCIONAL'**
  String get nutri2_create_brand;

  /// No description provided for @nutri2_create_brand_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: Nome da marca'**
  String get nutri2_create_brand_hint;

  /// No description provided for @nutri2_create_standard.
  ///
  /// In pt, this message translates to:
  /// **'PADRÃO'**
  String get nutri2_create_standard;

  /// No description provided for @nutri2_create_per_unit.
  ///
  /// In pt, this message translates to:
  /// **'POR UNIDADE'**
  String get nutri2_create_per_unit;

  /// No description provided for @nutri2_create_base.
  ///
  /// In pt, this message translates to:
  /// **'BASE NUTRICIONAL'**
  String get nutri2_create_base;

  /// No description provided for @nutri2_create_base_value.
  ///
  /// In pt, this message translates to:
  /// **'100 g   ·   FIXO'**
  String get nutri2_create_base_value;

  /// No description provided for @nutri2_create_type.
  ///
  /// In pt, this message translates to:
  /// **'TIPO DE ALIMENTO'**
  String get nutri2_create_type;

  /// No description provided for @nutri2_create_solid.
  ///
  /// In pt, this message translates to:
  /// **'SÓLIDO'**
  String get nutri2_create_solid;

  /// No description provided for @nutri2_create_liquid.
  ///
  /// In pt, this message translates to:
  /// **'LÍQUIDO'**
  String get nutri2_create_liquid;

  /// No description provided for @nutri2_create_help.
  ///
  /// In pt, this message translates to:
  /// **'Base padronizada pelo BLDR em 100 g ou 100 ml para manter os cálculos nutricionais consistentes.'**
  String get nutri2_create_help;

  /// No description provided for @nutri2_create_continue.
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR'**
  String get nutri2_create_continue;

  /// No description provided for @nutri2_create_info_title.
  ///
  /// In pt, this message translates to:
  /// **'Informação nutricional'**
  String get nutri2_create_info_title;

  /// No description provided for @nutri2_create_info_sub.
  ///
  /// In pt, this message translates to:
  /// **'{name} · base de 100 g'**
  String nutri2_create_info_sub(String name);

  /// No description provided for @nutri2_create_kcal.
  ///
  /// In pt, this message translates to:
  /// **'CALORIAS'**
  String get nutri2_create_kcal;

  /// No description provided for @nutri2_create_protein.
  ///
  /// In pt, this message translates to:
  /// **'PROTEÍNAS'**
  String get nutri2_create_protein;

  /// No description provided for @nutri2_create_carbs.
  ///
  /// In pt, this message translates to:
  /// **'CARBOIDRATOS'**
  String get nutri2_create_carbs;

  /// No description provided for @nutri2_create_fat.
  ///
  /// In pt, this message translates to:
  /// **'GORDURAS'**
  String get nutri2_create_fat;

  /// No description provided for @nutri2_create_fiber.
  ///
  /// In pt, this message translates to:
  /// **'FIBRAS · OPCIONAL'**
  String get nutri2_create_fiber;

  /// No description provided for @nutri2_create_sodium.
  ///
  /// In pt, this message translates to:
  /// **'SÓDIO · OPCIONAL'**
  String get nutri2_create_sodium;

  /// No description provided for @nutri2_create_sugar.
  ///
  /// In pt, this message translates to:
  /// **'AÇÚCARES · OPCIONAL'**
  String get nutri2_create_sugar;

  /// No description provided for @nutri2_create_note.
  ///
  /// In pt, this message translates to:
  /// **'Informe os valores referentes a 100 g. Para líquidos, use a base de 100 ml.'**
  String get nutri2_create_note;

  /// No description provided for @nutri2_create_save.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR E ADICIONAR'**
  String get nutri2_create_save;

  /// No description provided for @nutri2_create_back.
  ///
  /// In pt, this message translates to:
  /// **'VOLTAR'**
  String get nutri2_create_back;

  /// No description provided for @nutri2_create_need_name.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do alimento'**
  String get nutri2_create_need_name;

  /// No description provided for @nutri2_create_need_value.
  ///
  /// In pt, this message translates to:
  /// **'Preencha calorias ou pelo menos um macro'**
  String get nutri2_create_need_value;

  /// No description provided for @nutri2_toast_food_created.
  ///
  /// In pt, this message translates to:
  /// **'Alimento salvo nos favoritos'**
  String get nutri2_toast_food_created;

  /// No description provided for @toast_achievement_title.
  ///
  /// In pt, this message translates to:
  /// **'Nova conquista!'**
  String get toast_achievement_title;

  /// No description provided for @toast_achievement_details.
  ///
  /// In pt, this message translates to:
  /// **'VER DETALHES'**
  String get toast_achievement_details;

  /// No description provided for @toast_challenge_joined.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou no desafio!'**
  String get toast_challenge_joined;

  /// No description provided for @toast_challenge_join_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar no desafio'**
  String get toast_challenge_join_error;

  /// No description provided for @nutri2_toast_kcal_goal.
  ///
  /// In pt, this message translates to:
  /// **'Meta de calorias atingida!'**
  String get nutri2_toast_kcal_goal;

  /// No description provided for @nutri2_toast_kcal_goal_desc.
  ///
  /// In pt, this message translates to:
  /// **'Você alcançou sua meta diária de calorias.'**
  String get nutri2_toast_kcal_goal_desc;

  /// No description provided for @nutri2_toast_kcal_goal_label.
  ///
  /// In pt, this message translates to:
  /// **'Calorias do dia'**
  String get nutri2_toast_kcal_goal_label;

  /// No description provided for @nutri2_meal_menu_title.
  ///
  /// In pt, this message translates to:
  /// **'Refeição'**
  String get nutri2_meal_menu_title;

  /// No description provided for @nutri2_save_meal_menu.
  ///
  /// In pt, this message translates to:
  /// **'Salvar como refeição'**
  String get nutri2_save_meal_menu;

  /// No description provided for @nutri2_save_meal_title.
  ///
  /// In pt, this message translates to:
  /// **'Salvar refeição'**
  String get nutri2_save_meal_title;

  /// No description provided for @nutri2_save_meal_name.
  ///
  /// In pt, this message translates to:
  /// **'NOME DA REFEIÇÃO'**
  String get nutri2_save_meal_name;

  /// No description provided for @nutri2_save_meal_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: Almoço completo'**
  String get nutri2_save_meal_hint;

  /// No description provided for @nutri2_save_meal_cta.
  ///
  /// In pt, this message translates to:
  /// **'SALVAR REFEIÇÃO'**
  String get nutri2_save_meal_cta;

  /// No description provided for @nutri2_save_meal_desc.
  ///
  /// In pt, this message translates to:
  /// **'{count} alimentos · {kcal} kcal'**
  String nutri2_save_meal_desc(int count, String kcal);

  /// No description provided for @nutri2_toast_meal_saved.
  ///
  /// In pt, this message translates to:
  /// **'Refeição salva'**
  String get nutri2_toast_meal_saved;

  /// No description provided for @nutri2_saved_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'MINHA NUTRIÇÃO'**
  String get nutri2_saved_eyebrow;

  /// No description provided for @nutri2_saved_title.
  ///
  /// In pt, this message translates to:
  /// **'Refeições Salvas'**
  String get nutri2_saved_title;

  /// No description provided for @nutri2_saved_search.
  ///
  /// In pt, this message translates to:
  /// **'Buscar refeição salva'**
  String get nutri2_saved_search;

  /// No description provided for @nutri2_saved_list.
  ///
  /// In pt, this message translates to:
  /// **'REFEIÇÕES CADASTRADAS'**
  String get nutri2_saved_list;

  /// No description provided for @nutri2_saved_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma refeição salva. Use \"⋯\" numa refeição do dia e \"Salvar como refeição\".'**
  String get nutri2_saved_empty;

  /// No description provided for @nutri2_saved_macros.
  ///
  /// In pt, this message translates to:
  /// **'P {p}g  ·  C {c}g  ·  G {f}g'**
  String nutri2_saved_macros(String p, String c, String f);

  /// No description provided for @nutri2_saved_detail_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'REFEIÇÃO SALVA'**
  String get nutri2_saved_detail_eyebrow;

  /// No description provided for @nutri2_saved_detail_sub.
  ///
  /// In pt, this message translates to:
  /// **'{desc}  ·  {count} alimentos'**
  String nutri2_saved_detail_sub(String desc, int count);

  /// No description provided for @nutri2_saved_items.
  ///
  /// In pt, this message translates to:
  /// **'ALIMENTOS DA REFEIÇÃO'**
  String get nutri2_saved_items;

  /// No description provided for @nutri2_saved_add.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONAR AO DIÁRIO'**
  String get nutri2_saved_add;

  /// No description provided for @nutri2_saved_confirm_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'CONFIRMAR ADIÇÃO'**
  String get nutri2_saved_confirm_eyebrow;

  /// No description provided for @nutri2_saved_confirm_title.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar refeição'**
  String get nutri2_saved_confirm_title;

  /// No description provided for @nutri2_saved_confirm_note.
  ///
  /// In pt, this message translates to:
  /// **'Os {count} alimentos serão adicionados ao diário.'**
  String nutri2_saved_confirm_note(int count);

  /// No description provided for @nutri2_saved_confirm_cta.
  ///
  /// In pt, this message translates to:
  /// **'CONFIRMAR ADIÇÃO'**
  String get nutri2_saved_confirm_cta;

  /// No description provided for @nutri2_back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get nutri2_back;

  /// No description provided for @nutri2_toast_saved_added.
  ///
  /// In pt, this message translates to:
  /// **'{count} alimentos adicionados ao {meal}'**
  String nutri2_toast_saved_added(int count, String meal);

  /// No description provided for @nutri2_create_unit_weight.
  ///
  /// In pt, this message translates to:
  /// **'PESO DE 1 UNIDADE'**
  String get nutri2_create_unit_weight;

  /// No description provided for @nutri2_create_unit_measure.
  ///
  /// In pt, this message translates to:
  /// **'UNIDADE DE MEDIDA'**
  String get nutri2_create_unit_measure;

  /// No description provided for @nutri2_create_unit_help.
  ///
  /// In pt, this message translates to:
  /// **'Informe o peso de 1 unidade. O BLDR usa esse valor para calcular automaticamente qualquer quantidade consumida.'**
  String get nutri2_create_unit_help;

  /// No description provided for @nutri2_create_unit_desc.
  ///
  /// In pt, this message translates to:
  /// **'DESCRIÇÃO DA UNIDADE · OPCIONAL'**
  String get nutri2_create_unit_desc;

  /// No description provided for @nutri2_create_unit_desc_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex: 1 ovo, 1 barra, 1 pote'**
  String get nutri2_create_unit_desc_hint;

  /// No description provided for @nutri2_create_need_unit.
  ///
  /// In pt, this message translates to:
  /// **'Informe o peso de 1 unidade'**
  String get nutri2_create_need_unit;

  /// No description provided for @nutri2_create_base_value_ml.
  ///
  /// In pt, this message translates to:
  /// **'100 ml   ·   FIXO'**
  String get nutri2_create_base_value_ml;

  /// No description provided for @nutri2_create_info_sub_ml.
  ///
  /// In pt, this message translates to:
  /// **'{name} · base de 100 ml'**
  String nutri2_create_info_sub_ml(String name);

  /// No description provided for @nutri2_per_ml.
  ///
  /// In pt, this message translates to:
  /// **'por {ml} ml'**
  String nutri2_per_ml(String ml);

  /// No description provided for @nutri2_unit_weight_ml.
  ///
  /// In pt, this message translates to:
  /// **'VOLUME DE 1 UNIDADE (ml)'**
  String get nutri2_unit_weight_ml;

  /// No description provided for @nutri2_food_meta_ml.
  ///
  /// In pt, this message translates to:
  /// **'{ml} ml  ·  P {p}g  ·  C {c}g  ·  G {f}g'**
  String nutri2_food_meta_ml(String ml, String p, String c, String f);

  /// No description provided for @nutri2_qty_kcal.
  ///
  /// In pt, this message translates to:
  /// **'{qty} · {kcal} kcal'**
  String nutri2_qty_kcal(String qty, String kcal);

  /// No description provided for @nutri2_country_title.
  ///
  /// In pt, this message translates to:
  /// **'BANCO DE ALIMENTOS'**
  String get nutri2_country_title;

  /// No description provided for @nutri2_country_br.
  ///
  /// In pt, this message translates to:
  /// **'Brasil'**
  String get nutri2_country_br;

  /// No description provided for @nutri2_country_us.
  ///
  /// In pt, this message translates to:
  /// **'Estados Unidos'**
  String get nutri2_country_us;

  /// No description provided for @nutri2_country_ca.
  ///
  /// In pt, this message translates to:
  /// **'Canadá'**
  String get nutri2_country_ca;

  /// No description provided for @nutri2_country_it.
  ///
  /// In pt, this message translates to:
  /// **'Itália'**
  String get nutri2_country_it;

  /// No description provided for @nutri2_country_a11y.
  ///
  /// In pt, this message translates to:
  /// **'Banco de alimentos: {country}'**
  String nutri2_country_a11y(String country);

  /// No description provided for @cat_int_baked.
  ///
  /// In pt, this message translates to:
  /// **'Panificados'**
  String get cat_int_baked;

  /// No description provided for @cat_int_beef.
  ///
  /// In pt, this message translates to:
  /// **'Carne bovina'**
  String get cat_int_beef;

  /// No description provided for @cat_int_beverages.
  ///
  /// In pt, this message translates to:
  /// **'Bebidas'**
  String get cat_int_beverages;

  /// No description provided for @cat_int_breakfast.
  ///
  /// In pt, this message translates to:
  /// **'Cereais matinais'**
  String get cat_int_breakfast;

  /// No description provided for @cat_int_grains.
  ///
  /// In pt, this message translates to:
  /// **'Grãos e massas'**
  String get cat_int_grains;

  /// No description provided for @cat_int_dairy.
  ///
  /// In pt, this message translates to:
  /// **'Laticínios e ovos'**
  String get cat_int_dairy;

  /// No description provided for @cat_int_fastfood.
  ///
  /// In pt, this message translates to:
  /// **'Fast food'**
  String get cat_int_fastfood;

  /// No description provided for @cat_int_fats.
  ///
  /// In pt, this message translates to:
  /// **'Gorduras e óleos'**
  String get cat_int_fats;

  /// No description provided for @cat_int_fish.
  ///
  /// In pt, this message translates to:
  /// **'Peixes e frutos do mar'**
  String get cat_int_fish;

  /// No description provided for @cat_int_fruits.
  ///
  /// In pt, this message translates to:
  /// **'Frutas e sucos'**
  String get cat_int_fruits;

  /// No description provided for @cat_int_lamb.
  ///
  /// In pt, this message translates to:
  /// **'Cordeiro, vitela e caça'**
  String get cat_int_lamb;

  /// No description provided for @cat_int_legumes.
  ///
  /// In pt, this message translates to:
  /// **'Leguminosas'**
  String get cat_int_legumes;

  /// No description provided for @cat_int_meals.
  ///
  /// In pt, this message translates to:
  /// **'Pratos e acompanhamentos'**
  String get cat_int_meals;

  /// No description provided for @cat_int_mixed.
  ///
  /// In pt, this message translates to:
  /// **'Pratos mistos'**
  String get cat_int_mixed;

  /// No description provided for @cat_int_nuts.
  ///
  /// In pt, this message translates to:
  /// **'Oleaginosas e sementes'**
  String get cat_int_nuts;

  /// No description provided for @cat_int_pork.
  ///
  /// In pt, this message translates to:
  /// **'Carne suína'**
  String get cat_int_pork;

  /// No description provided for @cat_int_poultry.
  ///
  /// In pt, this message translates to:
  /// **'Aves'**
  String get cat_int_poultry;

  /// No description provided for @cat_int_sausages.
  ///
  /// In pt, this message translates to:
  /// **'Embutidos e frios'**
  String get cat_int_sausages;

  /// No description provided for @cat_int_snacks.
  ///
  /// In pt, this message translates to:
  /// **'Petiscos'**
  String get cat_int_snacks;

  /// No description provided for @cat_int_soups.
  ///
  /// In pt, this message translates to:
  /// **'Sopas e molhos'**
  String get cat_int_soups;

  /// No description provided for @cat_int_spices.
  ///
  /// In pt, this message translates to:
  /// **'Temperos e ervas'**
  String get cat_int_spices;

  /// No description provided for @cat_int_sweets.
  ///
  /// In pt, this message translates to:
  /// **'Doces'**
  String get cat_int_sweets;

  /// No description provided for @cat_int_vegetables.
  ///
  /// In pt, this message translates to:
  /// **'Vegetais'**
  String get cat_int_vegetables;

  /// No description provided for @nutri2_saved_delete.
  ///
  /// In pt, this message translates to:
  /// **'EXCLUIR REFEIÇÃO'**
  String get nutri2_saved_delete;

  /// No description provided for @nutri2_saved_delete_title.
  ///
  /// In pt, this message translates to:
  /// **'Excluir refeição salva?'**
  String get nutri2_saved_delete_title;

  /// No description provided for @nutri2_saved_delete_msg.
  ///
  /// In pt, this message translates to:
  /// **'\"{name}\" sairá das suas refeições salvas. O diário não muda.'**
  String nutri2_saved_delete_msg(String name);

  /// No description provided for @nutri2_saved_delete_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get nutri2_saved_delete_confirm;

  /// No description provided for @nutri2_toast_saved_deleted.
  ///
  /// In pt, this message translates to:
  /// **'Refeição salva excluída'**
  String get nutri2_toast_saved_deleted;

  /// No description provided for @nutri2_toast_saved_delete_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível excluir a refeição'**
  String get nutri2_toast_saved_delete_error;

  /// No description provided for @nutri2_ml_note.
  ///
  /// In pt, this message translates to:
  /// **'1 ml ≈ 1 g (cálculo aproximado)'**
  String get nutri2_ml_note;

  /// No description provided for @nutri2_unit_weight_g.
  ///
  /// In pt, this message translates to:
  /// **'PESO DE 1 UNIDADE (g)'**
  String get nutri2_unit_weight_g;

  /// No description provided for @nav_minimized_semantics.
  ///
  /// In pt, this message translates to:
  /// **'Navegação, aba atual: {tab}'**
  String nav_minimized_semantics(String tab);

  /// No description provided for @nav_expand_hint.
  ///
  /// In pt, this message translates to:
  /// **'Toque duas vezes para expandir a navegação'**
  String get nav_expand_hint;

  /// No description provided for @home_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar a Home. Puxe para atualizar.'**
  String get home_load_error;

  /// No description provided for @nutri2_refresh_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível atualizar. Mostrando os últimos dados.'**
  String get nutri2_refresh_error;

  /// No description provided for @common_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os dados. Tente novamente.'**
  String get common_load_error;

  /// No description provided for @wlib_title.
  ///
  /// In pt, this message translates to:
  /// **'BIBLIOTECA DE TREINOS'**
  String get wlib_title;

  /// No description provided for @wlib_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Encontre seu próximo treino'**
  String get wlib_subtitle;

  /// No description provided for @wlib_count_available.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 ficha disponível} other{{count} fichas disponíveis}}'**
  String wlib_count_available(int count);

  /// No description provided for @wlib_count_filtered.
  ///
  /// In pt, this message translates to:
  /// **'{visible} de {total} fichas'**
  String wlib_count_filtered(int visible, int total);

  /// No description provided for @wlib_section_classic.
  ///
  /// In pt, this message translates to:
  /// **'Clássicos'**
  String get wlib_section_classic;

  /// No description provided for @wlib_section_goat.
  ///
  /// In pt, this message translates to:
  /// **'GOAT'**
  String get wlib_section_goat;

  /// No description provided for @wlib_section_home.
  ///
  /// In pt, this message translates to:
  /// **'Em casa'**
  String get wlib_section_home;

  /// No description provided for @wlib_tap_hint.
  ///
  /// In pt, this message translates to:
  /// **'Clique no card para ver detalhes'**
  String get wlib_tap_hint;

  /// No description provided for @wlib_goal_hypertrophy.
  ///
  /// In pt, this message translates to:
  /// **'Hipertrofia'**
  String get wlib_goal_hypertrophy;

  /// No description provided for @wlib_goal_strength.
  ///
  /// In pt, this message translates to:
  /// **'Força'**
  String get wlib_goal_strength;

  /// No description provided for @wlib_goal_conditioning.
  ///
  /// In pt, this message translates to:
  /// **'Condicionamento'**
  String get wlib_goal_conditioning;

  /// No description provided for @wlib_level_beginner.
  ///
  /// In pt, this message translates to:
  /// **'Iniciante'**
  String get wlib_level_beginner;

  /// No description provided for @wlib_level_intermediate.
  ///
  /// In pt, this message translates to:
  /// **'Intermediário'**
  String get wlib_level_intermediate;

  /// No description provided for @wlib_level_advanced.
  ///
  /// In pt, this message translates to:
  /// **'Avançado'**
  String get wlib_level_advanced;

  /// No description provided for @wlib_days_per_week.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia na semana} other{{count} dias na semana}}'**
  String wlib_days_per_week(int count);

  /// No description provided for @wlib_cycle_days.
  ///
  /// In pt, this message translates to:
  /// **'Ciclo de {count} dias'**
  String wlib_cycle_days(int count);

  /// No description provided for @wlib_split.
  ///
  /// In pt, this message translates to:
  /// **'Divisão {label}'**
  String wlib_split(String label);

  /// No description provided for @wlib_minutes.
  ///
  /// In pt, this message translates to:
  /// **'~{minutes}min'**
  String wlib_minutes(int minutes);

  /// No description provided for @wlib_filter_button.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar fichas'**
  String get wlib_filter_button;

  /// No description provided for @wlib_filter_active.
  ///
  /// In pt, this message translates to:
  /// **'Filtros ativos'**
  String get wlib_filter_active;

  /// No description provided for @wlib_back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get wlib_back;

  /// No description provided for @wlib_empty_title.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get wlib_empty_title;

  /// No description provided for @wlib_empty_body.
  ///
  /// In pt, this message translates to:
  /// **'As fichas da Biblioteca BLDR estão sendo preparadas.'**
  String get wlib_empty_body;

  /// No description provided for @wlib_error_title.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar a Biblioteca'**
  String get wlib_error_title;

  /// No description provided for @wlib_error_body.
  ///
  /// In pt, this message translates to:
  /// **'Verifique sua conexão e tente novamente.'**
  String get wlib_error_body;

  /// No description provided for @wlib_retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get wlib_retry;

  /// No description provided for @wlib_no_results_title.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma ficha com esses filtros'**
  String get wlib_no_results_title;

  /// No description provided for @wlib_clear_filters.
  ///
  /// In pt, this message translates to:
  /// **'Limpar filtros'**
  String get wlib_clear_filters;

  /// No description provided for @wlib_dev_badge.
  ///
  /// In pt, this message translates to:
  /// **'DEV'**
  String get wlib_dev_badge;

  /// No description provided for @wlib_card_open_hint.
  ///
  /// In pt, this message translates to:
  /// **'Abrir detalhes'**
  String get wlib_card_open_hint;

  /// No description provided for @wlib_filter_title.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar fichas'**
  String get wlib_filter_title;

  /// No description provided for @wlib_filter_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Refine sua busca'**
  String get wlib_filter_subtitle;

  /// No description provided for @wlib_filter_days.
  ///
  /// In pt, this message translates to:
  /// **'Dias por semana'**
  String get wlib_filter_days;

  /// No description provided for @wlib_filter_goal.
  ///
  /// In pt, this message translates to:
  /// **'Objetivo'**
  String get wlib_filter_goal;

  /// No description provided for @wlib_filter_level.
  ///
  /// In pt, this message translates to:
  /// **'Nível'**
  String get wlib_filter_level;

  /// No description provided for @wlib_filter_equipment.
  ///
  /// In pt, this message translates to:
  /// **'Equipamentos'**
  String get wlib_filter_equipment;

  /// No description provided for @wlib_equipment_all.
  ///
  /// In pt, this message translates to:
  /// **'Todos os equipamentos'**
  String get wlib_equipment_all;

  /// No description provided for @wlib_equipment_gym.
  ///
  /// In pt, this message translates to:
  /// **'Academia completa'**
  String get wlib_equipment_gym;

  /// No description provided for @wlib_equipment_home.
  ///
  /// In pt, this message translates to:
  /// **'Em casa / equipamentos limitados'**
  String get wlib_equipment_home;

  /// No description provided for @wlib_filter_clear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get wlib_filter_clear;

  /// No description provided for @wlib_filter_apply.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar filtros'**
  String get wlib_filter_apply;

  /// No description provided for @wlib_close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get wlib_close;

  /// No description provided for @wlib_no_results_body.
  ///
  /// In pt, this message translates to:
  /// **'Ajuste ou limpe os filtros para ver mais fichas.'**
  String get wlib_no_results_body;

  /// No description provided for @wlib_muscle_chest.
  ///
  /// In pt, this message translates to:
  /// **'Peito'**
  String get wlib_muscle_chest;

  /// No description provided for @wlib_muscle_back.
  ///
  /// In pt, this message translates to:
  /// **'Costas'**
  String get wlib_muscle_back;

  /// No description provided for @wlib_muscle_shoulders.
  ///
  /// In pt, this message translates to:
  /// **'Ombros'**
  String get wlib_muscle_shoulders;

  /// No description provided for @wlib_muscle_rear_delts.
  ///
  /// In pt, this message translates to:
  /// **'Posterior de ombro'**
  String get wlib_muscle_rear_delts;

  /// No description provided for @wlib_muscle_biceps.
  ///
  /// In pt, this message translates to:
  /// **'Bíceps'**
  String get wlib_muscle_biceps;

  /// No description provided for @wlib_muscle_triceps.
  ///
  /// In pt, this message translates to:
  /// **'Tríceps'**
  String get wlib_muscle_triceps;

  /// No description provided for @wlib_muscle_forearms.
  ///
  /// In pt, this message translates to:
  /// **'Antebraços'**
  String get wlib_muscle_forearms;

  /// No description provided for @wlib_muscle_quads.
  ///
  /// In pt, this message translates to:
  /// **'Quadríceps'**
  String get wlib_muscle_quads;

  /// No description provided for @wlib_muscle_hamstrings.
  ///
  /// In pt, this message translates to:
  /// **'Posteriores'**
  String get wlib_muscle_hamstrings;

  /// No description provided for @wlib_muscle_glutes.
  ///
  /// In pt, this message translates to:
  /// **'Glúteos'**
  String get wlib_muscle_glutes;

  /// No description provided for @wlib_muscle_calves.
  ///
  /// In pt, this message translates to:
  /// **'Panturrilhas'**
  String get wlib_muscle_calves;

  /// No description provided for @wlib_muscle_core.
  ///
  /// In pt, this message translates to:
  /// **'Core'**
  String get wlib_muscle_core;

  /// No description provided for @wlib_muscle_adductors.
  ///
  /// In pt, this message translates to:
  /// **'Adutores'**
  String get wlib_muscle_adductors;

  /// No description provided for @wlib_exercise_count.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 exercício} other{{count} exercícios}}'**
  String wlib_exercise_count(int count);

  /// No description provided for @wlib_how_to_use.
  ///
  /// In pt, this message translates to:
  /// **'Como usar essa ficha'**
  String get wlib_how_to_use;

  /// No description provided for @wlib_add_to_my_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar a Meus Treinos'**
  String get wlib_add_to_my_workouts;

  /// No description provided for @wlib_gif.
  ///
  /// In pt, this message translates to:
  /// **'GIF'**
  String get wlib_gif;

  /// No description provided for @wlib_gif_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Demonstração indisponível'**
  String get wlib_gif_unavailable;

  /// No description provided for @wlib_or.
  ///
  /// In pt, this message translates to:
  /// **'ou'**
  String get wlib_or;

  /// No description provided for @wlib_per_side.
  ///
  /// In pt, this message translates to:
  /// **'/lado'**
  String get wlib_per_side;

  /// No description provided for @wlib_rir.
  ///
  /// In pt, this message translates to:
  /// **'RIR {value}'**
  String wlib_rir(String value);

  /// No description provided for @wlib_warmup_sets.
  ///
  /// In pt, this message translates to:
  /// **'+{count} aquec.'**
  String wlib_warmup_sets(int count);

  /// No description provided for @wlib_seconds.
  ///
  /// In pt, this message translates to:
  /// **'{value}s'**
  String wlib_seconds(int value);

  /// No description provided for @wlib_minutes_short.
  ///
  /// In pt, this message translates to:
  /// **'{value}min'**
  String wlib_minutes_short(int value);

  /// No description provided for @wlib_muscles_worked.
  ///
  /// In pt, this message translates to:
  /// **'Músculos trabalhados'**
  String get wlib_muscles_worked;

  /// No description provided for @wlib_primary.
  ///
  /// In pt, this message translates to:
  /// **'Primários'**
  String get wlib_primary;

  /// No description provided for @wlib_secondary.
  ///
  /// In pt, this message translates to:
  /// **'Secundários'**
  String get wlib_secondary;

  /// No description provided for @wlib_open_muscle_map.
  ///
  /// In pt, this message translates to:
  /// **'Ver músculos trabalhados'**
  String get wlib_open_muscle_map;

  /// No description provided for @wlib_equipment_label_gym.
  ///
  /// In pt, this message translates to:
  /// **'Academia'**
  String get wlib_equipment_label_gym;

  /// No description provided for @wlib_equipment_label_bodyweight.
  ///
  /// In pt, this message translates to:
  /// **'Peso corporal'**
  String get wlib_equipment_label_bodyweight;

  /// No description provided for @wlib_equipment_label_dumbbells.
  ///
  /// In pt, this message translates to:
  /// **'Halteres'**
  String get wlib_equipment_label_dumbbells;

  /// No description provided for @wlib_equipment_label_bands.
  ///
  /// In pt, this message translates to:
  /// **'Elásticos'**
  String get wlib_equipment_label_bands;

  /// No description provided for @wlib_edition_adapted.
  ///
  /// In pt, this message translates to:
  /// **'Adaptada'**
  String get wlib_edition_adapted;

  /// No description provided for @wlib_edition_historical.
  ///
  /// In pt, this message translates to:
  /// **'Histórica'**
  String get wlib_edition_historical;

  /// No description provided for @wlib_editions_title.
  ///
  /// In pt, this message translates to:
  /// **'Edições'**
  String get wlib_editions_title;

  /// No description provided for @wlib_edition_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'indisponível'**
  String get wlib_edition_unavailable;

  /// No description provided for @wlib_edition_select_hint.
  ///
  /// In pt, this message translates to:
  /// **'Trocar edição'**
  String get wlib_edition_select_hint;

  /// No description provided for @wlib_edition_adapted_desc.
  ///
  /// In pt, this message translates to:
  /// **'Ajustada pela BLDR para treino atual.'**
  String get wlib_edition_adapted_desc;

  /// No description provided for @wlib_edition_historical_desc.
  ///
  /// In pt, this message translates to:
  /// **'Como documentada na época.'**
  String get wlib_edition_historical_desc;

  /// No description provided for @wlib_references.
  ///
  /// In pt, this message translates to:
  /// **'Referências'**
  String get wlib_references;

  /// No description provided for @wlib_source_documented.
  ///
  /// In pt, this message translates to:
  /// **'Documentada'**
  String get wlib_source_documented;

  /// No description provided for @wlib_source_editorial.
  ///
  /// In pt, this message translates to:
  /// **'Reconstrução editorial'**
  String get wlib_source_editorial;

  /// No description provided for @wlib_source_adaptation.
  ///
  /// In pt, this message translates to:
  /// **'Adaptação BLDR'**
  String get wlib_source_adaptation;

  /// No description provided for @wlib_source_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Fonte indisponível'**
  String get wlib_source_unavailable;

  /// No description provided for @wlib_source_primary.
  ///
  /// In pt, this message translates to:
  /// **'Fonte primária'**
  String get wlib_source_primary;

  /// No description provided for @wlib_source_secondary.
  ///
  /// In pt, this message translates to:
  /// **'Fonte secundária'**
  String get wlib_source_secondary;

  /// No description provided for @wlib_source_editorial_kind.
  ///
  /// In pt, this message translates to:
  /// **'Editorial'**
  String get wlib_source_editorial_kind;

  /// No description provided for @wlib_selected.
  ///
  /// In pt, this message translates to:
  /// **'Selecionada'**
  String get wlib_selected;

  /// No description provided for @wlib_import_added.
  ///
  /// In pt, this message translates to:
  /// **'Adicionada'**
  String get wlib_import_added;

  /// No description provided for @wlib_import_add_again.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar novamente'**
  String get wlib_import_add_again;

  /// No description provided for @wlib_import_adding.
  ///
  /// In pt, this message translates to:
  /// **'Adicionando…'**
  String get wlib_import_adding;

  /// No description provided for @wlib_import_success.
  ///
  /// In pt, this message translates to:
  /// **'Ficha adicionada a Meus Treinos'**
  String get wlib_import_success;

  /// No description provided for @wlib_import_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível adicionar a ficha'**
  String get wlib_import_error;

  /// No description provided for @wlib_import_dup_title.
  ///
  /// In pt, this message translates to:
  /// **'Ficha já adicionada'**
  String get wlib_import_dup_title;

  /// No description provided for @wlib_import_dup_message.
  ///
  /// In pt, this message translates to:
  /// **'Você já adicionou esta ficha. Adicionar uma nova cópia independente?'**
  String get wlib_import_dup_message;

  /// No description provided for @wlib_import_dup_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar cópia'**
  String get wlib_import_dup_confirm;

  /// No description provided for @wlib_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get wlib_cancel;

  /// No description provided for @wlib_import_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Edição indisponível'**
  String get wlib_import_unavailable;

  /// No description provided for @wlib_import_incompatible.
  ///
  /// In pt, this message translates to:
  /// **'Em breve em Meus Treinos'**
  String get wlib_import_incompatible;

  /// No description provided for @wlib_import_incompatible_hint.
  ///
  /// In pt, this message translates to:
  /// **'Esta ficha usa recursos que Meus Treinos ainda não suporta.'**
  String get wlib_import_incompatible_hint;

  /// No description provided for @wlib_import_unavailable_hint.
  ///
  /// In pt, this message translates to:
  /// **'Selecione uma edição disponível.'**
  String get wlib_import_unavailable_hint;

  /// No description provided for @wlib_added_badge.
  ///
  /// In pt, this message translates to:
  /// **'ADICIONADA'**
  String get wlib_added_badge;

  /// No description provided for @pv2_title.
  ///
  /// In pt, this message translates to:
  /// **'Meu Perfil'**
  String get pv2_title;

  /// No description provided for @pv2_followers.
  ///
  /// In pt, this message translates to:
  /// **'Seguidores'**
  String get pv2_followers;

  /// No description provided for @pv2_following.
  ///
  /// In pt, this message translates to:
  /// **'Seguindo'**
  String get pv2_following;

  /// No description provided for @pv2_unit_workouts.
  ///
  /// In pt, this message translates to:
  /// **'treinos'**
  String get pv2_unit_workouts;

  /// No description provided for @pv2_unit_time.
  ///
  /// In pt, this message translates to:
  /// **'tempo'**
  String get pv2_unit_time;

  /// No description provided for @pv2_unit_days.
  ///
  /// In pt, this message translates to:
  /// **'dias'**
  String get pv2_unit_days;

  /// No description provided for @pv2_unit_achievements.
  ///
  /// In pt, this message translates to:
  /// **'conquistas'**
  String get pv2_unit_achievements;

  /// No description provided for @pv2_hours.
  ///
  /// In pt, this message translates to:
  /// **'{n}h'**
  String pv2_hours(int n);

  /// No description provided for @pv2_progress.
  ///
  /// In pt, this message translates to:
  /// **'SEU PROGRESSO'**
  String get pv2_progress;

  /// No description provided for @pv2_see_all.
  ///
  /// In pt, this message translates to:
  /// **'Ver tudo →'**
  String get pv2_see_all;

  /// No description provided for @pv2_weight_30d.
  ///
  /// In pt, this message translates to:
  /// **'PESO · ÚLTIMOS 30 DIAS'**
  String get pv2_weight_30d;

  /// No description provided for @pv2_weight_value.
  ///
  /// In pt, this message translates to:
  /// **'{v} kg'**
  String pv2_weight_value(String v);

  /// No description provided for @pv2_weight_empty.
  ///
  /// In pt, this message translates to:
  /// **'Registre seu peso para ver a evolução.'**
  String get pv2_weight_empty;

  /// No description provided for @pv2_bldr_progression.
  ///
  /// In pt, this message translates to:
  /// **'PROGRESSÃO BLDR'**
  String get pv2_bldr_progression;

  /// No description provided for @pv2_level.
  ///
  /// In pt, this message translates to:
  /// **'Nível {n}'**
  String pv2_level(int n);

  /// No description provided for @pv2_rank.
  ///
  /// In pt, this message translates to:
  /// **'#{n} no ranking'**
  String pv2_rank(int n);

  /// No description provided for @pv2_xp.
  ///
  /// In pt, this message translates to:
  /// **'{xp} XP'**
  String pv2_xp(String xp);

  /// No description provided for @pv2_achievements.
  ///
  /// In pt, this message translates to:
  /// **'CONQUISTAS'**
  String get pv2_achievements;

  /// No description provided for @pv2_achievements_count.
  ///
  /// In pt, this message translates to:
  /// **'{a}/{b} →'**
  String pv2_achievements_count(int a, int b);

  /// No description provided for @pv2_achievements_empty.
  ///
  /// In pt, this message translates to:
  /// **'Suas conquistas aparecem aqui.'**
  String get pv2_achievements_empty;

  /// No description provided for @pv2_consistency.
  ///
  /// In pt, this message translates to:
  /// **'CONSISTÊNCIA'**
  String get pv2_consistency;

  /// No description provided for @pv2_streak_days.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{0 dias} =1{1 dia} other{{n} dias}}'**
  String pv2_streak_days(int n);

  /// No description provided for @pv2_best.
  ///
  /// In pt, this message translates to:
  /// **'Melhor {n}'**
  String pv2_best(int n);

  /// No description provided for @pv2_best_lower.
  ///
  /// In pt, this message translates to:
  /// **'Melhor {n}+'**
  String pv2_best_lower(int n);

  /// No description provided for @pv2_wd_1.
  ///
  /// In pt, this message translates to:
  /// **'S'**
  String get pv2_wd_1;

  /// No description provided for @pv2_wd_2.
  ///
  /// In pt, this message translates to:
  /// **'T'**
  String get pv2_wd_2;

  /// No description provided for @pv2_wd_3.
  ///
  /// In pt, this message translates to:
  /// **'Q'**
  String get pv2_wd_3;

  /// No description provided for @pv2_wd_4.
  ///
  /// In pt, this message translates to:
  /// **'Q'**
  String get pv2_wd_4;

  /// No description provided for @pv2_wd_5.
  ///
  /// In pt, this message translates to:
  /// **'S'**
  String get pv2_wd_5;

  /// No description provided for @pv2_wd_6.
  ///
  /// In pt, this message translates to:
  /// **'S'**
  String get pv2_wd_6;

  /// No description provided for @pv2_wd_7.
  ///
  /// In pt, this message translates to:
  /// **'D'**
  String get pv2_wd_7;

  /// No description provided for @pv2_day_done.
  ///
  /// In pt, this message translates to:
  /// **'{day}: treinou'**
  String pv2_day_done(String day);

  /// No description provided for @pv2_day_missed.
  ///
  /// In pt, this message translates to:
  /// **'{day}: sem treino'**
  String pv2_day_missed(String day);

  /// No description provided for @pv2_edit_label.
  ///
  /// In pt, this message translates to:
  /// **'Editar perfil'**
  String get pv2_edit_label;

  /// No description provided for @pv2_settings_label.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get pv2_settings_label;

  /// No description provided for @pv2_share_label.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar perfil'**
  String get pv2_share_label;

  /// No description provided for @pv2_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar seu perfil.'**
  String get pv2_load_error;

  /// No description provided for @pv2_section_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar esta seção.'**
  String get pv2_section_error;

  /// No description provided for @pv2_followers_title.
  ///
  /// In pt, this message translates to:
  /// **'Seguidores'**
  String get pv2_followers_title;

  /// No description provided for @pv2_following_title.
  ///
  /// In pt, this message translates to:
  /// **'Seguindo'**
  String get pv2_following_title;

  /// No description provided for @pv2_follow_empty_followers.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém segue você ainda.'**
  String get pv2_follow_empty_followers;

  /// No description provided for @pv2_follow_empty_following.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não segue ninguém.'**
  String get pv2_follow_empty_following;

  /// No description provided for @pv2_follow_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Lista indisponível no momento.'**
  String get pv2_follow_unavailable;

  /// No description provided for @pv2_share_title.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar perfil'**
  String get pv2_share_title;

  /// No description provided for @pv2_share_card.
  ///
  /// In pt, this message translates to:
  /// **'Card do perfil'**
  String get pv2_share_card;

  /// No description provided for @pv2_share_card_sub.
  ///
  /// In pt, this message translates to:
  /// **'Imagem com seus números'**
  String get pv2_share_card_sub;

  /// No description provided for @pv2_share_text.
  ///
  /// In pt, this message translates to:
  /// **'Convite em texto'**
  String get pv2_share_text;

  /// No description provided for @pv2_share_text_sub.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem para chamar amigos'**
  String get pv2_share_text_sub;

  /// No description provided for @pv2_share_message.
  ///
  /// In pt, this message translates to:
  /// **'Confira meu perfil do BLDR!\n\nJunte-se à comunidade BLDR CLUB!'**
  String get pv2_share_message;

  /// No description provided for @pv2_share_subject.
  ///
  /// In pt, this message translates to:
  /// **'Perfil BLDR de {name}'**
  String pv2_share_subject(String name);

  /// No description provided for @pv2_share_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar o card.'**
  String get pv2_share_error;

  /// No description provided for @pv2_share_preview.
  ///
  /// In pt, this message translates to:
  /// **'Prévia do card'**
  String get pv2_share_preview;

  /// No description provided for @pv2_share_send.
  ///
  /// In pt, this message translates to:
  /// **'COMPARTILHAR'**
  String get pv2_share_send;

  /// No description provided for @pv2_card_level.
  ///
  /// In pt, this message translates to:
  /// **'NÍVEL {n}'**
  String pv2_card_level(int n);

  /// No description provided for @pv2_card_footer.
  ///
  /// In pt, this message translates to:
  /// **'bldrapp.com.br'**
  String get pv2_card_footer;

  /// No description provided for @pv2_edit_title.
  ///
  /// In pt, this message translates to:
  /// **'Editar perfil'**
  String get pv2_edit_title;

  /// No description provided for @pv2_edit_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Atualize como seu perfil aparece no BLDR'**
  String get pv2_edit_subtitle;

  /// No description provided for @pv2_edit_change_photo.
  ///
  /// In pt, this message translates to:
  /// **'Alterar foto'**
  String get pv2_edit_change_photo;

  /// No description provided for @pv2_edit_photo_camera.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get pv2_edit_photo_camera;

  /// No description provided for @pv2_edit_photo_gallery.
  ///
  /// In pt, this message translates to:
  /// **'Escolher da galeria'**
  String get pv2_edit_photo_gallery;

  /// No description provided for @pv2_edit_photo_remove.
  ///
  /// In pt, this message translates to:
  /// **'Remover foto'**
  String get pv2_edit_photo_remove;

  /// No description provided for @pv2_edit_photo_sub.
  ///
  /// In pt, this message translates to:
  /// **'A foto aparece no seu perfil'**
  String get pv2_edit_photo_sub;

  /// No description provided for @pv2_edit_name.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get pv2_edit_name;

  /// No description provided for @pv2_edit_username.
  ///
  /// In pt, this message translates to:
  /// **'Username'**
  String get pv2_edit_username;

  /// No description provided for @pv2_edit_bio.
  ///
  /// In pt, this message translates to:
  /// **'Bio'**
  String get pv2_edit_bio;

  /// No description provided for @pv2_edit_bio_hint.
  ///
  /// In pt, this message translates to:
  /// **'Conte em poucas palavras quem você é'**
  String get pv2_edit_bio_hint;

  /// No description provided for @pv2_edit_bio_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'A bio fica disponível após a próxima atualização do servidor.'**
  String get pv2_edit_bio_unavailable;

  /// No description provided for @pv2_edit_counter.
  ///
  /// In pt, this message translates to:
  /// **'{n} / {max}'**
  String pv2_edit_counter(int n, int max);

  /// No description provided for @pv2_edit_username_taken.
  ///
  /// In pt, this message translates to:
  /// **'Username já em uso'**
  String get pv2_edit_username_taken;

  /// No description provided for @pv2_edit_username_ok.
  ///
  /// In pt, this message translates to:
  /// **'Username disponível'**
  String get pv2_edit_username_ok;

  /// No description provided for @pv2_edit_username_checking.
  ///
  /// In pt, this message translates to:
  /// **'Verificando…'**
  String get pv2_edit_username_checking;

  /// No description provided for @pv2_edit_username_invalid.
  ///
  /// In pt, this message translates to:
  /// **'Use 3 a 30 letras minúsculas, números, ponto ou _'**
  String get pv2_edit_username_invalid;

  /// No description provided for @pv2_edit_name_invalid.
  ///
  /// In pt, this message translates to:
  /// **'Informe um nome com pelo menos 2 letras'**
  String get pv2_edit_name_invalid;

  /// No description provided for @pv2_edit_info_title.
  ///
  /// In pt, this message translates to:
  /// **'PERFIL'**
  String get pv2_edit_info_title;

  /// No description provided for @pv2_edit_info_1.
  ///
  /// In pt, this message translates to:
  /// **'Nome e username aparecem no seu perfil público.'**
  String get pv2_edit_info_1;

  /// No description provided for @pv2_edit_info_2.
  ///
  /// In pt, this message translates to:
  /// **'Você poderá alterar esses dados novamente quando quiser.'**
  String get pv2_edit_info_2;

  /// No description provided for @pv2_edit_save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar alterações'**
  String get pv2_edit_save;

  /// No description provided for @pv2_edit_saved.
  ///
  /// In pt, this message translates to:
  /// **'Perfil atualizado'**
  String get pv2_edit_saved;

  /// No description provided for @pv2_edit_discard_title.
  ///
  /// In pt, this message translates to:
  /// **'Descartar alterações?'**
  String get pv2_edit_discard_title;

  /// No description provided for @pv2_edit_discard_msg.
  ///
  /// In pt, this message translates to:
  /// **'As alterações que você fez não foram salvas.'**
  String get pv2_edit_discard_msg;

  /// No description provided for @pv2_edit_discard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get pv2_edit_discard;

  /// No description provided for @pv2_edit_keep.
  ///
  /// In pt, this message translates to:
  /// **'Continuar editando'**
  String get pv2_edit_keep;

  /// No description provided for @pv2_edit_photo_updated.
  ///
  /// In pt, this message translates to:
  /// **'Foto atualizada'**
  String get pv2_edit_photo_updated;

  /// No description provided for @pv2_edit_photo_removed.
  ///
  /// In pt, this message translates to:
  /// **'Foto removida'**
  String get pv2_edit_photo_removed;

  /// No description provided for @pv2_edit_photo_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível acessar a foto.'**
  String get pv2_edit_photo_error;

  /// No description provided for @pv2_settings_title.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get pv2_settings_title;

  /// No description provided for @pv2_settings_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua conta, preferências e conexões'**
  String get pv2_settings_subtitle;

  /// No description provided for @pv2_settings_account.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get pv2_settings_account;

  /// No description provided for @pv2_settings_preferences.
  ///
  /// In pt, this message translates to:
  /// **'Preferências'**
  String get pv2_settings_preferences;

  /// No description provided for @pv2_settings_training.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get pv2_settings_training;

  /// No description provided for @pv2_settings_connections.
  ///
  /// In pt, this message translates to:
  /// **'Conexões'**
  String get pv2_settings_connections;

  /// No description provided for @pv2_settings_support.
  ///
  /// In pt, this message translates to:
  /// **'Suporte'**
  String get pv2_settings_support;

  /// No description provided for @pv2_settings_legal.
  ///
  /// In pt, this message translates to:
  /// **'Legal'**
  String get pv2_settings_legal;

  /// No description provided for @pv2_settings_danger.
  ///
  /// In pt, this message translates to:
  /// **'Zona Crítica'**
  String get pv2_settings_danger;

  /// No description provided for @pv2_settings_plan.
  ///
  /// In pt, this message translates to:
  /// **'Plano e assinatura'**
  String get pv2_settings_plan;

  /// No description provided for @pv2_settings_notifications.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get pv2_settings_notifications;

  /// No description provided for @pv2_settings_language.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get pv2_settings_language;

  /// No description provided for @pv2_settings_privacy.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get pv2_settings_privacy;

  /// No description provided for @pv2_settings_privacy_sub.
  ///
  /// In pt, this message translates to:
  /// **'Nome, foto e visibilidade'**
  String get pv2_settings_privacy_sub;

  /// No description provided for @pv2_settings_onboarding.
  ///
  /// In pt, this message translates to:
  /// **'Onboarding'**
  String get pv2_settings_onboarding;

  /// No description provided for @pv2_settings_onboarding_sub.
  ///
  /// In pt, this message translates to:
  /// **'Atualize seu onboarding'**
  String get pv2_settings_onboarding_sub;

  /// No description provided for @pv2_settings_goals.
  ///
  /// In pt, this message translates to:
  /// **'Metas'**
  String get pv2_settings_goals;

  /// No description provided for @pv2_settings_goals_sub.
  ///
  /// In pt, this message translates to:
  /// **'Peso, calorias e macros'**
  String get pv2_settings_goals_sub;

  /// No description provided for @pv2_settings_integrations.
  ///
  /// In pt, this message translates to:
  /// **'Integrações'**
  String get pv2_settings_integrations;

  /// No description provided for @pv2_settings_report.
  ///
  /// In pt, this message translates to:
  /// **'Relatar problema'**
  String get pv2_settings_report;

  /// No description provided for @pv2_settings_suggest.
  ///
  /// In pt, this message translates to:
  /// **'Sugerir funcionalidade'**
  String get pv2_settings_suggest;

  /// No description provided for @pv2_settings_feedback.
  ///
  /// In pt, this message translates to:
  /// **'Enviar feedback'**
  String get pv2_settings_feedback;

  /// No description provided for @pv2_settings_help.
  ///
  /// In pt, this message translates to:
  /// **'Central de ajuda'**
  String get pv2_settings_help;

  /// No description provided for @pv2_settings_policy.
  ///
  /// In pt, this message translates to:
  /// **'Política de Privacidade'**
  String get pv2_settings_policy;

  /// No description provided for @pv2_settings_terms.
  ///
  /// In pt, this message translates to:
  /// **'Termos de Uso'**
  String get pv2_settings_terms;

  /// No description provided for @pv2_settings_sign_out.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get pv2_settings_sign_out;

  /// No description provided for @pv2_settings_delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir conta'**
  String get pv2_settings_delete;

  /// No description provided for @pv2_settings_version.
  ///
  /// In pt, this message translates to:
  /// **'versão {v}'**
  String pv2_settings_version(String v);

  /// No description provided for @pv2_settings_free.
  ///
  /// In pt, this message translates to:
  /// **'Gratuito'**
  String get pv2_settings_free;

  /// No description provided for @pv2_settings_sign_out_title.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta?'**
  String get pv2_settings_sign_out_title;

  /// No description provided for @pv2_settings_sign_out_msg.
  ///
  /// In pt, this message translates to:
  /// **'Você poderá entrar de novo quando quiser.'**
  String get pv2_settings_sign_out_msg;

  /// No description provided for @pv2_settings_delete_title.
  ///
  /// In pt, this message translates to:
  /// **'Excluir sua conta?'**
  String get pv2_settings_delete_title;

  /// No description provided for @pv2_settings_delete_msg.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados e seu histórico serão apagados de forma permanente. Assinaturas da App Store precisam ser canceladas nos Ajustes do iPhone.'**
  String get pv2_settings_delete_msg;

  /// No description provided for @pv2_settings_delete_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get pv2_settings_delete_confirm;

  /// No description provided for @pv2_settings_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get pv2_settings_cancel;

  /// No description provided for @pv2_settings_sign_out_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível sair. Tente de novo.'**
  String get pv2_settings_sign_out_error;

  /// No description provided for @pv2_settings_delete_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível excluir a conta. Tente de novo.'**
  String get pv2_settings_delete_error;

  /// No description provided for @pv2_plan_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Plano e assinatura'**
  String get pv2_plan_sheet_title;

  /// No description provided for @pv2_plan_upgrade.
  ///
  /// In pt, this message translates to:
  /// **'Assinar o BLDR CLUB'**
  String get pv2_plan_upgrade;

  /// No description provided for @pv2_plan_upgrade_sub.
  ///
  /// In pt, this message translates to:
  /// **'Treinos, HAVOK e comunidade completos'**
  String get pv2_plan_upgrade_sub;

  /// No description provided for @pv2_plan_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar assinatura'**
  String get pv2_plan_cancel;

  /// No description provided for @pv2_plan_cancel_sub.
  ///
  /// In pt, this message translates to:
  /// **'Veja como cancelar'**
  String get pv2_plan_cancel_sub;

  /// No description provided for @pv2_plan_cancel_info.
  ///
  /// In pt, this message translates to:
  /// **'Para cancelar, escreva para contato@bldrapp.com.br. Assinaturas da App Store são canceladas em Ajustes > Apple ID > Assinaturas.'**
  String get pv2_plan_cancel_info;

  /// No description provided for @pv2_notif_title.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get pv2_notif_title;

  /// No description provided for @pv2_notif_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha quais avisos você quer receber.'**
  String get pv2_notif_subtitle;

  /// No description provided for @pv2_notif_all.
  ///
  /// In pt, this message translates to:
  /// **'Todas as notificações'**
  String get pv2_notif_all;

  /// No description provided for @pv2_notif_all_sub.
  ///
  /// In pt, this message translates to:
  /// **'Desligar pausa os avisos opcionais e guarda suas escolhas'**
  String get pv2_notif_all_sub;

  /// No description provided for @pv2_notif_workout.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes de treino'**
  String get pv2_notif_workout;

  /// No description provided for @pv2_notif_rest.
  ///
  /// In pt, this message translates to:
  /// **'Descanso e timers'**
  String get pv2_notif_rest;

  /// No description provided for @pv2_notif_progress.
  ///
  /// In pt, this message translates to:
  /// **'Progresso e conquistas'**
  String get pv2_notif_progress;

  /// No description provided for @pv2_notif_community.
  ///
  /// In pt, this message translates to:
  /// **'Comunidade'**
  String get pv2_notif_community;

  /// No description provided for @pv2_notif_hydration.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes de Hidratação'**
  String get pv2_notif_hydration;

  /// No description provided for @pv2_notif_havok.
  ///
  /// In pt, this message translates to:
  /// **'Havok'**
  String get pv2_notif_havok;

  /// No description provided for @pv2_notif_system.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes do sistema'**
  String get pv2_notif_system;

  /// No description provided for @pv2_notif_system_sub.
  ///
  /// In pt, this message translates to:
  /// **'Gerencie permissões de notificações'**
  String get pv2_notif_system_sub;

  /// No description provided for @pv2_notif_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'As categorias ficam disponíveis após a próxima atualização do servidor.'**
  String get pv2_notif_unavailable;

  /// No description provided for @pv2_notif_blocked.
  ///
  /// In pt, this message translates to:
  /// **'As notificações estão bloqueadas nos ajustes do aparelho.'**
  String get pv2_notif_blocked;

  /// No description provided for @pv2_notif_open_settings.
  ///
  /// In pt, this message translates to:
  /// **'Abrir ajustes'**
  String get pv2_notif_open_settings;

  /// No description provided for @pv2_notif_on.
  ///
  /// In pt, this message translates to:
  /// **'Ativadas'**
  String get pv2_notif_on;

  /// No description provided for @pv2_notif_off.
  ///
  /// In pt, this message translates to:
  /// **'Desativadas'**
  String get pv2_notif_off;

  /// No description provided for @pv2_lang_title.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get pv2_lang_title;

  /// No description provided for @pv2_lang_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Selecione o idioma usado no BLDR.'**
  String get pv2_lang_subtitle;

  /// No description provided for @pv2_integrations_title.
  ///
  /// In pt, this message translates to:
  /// **'Integrações'**
  String get pv2_integrations_title;

  /// No description provided for @pv2_integrations_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Wearables e apps conectados'**
  String get pv2_integrations_subtitle;

  /// No description provided for @pv2_integrations_whoop_connected.
  ///
  /// In pt, this message translates to:
  /// **'Conectado · dados sincronizados'**
  String get pv2_integrations_whoop_connected;

  /// No description provided for @pv2_integrations_whoop_connect.
  ///
  /// In pt, this message translates to:
  /// **'Conecte para sincronizar recovery e strain'**
  String get pv2_integrations_whoop_connect;

  /// No description provided for @pv2_integrations_disconnect.
  ///
  /// In pt, this message translates to:
  /// **'Desconectar'**
  String get pv2_integrations_disconnect;

  /// No description provided for @pv2_integrations_health_connected.
  ///
  /// In pt, this message translates to:
  /// **'FC, calorias e treinos sincronizados'**
  String get pv2_integrations_health_connected;

  /// No description provided for @pv2_integrations_health_connect.
  ///
  /// In pt, this message translates to:
  /// **'Conecte para sincronizar FC e calorias'**
  String get pv2_integrations_health_connect;

  /// No description provided for @pv2_integrations_soon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get pv2_integrations_soon;

  /// No description provided for @pv2_integrations_others.
  ///
  /// In pt, this message translates to:
  /// **'Outros relógios'**
  String get pv2_integrations_others;

  /// No description provided for @pv2_privacy_title.
  ///
  /// In pt, this message translates to:
  /// **'Privacidade'**
  String get pv2_privacy_title;

  /// No description provided for @pv2_privacy_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Controle o que aparece para a comunidade'**
  String get pv2_privacy_subtitle;

  /// No description provided for @pv2_help_title.
  ///
  /// In pt, this message translates to:
  /// **'Central de ajuda'**
  String get pv2_help_title;

  /// No description provided for @pv2_help_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Fale com o time BLDR'**
  String get pv2_help_subtitle;

  /// No description provided for @pv2_help_email.
  ///
  /// In pt, this message translates to:
  /// **'Enviar e-mail'**
  String get pv2_help_email;

  /// No description provided for @pv2_help_email_sub.
  ///
  /// In pt, this message translates to:
  /// **'suporte@bldrapp.com.br'**
  String get pv2_help_email_sub;

  /// No description provided for @pv2_help_email_error.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum app de e-mail disponível. Escreva para suporte@bldrapp.com.br.'**
  String get pv2_help_email_error;

  /// No description provided for @pv2_saved.
  ///
  /// In pt, this message translates to:
  /// **'Preferência salva'**
  String get pv2_saved;

  /// No description provided for @pv2_goals_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Peso, calorias e macronutrientes'**
  String get pv2_goals_subtitle;

  /// No description provided for @pv2_goals_current_sub.
  ///
  /// In pt, this message translates to:
  /// **'Registrado em Progresso'**
  String get pv2_goals_current_sub;

  /// No description provided for @pv2_goals_target_sub.
  ///
  /// In pt, this message translates to:
  /// **'Meta corporal'**
  String get pv2_goals_target_sub;

  /// No description provided for @pv2_goals_pace_light.
  ///
  /// In pt, this message translates to:
  /// **'Leve'**
  String get pv2_goals_pace_light;

  /// No description provided for @pv2_goals_pace_moderate.
  ///
  /// In pt, this message translates to:
  /// **'Moderado'**
  String get pv2_goals_pace_moderate;

  /// No description provided for @pv2_goals_pace_aggressive.
  ///
  /// In pt, this message translates to:
  /// **'Agressivo'**
  String get pv2_goals_pace_aggressive;

  /// No description provided for @pv2_goals_custom_sub.
  ///
  /// In pt, this message translates to:
  /// **'Definida por você'**
  String get pv2_goals_custom_sub;

  /// No description provided for @pv2_goals_edit_target_title.
  ///
  /// In pt, this message translates to:
  /// **'Editar peso alvo'**
  String get pv2_goals_edit_target_title;

  /// No description provided for @pv2_goals_edit_target_sub.
  ///
  /// In pt, this message translates to:
  /// **'Defina o peso que você deseja alcançar.'**
  String get pv2_goals_edit_target_sub;

  /// No description provided for @pv2_goals_edit_target_label.
  ///
  /// In pt, this message translates to:
  /// **'PESO ALVO'**
  String get pv2_goals_edit_target_label;

  /// No description provided for @pv2_goals_edit_target_help.
  ///
  /// In pt, this message translates to:
  /// **'Use um valor realista para acompanhar sua evolução.'**
  String get pv2_goals_edit_target_help;

  /// No description provided for @pv2_goals_edit_cal_title.
  ///
  /// In pt, this message translates to:
  /// **'Editar meta calórica'**
  String get pv2_goals_edit_cal_title;

  /// No description provided for @pv2_goals_edit_cal_sub.
  ///
  /// In pt, this message translates to:
  /// **'Sua meta atual foi calculada pelo HAVOK.'**
  String get pv2_goals_edit_cal_sub;

  /// No description provided for @pv2_goals_edit_cal_sub_custom.
  ///
  /// In pt, this message translates to:
  /// **'Sua meta atual foi definida por você.'**
  String get pv2_goals_edit_cal_sub_custom;

  /// No description provided for @pv2_goals_edit_cal_label.
  ///
  /// In pt, this message translates to:
  /// **'META DIÁRIA'**
  String get pv2_goals_edit_cal_label;

  /// No description provided for @pv2_goals_edit_cal_help.
  ///
  /// In pt, this message translates to:
  /// **'Ao definir uma meta manual, a recomendação do HAVOK será substituída.'**
  String get pv2_goals_edit_cal_help;

  /// No description provided for @pv2_goals_use_havok.
  ///
  /// In pt, this message translates to:
  /// **'Usar recomendação do HAVOK'**
  String get pv2_goals_use_havok;

  /// No description provided for @pv2_goals_edit_macro_title.
  ///
  /// In pt, this message translates to:
  /// **'Editar {macro}'**
  String pv2_goals_edit_macro_title(String macro);

  /// No description provided for @pv2_goals_edit_macro_sub.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade diária em gramas.'**
  String get pv2_goals_edit_macro_sub;

  /// No description provided for @pv2_goals_edit_macro_label.
  ///
  /// In pt, this message translates to:
  /// **'GRAMAS POR DIA'**
  String get pv2_goals_edit_macro_label;

  /// No description provided for @pv2_goals_update.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar meta'**
  String get pv2_goals_update;

  /// No description provided for @pv2_goals_invalid.
  ///
  /// In pt, this message translates to:
  /// **'Informe um valor válido.'**
  String get pv2_goals_invalid;

  /// No description provided for @pv2_goals_discard_title.
  ///
  /// In pt, this message translates to:
  /// **'Descartar alterações?'**
  String get pv2_goals_discard_title;

  /// No description provided for @pv2_goals_discard_msg.
  ///
  /// In pt, this message translates to:
  /// **'Suas metas não foram salvas.'**
  String get pv2_goals_discard_msg;

  /// No description provided for @pv2_goals_discard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get pv2_goals_discard;

  /// No description provided for @pv2_goals_keep.
  ///
  /// In pt, this message translates to:
  /// **'Continuar editando'**
  String get pv2_goals_keep;

  /// No description provided for @pv2_privacy_nickname_title.
  ///
  /// In pt, this message translates to:
  /// **'Usar apelido'**
  String get pv2_privacy_nickname_title;

  /// No description provided for @pv2_privacy_nickname_sub.
  ///
  /// In pt, this message translates to:
  /// **'Exibe seu apelido em vez do nome'**
  String get pv2_privacy_nickname_sub;

  /// No description provided for @pv2_privacy_nickname_label.
  ///
  /// In pt, this message translates to:
  /// **'Apelido'**
  String get pv2_privacy_nickname_label;

  /// No description provided for @pv2_privacy_photo_squad.
  ///
  /// In pt, this message translates to:
  /// **'Visível só para o seu squad'**
  String get pv2_privacy_photo_squad;

  /// No description provided for @pv2_privacy_feed_on.
  ///
  /// In pt, this message translates to:
  /// **'Suas atividades aparecem para outros'**
  String get pv2_privacy_feed_on;

  /// No description provided for @pv2_privacy_feed_off.
  ///
  /// In pt, this message translates to:
  /// **'Suas atividades não aparecem para outros'**
  String get pv2_privacy_feed_off;

  /// No description provided for @pv2_privacy_ranking_off.
  ///
  /// In pt, this message translates to:
  /// **'Não aparece no ranking geral'**
  String get pv2_privacy_ranking_off;

  /// No description provided for @pv2_privacy_policy_link.
  ///
  /// In pt, this message translates to:
  /// **'Ver política de privacidade →'**
  String get pv2_privacy_policy_link;

  /// No description provided for @pv2_privacy_discard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar alterações?'**
  String get pv2_privacy_discard;

  /// No description provided for @pv2_privacy_discard_body.
  ///
  /// In pt, this message translates to:
  /// **'As alterações de privacidade não foram salvas.'**
  String get pv2_privacy_discard_body;

  /// No description provided for @pv2_privacy_discard_cta.
  ///
  /// In pt, this message translates to:
  /// **'DESCARTAR'**
  String get pv2_privacy_discard_cta;

  /// No description provided for @pv2_privacy_keep_cta.
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR EDITANDO'**
  String get pv2_privacy_keep_cta;

  /// No description provided for @pv2_privacy_nickname_invalid.
  ///
  /// In pt, this message translates to:
  /// **'Use de 2 a 20 caracteres no apelido.'**
  String get pv2_privacy_nickname_invalid;

  /// No description provided for @pv2_privacy_section_data.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados'**
  String get pv2_privacy_section_data;

  /// No description provided for @pv2_privacy_header_sub.
  ///
  /// In pt, this message translates to:
  /// **'Controle como você aparece no BLDR'**
  String get pv2_privacy_header_sub;

  /// No description provided for @pv2_integrations_garmin_connect.
  ///
  /// In pt, this message translates to:
  /// **'Conecte para receber suas atividades'**
  String get pv2_integrations_garmin_connect;

  /// No description provided for @pv2_integrations_garmin_connected.
  ///
  /// In pt, this message translates to:
  /// **'Conectado · atividades recebidas'**
  String get pv2_integrations_garmin_connected;

  /// No description provided for @pv2_integrations_garmin_reauth.
  ///
  /// In pt, this message translates to:
  /// **'Reconecte para continuar recebendo'**
  String get pv2_integrations_garmin_reauth;

  /// No description provided for @pv2_integrations_garmin_disconnect_title.
  ///
  /// In pt, this message translates to:
  /// **'Desconectar Garmin?'**
  String get pv2_integrations_garmin_disconnect_title;

  /// No description provided for @pv2_integrations_garmin_disconnect_body.
  ///
  /// In pt, this message translates to:
  /// **'O BLDR deixa de receber suas atividades e o acesso é revogado na Garmin. Atividades já confirmadas continuam no seu histórico.'**
  String get pv2_integrations_garmin_disconnect_body;

  /// No description provided for @pv2_integrations_garmin_connected_toast.
  ///
  /// In pt, this message translates to:
  /// **'Garmin conectado'**
  String get pv2_integrations_garmin_connected_toast;

  /// No description provided for @pv2_integrations_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get pv2_integrations_cancel;

  /// No description provided for @pv2_settings_delete_msg_base.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados e seu histórico serão apagados de forma permanente.'**
  String get pv2_settings_delete_msg_base;

  /// No description provided for @pv2_settings_delete_notice_stripe.
  ///
  /// In pt, this message translates to:
  /// **'Sua assinatura BLDR Club paga pelo site será cancelada junto com a conta.'**
  String get pv2_settings_delete_notice_stripe;

  /// No description provided for @pv2_settings_delete_notice_ios.
  ///
  /// In pt, this message translates to:
  /// **'A assinatura da App Store não é cancelada automaticamente: cancele em Ajustes > seu nome > Assinaturas.'**
  String get pv2_settings_delete_notice_ios;

  /// No description provided for @pv2_settings_delete_notice_android.
  ///
  /// In pt, this message translates to:
  /// **'A assinatura do Google Play não é cancelada automaticamente: cancele no app Play Store > Pagamentos e assinaturas.'**
  String get pv2_settings_delete_notice_android;

  /// No description provided for @pv2_settings_reauth_title.
  ///
  /// In pt, this message translates to:
  /// **'Confirme sua identidade'**
  String get pv2_settings_reauth_title;

  /// No description provided for @pv2_settings_reauth_body.
  ///
  /// In pt, this message translates to:
  /// **'Por segurança, digite sua senha para excluir a conta.'**
  String get pv2_settings_reauth_body;

  /// No description provided for @pv2_settings_reauth_password.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get pv2_settings_reauth_password;

  /// No description provided for @pv2_settings_reauth_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar exclusão'**
  String get pv2_settings_reauth_confirm;

  /// No description provided for @pv2_int_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Conecte seus dados de saúde e performance'**
  String get pv2_int_subtitle;

  /// No description provided for @pv2_int_connected_section.
  ///
  /// In pt, this message translates to:
  /// **'CONECTADAS'**
  String get pv2_int_connected_section;

  /// No description provided for @pv2_int_available_section.
  ///
  /// In pt, this message translates to:
  /// **'DISPONÍVEIS'**
  String get pv2_int_available_section;

  /// No description provided for @pv2_int_sync_section.
  ///
  /// In pt, this message translates to:
  /// **'SINCRONIZAÇÃO'**
  String get pv2_int_sync_section;

  /// No description provided for @pv2_int_wearables.
  ///
  /// In pt, this message translates to:
  /// **'Wearables'**
  String get pv2_int_wearables;

  /// No description provided for @pv2_int_wearables_sub.
  ///
  /// In pt, this message translates to:
  /// **'Dispositivos e fontes compatíveis'**
  String get pv2_int_wearables_sub;

  /// No description provided for @pv2_int_configure.
  ///
  /// In pt, this message translates to:
  /// **'Configurar'**
  String get pv2_int_configure;

  /// No description provided for @pv2_int_sync_title.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização de dados'**
  String get pv2_int_sync_title;

  /// No description provided for @pv2_int_sync_now.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar agora'**
  String get pv2_int_sync_now;

  /// No description provided for @pv2_int_sync_never.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma sincronização registrada'**
  String get pv2_int_sync_never;

  /// No description provided for @pv2_int_sync_ago.
  ///
  /// In pt, this message translates to:
  /// **'Última sincronização {time}'**
  String pv2_int_sync_ago(String time);

  /// No description provided for @pv2_int_sync_done.
  ///
  /// In pt, this message translates to:
  /// **'Dados sincronizados'**
  String get pv2_int_sync_done;

  /// No description provided for @pv2_int_helper1.
  ///
  /// In pt, this message translates to:
  /// **'O BLDR usa somente os dados autorizados por você.'**
  String get pv2_int_helper1;

  /// No description provided for @pv2_int_helper2.
  ///
  /// In pt, this message translates to:
  /// **'Permissões podem ser alteradas a qualquer momento.'**
  String get pv2_int_helper2;

  /// No description provided for @pv2_int_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as integrações.'**
  String get pv2_int_load_error;

  /// No description provided for @pv2_int_retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get pv2_int_retry;

  /// No description provided for @pv2_wear_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Conecte dispositivos e fontes compatíveis ao BLDR'**
  String get pv2_wear_subtitle;

  /// No description provided for @pv2_wear_helper1.
  ///
  /// In pt, this message translates to:
  /// **'A disponibilidade pode variar conforme o dispositivo e'**
  String get pv2_wear_helper1;

  /// No description provided for @pv2_wear_helper2.
  ///
  /// In pt, this message translates to:
  /// **'as permissões concedidas ao BLDR.'**
  String get pv2_wear_helper2;

  /// No description provided for @pv2_wear_desc_whoop.
  ///
  /// In pt, this message translates to:
  /// **'Recovery, strain, sono e atividades'**
  String get pv2_wear_desc_whoop;

  /// No description provided for @pv2_wear_desc_health.
  ///
  /// In pt, this message translates to:
  /// **'Atividade, saúde e treinos'**
  String get pv2_wear_desc_health;

  /// No description provided for @pv2_wear_desc_garmin.
  ///
  /// In pt, this message translates to:
  /// **'Atividade, treinos e métricas de saúde'**
  String get pv2_wear_desc_garmin;

  /// No description provided for @pv2_wear_desc_polar.
  ///
  /// In pt, this message translates to:
  /// **'Treinos, frequência cardíaca e recuperação'**
  String get pv2_wear_desc_polar;

  /// No description provided for @pv2_wear_desc_coros.
  ///
  /// In pt, this message translates to:
  /// **'Treinos, corrida e dados de performance'**
  String get pv2_wear_desc_coros;

  /// No description provided for @pv2_wear_desc_fitbit.
  ///
  /// In pt, this message translates to:
  /// **'Atividade diária, sono e frequência cardíaca'**
  String get pv2_wear_desc_fitbit;

  /// No description provided for @pv2_wear_state_connected.
  ///
  /// In pt, this message translates to:
  /// **'Conectado'**
  String get pv2_wear_state_connected;

  /// No description provided for @pv2_wear_state_disconnected.
  ///
  /// In pt, this message translates to:
  /// **'Desconectado'**
  String get pv2_wear_state_disconnected;

  /// No description provided for @pv2_wear_state_reauth.
  ///
  /// In pt, this message translates to:
  /// **'Autorização expirada'**
  String get pv2_wear_state_reauth;

  /// No description provided for @pv2_wear_state_partial.
  ///
  /// In pt, this message translates to:
  /// **'Permissões parciais'**
  String get pv2_wear_state_partial;

  /// No description provided for @pv2_wear_state_setup.
  ///
  /// In pt, this message translates to:
  /// **'Configuração pendente'**
  String get pv2_wear_state_setup;

  /// No description provided for @pv2_wear_state_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Indisponível neste aparelho'**
  String get pv2_wear_state_unavailable;

  /// No description provided for @pv2_wear_state_soon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve'**
  String get pv2_wear_state_soon;

  /// No description provided for @pv2_wear_state_error.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao verificar'**
  String get pv2_wear_state_error;

  /// No description provided for @pv2_wear_state_health_on.
  ///
  /// In pt, this message translates to:
  /// **'Acesso permitido'**
  String get pv2_wear_state_health_on;

  /// No description provided for @pv2_wear_connect.
  ///
  /// In pt, this message translates to:
  /// **'Conectar'**
  String get pv2_wear_connect;

  /// No description provided for @pv2_wear_manage_sub.
  ///
  /// In pt, this message translates to:
  /// **'Gerencie sua conexão e os dados sincronizados'**
  String get pv2_wear_manage_sub;

  /// No description provided for @pv2_wear_data_section.
  ///
  /// In pt, this message translates to:
  /// **'DADOS SINCRONIZADOS'**
  String get pv2_wear_data_section;

  /// No description provided for @pv2_wear_connection_section.
  ///
  /// In pt, this message translates to:
  /// **'CONEXÃO'**
  String get pv2_wear_connection_section;

  /// No description provided for @pv2_wear_permissions_section.
  ///
  /// In pt, this message translates to:
  /// **'PERMISSÕES'**
  String get pv2_wear_permissions_section;

  /// No description provided for @pv2_wear_data_recovery.
  ///
  /// In pt, this message translates to:
  /// **'Recovery'**
  String get pv2_wear_data_recovery;

  /// No description provided for @pv2_wear_data_recovery_sub.
  ///
  /// In pt, this message translates to:
  /// **'Recuperação diária'**
  String get pv2_wear_data_recovery_sub;

  /// No description provided for @pv2_wear_data_strain.
  ///
  /// In pt, this message translates to:
  /// **'Strain'**
  String get pv2_wear_data_strain;

  /// No description provided for @pv2_wear_data_strain_sub.
  ///
  /// In pt, this message translates to:
  /// **'Carga e esforço'**
  String get pv2_wear_data_strain_sub;

  /// No description provided for @pv2_wear_data_sleep.
  ///
  /// In pt, this message translates to:
  /// **'Sono'**
  String get pv2_wear_data_sleep;

  /// No description provided for @pv2_wear_data_sleep_sub.
  ///
  /// In pt, this message translates to:
  /// **'Duração e qualidade'**
  String get pv2_wear_data_sleep_sub;

  /// No description provided for @pv2_wear_data_hr.
  ///
  /// In pt, this message translates to:
  /// **'Frequência cardíaca'**
  String get pv2_wear_data_hr;

  /// No description provided for @pv2_wear_data_hr_sub.
  ///
  /// In pt, this message translates to:
  /// **'FC e métricas relacionadas'**
  String get pv2_wear_data_hr_sub;

  /// No description provided for @pv2_wear_data_activities.
  ///
  /// In pt, this message translates to:
  /// **'Atividades'**
  String get pv2_wear_data_activities;

  /// No description provided for @pv2_wear_data_activities_sub.
  ///
  /// In pt, this message translates to:
  /// **'Treinos e atividades registradas'**
  String get pv2_wear_data_activities_sub;

  /// No description provided for @pv2_wear_data_energy.
  ///
  /// In pt, this message translates to:
  /// **'Calorias ativas'**
  String get pv2_wear_data_energy;

  /// No description provided for @pv2_wear_data_energy_sub.
  ///
  /// In pt, this message translates to:
  /// **'Gravadas no app Saúde'**
  String get pv2_wear_data_energy_sub;

  /// No description provided for @pv2_wear_disconnect.
  ///
  /// In pt, this message translates to:
  /// **'Desconectar {name}'**
  String pv2_wear_disconnect(String name);

  /// No description provided for @pv2_wear_reconnect.
  ///
  /// In pt, this message translates to:
  /// **'Reconectar {name}'**
  String pv2_wear_reconnect(String name);

  /// No description provided for @pv2_wear_connect_name.
  ///
  /// In pt, this message translates to:
  /// **'Conectar {name}'**
  String pv2_wear_connect_name(String name);

  /// No description provided for @pv2_wear_disconnect_title.
  ///
  /// In pt, this message translates to:
  /// **'Desconectar {name}?'**
  String pv2_wear_disconnect_title(String name);

  /// No description provided for @pv2_wear_disconnect_whoop_body.
  ///
  /// In pt, this message translates to:
  /// **'O BLDR deixa de sincronizar seus dados do WHOOP. Dados já sincronizados continuam no seu histórico.'**
  String get pv2_wear_disconnect_whoop_body;

  /// No description provided for @pv2_wear_push_note.
  ///
  /// In pt, this message translates to:
  /// **'A Garmin envia suas atividades automaticamente após cada sincronização do relógio.'**
  String get pv2_wear_push_note;

  /// No description provided for @pv2_wear_setup_note.
  ///
  /// In pt, this message translates to:
  /// **'A integração está pronta no BLDR e aguarda a liberação da Garmin. Você poderá conectar assim que estiver disponível.'**
  String get pv2_wear_setup_note;

  /// No description provided for @pv2_wear_partial_note.
  ///
  /// In pt, this message translates to:
  /// **'Permita o compartilhamento de atividades na Garmin para que o BLDR receba seus treinos.'**
  String get pv2_wear_partial_note;

  /// No description provided for @pv2_wear_soon_note.
  ///
  /// In pt, this message translates to:
  /// **'Esta integração ainda não está disponível.'**
  String get pv2_wear_soon_note;

  /// No description provided for @pv2_wear_health_read_note.
  ///
  /// In pt, this message translates to:
  /// **'O iOS não informa ao BLDR se a leitura foi permitida. Se algum dado não aparecer, confira em Ajustes > Saúde > Acesso a Dados.'**
  String get pv2_wear_health_read_note;

  /// No description provided for @pv2_wear_health_allow.
  ///
  /// In pt, this message translates to:
  /// **'Permitir acesso ao Apple Health'**
  String get pv2_wear_health_allow;

  /// No description provided for @pv2_wear_health_manage.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar permissões'**
  String get pv2_wear_health_manage;

  /// No description provided for @pv2_wear_health_manage_sub.
  ///
  /// In pt, this message translates to:
  /// **'Para parar de compartilhar, desative o acesso do BLDR em Ajustes > Saúde.'**
  String get pv2_wear_health_manage_sub;

  /// No description provided for @pv2_wear_unknown.
  ///
  /// In pt, this message translates to:
  /// **'Não informado pelo iOS'**
  String get pv2_wear_unknown;

  /// No description provided for @pv2_wear_action_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível concluir. Tente novamente.'**
  String get pv2_wear_action_error;

  /// No description provided for @pv2_planv2_title.
  ///
  /// In pt, this message translates to:
  /// **'Plano e assinatura'**
  String get pv2_planv2_title;

  /// No description provided for @pv2_planv2_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Gerencie seu acesso ao BLDR'**
  String get pv2_planv2_subtitle;

  /// No description provided for @pv2_planv2_current.
  ///
  /// In pt, this message translates to:
  /// **'PLANO ATUAL'**
  String get pv2_planv2_current;

  /// No description provided for @pv2_planv2_free_name.
  ///
  /// In pt, this message translates to:
  /// **'BLDR Free'**
  String get pv2_planv2_free_name;

  /// No description provided for @pv2_planv2_club_name.
  ///
  /// In pt, this message translates to:
  /// **'BLDR CLUB'**
  String get pv2_planv2_club_name;

  /// No description provided for @pv2_planv2_state_free.
  ///
  /// In pt, this message translates to:
  /// **'Plano gratuito'**
  String get pv2_planv2_state_free;

  /// No description provided for @pv2_planv2_state_active.
  ///
  /// In pt, this message translates to:
  /// **'Plano ativo'**
  String get pv2_planv2_state_active;

  /// No description provided for @pv2_planv2_state_trial.
  ///
  /// In pt, this message translates to:
  /// **'Período de teste'**
  String get pv2_planv2_state_trial;

  /// No description provided for @pv2_planv2_state_canceled.
  ///
  /// In pt, this message translates to:
  /// **'Cancelado · acesso até o fim do período'**
  String get pv2_planv2_state_canceled;

  /// No description provided for @pv2_planv2_state_expired.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura expirada'**
  String get pv2_planv2_state_expired;

  /// No description provided for @pv2_planv2_state_billing.
  ///
  /// In pt, this message translates to:
  /// **'Problema na cobrança'**
  String get pv2_planv2_state_billing;

  /// No description provided for @pv2_planv2_badge_active.
  ///
  /// In pt, this message translates to:
  /// **'ATIVO'**
  String get pv2_planv2_badge_active;

  /// No description provided for @pv2_planv2_badge_trial.
  ///
  /// In pt, this message translates to:
  /// **'TESTE'**
  String get pv2_planv2_badge_trial;

  /// No description provided for @pv2_planv2_badge_canceled.
  ///
  /// In pt, this message translates to:
  /// **'CANCELADO'**
  String get pv2_planv2_badge_canceled;

  /// No description provided for @pv2_planv2_badge_expired.
  ///
  /// In pt, this message translates to:
  /// **'EXPIRADO'**
  String get pv2_planv2_badge_expired;

  /// No description provided for @pv2_planv2_badge_billing.
  ///
  /// In pt, this message translates to:
  /// **'PENDENTE'**
  String get pv2_planv2_badge_billing;

  /// No description provided for @pv2_planv2_badge_free.
  ///
  /// In pt, this message translates to:
  /// **'FREE'**
  String get pv2_planv2_badge_free;

  /// No description provided for @pv2_planv2_renewal.
  ///
  /// In pt, this message translates to:
  /// **'Renovação'**
  String get pv2_planv2_renewal;

  /// No description provided for @pv2_planv2_monthly.
  ///
  /// In pt, this message translates to:
  /// **'Mensal'**
  String get pv2_planv2_monthly;

  /// No description provided for @pv2_planv2_annual.
  ///
  /// In pt, this message translates to:
  /// **'Anual'**
  String get pv2_planv2_annual;

  /// No description provided for @pv2_planv2_next_charge.
  ///
  /// In pt, this message translates to:
  /// **'Próxima cobrança'**
  String get pv2_planv2_next_charge;

  /// No description provided for @pv2_planv2_access_until.
  ///
  /// In pt, this message translates to:
  /// **'Acesso até'**
  String get pv2_planv2_access_until;

  /// No description provided for @pv2_planv2_trial_until.
  ///
  /// In pt, this message translates to:
  /// **'Teste termina em'**
  String get pv2_planv2_trial_until;

  /// No description provided for @pv2_planv2_benefits.
  ///
  /// In pt, this message translates to:
  /// **'SEU PLANO'**
  String get pv2_planv2_benefits;

  /// No description provided for @pv2_planv2_benefits_club.
  ///
  /// In pt, this message translates to:
  /// **'O BLDR CLUB INCLUI'**
  String get pv2_planv2_benefits_club;

  /// No description provided for @pv2_planv2_b1.
  ///
  /// In pt, this message translates to:
  /// **'Acesso completo ao BLDR CLUB'**
  String get pv2_planv2_b1;

  /// No description provided for @pv2_planv2_b1_sub.
  ///
  /// In pt, this message translates to:
  /// **'Treinos e experiências premium'**
  String get pv2_planv2_b1_sub;

  /// No description provided for @pv2_planv2_b2.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK com contexto avançado'**
  String get pv2_planv2_b2;

  /// No description provided for @pv2_planv2_b2_sub.
  ///
  /// In pt, this message translates to:
  /// **'Análises e recomendações personalizadas'**
  String get pv2_planv2_b2_sub;

  /// No description provided for @pv2_planv2_b3.
  ///
  /// In pt, this message translates to:
  /// **'Comunidade BLDR'**
  String get pv2_planv2_b3;

  /// No description provided for @pv2_planv2_b3_sub.
  ///
  /// In pt, this message translates to:
  /// **'Ranking, desafios e recursos sociais'**
  String get pv2_planv2_b3_sub;

  /// No description provided for @pv2_planv2_subscription.
  ///
  /// In pt, this message translates to:
  /// **'ASSINATURA'**
  String get pv2_planv2_subscription;

  /// No description provided for @pv2_planv2_manage.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar assinatura'**
  String get pv2_planv2_manage;

  /// No description provided for @pv2_planv2_manage_sub.
  ///
  /// In pt, this message translates to:
  /// **'Cobrança, renovação e cancelamento'**
  String get pv2_planv2_manage_sub;

  /// No description provided for @pv2_planv2_upgrade.
  ///
  /// In pt, this message translates to:
  /// **'Assinar o BLDR CLUB'**
  String get pv2_planv2_upgrade;

  /// No description provided for @pv2_planv2_upgrade_sub.
  ///
  /// In pt, this message translates to:
  /// **'Treinos, HAVOK e comunidade completos'**
  String get pv2_planv2_upgrade_sub;

  /// No description provided for @pv2_planv2_restore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar compras'**
  String get pv2_planv2_restore;

  /// No description provided for @pv2_planv2_restore_sub.
  ///
  /// In pt, this message translates to:
  /// **'Recupere uma assinatura feita na loja'**
  String get pv2_planv2_restore_sub;

  /// No description provided for @pv2_planv2_restore_ok.
  ///
  /// In pt, this message translates to:
  /// **'Assinatura restaurada'**
  String get pv2_planv2_restore_ok;

  /// No description provided for @pv2_planv2_restore_none.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma assinatura ativa encontrada'**
  String get pv2_planv2_restore_none;

  /// No description provided for @pv2_planv2_info1.
  ///
  /// In pt, this message translates to:
  /// **'A assinatura é gerenciada pela loja onde foi contratada.'**
  String get pv2_planv2_info1;

  /// No description provided for @pv2_planv2_info2.
  ///
  /// In pt, this message translates to:
  /// **'Você mantém seus dados mesmo ao cancelar o plano.'**
  String get pv2_planv2_info2;

  /// No description provided for @pv2_planv2_billing_note.
  ///
  /// In pt, this message translates to:
  /// **'Atualize a forma de pagamento para manter o acesso.'**
  String get pv2_planv2_billing_note;

  /// No description provided for @pv2_planv2_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Indisponível'**
  String get pv2_planv2_unavailable;

  /// No description provided for @pv2_planv2_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar sua assinatura.'**
  String get pv2_planv2_error;

  /// No description provided for @pv2_planv2_manage_store.
  ///
  /// In pt, this message translates to:
  /// **'Abrir assinaturas da loja'**
  String get pv2_planv2_manage_store;

  /// No description provided for @pv2_planv2_manage_store_sub.
  ///
  /// In pt, this message translates to:
  /// **'Cobrança, renovação e cancelamento na loja'**
  String get pv2_planv2_manage_store_sub;

  /// No description provided for @paywall_already_subscribed.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem uma assinatura BLDR CLUB ativa. Veja em Configurações › Plano e assinatura.'**
  String get paywall_already_subscribed;

  /// No description provided for @paywall_already_subscribed_stripe.
  ///
  /// In pt, this message translates to:
  /// **'Sua assinatura BLDR CLUB pelo site continua ativa. Gerencie ou cancele em Configurações › Plano e assinatura; depois do fim do período, você poderá assinar pela loja.'**
  String get paywall_already_subscribed_stripe;

  /// No description provided for @paywall_eligibility_check_failed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível confirmar sua assinatura agora. Tente novamente em instantes.'**
  String get paywall_eligibility_check_failed;

  /// No description provided for @pv2_wear_health_expand.
  ///
  /// In pt, this message translates to:
  /// **'Ampliar acesso'**
  String get pv2_wear_health_expand;

  /// No description provided for @pv2_wear_health_expand_sub.
  ///
  /// In pt, this message translates to:
  /// **'Escolha outros dados do app Saúde que o BLDR pode ler.'**
  String get pv2_wear_health_expand_sub;

  /// No description provided for @pv2_health_expand_title.
  ///
  /// In pt, this message translates to:
  /// **'Ampliar acesso'**
  String get pv2_health_expand_title;

  /// No description provided for @pv2_health_expand_sub.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um grupo. O iOS mostra a permissão de cada dado, e você liga só o que quiser.'**
  String get pv2_health_expand_sub;

  /// No description provided for @pv2_health_expand_sleep.
  ///
  /// In pt, this message translates to:
  /// **'Sono e recuperação'**
  String get pv2_health_expand_sleep;

  /// No description provided for @pv2_health_expand_sleep_sub.
  ///
  /// In pt, this message translates to:
  /// **'Sono, HRV, FC de repouso, respiração e SpO₂, para acompanhar sua recuperação.'**
  String get pv2_health_expand_sleep_sub;

  /// No description provided for @pv2_health_expand_body.
  ///
  /// In pt, this message translates to:
  /// **'Composição corporal'**
  String get pv2_health_expand_body;

  /// No description provided for @pv2_health_expand_body_sub.
  ///
  /// In pt, this message translates to:
  /// **'Peso, altura, IMC, % de gordura e massa magra, para acompanhar sua evolução.'**
  String get pv2_health_expand_body_sub;

  /// No description provided for @pv2_health_expand_activity.
  ///
  /// In pt, this message translates to:
  /// **'Atividade'**
  String get pv2_health_expand_activity;

  /// No description provided for @pv2_health_expand_activity_sub.
  ///
  /// In pt, this message translates to:
  /// **'Passos, distâncias, minutos de exercício e escadas, para ver sua atividade do dia.'**
  String get pv2_health_expand_activity_sub;

  /// No description provided for @pv2_health_expand_done.
  ///
  /// In pt, this message translates to:
  /// **'Pedido enviado. Para revisar, acesse Ajustes > Saúde > Acesso a Dados e Dispositivos > BLDR.'**
  String get pv2_health_expand_done;

  /// No description provided for @pv2_report_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Conte o que aconteceu para podermos investigar.'**
  String get pv2_report_subtitle;

  /// No description provided for @pv2_report_category.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get pv2_report_category;

  /// No description provided for @pv2_report_category_hint.
  ///
  /// In pt, this message translates to:
  /// **'Selecione uma categoria'**
  String get pv2_report_category_hint;

  /// No description provided for @pv2_report_cat_problem.
  ///
  /// In pt, this message translates to:
  /// **'Relatar problema'**
  String get pv2_report_cat_problem;

  /// No description provided for @pv2_report_cat_suggestion.
  ///
  /// In pt, this message translates to:
  /// **'Enviar sugestão'**
  String get pv2_report_cat_suggestion;

  /// No description provided for @pv2_report_cat_general.
  ///
  /// In pt, this message translates to:
  /// **'Feedback geral'**
  String get pv2_report_cat_general;

  /// No description provided for @pv2_report_description.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get pv2_report_description;

  /// No description provided for @pv2_report_description_hint.
  ///
  /// In pt, this message translates to:
  /// **'Descreva o problema…'**
  String get pv2_report_description_hint;

  /// No description provided for @pv2_report_description_required.
  ///
  /// In pt, this message translates to:
  /// **'Descreva sua solicitação.'**
  String get pv2_report_description_required;

  /// No description provided for @pv2_report_attach.
  ///
  /// In pt, this message translates to:
  /// **'Anexar captura de tela (opcional)'**
  String get pv2_report_attach;

  /// No description provided for @pv2_report_attach_remove.
  ///
  /// In pt, this message translates to:
  /// **'Remover anexo'**
  String get pv2_report_attach_remove;

  /// No description provided for @pv2_report_attach_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar a imagem.'**
  String get pv2_report_attach_error;

  /// No description provided for @pv2_report_submit.
  ///
  /// In pt, this message translates to:
  /// **'Enviar relatório'**
  String get pv2_report_submit;

  /// No description provided for @pv2_report_sending.
  ///
  /// In pt, this message translates to:
  /// **'Enviando…'**
  String get pv2_report_sending;

  /// No description provided for @pv2_report_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível enviar agora. Tente novamente.'**
  String get pv2_report_error;

  /// No description provided for @pv2_report_sent.
  ///
  /// In pt, this message translates to:
  /// **'Recebemos sua mensagem. Protocolo {protocolo}.'**
  String pv2_report_sent(String protocolo);

  /// No description provided for @auth2_back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get auth2_back;

  /// No description provided for @auth2_login_title.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo de volta'**
  String get auth2_login_title;

  /// No description provided for @auth2_login_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Entre para continuar sua jornada.'**
  String get auth2_login_subtitle;

  /// No description provided for @auth2_apple.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com a Apple'**
  String get auth2_apple;

  /// No description provided for @auth2_google.
  ///
  /// In pt, this message translates to:
  /// **'Fazer login com o Google'**
  String get auth2_google;

  /// No description provided for @auth2_or.
  ///
  /// In pt, this message translates to:
  /// **'ou'**
  String get auth2_or;

  /// No description provided for @auth2_email_label.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get auth2_email_label;

  /// No description provided for @auth2_email_hint.
  ///
  /// In pt, this message translates to:
  /// **'seu@email.com'**
  String get auth2_email_hint;

  /// No description provided for @auth2_password_label.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get auth2_password_label;

  /// No description provided for @auth2_password_hint.
  ///
  /// In pt, this message translates to:
  /// **'••••••••'**
  String get auth2_password_hint;

  /// No description provided for @auth2_show_password.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar senha'**
  String get auth2_show_password;

  /// No description provided for @auth2_hide_password.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar senha'**
  String get auth2_hide_password;

  /// No description provided for @auth2_forgot.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci minha senha'**
  String get auth2_forgot;

  /// No description provided for @auth2_login_cta.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get auth2_login_cta;

  /// No description provided for @auth2_no_account.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não tem uma conta?'**
  String get auth2_no_account;

  /// No description provided for @auth2_create_account.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get auth2_create_account;

  /// No description provided for @auth2_login_legal_prefix.
  ///
  /// In pt, this message translates to:
  /// **'Ao continuar, você concorda com os'**
  String get auth2_login_legal_prefix;

  /// No description provided for @auth2_signup_legal_prefix.
  ///
  /// In pt, this message translates to:
  /// **'Li e concordo com os'**
  String get auth2_signup_legal_prefix;

  /// No description provided for @auth2_terms.
  ///
  /// In pt, this message translates to:
  /// **'Termos de Uso'**
  String get auth2_terms;

  /// No description provided for @auth2_and.
  ///
  /// In pt, this message translates to:
  /// **'e a'**
  String get auth2_and;

  /// No description provided for @auth2_privacy.
  ///
  /// In pt, this message translates to:
  /// **'Política de Privacidade'**
  String get auth2_privacy;

  /// No description provided for @auth2_legal_suffix.
  ///
  /// In pt, this message translates to:
  /// **'.'**
  String get auth2_legal_suffix;

  /// No description provided for @auth2_link_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o link.'**
  String get auth2_link_error;

  /// No description provided for @auth2_email_invalid.
  ///
  /// In pt, this message translates to:
  /// **'Informe um e-mail válido.'**
  String get auth2_email_invalid;

  /// No description provided for @auth2_password_required.
  ///
  /// In pt, this message translates to:
  /// **'Informe sua senha.'**
  String get auth2_password_required;

  /// No description provided for @auth2_name_invalid.
  ///
  /// In pt, this message translates to:
  /// **'Informe um nome com pelo menos 2 letras.'**
  String get auth2_name_invalid;

  /// No description provided for @auth2_username_invalid.
  ///
  /// In pt, this message translates to:
  /// **'3 a 30 caracteres: letras minúsculas, números, ponto ou _.'**
  String get auth2_username_invalid;

  /// No description provided for @auth2_password_weak.
  ///
  /// In pt, this message translates to:
  /// **'A senha não atende aos requisitos.'**
  String get auth2_password_weak;

  /// No description provided for @auth2_password_mismatch.
  ///
  /// In pt, this message translates to:
  /// **'As senhas não coincidem.'**
  String get auth2_password_mismatch;

  /// No description provided for @auth2_terms_required.
  ///
  /// In pt, this message translates to:
  /// **'Aceite os Termos de Uso e a Política de Privacidade para continuar.'**
  String get auth2_terms_required;

  /// No description provided for @auth2_apple_canceled.
  ///
  /// In pt, this message translates to:
  /// **'Login com a Apple cancelado.'**
  String get auth2_apple_canceled;

  /// No description provided for @auth2_signup_title.
  ///
  /// In pt, this message translates to:
  /// **'Crie sua conta'**
  String get auth2_signup_title;

  /// No description provided for @auth2_signup_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Defina seus dados de acesso ao BLDR.'**
  String get auth2_signup_subtitle;

  /// No description provided for @auth2_name_label.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get auth2_name_label;

  /// No description provided for @auth2_name_hint.
  ///
  /// In pt, this message translates to:
  /// **'Seu nome'**
  String get auth2_name_hint;

  /// No description provided for @auth2_username_label.
  ///
  /// In pt, this message translates to:
  /// **'Username'**
  String get auth2_username_label;

  /// No description provided for @auth2_username_hint.
  ///
  /// In pt, this message translates to:
  /// **'seuusername'**
  String get auth2_username_hint;

  /// No description provided for @auth2_username_helper.
  ///
  /// In pt, this message translates to:
  /// **'Será como outros usuários encontrarão você no BLDR.'**
  String get auth2_username_helper;

  /// No description provided for @auth2_confirm_password_label.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar senha'**
  String get auth2_confirm_password_label;

  /// No description provided for @auth2_req_length.
  ///
  /// In pt, this message translates to:
  /// **'8+ caracteres'**
  String get auth2_req_length;

  /// No description provided for @auth2_req_upper.
  ///
  /// In pt, this message translates to:
  /// **'1 letra maiúscula'**
  String get auth2_req_upper;

  /// No description provided for @auth2_req_digit.
  ///
  /// In pt, this message translates to:
  /// **'1 número'**
  String get auth2_req_digit;

  /// No description provided for @auth2_signup_cta.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get auth2_signup_cta;

  /// No description provided for @auth2_have_account.
  ///
  /// In pt, this message translates to:
  /// **'Já possui uma conta?'**
  String get auth2_have_account;

  /// No description provided for @auth2_login_link.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get auth2_login_link;

  /// No description provided for @auth2_verify_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Verifique seu e-mail'**
  String get auth2_verify_eyebrow;

  /// No description provided for @auth2_verify_title.
  ///
  /// In pt, this message translates to:
  /// **'Confirme seu e-mail'**
  String get auth2_verify_title;

  /// No description provided for @auth2_verify_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos um código de 6 dígitos para confirmar que este e-mail é seu.'**
  String get auth2_verify_subtitle;

  /// No description provided for @auth2_verify_cta.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar e-mail'**
  String get auth2_verify_cta;

  /// No description provided for @auth2_resend_prompt.
  ///
  /// In pt, this message translates to:
  /// **'Não recebeu?'**
  String get auth2_resend_prompt;

  /// No description provided for @auth2_resend_action.
  ///
  /// In pt, this message translates to:
  /// **'Reenviar código'**
  String get auth2_resend_action;

  /// No description provided for @auth2_wrong_email_prompt.
  ///
  /// In pt, this message translates to:
  /// **'E-mail incorreto?'**
  String get auth2_wrong_email_prompt;

  /// No description provided for @auth2_wrong_email_action.
  ///
  /// In pt, this message translates to:
  /// **'Alterar e-mail'**
  String get auth2_wrong_email_action;

  /// No description provided for @auth2_code_resent.
  ///
  /// In pt, this message translates to:
  /// **'Código reenviado.'**
  String get auth2_code_resent;

  /// No description provided for @auth2_code_invalid.
  ///
  /// In pt, this message translates to:
  /// **'Código inválido ou expirado.'**
  String get auth2_code_invalid;

  /// No description provided for @auth2_code_incomplete.
  ///
  /// In pt, this message translates to:
  /// **'Digite os 6 dígitos do código.'**
  String get auth2_code_incomplete;

  /// No description provided for @auth2_email_verified.
  ///
  /// In pt, this message translates to:
  /// **'E-mail confirmado.'**
  String get auth2_email_verified;

  /// No description provided for @auth2_username_taken.
  ///
  /// In pt, this message translates to:
  /// **'Esse username já está em uso. Você pode escolher outro no seu perfil.'**
  String get auth2_username_taken;

  /// No description provided for @auth2_forgot_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Recuperar senha'**
  String get auth2_forgot_eyebrow;

  /// No description provided for @auth2_forgot_title.
  ///
  /// In pt, this message translates to:
  /// **'Recupere sua senha'**
  String get auth2_forgot_title;

  /// No description provided for @auth2_forgot_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Informe o e-mail da sua conta. Enviaremos um código de verificação para você.'**
  String get auth2_forgot_subtitle;

  /// No description provided for @auth2_forgot_cta.
  ///
  /// In pt, this message translates to:
  /// **'Enviar código'**
  String get auth2_forgot_cta;

  /// No description provided for @auth2_remember_prompt.
  ///
  /// In pt, this message translates to:
  /// **'Lembrou sua senha?'**
  String get auth2_remember_prompt;

  /// No description provided for @auth2_back_to_login.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao login'**
  String get auth2_back_to_login;

  /// No description provided for @auth2_code_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Verificação'**
  String get auth2_code_eyebrow;

  /// No description provided for @auth2_code_title.
  ///
  /// In pt, this message translates to:
  /// **'Digite o código'**
  String get auth2_code_title;

  /// No description provided for @auth2_code_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Enviamos um código de 6 dígitos para seu e-mail.'**
  String get auth2_code_subtitle;

  /// No description provided for @auth2_code_cta.
  ///
  /// In pt, this message translates to:
  /// **'Verificar código'**
  String get auth2_code_cta;

  /// No description provided for @auth2_newpass_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Nova senha'**
  String get auth2_newpass_eyebrow;

  /// No description provided for @auth2_newpass_title.
  ///
  /// In pt, this message translates to:
  /// **'Crie uma nova senha'**
  String get auth2_newpass_title;

  /// No description provided for @auth2_newpass_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma senha diferente da anterior para proteger sua conta.'**
  String get auth2_newpass_subtitle;

  /// No description provided for @auth2_newpass_label.
  ///
  /// In pt, this message translates to:
  /// **'Nova senha'**
  String get auth2_newpass_label;

  /// No description provided for @auth2_newpass_cta.
  ///
  /// In pt, this message translates to:
  /// **'Alterar senha'**
  String get auth2_newpass_cta;

  /// No description provided for @auth2_newpass_success.
  ///
  /// In pt, this message translates to:
  /// **'Senha alterada.'**
  String get auth2_newpass_success;

  /// No description provided for @auth2_recovery_expired.
  ///
  /// In pt, this message translates to:
  /// **'Sua sessão de recuperação expirou. Solicite um novo código.'**
  String get auth2_recovery_expired;

  /// No description provided for @auth2_resend_in.
  ///
  /// In pt, this message translates to:
  /// **'Reenviar em {time}'**
  String auth2_resend_in(String time);

  /// No description provided for @auth2_username_not_applied.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível usar o username escolhido. Você pode definir um no seu perfil.'**
  String get auth2_username_not_applied;

  /// No description provided for @auth2_apple_manual_title.
  ///
  /// In pt, this message translates to:
  /// **'Desconecte o BLDR da Apple'**
  String get auth2_apple_manual_title;

  /// No description provided for @auth2_apple_manual_body.
  ///
  /// In pt, this message translates to:
  /// **'Sua conta foi excluída. Para remover também o acesso do BLDR ao seu Apple ID, abra Ajustes > [seu nome] > Iniciar Sessão com a Apple > BLDR e toque em Parar de usar o ID Apple.'**
  String get auth2_apple_manual_body;

  /// No description provided for @auth2_apple_manual_ok.
  ///
  /// In pt, this message translates to:
  /// **'ENTENDI'**
  String get auth2_apple_manual_ok;

  /// No description provided for @auth2_apple_authorize_title.
  ///
  /// In pt, this message translates to:
  /// **'Desconectar o Apple ID'**
  String get auth2_apple_authorize_title;

  /// No description provided for @auth2_apple_authorize_body.
  ///
  /// In pt, this message translates to:
  /// **'Sua conta tem o Apple ID vinculado. Confirme com a Apple para o BLDR revogar esse acesso junto com a exclusão.'**
  String get auth2_apple_authorize_body;

  /// No description provided for @auth2_apple_authorize_confirm.
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR COM A APPLE'**
  String get auth2_apple_authorize_confirm;

  /// No description provided for @auth2_apple_authorize_skip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get auth2_apple_authorize_skip;

  /// No description provided for @workout_unavailable_title.
  ///
  /// In pt, this message translates to:
  /// **'Treino indisponível'**
  String get workout_unavailable_title;

  /// No description provided for @workout_unavailable_body.
  ///
  /// In pt, this message translates to:
  /// **'O treino planejado não está mais disponível.'**
  String get workout_unavailable_body;

  /// No description provided for @workout_unavailable_cta.
  ///
  /// In pt, this message translates to:
  /// **'AJUSTAR PLANEJAMENTO'**
  String get workout_unavailable_cta;

  /// No description provided for @workout_unavailable_tag.
  ///
  /// In pt, this message translates to:
  /// **'Indisponível'**
  String get workout_unavailable_tag;

  /// No description provided for @workout_delete_linked_title.
  ///
  /// In pt, this message translates to:
  /// **'Excluir treino?'**
  String get workout_delete_linked_title;

  /// No description provided for @workout_delete_linked_body.
  ///
  /// In pt, this message translates to:
  /// **'Este treino está em {count, plural, =1{1 dia} other{{count} dias}} do seu planejamento semanal. Ao excluí-lo, esses dias ficarão como “Treino indisponível” até você ajustar o planejamento. Seu histórico não é alterado.'**
  String workout_delete_linked_body(int count);

  /// No description provided for @workout_delete_linked_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir treino'**
  String get workout_delete_linked_confirm;

  /// No description provided for @garmin_connect_name.
  ///
  /// In pt, this message translates to:
  /// **'Garmin Connect™'**
  String get garmin_connect_name;

  /// No description provided for @garmin_status_updated_at.
  ///
  /// In pt, this message translates to:
  /// **'Dados Garmin · atualizado às {time}'**
  String garmin_status_updated_at(String time);

  /// No description provided for @garmin_status_updated_on.
  ///
  /// In pt, this message translates to:
  /// **'Dados Garmin · atualizado em {date}, {time}'**
  String garmin_status_updated_on(String date, String time);

  /// No description provided for @garmin_status_awaiting.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando a primeira sincronização da Garmin'**
  String get garmin_status_awaiting;

  /// No description provided for @garmin_status_stale.
  ///
  /// In pt, this message translates to:
  /// **'Última sincronização Garmin: {date}'**
  String garmin_status_stale(String date);

  /// No description provided for @garmin_status_reauth.
  ///
  /// In pt, this message translates to:
  /// **'Reconecte sua conta Garmin Connect™'**
  String get garmin_status_reauth;

  /// No description provided for @garmin_status_permissions.
  ///
  /// In pt, this message translates to:
  /// **'Ative o compartilhamento no Garmin Connect™'**
  String get garmin_status_permissions;

  /// No description provided for @garmin_status_error.
  ///
  /// In pt, this message translates to:
  /// **'Dados Garmin indisponíveis no momento'**
  String get garmin_status_error;

  /// No description provided for @garmin_ai_section.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK E DADOS GARMIN'**
  String get garmin_ai_section;

  /// No description provided for @garmin_ai_allow.
  ///
  /// In pt, this message translates to:
  /// **'Permitir que o HAVOK use dados Garmin'**
  String get garmin_ai_allow;

  /// No description provided for @garmin_ai_allow_sub.
  ///
  /// In pt, this message translates to:
  /// **'Desativado. A integração Garmin funciona normalmente sem isso.'**
  String get garmin_ai_allow_sub;

  /// No description provided for @garmin_ai_on.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK autorizado a usar dados Garmin'**
  String get garmin_ai_on;

  /// No description provided for @garmin_ai_on_sub.
  ///
  /// In pt, this message translates to:
  /// **'Ativado. Toque para revogar a qualquer momento.'**
  String get garmin_ai_on_sub;

  /// No description provided for @garmin_ai_unavailable_sub.
  ///
  /// In pt, this message translates to:
  /// **'Disponível após a liberação da Garmin. Você poderá autorizar aqui.'**
  String get garmin_ai_unavailable_sub;

  /// No description provided for @garmin_ai_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK e seus dados Garmin'**
  String get garmin_ai_sheet_title;

  /// No description provided for @garmin_ai_sheet_data.
  ///
  /// In pt, this message translates to:
  /// **'Dados usados: sono (Sleep Score e duração), Body Battery, nível de estresse, FC de repouso, passos e resumos de atividades. Nada de GPS.'**
  String get garmin_ai_sheet_data;

  /// No description provided for @garmin_ai_sheet_purpose.
  ///
  /// In pt, this message translates to:
  /// **'Finalidade: o HAVOK, assistente de IA do BLDR, usa esses dados só para responder às suas perguntas com orientações de treino e bem-estar. Não é diagnóstico médico.'**
  String get garmin_ai_sheet_purpose;

  /// No description provided for @garmin_ai_sheet_how.
  ///
  /// In pt, this message translates to:
  /// **'Como funciona: o BLDR calcula médias e tendências e envia ao modelo apenas o resumo necessário para cada pergunta. Seus dados Garmin não treinam nem melhoram modelos de IA e não viram memória do HAVOK.'**
  String get garmin_ai_sheet_how;

  /// No description provided for @garmin_ai_sheet_third.
  ///
  /// In pt, this message translates to:
  /// **'Terceiros: o modelo é operado pela Anthropic (EUA), como processador do BLDR, sem uso para treinamento.'**
  String get garmin_ai_sheet_third;

  /// No description provided for @garmin_ai_sheet_revoke.
  ///
  /// In pt, this message translates to:
  /// **'Revogação: desative aqui a qualquer momento. O HAVOK para de acessar seus dados Garmin na hora; a integração Garmin continua funcionando.'**
  String get garmin_ai_sheet_revoke;

  /// No description provided for @garmin_ai_accept.
  ///
  /// In pt, this message translates to:
  /// **'AUTORIZAR'**
  String get garmin_ai_accept;

  /// No description provided for @garmin_ai_revoke_title.
  ///
  /// In pt, this message translates to:
  /// **'Revogar autorização do HAVOK?'**
  String get garmin_ai_revoke_title;

  /// No description provided for @garmin_ai_revoke_body.
  ///
  /// In pt, this message translates to:
  /// **'O HAVOK deixará de usar seus dados Garmin imediatamente. Sua conexão Garmin e o card na Home continuam.'**
  String get garmin_ai_revoke_body;

  /// No description provided for @garmin_ai_revoke.
  ///
  /// In pt, this message translates to:
  /// **'Revogar'**
  String get garmin_ai_revoke;

  /// No description provided for @garmin_ai_saved.
  ///
  /// In pt, this message translates to:
  /// **'Autorização salva.'**
  String get garmin_ai_saved;

  /// No description provided for @garmin_ai_revoked.
  ///
  /// In pt, this message translates to:
  /// **'Autorização revogada.'**
  String get garmin_ai_revoked;

  /// No description provided for @havok_memory_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as memórias.'**
  String get havok_memory_load_error;

  /// No description provided for @havok_memory_retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get havok_memory_retry;

  /// No description provided for @havok_memory_write_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar a alteração. Tente de novo.'**
  String get havok_memory_write_error;

  /// No description provided for @havok_mem_training_time.
  ///
  /// In pt, this message translates to:
  /// **'Horário de treino'**
  String get havok_mem_training_time;

  /// No description provided for @havok_mem_music.
  ///
  /// In pt, this message translates to:
  /// **'Música durante o treino'**
  String get havok_mem_music;

  /// No description provided for @havok_mem_equipment.
  ///
  /// In pt, this message translates to:
  /// **'Equipamentos'**
  String get havok_mem_equipment;

  /// No description provided for @havok_mem_location.
  ///
  /// In pt, this message translates to:
  /// **'Local de treino'**
  String get havok_mem_location;

  /// No description provided for @havok_mem_diet.
  ///
  /// In pt, this message translates to:
  /// **'Alimentação'**
  String get havok_mem_diet;

  /// No description provided for @havok_mem_communication.
  ///
  /// In pt, this message translates to:
  /// **'Comunicação'**
  String get havok_mem_communication;

  /// No description provided for @havok_mem_goal.
  ///
  /// In pt, this message translates to:
  /// **'Objetivo'**
  String get havok_mem_goal;

  /// No description provided for @havok_mem_routine.
  ///
  /// In pt, this message translates to:
  /// **'Rotina'**
  String get havok_mem_routine;

  /// No description provided for @havok_mem_training_preference.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get havok_mem_training_preference;

  /// No description provided for @havok_mem_preference.
  ///
  /// In pt, this message translates to:
  /// **'Preferência'**
  String get havok_mem_preference;

  /// No description provided for @havok_mem_constraint.
  ///
  /// In pt, this message translates to:
  /// **'Restrição'**
  String get havok_mem_constraint;

  /// No description provided for @havok_mem_other.
  ///
  /// In pt, this message translates to:
  /// **'Outros'**
  String get havok_mem_other;

  /// No description provided for @havok_new_conversation.
  ///
  /// In pt, this message translates to:
  /// **'Nova conversa'**
  String get havok_new_conversation;

  /// No description provided for @havok_new_conversation_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível iniciar uma nova conversa.'**
  String get havok_new_conversation_error;

  /// No description provided for @garmin_internal_section.
  ///
  /// In pt, this message translates to:
  /// **'Análises do HAVOK'**
  String get garmin_internal_section;

  /// No description provided for @garmin_internal_allow.
  ///
  /// In pt, this message translates to:
  /// **'Permitir análises no HAVOK'**
  String get garmin_internal_allow;

  /// No description provided for @garmin_internal_allow_sub.
  ///
  /// In pt, this message translates to:
  /// **'O BLDR calcula seus dados Garmin internamente, sem IA externa.'**
  String get garmin_internal_allow_sub;

  /// No description provided for @garmin_internal_on.
  ///
  /// In pt, this message translates to:
  /// **'Análises no HAVOK ativadas'**
  String get garmin_internal_on;

  /// No description provided for @garmin_internal_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Análises Garmin no HAVOK'**
  String get garmin_internal_sheet_title;

  /// No description provided for @garmin_internal_sheet_data.
  ///
  /// In pt, this message translates to:
  /// **'Dados: sono, Body Battery, FC de repouso, estresse, passos e atividades dos últimos 7 dias.'**
  String get garmin_internal_sheet_data;

  /// No description provided for @garmin_internal_sheet_how.
  ///
  /// In pt, this message translates to:
  /// **'Como: o BLDR Analytics Engine calcula médias e tendências nos servidores do BLDR e o HAVOK mostra o resultado em um card.'**
  String get garmin_internal_sheet_how;

  /// No description provided for @garmin_internal_sheet_no_ai.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados Garmin não são enviados a nenhum fornecedor de IA, nem usados para treinar modelos.'**
  String get garmin_internal_sheet_no_ai;

  /// No description provided for @garmin_internal_revoke_title.
  ///
  /// In pt, this message translates to:
  /// **'Desativar análises Garmin no HAVOK?'**
  String get garmin_internal_revoke_title;

  /// No description provided for @garmin_internal_revoke_body.
  ///
  /// In pt, this message translates to:
  /// **'O HAVOK deixa de mostrar resumos com seus dados Garmin. A conexão com a Garmin continua.'**
  String get garmin_internal_revoke_body;

  /// No description provided for @havok_garmin_sleep_score.
  ///
  /// In pt, this message translates to:
  /// **'Sleep Score'**
  String get havok_garmin_sleep_score;

  /// No description provided for @havok_garmin_sleep_duration.
  ///
  /// In pt, this message translates to:
  /// **'Sono'**
  String get havok_garmin_sleep_duration;

  /// No description provided for @havok_garmin_body_battery.
  ///
  /// In pt, this message translates to:
  /// **'Body Battery'**
  String get havok_garmin_body_battery;

  /// No description provided for @havok_garmin_resting_hr.
  ///
  /// In pt, this message translates to:
  /// **'FC de repouso'**
  String get havok_garmin_resting_hr;

  /// No description provided for @havok_garmin_stress.
  ///
  /// In pt, this message translates to:
  /// **'Estresse médio'**
  String get havok_garmin_stress;

  /// No description provided for @havok_garmin_steps.
  ///
  /// In pt, this message translates to:
  /// **'Passos/dia'**
  String get havok_garmin_steps;

  /// No description provided for @havok_garmin_period.
  ///
  /// In pt, this message translates to:
  /// **'Média dos últimos {days} dias'**
  String havok_garmin_period(int days);

  /// No description provided for @havok_garmin_activities.
  ///
  /// In pt, this message translates to:
  /// **'{count} atividades · {minutes} min'**
  String havok_garmin_activities(int count, int minutes);

  /// No description provided for @havok_garmin_corr_sleep_battery.
  ///
  /// In pt, this message translates to:
  /// **'Sono e Body Battery variaram juntos no período (correlação, não causa).'**
  String get havok_garmin_corr_sleep_battery;

  /// No description provided for @havok_garmin_corr_stress_sleep.
  ///
  /// In pt, this message translates to:
  /// **'Estresse e Sleep Score variaram em sentidos opostos no período (correlação, não causa).'**
  String get havok_garmin_corr_stress_sleep;

  /// No description provided for @havok_garmin_computed_by.
  ///
  /// In pt, this message translates to:
  /// **'Calculado pelo BLDR Analytics · sem IA externa'**
  String get havok_garmin_computed_by;

  /// No description provided for @sport2_tagline.
  ///
  /// In pt, this message translates to:
  /// **'SEU ESPORTE. SEU RITMO.'**
  String get sport2_tagline;

  /// No description provided for @sport2_hub_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Tudo pronto para sua próxima atividade.'**
  String get sport2_hub_subtitle;

  /// No description provided for @sport2_outdoor_label.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADE AO AR LIVRE'**
  String get sport2_outdoor_label;

  /// No description provided for @sport2_run_caption.
  ///
  /// In pt, this message translates to:
  /// **'Corrida, caminhada e ciclismo'**
  String get sport2_run_caption;

  /// No description provided for @sport2_kind_run.
  ///
  /// In pt, this message translates to:
  /// **'Corrida'**
  String get sport2_kind_run;

  /// No description provided for @sport2_kind_walk.
  ///
  /// In pt, this message translates to:
  /// **'Caminhada'**
  String get sport2_kind_walk;

  /// No description provided for @sport2_kind_ride.
  ///
  /// In pt, this message translates to:
  /// **'Ciclismo'**
  String get sport2_kind_ride;

  /// No description provided for @sport2_kind_rounds.
  ///
  /// In pt, this message translates to:
  /// **'Round Timer'**
  String get sport2_kind_rounds;

  /// No description provided for @sport2_kind_match.
  ///
  /// In pt, this message translates to:
  /// **'Match Tracker'**
  String get sport2_kind_match;

  /// No description provided for @sport2_start_run.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar corrida'**
  String get sport2_start_run;

  /// No description provided for @sport2_start_walk.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar caminhada'**
  String get sport2_start_walk;

  /// No description provided for @sport2_start_ride.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar pedalada'**
  String get sport2_start_ride;

  /// No description provided for @sport2_modality_choose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher modalidade'**
  String get sport2_modality_choose;

  /// No description provided for @sport2_modality_sheet_title.
  ///
  /// In pt, this message translates to:
  /// **'Modalidade'**
  String get sport2_modality_sheet_title;

  /// No description provided for @sport2_more_sports.
  ///
  /// In pt, this message translates to:
  /// **'Mais esportes'**
  String get sport2_more_sports;

  /// No description provided for @sport2_explore.
  ///
  /// In pt, this message translates to:
  /// **'Explore'**
  String get sport2_explore;

  /// No description provided for @sport2_round_caption.
  ///
  /// In pt, this message translates to:
  /// **'Combate e intervalos'**
  String get sport2_round_caption;

  /// No description provided for @sport2_match_caption.
  ///
  /// In pt, this message translates to:
  /// **'Placar e partidas'**
  String get sport2_match_caption;

  /// No description provided for @sport2_your_activities.
  ///
  /// In pt, this message translates to:
  /// **'Suas atividades'**
  String get sport2_your_activities;

  /// No description provided for @sport2_your_activities_caption.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhe seus registros esportivos.'**
  String get sport2_your_activities_caption;

  /// No description provided for @sport2_explore_more.
  ///
  /// In pt, this message translates to:
  /// **'Explore mais'**
  String get sport2_explore_more;

  /// No description provided for @sport2_agenda.
  ///
  /// In pt, this message translates to:
  /// **'Agenda'**
  String get sport2_agenda;

  /// No description provided for @sport2_agenda_caption.
  ///
  /// In pt, this message translates to:
  /// **'Planeje atividades'**
  String get sport2_agenda_caption;

  /// No description provided for @sport2_routes.
  ///
  /// In pt, this message translates to:
  /// **'Rotas'**
  String get sport2_routes;

  /// No description provided for @sport2_routes_caption.
  ///
  /// In pt, this message translates to:
  /// **'Seus percursos'**
  String get sport2_routes_caption;

  /// No description provided for @sport2_stats.
  ///
  /// In pt, this message translates to:
  /// **'Estatísticas'**
  String get sport2_stats;

  /// No description provided for @sport2_stats_caption.
  ///
  /// In pt, this message translates to:
  /// **'Veja sua evolução'**
  String get sport2_stats_caption;

  /// No description provided for @sport2_back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get sport2_back;

  /// No description provided for @sport2_activities_title.
  ///
  /// In pt, this message translates to:
  /// **'Suas atividades'**
  String get sport2_activities_title;

  /// No description provided for @sport2_activities_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu histórico de performance'**
  String get sport2_activities_subtitle;

  /// No description provided for @sport2_last_30_days.
  ///
  /// In pt, this message translates to:
  /// **'Últimos 30 dias'**
  String get sport2_last_30_days;

  /// No description provided for @sport2_sessions.
  ///
  /// In pt, this message translates to:
  /// **'Sessões'**
  String get sport2_sessions;

  /// No description provided for @sport2_distance.
  ///
  /// In pt, this message translates to:
  /// **'Distância'**
  String get sport2_distance;

  /// No description provided for @sport2_time.
  ///
  /// In pt, this message translates to:
  /// **'Tempo'**
  String get sport2_time;

  /// No description provided for @sport2_filter_by.
  ///
  /// In pt, this message translates to:
  /// **'Filtrar por modalidade'**
  String get sport2_filter_by;

  /// No description provided for @sport2_filter_all.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get sport2_filter_all;

  /// No description provided for @sport2_filter_timer.
  ///
  /// In pt, this message translates to:
  /// **'Timer'**
  String get sport2_filter_timer;

  /// No description provided for @sport2_filter_match.
  ///
  /// In pt, this message translates to:
  /// **'Match'**
  String get sport2_filter_match;

  /// No description provided for @sport2_recent.
  ///
  /// In pt, this message translates to:
  /// **'Recentes'**
  String get sport2_recent;

  /// No description provided for @sport2_see_all.
  ///
  /// In pt, this message translates to:
  /// **'Ver tudo'**
  String get sport2_see_all;

  /// No description provided for @sport2_show_less.
  ///
  /// In pt, this message translates to:
  /// **'Ver menos'**
  String get sport2_show_less;

  /// No description provided for @sport2_load_more.
  ///
  /// In pt, this message translates to:
  /// **'Carregar mais'**
  String get sport2_load_more;

  /// No description provided for @sport2_today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get sport2_today;

  /// No description provided for @sport2_yesterday.
  ///
  /// In pt, this message translates to:
  /// **'Ontem'**
  String get sport2_yesterday;

  /// No description provided for @sport2_status_done_f.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get sport2_status_done_f;

  /// No description provided for @sport2_status_done_m.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get sport2_status_done_m;

  /// No description provided for @sport2_rounds_count.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 round} other{{count} rounds}}'**
  String sport2_rounds_count(int count);

  /// No description provided for @sport2_work_seconds.
  ///
  /// In pt, this message translates to:
  /// **'{value} de trabalho'**
  String sport2_work_seconds(String value);

  /// No description provided for @sport2_intensity.
  ///
  /// In pt, this message translates to:
  /// **'Intensidade {value}/10'**
  String sport2_intensity(int value);

  /// No description provided for @sport2_result_win.
  ///
  /// In pt, this message translates to:
  /// **'Vitória'**
  String get sport2_result_win;

  /// No description provided for @sport2_result_loss.
  ///
  /// In pt, this message translates to:
  /// **'Derrota'**
  String get sport2_result_loss;

  /// No description provided for @sport2_result_draw.
  ///
  /// In pt, this message translates to:
  /// **'Empate'**
  String get sport2_result_draw;

  /// No description provided for @sport2_activities_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma atividade registrada ainda. Comece pelo BLDR RUN, Round Timer ou Match Tracker.'**
  String get sport2_activities_empty;

  /// No description provided for @sport2_activities_filter_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma atividade desta modalidade.'**
  String get sport2_activities_filter_empty;

  /// No description provided for @sport2_search_hint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar atividades'**
  String get sport2_search_hint;

  /// No description provided for @sport2_load_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar suas atividades.'**
  String get sport2_load_error;

  /// No description provided for @sport2_retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get sport2_retry;

  /// No description provided for @sport2_delete_activity.
  ///
  /// In pt, this message translates to:
  /// **'Excluir atividade'**
  String get sport2_delete_activity;

  /// No description provided for @sport2_delete_activity_body.
  ///
  /// In pt, this message translates to:
  /// **'A atividade será removida do seu histórico. Isso não pode ser desfeito.'**
  String get sport2_delete_activity_body;

  /// No description provided for @sport2_deleted.
  ///
  /// In pt, this message translates to:
  /// **'Atividade excluída.'**
  String get sport2_deleted;

  /// No description provided for @sport2_delete_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível excluir a atividade.'**
  String get sport2_delete_error;

  /// No description provided for @sport2_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get sport2_cancel;

  /// No description provided for @sport2_delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get sport2_delete;

  /// No description provided for @sport2_evolution_title.
  ///
  /// In pt, this message translates to:
  /// **'Evolução'**
  String get sport2_evolution_title;

  /// No description provided for @sport2_evolution_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu desempenho nos esportes'**
  String get sport2_evolution_subtitle;

  /// No description provided for @sport2_period_7d.
  ///
  /// In pt, this message translates to:
  /// **'7D'**
  String get sport2_period_7d;

  /// No description provided for @sport2_period_30d.
  ///
  /// In pt, this message translates to:
  /// **'30D'**
  String get sport2_period_30d;

  /// No description provided for @sport2_period_90d.
  ///
  /// In pt, this message translates to:
  /// **'90D'**
  String get sport2_period_90d;

  /// No description provided for @sport2_period_1y.
  ///
  /// In pt, this message translates to:
  /// **'1A'**
  String get sport2_period_1y;

  /// No description provided for @sport2_active_time.
  ///
  /// In pt, this message translates to:
  /// **'Tempo ativo'**
  String get sport2_active_time;

  /// No description provided for @sport2_avg_pace.
  ///
  /// In pt, this message translates to:
  /// **'Pace médio'**
  String get sport2_avg_pace;

  /// No description provided for @sport2_distance_chart.
  ///
  /// In pt, this message translates to:
  /// **'Distância percorrida'**
  String get sport2_distance_chart;

  /// No description provided for @sport2_chart_last_days.
  ///
  /// In pt, this message translates to:
  /// **'Últimos {count} dias'**
  String sport2_chart_last_days(int count);

  /// No description provided for @sport2_chart_last_weeks.
  ///
  /// In pt, this message translates to:
  /// **'Últimas {count} semanas'**
  String sport2_chart_last_weeks(int count);

  /// No description provided for @sport2_chart_last_months.
  ///
  /// In pt, this message translates to:
  /// **'Últimos {count} meses'**
  String sport2_chart_last_months(int count);

  /// No description provided for @sport2_week_short.
  ///
  /// In pt, this message translates to:
  /// **'Sem {n}'**
  String sport2_week_short(int n);

  /// No description provided for @sport2_by_sport.
  ///
  /// In pt, this message translates to:
  /// **'Atividade por esporte'**
  String get sport2_by_sport;

  /// No description provided for @sport2_sessions_count.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 sessões} =1{1 sessão} other{{count} sessões}}'**
  String sport2_sessions_count(int count);

  /// No description provided for @sport2_vs_previous.
  ///
  /// In pt, this message translates to:
  /// **'{delta} sessões vs. período anterior'**
  String sport2_vs_previous(String delta);

  /// No description provided for @sport2_evolution_empty.
  ///
  /// In pt, this message translates to:
  /// **'Sem atividades neste período. Suas métricas aparecem aqui assim que você registrar uma atividade.'**
  String get sport2_evolution_empty;

  /// No description provided for @sport2_no_data.
  ///
  /// In pt, this message translates to:
  /// **'—'**
  String get sport2_no_data;

  /// No description provided for @sport2_speed_avg.
  ///
  /// In pt, this message translates to:
  /// **'Velocidade média'**
  String get sport2_speed_avg;

  /// No description provided for @sport2_share_title_run.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar corrida'**
  String get sport2_share_title_run;

  /// No description provided for @sport2_share_title_walk.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar caminhada'**
  String get sport2_share_title_walk;

  /// No description provided for @sport2_share_title_ride.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar pedalada'**
  String get sport2_share_title_ride;

  /// No description provided for @sport2_share_title_rounds.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar Round Timer'**
  String get sport2_share_title_rounds;

  /// No description provided for @sport2_share_title_match.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar partida'**
  String get sport2_share_title_match;

  /// No description provided for @sport2_share_overlay.
  ///
  /// In pt, this message translates to:
  /// **'Overlay'**
  String get sport2_share_overlay;

  /// No description provided for @sport2_share_card.
  ///
  /// In pt, this message translates to:
  /// **'Card'**
  String get sport2_share_card;

  /// No description provided for @sport2_share_transparent.
  ///
  /// In pt, this message translates to:
  /// **'Área transparente'**
  String get sport2_share_transparent;

  /// No description provided for @sport2_share_caption_overlay_gps.
  ///
  /// In pt, this message translates to:
  /// **'PNG transparente · percurso + métricas'**
  String get sport2_share_caption_overlay_gps;

  /// No description provided for @sport2_share_caption_card_gps.
  ///
  /// In pt, this message translates to:
  /// **'Card completo · mapa + percurso + métricas'**
  String get sport2_share_caption_card_gps;

  /// No description provided for @sport2_share_caption_overlay.
  ///
  /// In pt, this message translates to:
  /// **'PNG transparente · métricas da sessão'**
  String get sport2_share_caption_overlay;

  /// No description provided for @sport2_share_caption_card.
  ///
  /// In pt, this message translates to:
  /// **'Card BLDR · métricas da sessão'**
  String get sport2_share_caption_card;

  /// No description provided for @sport2_share_save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar imagem'**
  String get sport2_share_save;

  /// No description provided for @sport2_share_share.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get sport2_share_share;

  /// No description provided for @sport2_share_saved.
  ///
  /// In pt, this message translates to:
  /// **'Imagem salva na galeria.'**
  String get sport2_share_saved;

  /// No description provided for @sport2_share_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar a imagem. Tente novamente.'**
  String get sport2_share_error;

  /// No description provided for @sport2_share_permission.
  ///
  /// In pt, this message translates to:
  /// **'Permita o acesso às Fotos nos Ajustes para salvar a imagem.'**
  String get sport2_share_permission;

  /// No description provided for @sport2_share_rounds_done.
  ///
  /// In pt, this message translates to:
  /// **'Rounds concluídos'**
  String get sport2_share_rounds_done;

  /// No description provided for @sport2_share_total.
  ///
  /// In pt, this message translates to:
  /// **'Sessão total'**
  String get sport2_share_total;

  /// No description provided for @sport2_work.
  ///
  /// In pt, this message translates to:
  /// **'Trabalho'**
  String get sport2_work;

  /// No description provided for @sport2_rest.
  ///
  /// In pt, this message translates to:
  /// **'Descanso'**
  String get sport2_rest;

  /// No description provided for @sport2_pace.
  ///
  /// In pt, this message translates to:
  /// **'Pace'**
  String get sport2_pace;

  /// No description provided for @sport2_speed.
  ///
  /// In pt, this message translates to:
  /// **'Velocidade'**
  String get sport2_speed;

  /// No description provided for @sport2_intensity_label.
  ///
  /// In pt, this message translates to:
  /// **'Intensidade'**
  String get sport2_intensity_label;

  /// No description provided for @sport2_route_map.
  ///
  /// In pt, this message translates to:
  /// **'Mapa do percurso'**
  String get sport2_route_map;

  /// No description provided for @sport2_favorite.
  ///
  /// In pt, this message translates to:
  /// **'Favoritar rota'**
  String get sport2_favorite;

  /// No description provided for @sport2_unfavorite.
  ///
  /// In pt, this message translates to:
  /// **'Remover favorita'**
  String get sport2_unfavorite;

  /// No description provided for @sport2_favorite_added.
  ///
  /// In pt, this message translates to:
  /// **'Rota adicionada às favoritas.'**
  String get sport2_favorite_added;

  /// No description provided for @sport2_favorite_removed.
  ///
  /// In pt, this message translates to:
  /// **'Rota removida das favoritas.'**
  String get sport2_favorite_removed;

  /// No description provided for @sport2_favorite_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível atualizar a favorita.'**
  String get sport2_favorite_error;

  /// No description provided for @sport2_routes_title.
  ///
  /// In pt, this message translates to:
  /// **'Rotas'**
  String get sport2_routes_title;

  /// No description provided for @sport2_routes_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Seus percursos do BLDR RUN'**
  String get sport2_routes_subtitle;

  /// No description provided for @sport2_routes_recent.
  ///
  /// In pt, this message translates to:
  /// **'Recentes'**
  String get sport2_routes_recent;

  /// No description provided for @sport2_routes_favorites.
  ///
  /// In pt, this message translates to:
  /// **'Favoritas'**
  String get sport2_routes_favorites;

  /// No description provided for @sport2_routes_empty.
  ///
  /// In pt, this message translates to:
  /// **'Seus percursos com GPS aparecem aqui depois da primeira atividade no BLDR RUN.'**
  String get sport2_routes_empty;

  /// No description provided for @sport2_routes_fav_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma rota favorita ainda. Abra um percurso e toque em Favoritar rota.'**
  String get sport2_routes_fav_empty;

  /// No description provided for @sport2_routes_start.
  ///
  /// In pt, this message translates to:
  /// **'Correr esta rota'**
  String get sport2_routes_start;

  /// No description provided for @sport2_agenda_prev.
  ///
  /// In pt, this message translates to:
  /// **'Mês anterior'**
  String get sport2_agenda_prev;

  /// No description provided for @sport2_agenda_next.
  ///
  /// In pt, this message translates to:
  /// **'Próximo mês'**
  String get sport2_agenda_next;

  /// No description provided for @sport2_agenda_empty.
  ///
  /// In pt, this message translates to:
  /// **'Nada neste dia. Toque em Agendar atividade para planejar.'**
  String get sport2_agenda_empty;

  /// No description provided for @sport2_agenda_schedule.
  ///
  /// In pt, this message translates to:
  /// **'Agendar atividade'**
  String get sport2_agenda_schedule;

  /// No description provided for @sport2_agenda_sheet_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma modalidade e defina o horário.'**
  String get sport2_agenda_sheet_subtitle;

  /// No description provided for @sport2_agenda_modality.
  ///
  /// In pt, this message translates to:
  /// **'Modalidade'**
  String get sport2_agenda_modality;

  /// No description provided for @sport2_agenda_date.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get sport2_agenda_date;

  /// No description provided for @sport2_agenda_time.
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get sport2_agenda_time;

  /// No description provided for @sport2_agenda_goal.
  ///
  /// In pt, this message translates to:
  /// **'Meta'**
  String get sport2_agenda_goal;

  /// No description provided for @sport2_agenda_goal_optional.
  ///
  /// In pt, this message translates to:
  /// **'Meta de distância (opcional)'**
  String get sport2_agenda_goal_optional;

  /// No description provided for @sport2_agenda_goal_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: 5'**
  String get sport2_agenda_goal_hint;

  /// No description provided for @sport2_agenda_goal_value.
  ///
  /// In pt, this message translates to:
  /// **'Meta: {value}'**
  String sport2_agenda_goal_value(String value);

  /// No description provided for @sport2_agenda_notes.
  ///
  /// In pt, this message translates to:
  /// **'Observação (opcional)'**
  String get sport2_agenda_notes;

  /// No description provided for @sport2_agenda_notes_hint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Tênis com o João'**
  String get sport2_agenda_notes_hint;

  /// No description provided for @sport2_agenda_save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar agendamento'**
  String get sport2_agenda_save;

  /// No description provided for @sport2_agenda_saving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando…'**
  String get sport2_agenda_saving;

  /// No description provided for @sport2_agenda_saved.
  ///
  /// In pt, this message translates to:
  /// **'Atividade agendada.'**
  String get sport2_agenda_saved;

  /// No description provided for @sport2_agenda_save_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar. Tente novamente.'**
  String get sport2_agenda_save_error;

  /// No description provided for @sport2_agenda_err_past.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um horário a partir de agora.'**
  String get sport2_agenda_err_past;

  /// No description provided for @sport2_agenda_err_goal.
  ///
  /// In pt, this message translates to:
  /// **'Informe a meta em km (0,1 a 500).'**
  String get sport2_agenda_err_goal;

  /// No description provided for @sport2_agenda_err_notes.
  ///
  /// In pt, this message translates to:
  /// **'Observação muito longa (máx. 280).'**
  String get sport2_agenda_err_notes;

  /// No description provided for @sport2_agenda_planned_eyebrow.
  ///
  /// In pt, this message translates to:
  /// **'Atividade planejada'**
  String get sport2_agenda_planned_eyebrow;

  /// No description provided for @sport2_agenda_start.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar atividade'**
  String get sport2_agenda_start;

  /// No description provided for @sport2_agenda_edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar agendamento'**
  String get sport2_agenda_edit;

  /// No description provided for @sport2_agenda_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar atividade'**
  String get sport2_agenda_cancel;

  /// No description provided for @sport2_agenda_cancel_title.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar atividade?'**
  String get sport2_agenda_cancel_title;

  /// No description provided for @sport2_agenda_cancel_body.
  ///
  /// In pt, this message translates to:
  /// **'O agendamento será removido da sua agenda.'**
  String get sport2_agenda_cancel_body;

  /// No description provided for @sport2_agenda_cancelled.
  ///
  /// In pt, this message translates to:
  /// **'Atividade cancelada.'**
  String get sport2_agenda_cancelled;

  /// No description provided for @sport2_agenda_status_planned.
  ///
  /// In pt, this message translates to:
  /// **'Planejada'**
  String get sport2_agenda_status_planned;

  /// No description provided for @sport2_agenda_status_done.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get sport2_agenda_status_done;

  /// No description provided for @sport2_agenda_status_overdue.
  ///
  /// In pt, this message translates to:
  /// **'Pendente'**
  String get sport2_agenda_status_overdue;

  /// No description provided for @sport2_run_gps_off.
  ///
  /// In pt, this message translates to:
  /// **'Ative a localização do aparelho para rastrear a atividade.'**
  String get sport2_run_gps_off;

  /// No description provided for @sport2_run_perm_title.
  ///
  /// In pt, this message translates to:
  /// **'Localização necessária'**
  String get sport2_run_perm_title;

  /// No description provided for @sport2_run_perm_body.
  ///
  /// In pt, this message translates to:
  /// **'O BLDR RUN usa sua localização só durante a atividade para medir percurso, distância e ritmo. Permita o acesso nos Ajustes.'**
  String get sport2_run_perm_body;

  /// No description provided for @sport2_run_perm_open.
  ///
  /// In pt, this message translates to:
  /// **'Abrir Ajustes'**
  String get sport2_run_perm_open;

  /// No description provided for @sport2_run_notif_title.
  ///
  /// In pt, this message translates to:
  /// **'BLDR RUN em andamento'**
  String get sport2_run_notif_title;

  /// No description provided for @sport2_run_notif_body.
  ///
  /// In pt, this message translates to:
  /// **'Registrando seu percurso.'**
  String get sport2_run_notif_body;

  /// No description provided for @sport2_run_live.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento'**
  String get sport2_run_live;

  /// No description provided for @sport2_run_paused.
  ///
  /// In pt, this message translates to:
  /// **'Atividade pausada'**
  String get sport2_run_paused;

  /// No description provided for @sport2_run_weak_signal.
  ///
  /// In pt, this message translates to:
  /// **'Sinal de GPS fraco'**
  String get sport2_run_weak_signal;

  /// No description provided for @sport2_run_pause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get sport2_run_pause;

  /// No description provided for @sport2_run_resume.
  ///
  /// In pt, this message translates to:
  /// **'Retomar'**
  String get sport2_run_resume;

  /// No description provided for @sport2_run_finish.
  ///
  /// In pt, this message translates to:
  /// **'Finalizar'**
  String get sport2_run_finish;

  /// No description provided for @sport2_run_recenter.
  ///
  /// In pt, this message translates to:
  /// **'Centralizar no mapa'**
  String get sport2_run_recenter;

  /// No description provided for @sport2_run_done_run.
  ///
  /// In pt, this message translates to:
  /// **'Corrida concluída'**
  String get sport2_run_done_run;

  /// No description provided for @sport2_run_done_walk.
  ///
  /// In pt, this message translates to:
  /// **'Caminhada concluída'**
  String get sport2_run_done_walk;

  /// No description provided for @sport2_run_done_ride.
  ///
  /// In pt, this message translates to:
  /// **'Pedalada concluída'**
  String get sport2_run_done_ride;

  /// No description provided for @sport2_run_done_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu percurso está pronto para compartilhar'**
  String get sport2_run_done_subtitle;

  /// No description provided for @sport2_run_save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar atividade'**
  String get sport2_run_save;

  /// No description provided for @sport2_run_saved_label.
  ///
  /// In pt, this message translates to:
  /// **'Salva'**
  String get sport2_run_saved_label;

  /// No description provided for @sport2_run_saved.
  ///
  /// In pt, this message translates to:
  /// **'Atividade salva no seu histórico.'**
  String get sport2_run_saved;

  /// No description provided for @sport2_run_discard_title.
  ///
  /// In pt, this message translates to:
  /// **'Descartar atividade?'**
  String get sport2_run_discard_title;

  /// No description provided for @sport2_run_discard_body.
  ///
  /// In pt, this message translates to:
  /// **'O percurso ainda não foi salvo e será perdido.'**
  String get sport2_run_discard_body;

  /// No description provided for @sport2_run_discard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get sport2_run_discard;

  /// No description provided for @sport2_close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get sport2_close;

  /// No description provided for @sport2_tracker_saved.
  ///
  /// In pt, this message translates to:
  /// **'Sessão salva no seu histórico.'**
  String get sport2_tracker_saved;

  /// No description provided for @sport2_rt_ready.
  ///
  /// In pt, this message translates to:
  /// **'Pronto para começar'**
  String get sport2_rt_ready;

  /// No description provided for @sport2_rt_prep.
  ///
  /// In pt, this message translates to:
  /// **'Preparar'**
  String get sport2_rt_prep;

  /// No description provided for @sport2_rt_round_live.
  ///
  /// In pt, this message translates to:
  /// **'Round em andamento'**
  String get sport2_rt_round_live;

  /// No description provided for @sport2_rt_rest_live.
  ///
  /// In pt, this message translates to:
  /// **'Descanso'**
  String get sport2_rt_rest_live;

  /// No description provided for @sport2_rt_paused.
  ///
  /// In pt, this message translates to:
  /// **'Pausado'**
  String get sport2_rt_paused;

  /// No description provided for @sport2_rt_done.
  ///
  /// In pt, this message translates to:
  /// **'Sessão finalizada'**
  String get sport2_rt_done;

  /// No description provided for @sport2_rt_round_of.
  ///
  /// In pt, this message translates to:
  /// **'Round {current} de {total}'**
  String sport2_rt_round_of(int current, int total);

  /// No description provided for @sport2_rt_round.
  ///
  /// In pt, this message translates to:
  /// **'Round'**
  String get sport2_rt_round;

  /// No description provided for @sport2_rt_rounds.
  ///
  /// In pt, this message translates to:
  /// **'Rounds'**
  String get sport2_rt_rounds;

  /// No description provided for @sport2_rt_less.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir'**
  String get sport2_rt_less;

  /// No description provided for @sport2_rt_more.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar'**
  String get sport2_rt_more;

  /// No description provided for @sport2_rt_history.
  ///
  /// In pt, this message translates to:
  /// **'Últimas sessões'**
  String get sport2_rt_history;

  /// No description provided for @sport2_rt_history_row.
  ///
  /// In pt, this message translates to:
  /// **'{rounds} rounds · {time}'**
  String sport2_rt_history_row(String rounds, String time);

  /// No description provided for @sport2_rt_restart.
  ///
  /// In pt, this message translates to:
  /// **'Reiniciar'**
  String get sport2_rt_restart;

  /// No description provided for @sport2_rt_start.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar'**
  String get sport2_rt_start;

  /// No description provided for @sport2_rt_summary_title.
  ///
  /// In pt, this message translates to:
  /// **'Sessão concluída'**
  String get sport2_rt_summary_title;

  /// No description provided for @sport2_rt_save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar sessão'**
  String get sport2_rt_save;

  /// No description provided for @sport2_tracker_leave_title.
  ///
  /// In pt, this message translates to:
  /// **'Sair da sessão?'**
  String get sport2_tracker_leave_title;

  /// No description provided for @sport2_tracker_leave_body.
  ///
  /// In pt, this message translates to:
  /// **'A sessão em andamento será perdida.'**
  String get sport2_tracker_leave_body;

  /// No description provided for @sport2_mt_waiting.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando início'**
  String get sport2_mt_waiting;

  /// No description provided for @sport2_mt_live.
  ///
  /// In pt, this message translates to:
  /// **'Partida em andamento'**
  String get sport2_mt_live;

  /// No description provided for @sport2_mt_done.
  ///
  /// In pt, this message translates to:
  /// **'Partida finalizada'**
  String get sport2_mt_done;

  /// No description provided for @sport2_mt_score.
  ///
  /// In pt, this message translates to:
  /// **'Placar da partida'**
  String get sport2_mt_score;

  /// No description provided for @sport2_mt_set_live.
  ///
  /// In pt, this message translates to:
  /// **'Set {n}  ·  em andamento'**
  String sport2_mt_set_live(int n);

  /// No description provided for @sport2_mt_you.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get sport2_mt_you;

  /// No description provided for @sport2_mt_opponent.
  ///
  /// In pt, this message translates to:
  /// **'Adversário'**
  String get sport2_mt_opponent;

  /// No description provided for @sport2_mt_add_set.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar set'**
  String get sport2_mt_add_set;

  /// No description provided for @sport2_mt_intensity.
  ///
  /// In pt, this message translates to:
  /// **'Intensidade percebida'**
  String get sport2_mt_intensity;

  /// No description provided for @sport2_mt_summary_title.
  ///
  /// In pt, this message translates to:
  /// **'Partida concluída'**
  String get sport2_mt_summary_title;

  /// No description provided for @sport2_mt_summary_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'{modality}  ·  {result}  ·  {won} a {lost}'**
  String sport2_mt_summary_subtitle(
      String modality, String result, int won, int lost);

  /// No description provided for @sport2_mt_sets_played.
  ///
  /// In pt, this message translates to:
  /// **'Sets jogados'**
  String get sport2_mt_sets_played;

  /// No description provided for @sport2_mt_result.
  ///
  /// In pt, this message translates to:
  /// **'Resultado'**
  String get sport2_mt_result;

  /// No description provided for @sport2_mt_duration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get sport2_mt_duration;

  /// No description provided for @sport2_mt_set_n.
  ///
  /// In pt, this message translates to:
  /// **'Set {n}'**
  String sport2_mt_set_n(int n);

  /// No description provided for @sport2_mt_new.
  ///
  /// In pt, this message translates to:
  /// **'Nova partida'**
  String get sport2_mt_new;

  /// No description provided for @havok2_status_context.
  ///
  /// In pt, this message translates to:
  /// **'Contexto BLDR ativo • {screen}'**
  String havok2_status_context(String screen);

  /// No description provided for @havok2_new_chat.
  ///
  /// In pt, this message translates to:
  /// **'Nova conversa'**
  String get havok2_new_chat;

  /// No description provided for @havok2_memory.
  ///
  /// In pt, this message translates to:
  /// **'Memória do HAVOK'**
  String get havok2_memory;

  /// No description provided for @havok2_hero_title.
  ///
  /// In pt, this message translates to:
  /// **'O que vamos analisar hoje?'**
  String get havok2_hero_title;

  /// No description provided for @havok2_hero_sub.
  ///
  /// In pt, this message translates to:
  /// **'Sua nutrição, macros e treinos cruzados em tempo real.'**
  String get havok2_hero_sub;

  /// No description provided for @havok2_ctx_remaining.
  ///
  /// In pt, this message translates to:
  /// **'Restante'**
  String get havok2_ctx_remaining;

  /// No description provided for @havok2_ctx_kcal.
  ///
  /// In pt, this message translates to:
  /// **'{value} kcal'**
  String havok2_ctx_kcal(String value);

  /// No description provided for @havok2_ctx_protein.
  ///
  /// In pt, this message translates to:
  /// **'Proteína'**
  String get havok2_ctx_protein;

  /// No description provided for @havok2_ctx_protein_left.
  ///
  /// In pt, this message translates to:
  /// **'{grams}g faltam'**
  String havok2_ctx_protein_left(String grams);

  /// No description provided for @havok2_ctx_protein_done.
  ///
  /// In pt, this message translates to:
  /// **'Meta batida'**
  String get havok2_ctx_protein_done;

  /// No description provided for @havok2_ctx_iqd.
  ///
  /// In pt, this message translates to:
  /// **'IQD hoje'**
  String get havok2_ctx_iqd;

  /// No description provided for @havok2_ctx_iqd_value.
  ///
  /// In pt, this message translates to:
  /// **'{score} · {label}'**
  String havok2_ctx_iqd_value(String score, String label);

  /// No description provided for @havok2_suggestions.
  ///
  /// In pt, this message translates to:
  /// **'Sugestões para hoje'**
  String get havok2_suggestions;

  /// No description provided for @havok2_prompt_nutri_1.
  ///
  /// In pt, this message translates to:
  /// **'Montar refeição pro que falta hoje'**
  String get havok2_prompt_nutri_1;

  /// No description provided for @havok2_prompt_nutri_2.
  ///
  /// In pt, this message translates to:
  /// **'Lanche rápido com 30g de proteína'**
  String get havok2_prompt_nutri_2;

  /// No description provided for @havok2_prompt_nutri_3.
  ///
  /// In pt, this message translates to:
  /// **'Como melhorar meu IQD hoje?'**
  String get havok2_prompt_nutri_3;

  /// No description provided for @havok2_free_counter.
  ///
  /// In pt, this message translates to:
  /// **'Plano grátis · {remaining}/{limit} {remaining, plural, =1{mensagem restante} other{mensagens restantes}} hoje'**
  String havok2_free_counter(int remaining, int limit);

  /// No description provided for @havok2_club_cta.
  ///
  /// In pt, this message translates to:
  /// **'BLDR CLUB →'**
  String get havok2_club_cta;

  /// No description provided for @havok2_hint.
  ///
  /// In pt, this message translates to:
  /// **'Pergunte ao HAVOK...'**
  String get havok2_hint;

  /// No description provided for @havok2_hint_listening.
  ///
  /// In pt, this message translates to:
  /// **'Ouvindo...'**
  String get havok2_hint_listening;

  /// No description provided for @havok2_camera.
  ///
  /// In pt, this message translates to:
  /// **'Enviar foto'**
  String get havok2_camera;

  /// No description provided for @havok2_mic.
  ///
  /// In pt, this message translates to:
  /// **'Falar com o HAVOK'**
  String get havok2_mic;

  /// No description provided for @havok2_send.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get havok2_send;

  /// No description provided for @havok2_photo_title.
  ///
  /// In pt, this message translates to:
  /// **'Enviar foto ao HAVOK'**
  String get havok2_photo_title;

  /// No description provided for @havok2_photo_camera.
  ///
  /// In pt, this message translates to:
  /// **'Tirar foto'**
  String get havok2_photo_camera;

  /// No description provided for @havok2_photo_gallery.
  ///
  /// In pt, this message translates to:
  /// **'Escolher da galeria'**
  String get havok2_photo_gallery;

  /// No description provided for @havok2_photo_default.
  ///
  /// In pt, this message translates to:
  /// **'Analise esta foto.'**
  String get havok2_photo_default;

  /// No description provided for @havok2_photo_meal_default.
  ///
  /// In pt, this message translates to:
  /// **'Estime os macros desta refeição.'**
  String get havok2_photo_meal_default;

  /// No description provided for @havok2_image_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível usar essa imagem.'**
  String get havok2_image_error;

  /// No description provided for @havok2_mic_unavailable.
  ///
  /// In pt, this message translates to:
  /// **'Microfone indisponível. Verifique a permissão.'**
  String get havok2_mic_unavailable;

  /// No description provided for @havok2_recipe_badge.
  ///
  /// In pt, this message translates to:
  /// **'Receita sugerida'**
  String get havok2_recipe_badge;

  /// No description provided for @havok2_recipe_photo_badge.
  ///
  /// In pt, this message translates to:
  /// **'Refeição estimada'**
  String get havok2_recipe_photo_badge;

  /// No description provided for @havok2_kcal.
  ///
  /// In pt, this message translates to:
  /// **'kcal'**
  String get havok2_kcal;

  /// No description provided for @havok2_protein.
  ///
  /// In pt, this message translates to:
  /// **'Proteína'**
  String get havok2_protein;

  /// No description provided for @havok2_carbs.
  ///
  /// In pt, this message translates to:
  /// **'Carbo'**
  String get havok2_carbs;

  /// No description provided for @havok2_fat.
  ///
  /// In pt, this message translates to:
  /// **'Gordura'**
  String get havok2_fat;

  /// No description provided for @havok2_register.
  ///
  /// In pt, this message translates to:
  /// **'Registrar no diário'**
  String get havok2_register;

  /// No description provided for @havok2_logged.
  ///
  /// In pt, this message translates to:
  /// **'Registrado em {meal}'**
  String havok2_logged(String meal);

  /// No description provided for @havok2_meal_title.
  ///
  /// In pt, this message translates to:
  /// **'Em qual refeição registrar?'**
  String get havok2_meal_title;

  /// No description provided for @havok2_meal_sub.
  ///
  /// In pt, this message translates to:
  /// **'{name} · {kcal} kcal · {protein}g P'**
  String havok2_meal_sub(String name, String kcal, String protein);

  /// No description provided for @havok2_meal_hours.
  ///
  /// In pt, this message translates to:
  /// **'{start}h–{end}h'**
  String havok2_meal_hours(String start, String end);

  /// No description provided for @havok2_meal_suggested.
  ///
  /// In pt, this message translates to:
  /// **'Sugerida agora'**
  String get havok2_meal_suggested;

  /// No description provided for @havok2_meal_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar em {meal}'**
  String havok2_meal_confirm(String meal);

  /// No description provided for @havok2_save_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível registrar. Tente de novo.'**
  String get havok2_save_error;

  /// No description provided for @havok2_limit_title.
  ///
  /// In pt, this message translates to:
  /// **'Limite diário atingido ({used}/{limit})'**
  String havok2_limit_title(int used, int limit);

  /// No description provided for @havok2_limit_body.
  ///
  /// In pt, this message translates to:
  /// **'Você usou as {limit} mensagens grátis de hoje. Com o BLDR CLUB, o HAVOK fica ilimitado — ou volte amanhã.'**
  String havok2_limit_body(int limit);

  /// No description provided for @havok2_unlock.
  ///
  /// In pt, this message translates to:
  /// **'Desbloquear BLDR CLUB'**
  String get havok2_unlock;

  /// No description provided for @havok2_error.
  ///
  /// In pt, this message translates to:
  /// **'O HAVOK não respondeu. Tente de novo.'**
  String get havok2_error;

  /// No description provided for @onb2_step_of.
  ///
  /// In pt, this message translates to:
  /// **'ETAPA {step} DE {total}'**
  String onb2_step_of(int step, int total);

  /// No description provided for @onb2_skip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get onb2_skip;

  /// No description provided for @onb2_back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get onb2_back;

  /// No description provided for @onb2_continue.
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR'**
  String get onb2_continue;

  /// No description provided for @onb2_start_now.
  ///
  /// In pt, this message translates to:
  /// **'COMEÇAR AGORA'**
  String get onb2_start_now;

  /// No description provided for @onb2_generate.
  ///
  /// In pt, this message translates to:
  /// **'GERAR MEU PLANO'**
  String get onb2_generate;

  /// No description provided for @onb2_welcome_pill.
  ///
  /// In pt, this message translates to:
  /// **'LEVA MENOS DE 1 MINUTO'**
  String get onb2_welcome_pill;

  /// No description provided for @onb2_welcome_title.
  ///
  /// In pt, this message translates to:
  /// **'Seu plano de treino e dieta pronto em 1 minuto'**
  String get onb2_welcome_title;

  /// No description provided for @onb2_welcome_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'A IA HAVOK analisa seu corpo, rotina e objetivo para montar sua semana sob medida.'**
  String get onb2_welcome_subtitle;

  /// No description provided for @onb2_benefit_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos personalizados'**
  String get onb2_benefit_workouts;

  /// No description provided for @onb2_benefit_workouts_sub.
  ///
  /// In pt, this message translates to:
  /// **'Divisão, volume e exercícios adaptados ao seu nível.'**
  String get onb2_benefit_workouts_sub;

  /// No description provided for @onb2_benefit_macros.
  ///
  /// In pt, this message translates to:
  /// **'Macros e calorias exatas'**
  String get onb2_benefit_macros;

  /// No description provided for @onb2_benefit_macros_sub.
  ///
  /// In pt, this message translates to:
  /// **'Meta diária de proteína, carboidratos, gordura e água.'**
  String get onb2_benefit_macros_sub;

  /// No description provided for @onb2_benefit_havok.
  ///
  /// In pt, this message translates to:
  /// **'Evolução contínua com HAVOK'**
  String get onb2_benefit_havok;

  /// No description provided for @onb2_benefit_havok_sub.
  ///
  /// In pt, this message translates to:
  /// **'Ajustes inteligentes conforme seu progresso real.'**
  String get onb2_benefit_havok_sub;

  /// No description provided for @onb2_goal_title.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o seu objetivo?'**
  String get onb2_goal_title;

  /// No description provided for @onb2_goal_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Definimos suas calorias e o volume de treino a partir daqui.'**
  String get onb2_goal_subtitle;

  /// No description provided for @onb2_goal_lose.
  ///
  /// In pt, this message translates to:
  /// **'Perder Gordura'**
  String get onb2_goal_lose;

  /// No description provided for @onb2_goal_lose_sub.
  ///
  /// In pt, this message translates to:
  /// **'Déficit calórico preservando massa magra.'**
  String get onb2_goal_lose_sub;

  /// No description provided for @onb2_goal_maintain.
  ///
  /// In pt, this message translates to:
  /// **'Manter o Peso'**
  String get onb2_goal_maintain;

  /// No description provided for @onb2_goal_maintain_sub.
  ///
  /// In pt, this message translates to:
  /// **'Recomposição corporal e consistência.'**
  String get onb2_goal_maintain_sub;

  /// No description provided for @onb2_goal_gain.
  ///
  /// In pt, this message translates to:
  /// **'Ganhar Massa Muscular'**
  String get onb2_goal_gain;

  /// No description provided for @onb2_goal_gain_sub.
  ///
  /// In pt, this message translates to:
  /// **'Superávit controlado para hipertrofia.'**
  String get onb2_goal_gain_sub;

  /// No description provided for @onb2_pace_label.
  ///
  /// In pt, this message translates to:
  /// **'RITMO DESEJADO'**
  String get onb2_pace_label;

  /// No description provided for @onb2_pace_adjustable.
  ///
  /// In pt, this message translates to:
  /// **'Ajustável depois'**
  String get onb2_pace_adjustable;

  /// No description provided for @onb2_pace_light.
  ///
  /// In pt, this message translates to:
  /// **'Leve'**
  String get onb2_pace_light;

  /// No description provided for @onb2_pace_moderate.
  ///
  /// In pt, this message translates to:
  /// **'Moderado'**
  String get onb2_pace_moderate;

  /// No description provided for @onb2_pace_aggressive.
  ///
  /// In pt, this message translates to:
  /// **'Agressivo'**
  String get onb2_pace_aggressive;

  /// No description provided for @onb2_pace_light_sub.
  ///
  /// In pt, this message translates to:
  /// **'Mais flexível'**
  String get onb2_pace_light_sub;

  /// No description provided for @onb2_pace_moderate_sub.
  ///
  /// In pt, this message translates to:
  /// **'Recomendado'**
  String get onb2_pace_moderate_sub;

  /// No description provided for @onb2_pace_aggressive_sub.
  ///
  /// In pt, this message translates to:
  /// **'Mais intenso'**
  String get onb2_pace_aggressive_sub;

  /// No description provided for @onb2_rate_per_week.
  ///
  /// In pt, this message translates to:
  /// **'{value}/sem'**
  String onb2_rate_per_week(String value);

  /// No description provided for @onb2_profile_title.
  ///
  /// In pt, this message translates to:
  /// **'Seu perfil'**
  String get onb2_profile_title;

  /// No description provided for @onb2_profile_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Usamos esses dados para calcular seu gasto calórico diário com precisão.'**
  String get onb2_profile_subtitle;

  /// No description provided for @onb2_units_metric.
  ///
  /// In pt, this message translates to:
  /// **'kg · cm'**
  String get onb2_units_metric;

  /// No description provided for @onb2_units_imperial.
  ///
  /// In pt, this message translates to:
  /// **'lb · ft'**
  String get onb2_units_imperial;

  /// No description provided for @onb2_gender_male.
  ///
  /// In pt, this message translates to:
  /// **'Masculino'**
  String get onb2_gender_male;

  /// No description provided for @onb2_gender_female.
  ///
  /// In pt, this message translates to:
  /// **'Feminino'**
  String get onb2_gender_female;

  /// No description provided for @onb2_age.
  ///
  /// In pt, this message translates to:
  /// **'IDADE'**
  String get onb2_age;

  /// No description provided for @onb2_age_unit.
  ///
  /// In pt, this message translates to:
  /// **'anos'**
  String get onb2_age_unit;

  /// No description provided for @onb2_height.
  ///
  /// In pt, this message translates to:
  /// **'ALTURA'**
  String get onb2_height;

  /// No description provided for @onb2_weight.
  ///
  /// In pt, this message translates to:
  /// **'PESO ATUAL'**
  String get onb2_weight;

  /// No description provided for @onb2_decrease.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir'**
  String get onb2_decrease;

  /// No description provided for @onb2_increase.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar'**
  String get onb2_increase;

  /// No description provided for @onb2_target_title.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o seu peso alvo?'**
  String get onb2_target_title;

  /// No description provided for @onb2_target_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Usamos sua meta para acompanhar sua evolução no card da Home.'**
  String get onb2_target_subtitle;

  /// No description provided for @onb2_target_current.
  ///
  /// In pt, this message translates to:
  /// **'Atual {current}  →  {delta}'**
  String onb2_target_current(String current, String delta);

  /// No description provided for @onb2_target_weeks.
  ///
  /// In pt, this message translates to:
  /// **'Meta estimada em ~{weeks} semanas'**
  String onb2_target_weeks(int weeks);

  /// No description provided for @onb2_target_forecast.
  ///
  /// In pt, this message translates to:
  /// **'Ritmo {pace} (~{rate}) · Previsão: {date}'**
  String onb2_target_forecast(String pace, String rate, String date);

  /// No description provided for @onb2_routine_title.
  ///
  /// In pt, this message translates to:
  /// **'Experiência e rotina'**
  String get onb2_routine_title;

  /// No description provided for @onb2_routine_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Calibra intensidade dos treinos e gasto fora da academia.'**
  String get onb2_routine_subtitle;

  /// No description provided for @onb2_level_label.
  ///
  /// In pt, this message translates to:
  /// **'NÍVEL DE TREINO'**
  String get onb2_level_label;

  /// No description provided for @onb2_level_beginner.
  ///
  /// In pt, this message translates to:
  /// **'Iniciante'**
  String get onb2_level_beginner;

  /// No description provided for @onb2_level_beginner_sub.
  ///
  /// In pt, this message translates to:
  /// **'0 – 6 meses'**
  String get onb2_level_beginner_sub;

  /// No description provided for @onb2_level_intermediate.
  ///
  /// In pt, this message translates to:
  /// **'Intermediário'**
  String get onb2_level_intermediate;

  /// No description provided for @onb2_level_intermediate_sub.
  ///
  /// In pt, this message translates to:
  /// **'6m – 2 anos'**
  String get onb2_level_intermediate_sub;

  /// No description provided for @onb2_level_advanced.
  ///
  /// In pt, this message translates to:
  /// **'Avançado'**
  String get onb2_level_advanced;

  /// No description provided for @onb2_level_advanced_sub.
  ///
  /// In pt, this message translates to:
  /// **'+2 anos'**
  String get onb2_level_advanced_sub;

  /// No description provided for @onb2_activity_label.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADE DIÁRIA (FORA DO TREINO)'**
  String get onb2_activity_label;

  /// No description provided for @onb2_activity_sedentary.
  ///
  /// In pt, this message translates to:
  /// **'Sedentário'**
  String get onb2_activity_sedentary;

  /// No description provided for @onb2_activity_sedentary_sub.
  ///
  /// In pt, this message translates to:
  /// **'Trabalho sentado, pouca caminhada no dia.'**
  String get onb2_activity_sedentary_sub;

  /// No description provided for @onb2_activity_light.
  ///
  /// In pt, this message translates to:
  /// **'Levemente Ativo'**
  String get onb2_activity_light;

  /// No description provided for @onb2_activity_light_sub.
  ///
  /// In pt, this message translates to:
  /// **'Caminhadas curtas e rotina moderada.'**
  String get onb2_activity_light_sub;

  /// No description provided for @onb2_activity_active.
  ///
  /// In pt, this message translates to:
  /// **'Ativo'**
  String get onb2_activity_active;

  /// No description provided for @onb2_activity_active_sub.
  ///
  /// In pt, this message translates to:
  /// **'Em movimento boa parte do dia.'**
  String get onb2_activity_active_sub;

  /// No description provided for @onb2_activity_very.
  ///
  /// In pt, this message translates to:
  /// **'Muito Ativo'**
  String get onb2_activity_very;

  /// No description provided for @onb2_activity_very_sub.
  ///
  /// In pt, this message translates to:
  /// **'Trabalho físico intenso ou esportes diários.'**
  String get onb2_activity_very_sub;

  /// No description provided for @onb2_week_title.
  ///
  /// In pt, this message translates to:
  /// **'Como será sua semana?'**
  String get onb2_week_title;

  /// No description provided for @onb2_week_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'A HAVOK distribui seus treinos para caber na sua agenda real.'**
  String get onb2_week_subtitle;

  /// No description provided for @onb2_days_label.
  ///
  /// In pt, this message translates to:
  /// **'DIAS DE TREINO POR SEMANA'**
  String get onb2_days_label;

  /// No description provided for @onb2_days_unit.
  ///
  /// In pt, this message translates to:
  /// **'dias'**
  String get onb2_days_unit;

  /// No description provided for @onb2_days_hint_2.
  ///
  /// In pt, this message translates to:
  /// **'2 dias · ideal para começar ou rotina corrida'**
  String get onb2_days_hint_2;

  /// No description provided for @onb2_days_hint_3.
  ///
  /// In pt, this message translates to:
  /// **'3 dias · base sólida com boa recuperação'**
  String get onb2_days_hint_3;

  /// No description provided for @onb2_days_hint_4.
  ///
  /// In pt, this message translates to:
  /// **'4 dias · equilíbrio ideal entre estímulo e recuperação'**
  String get onb2_days_hint_4;

  /// No description provided for @onb2_days_hint_5.
  ///
  /// In pt, this message translates to:
  /// **'5 dias · mais volume para evoluir rápido'**
  String get onb2_days_hint_5;

  /// No description provided for @onb2_days_hint_6.
  ///
  /// In pt, this message translates to:
  /// **'6 dias · alta frequência para quem já tem base'**
  String get onb2_days_hint_6;

  /// No description provided for @onb2_duration_label.
  ///
  /// In pt, this message translates to:
  /// **'DURAÇÃO MÉDIA POR TREINO'**
  String get onb2_duration_label;

  /// No description provided for @onb2_duration_30.
  ///
  /// In pt, this message translates to:
  /// **'30 – 45 min'**
  String get onb2_duration_30;

  /// No description provided for @onb2_duration_45.
  ///
  /// In pt, this message translates to:
  /// **'45 – 60 min'**
  String get onb2_duration_45;

  /// No description provided for @onb2_duration_60.
  ///
  /// In pt, this message translates to:
  /// **'60 – 90 min'**
  String get onb2_duration_60;

  /// No description provided for @onb2_duration_90.
  ///
  /// In pt, this message translates to:
  /// **'90+ min'**
  String get onb2_duration_90;

  /// No description provided for @onb2_duration_30_sub.
  ///
  /// In pt, this message translates to:
  /// **'Rápido e direto'**
  String get onb2_duration_30_sub;

  /// No description provided for @onb2_duration_45_sub.
  ///
  /// In pt, this message translates to:
  /// **'Mais escolhido'**
  String get onb2_duration_45_sub;

  /// No description provided for @onb2_duration_60_sub.
  ///
  /// In pt, this message translates to:
  /// **'Volume completo'**
  String get onb2_duration_60_sub;

  /// No description provided for @onb2_duration_90_sub.
  ///
  /// In pt, this message translates to:
  /// **'Sessão longa'**
  String get onb2_duration_90_sub;

  /// No description provided for @onb2_place_title.
  ///
  /// In pt, this message translates to:
  /// **'Onde você treina?'**
  String get onb2_place_title;

  /// No description provided for @onb2_place_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Só escolhemos exercícios com o que você realmente tem disponível.'**
  String get onb2_place_subtitle;

  /// No description provided for @onb2_place_gym.
  ///
  /// In pt, this message translates to:
  /// **'Academia Completa'**
  String get onb2_place_gym;

  /// No description provided for @onb2_place_gym_sub.
  ///
  /// In pt, this message translates to:
  /// **'Máquinas, cabos, barras e halteres livres.'**
  String get onb2_place_gym_sub;

  /// No description provided for @onb2_place_home.
  ///
  /// In pt, this message translates to:
  /// **'Casa com Equipamentos'**
  String get onb2_place_home;

  /// No description provided for @onb2_place_home_sub.
  ///
  /// In pt, this message translates to:
  /// **'Treinos adaptados ao que você tem em casa.'**
  String get onb2_place_home_sub;

  /// No description provided for @onb2_place_bodyweight.
  ///
  /// In pt, this message translates to:
  /// **'Apenas Peso Corporal'**
  String get onb2_place_bodyweight;

  /// No description provided for @onb2_place_bodyweight_sub.
  ///
  /// In pt, this message translates to:
  /// **'Sem equipamentos, em qualquer lugar.'**
  String get onb2_place_bodyweight_sub;

  /// No description provided for @onb2_equipment_label.
  ///
  /// In pt, this message translates to:
  /// **'EQUIPAMENTOS DISPONÍVEIS'**
  String get onb2_equipment_label;

  /// No description provided for @onb2_eq_dumbbells.
  ///
  /// In pt, this message translates to:
  /// **'Halteres'**
  String get onb2_eq_dumbbells;

  /// No description provided for @onb2_eq_kettlebell.
  ///
  /// In pt, this message translates to:
  /// **'Kettlebell'**
  String get onb2_eq_kettlebell;

  /// No description provided for @onb2_eq_bands.
  ///
  /// In pt, this message translates to:
  /// **'Elásticos'**
  String get onb2_eq_bands;

  /// No description provided for @onb2_eq_pullup.
  ///
  /// In pt, this message translates to:
  /// **'Barra de Pull-up'**
  String get onb2_eq_pullup;

  /// No description provided for @onb2_eq_bench.
  ///
  /// In pt, this message translates to:
  /// **'Banco'**
  String get onb2_eq_bench;

  /// No description provided for @onb2_other.
  ///
  /// In pt, this message translates to:
  /// **'Outro'**
  String get onb2_other;

  /// No description provided for @onb2_sports_title.
  ///
  /// In pt, this message translates to:
  /// **'Esportes e foco muscular'**
  String get onb2_sports_title;

  /// No description provided for @onb2_sports_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Opcional — ajuda a HAVOK a equilibrar volume e prioridades.'**
  String get onb2_sports_subtitle;

  /// No description provided for @onb2_sports_label.
  ///
  /// In pt, this message translates to:
  /// **'ATIVIDADES REGULARES'**
  String get onb2_sports_label;

  /// No description provided for @onb2_sport_weights.
  ///
  /// In pt, this message translates to:
  /// **'Musculação'**
  String get onb2_sport_weights;

  /// No description provided for @onb2_sport_crossfit.
  ///
  /// In pt, this message translates to:
  /// **'Crossfit'**
  String get onb2_sport_crossfit;

  /// No description provided for @onb2_sport_running.
  ///
  /// In pt, this message translates to:
  /// **'Corrida'**
  String get onb2_sport_running;

  /// No description provided for @onb2_sport_cycling.
  ///
  /// In pt, this message translates to:
  /// **'Ciclismo'**
  String get onb2_sport_cycling;

  /// No description provided for @onb2_sport_soccer.
  ///
  /// In pt, this message translates to:
  /// **'Futebol'**
  String get onb2_sport_soccer;

  /// No description provided for @onb2_sport_swimming.
  ///
  /// In pt, this message translates to:
  /// **'Natação'**
  String get onb2_sport_swimming;

  /// No description provided for @onb2_muscle_label.
  ///
  /// In pt, this message translates to:
  /// **'FOCO MUSCULAR'**
  String get onb2_muscle_label;

  /// No description provided for @onb2_muscle_all.
  ///
  /// In pt, this message translates to:
  /// **'Todos os músculos (equilibrado)'**
  String get onb2_muscle_all;

  /// No description provided for @onb2_muscle_or.
  ///
  /// In pt, this message translates to:
  /// **'Ou marque grupos específicos para dar ênfase:'**
  String get onb2_muscle_or;

  /// No description provided for @onb2_muscle_chest.
  ///
  /// In pt, this message translates to:
  /// **'Peito'**
  String get onb2_muscle_chest;

  /// No description provided for @onb2_muscle_back.
  ///
  /// In pt, this message translates to:
  /// **'Costas'**
  String get onb2_muscle_back;

  /// No description provided for @onb2_muscle_shoulders.
  ///
  /// In pt, this message translates to:
  /// **'Ombros'**
  String get onb2_muscle_shoulders;

  /// No description provided for @onb2_muscle_biceps.
  ///
  /// In pt, this message translates to:
  /// **'Bíceps'**
  String get onb2_muscle_biceps;

  /// No description provided for @onb2_muscle_triceps.
  ///
  /// In pt, this message translates to:
  /// **'Tríceps'**
  String get onb2_muscle_triceps;

  /// No description provided for @onb2_muscle_abs.
  ///
  /// In pt, this message translates to:
  /// **'Abdômen'**
  String get onb2_muscle_abs;

  /// No description provided for @onb2_muscle_quads.
  ///
  /// In pt, this message translates to:
  /// **'Quadríceps'**
  String get onb2_muscle_quads;

  /// No description provided for @onb2_muscle_hamstrings.
  ///
  /// In pt, this message translates to:
  /// **'Posteriores'**
  String get onb2_muscle_hamstrings;

  /// No description provided for @onb2_muscle_glutes.
  ///
  /// In pt, this message translates to:
  /// **'Glúteos'**
  String get onb2_muscle_glutes;

  /// No description provided for @onb2_muscle_lower_back.
  ///
  /// In pt, this message translates to:
  /// **'Lombar'**
  String get onb2_muscle_lower_back;

  /// No description provided for @onb2_muscle_calves.
  ///
  /// In pt, this message translates to:
  /// **'Panturrilhas'**
  String get onb2_muscle_calves;

  /// No description provided for @onb2_muscle_forearm.
  ///
  /// In pt, this message translates to:
  /// **'Antebraço'**
  String get onb2_muscle_forearm;

  /// No description provided for @onb2_injury_title.
  ///
  /// In pt, this message translates to:
  /// **'Alguma lesão ou restrição?'**
  String get onb2_injury_title;

  /// No description provided for @onb2_injury_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'A HAVOK adapta os exercícios automaticamente para você treinar com segurança.'**
  String get onb2_injury_subtitle;

  /// No description provided for @onb2_injury_none.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma lesão atual'**
  String get onb2_injury_none;

  /// No description provided for @onb2_injury_none_sub.
  ///
  /// In pt, this message translates to:
  /// **'Posso executar movimentos normalmente.'**
  String get onb2_injury_none_sub;

  /// No description provided for @onb2_injury_regions.
  ///
  /// In pt, this message translates to:
  /// **'OU SELECIONE REGIÕES SENSÍVEIS'**
  String get onb2_injury_regions;

  /// No description provided for @onb2_injury_shoulder.
  ///
  /// In pt, this message translates to:
  /// **'Ombro / Rotador'**
  String get onb2_injury_shoulder;

  /// No description provided for @onb2_injury_knee.
  ///
  /// In pt, this message translates to:
  /// **'Joelho'**
  String get onb2_injury_knee;

  /// No description provided for @onb2_injury_lower_back.
  ///
  /// In pt, this message translates to:
  /// **'Lombar / Coluna'**
  String get onb2_injury_lower_back;

  /// No description provided for @onb2_injury_hip.
  ///
  /// In pt, this message translates to:
  /// **'Quadril'**
  String get onb2_injury_hip;

  /// No description provided for @onb2_injury_elbow.
  ///
  /// In pt, this message translates to:
  /// **'Cotovelo / Pulso'**
  String get onb2_injury_elbow;

  /// No description provided for @onb2_injury_ankle.
  ///
  /// In pt, this message translates to:
  /// **'Tornozelo / Pé'**
  String get onb2_injury_ankle;

  /// No description provided for @onb2_injury_other_hint.
  ///
  /// In pt, this message translates to:
  /// **'Outro: descreva sua restrição (opcional)...'**
  String get onb2_injury_other_hint;

  /// No description provided for @onb2_split_label.
  ///
  /// In pt, this message translates to:
  /// **'Divisão de treino:'**
  String get onb2_split_label;

  /// No description provided for @onb2_split_havok.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK decide (padrão)'**
  String get onb2_split_havok;

  /// No description provided for @onb2_split_full.
  ///
  /// In pt, this message translates to:
  /// **'Full Body'**
  String get onb2_split_full;

  /// No description provided for @onb2_split_upper.
  ///
  /// In pt, this message translates to:
  /// **'Upper/Lower'**
  String get onb2_split_upper;

  /// No description provided for @onb2_split_ppl.
  ///
  /// In pt, this message translates to:
  /// **'Push/Pull/Legs'**
  String get onb2_split_ppl;

  /// No description provided for @onb2_split_abcde.
  ///
  /// In pt, this message translates to:
  /// **'ABCDE'**
  String get onb2_split_abcde;

  /// No description provided for @onb2_save_error.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar suas respostas. Tente de novo.'**
  String get onb2_save_error;

  /// No description provided for @onb2_gen_title.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK montando seu plano'**
  String get onb2_gen_title;

  /// No description provided for @onb2_gen_subtitle_target.
  ///
  /// In pt, this message translates to:
  /// **'Cruzando seu perfil, meta de {target} e {days} treinos por semana.'**
  String onb2_gen_subtitle_target(String target, int days);

  /// No description provided for @onb2_gen_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Cruzando seu perfil, objetivo e {days} treinos por semana.'**
  String onb2_gen_subtitle(int days);

  /// No description provided for @onb2_gen_step1.
  ///
  /// In pt, this message translates to:
  /// **'Calculando TDEE, calorias e macros diários'**
  String get onb2_gen_step1;

  /// No description provided for @onb2_gen_step2.
  ///
  /// In pt, this message translates to:
  /// **'Definindo divisão ideal para {days} dias/semana'**
  String onb2_gen_step2(int days);

  /// No description provided for @onb2_gen_step3.
  ///
  /// In pt, this message translates to:
  /// **'Selecionando exercícios seguros e eficazes'**
  String get onb2_gen_step3;

  /// No description provided for @onb2_gen_step4.
  ///
  /// In pt, this message translates to:
  /// **'Organizando sua semana de treinos'**
  String get onb2_gen_step4;

  /// No description provided for @onb2_gen_error_title.
  ///
  /// In pt, this message translates to:
  /// **'Não conseguimos gerar seu plano'**
  String get onb2_gen_error_title;

  /// No description provided for @onb2_gen_error_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Verifique sua conexão e tente de novo. Suas respostas já estão salvas.'**
  String get onb2_gen_error_subtitle;

  /// No description provided for @onb2_retry.
  ///
  /// In pt, this message translates to:
  /// **'TENTAR NOVAMENTE'**
  String get onb2_retry;

  /// No description provided for @onb2_continue_without_plan.
  ///
  /// In pt, this message translates to:
  /// **'Continuar sem plano'**
  String get onb2_continue_without_plan;

  /// No description provided for @onb2_ready_badge.
  ///
  /// In pt, this message translates to:
  /// **'PLANO PERSONALIZADO PRONTO'**
  String get onb2_ready_badge;

  /// No description provided for @onb2_ready_title.
  ///
  /// In pt, this message translates to:
  /// **'Tudo pronto para começar'**
  String get onb2_ready_title;

  /// No description provided for @onb2_ready_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua semana de treinos e suas metas diárias foram calibradas pela HAVOK.'**
  String get onb2_ready_subtitle;

  /// No description provided for @onb2_ready_weeks.
  ///
  /// In pt, this message translates to:
  /// **'~{weeks} semanas'**
  String onb2_ready_weeks(int weeks);

  /// No description provided for @onb2_ready_daily.
  ///
  /// In pt, this message translates to:
  /// **'METAS DIÁRIAS'**
  String get onb2_ready_daily;

  /// No description provided for @onb2_ready_kcal.
  ///
  /// In pt, this message translates to:
  /// **'kcal / dia'**
  String get onb2_ready_kcal;

  /// No description provided for @onb2_ready_protein.
  ///
  /// In pt, this message translates to:
  /// **'proteína'**
  String get onb2_ready_protein;

  /// No description provided for @onb2_ready_water.
  ///
  /// In pt, this message translates to:
  /// **'água'**
  String get onb2_ready_water;

  /// No description provided for @onb2_ready_macros.
  ///
  /// In pt, this message translates to:
  /// **'Carboidratos: {carbs} g  ·  Gorduras: {fat} g  ·  TDEE: {tdee} kcal'**
  String onb2_ready_macros(String carbs, String fat, String tdee);

  /// No description provided for @onb2_ready_today.
  ///
  /// In pt, this message translates to:
  /// **'COMEÇA HOJE · {name}'**
  String onb2_ready_today(String name);

  /// No description provided for @onb2_ready_next.
  ///
  /// In pt, this message translates to:
  /// **'PRÓXIMO TREINO · {day}'**
  String onb2_ready_next(String day);

  /// No description provided for @onb2_ready_today_meta.
  ///
  /// In pt, this message translates to:
  /// **'{exercises} exercícios · {sets} séries · ~{minutes} min'**
  String onb2_ready_today_meta(int exercises, int sets, int minutes);

  /// No description provided for @onb2_ready_week.
  ///
  /// In pt, this message translates to:
  /// **'SUA SEMANA (TOQUE PARA VER EXERCÍCIOS)'**
  String get onb2_ready_week;

  /// No description provided for @onb2_ready_off.
  ///
  /// In pt, this message translates to:
  /// **'Off'**
  String get onb2_ready_off;

  /// No description provided for @onb2_ready_regenerate.
  ///
  /// In pt, this message translates to:
  /// **'Regenerar plano ({left} restantes)'**
  String onb2_ready_regenerate(int left);

  /// No description provided for @onb2_ready_fallback.
  ///
  /// In pt, this message translates to:
  /// **'Montamos um treino inicial da biblioteca BLDR. A HAVOK ajusta seu plano depois.'**
  String get onb2_ready_fallback;

  /// No description provided for @onb2_continue_free.
  ///
  /// In pt, this message translates to:
  /// **'Continuar no plano grátis'**
  String get onb2_continue_free;

  /// No description provided for @onb2_wd_mon.
  ///
  /// In pt, this message translates to:
  /// **'Seg'**
  String get onb2_wd_mon;

  /// No description provided for @onb2_wd_tue.
  ///
  /// In pt, this message translates to:
  /// **'Ter'**
  String get onb2_wd_tue;

  /// No description provided for @onb2_wd_wed.
  ///
  /// In pt, this message translates to:
  /// **'Qua'**
  String get onb2_wd_wed;

  /// No description provided for @onb2_wd_thu.
  ///
  /// In pt, this message translates to:
  /// **'Qui'**
  String get onb2_wd_thu;

  /// No description provided for @onb2_wd_fri.
  ///
  /// In pt, this message translates to:
  /// **'Sex'**
  String get onb2_wd_fri;

  /// No description provided for @onb2_wd_sat.
  ///
  /// In pt, this message translates to:
  /// **'Sáb'**
  String get onb2_wd_sat;

  /// No description provided for @onb2_wd_sun.
  ///
  /// In pt, this message translates to:
  /// **'Dom'**
  String get onb2_wd_sun;

  /// No description provided for @havok3_sugg_nutrition_1.
  ///
  /// In pt, this message translates to:
  /// **'Quanto falta de proteína hoje?'**
  String get havok3_sugg_nutrition_1;

  /// No description provided for @havok3_sugg_nutrition_2.
  ///
  /// In pt, this message translates to:
  /// **'Sugere uma refeição dentro da minha meta'**
  String get havok3_sugg_nutrition_2;

  /// No description provided for @havok3_sugg_progress_1.
  ///
  /// In pt, this message translates to:
  /// **'Como está minha evolução?'**
  String get havok3_sugg_progress_1;

  /// No description provided for @havok3_sugg_progress_2.
  ///
  /// In pt, this message translates to:
  /// **'Minha tendência de peso está boa?'**
  String get havok3_sugg_progress_2;

  /// No description provided for @havok3_sugg_plan_1.
  ///
  /// In pt, this message translates to:
  /// **'Reorganiza minha semana'**
  String get havok3_sugg_plan_1;

  /// No description provided for @havok3_sugg_plan_2.
  ///
  /// In pt, this message translates to:
  /// **'Por que esse treino está hoje?'**
  String get havok3_sugg_plan_2;

  /// No description provided for @havok3_sugg_workouts_1.
  ///
  /// In pt, this message translates to:
  /// **'Ajusta o volume do meu treino'**
  String get havok3_sugg_workouts_1;

  /// No description provided for @havok3_sugg_workouts_2.
  ///
  /// In pt, this message translates to:
  /// **'Qual grupo muscular estou negligenciando?'**
  String get havok3_sugg_workouts_2;

  /// No description provided for @havok3_sugg_club_workouts_1.
  ///
  /// In pt, this message translates to:
  /// **'Como está minha aderência no Club?'**
  String get havok3_sugg_club_workouts_1;

  /// No description provided for @havok3_sugg_club_workouts_2.
  ///
  /// In pt, this message translates to:
  /// **'Sugere um ajuste no meu treino de hoje'**
  String get havok3_sugg_club_workouts_2;

  /// No description provided for @havok3_sugg_club_sports_1.
  ///
  /// In pt, this message translates to:
  /// **'Monta um treino pro meu esporte'**
  String get havok3_sugg_club_sports_1;

  /// No description provided for @havok3_sugg_club_sports_2.
  ///
  /// In pt, this message translates to:
  /// **'Como ajusto o protocolo ativo?'**
  String get havok3_sugg_club_sports_2;

  /// No description provided for @havok3_sugg_club_community_1.
  ///
  /// In pt, this message translates to:
  /// **'Como estou no ranking da semana?'**
  String get havok3_sugg_club_community_1;

  /// No description provided for @havok3_sugg_club_community_2.
  ///
  /// In pt, this message translates to:
  /// **'Bora bater uma meta em grupo?'**
  String get havok3_sugg_club_community_2;

  /// No description provided for @havok3_sugg_dashboard_1.
  ///
  /// In pt, this message translates to:
  /// **'Como está minha semana?'**
  String get havok3_sugg_dashboard_1;

  /// No description provided for @havok3_sugg_dashboard_2.
  ///
  /// In pt, this message translates to:
  /// **'O que eu ajusto no meu plano hoje?'**
  String get havok3_sugg_dashboard_2;

  /// No description provided for @havok3_sugg_dashboard_3.
  ///
  /// In pt, this message translates to:
  /// **'Monta uma refeição para bater minha proteína'**
  String get havok3_sugg_dashboard_3;

  /// No description provided for @havok3_status_thinking.
  ///
  /// In pt, this message translates to:
  /// **'Analisando seu contexto BLDR...'**
  String get havok3_status_thinking;

  /// No description provided for @havok3_status_typing.
  ///
  /// In pt, this message translates to:
  /// **'Respondendo com seu contexto BLDR'**
  String get havok3_status_typing;

  /// No description provided for @havok3_thinking.
  ///
  /// In pt, this message translates to:
  /// **'Pensando'**
  String get havok3_thinking;

  /// No description provided for @havok3_typing.
  ///
  /// In pt, this message translates to:
  /// **'Digitando'**
  String get havok3_typing;

  /// No description provided for @havok3_hint_thinking.
  ///
  /// In pt, this message translates to:
  /// **'HAVOK está analisando...'**
  String get havok3_hint_thinking;

  /// No description provided for @havok3_hint_typing.
  ///
  /// In pt, this message translates to:
  /// **'Gerando resposta...'**
  String get havok3_hint_typing;

  /// No description provided for @havok3_stop.
  ///
  /// In pt, this message translates to:
  /// **'Parar'**
  String get havok3_stop;

  /// No description provided for @havok3_cross_title.
  ///
  /// In pt, this message translates to:
  /// **'CRUZANDO SEU CONTEXTO BLDR'**
  String get havok3_cross_title;

  /// No description provided for @havok3_cross_reading.
  ///
  /// In pt, this message translates to:
  /// **'Lendo seu contexto BLDR...'**
  String get havok3_cross_reading;

  /// No description provided for @havok3_cross_preparing.
  ///
  /// In pt, this message translates to:
  /// **'Preparando sua resposta...'**
  String get havok3_cross_preparing;

  /// No description provided for @havok3_sig_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos desta semana'**
  String get havok3_sig_workouts;

  /// No description provided for @havok3_sig_workouts_value.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {planned}'**
  String havok3_sig_workouts_value(int done, int planned);

  /// No description provided for @havok3_sig_workouts_count.
  ///
  /// In pt, this message translates to:
  /// **'{done} concluídos'**
  String havok3_sig_workouts_count(int done);

  /// No description provided for @havok3_sig_nutrition.
  ///
  /// In pt, this message translates to:
  /// **'Nutrição de hoje'**
  String get havok3_sig_nutrition;

  /// No description provided for @havok3_sig_nutrition_value.
  ///
  /// In pt, this message translates to:
  /// **'{protein} de {goal} g proteína'**
  String havok3_sig_nutrition_value(String protein, String goal);

  /// No description provided for @havok3_sig_sleep.
  ///
  /// In pt, this message translates to:
  /// **'Sono recente ({source})'**
  String havok3_sig_sleep(String source);

  /// No description provided for @havok3_sig_streak.
  ///
  /// In pt, this message translates to:
  /// **'Sequência de treinos'**
  String get havok3_sig_streak;

  /// No description provided for @havok3_sig_streak_value.
  ///
  /// In pt, this message translates to:
  /// **'{days} dias'**
  String havok3_sig_streak_value(int days);

  /// No description provided for @havok3_short_workouts.
  ///
  /// In pt, this message translates to:
  /// **'treinos'**
  String get havok3_short_workouts;

  /// No description provided for @havok3_short_nutrition.
  ///
  /// In pt, this message translates to:
  /// **'nutrição'**
  String get havok3_short_nutrition;

  /// No description provided for @havok3_short_sleep.
  ///
  /// In pt, this message translates to:
  /// **'sono'**
  String get havok3_short_sleep;

  /// No description provided for @havok3_short_streak.
  ///
  /// In pt, this message translates to:
  /// **'sequência'**
  String get havok3_short_streak;

  /// No description provided for @havok3_context_done.
  ///
  /// In pt, this message translates to:
  /// **'Contexto analisado'**
  String get havok3_context_done;

  /// No description provided for @havok3_context_done_with.
  ///
  /// In pt, this message translates to:
  /// **'Contexto analisado · {list}'**
  String havok3_context_done_with(String list);

  /// No description provided for @havok3_preparing_cards.
  ///
  /// In pt, this message translates to:
  /// **'PREPARANDO RESUMO E SUGESTÃO'**
  String get havok3_preparing_cards;

  /// No description provided for @havok3_mem_title.
  ///
  /// In pt, this message translates to:
  /// **'Memória do HAVOK'**
  String get havok3_mem_title;

  /// No description provided for @havok3_mem_subtitle.
  ///
  /// In pt, this message translates to:
  /// **'Contexto que o HAVOK usa para personalizar suas respostas.'**
  String get havok3_mem_subtitle;

  /// No description provided for @havok3_mem_section.
  ///
  /// In pt, this message translates to:
  /// **'O QUE O HAVOK LEMBRA'**
  String get havok3_mem_section;

  /// No description provided for @havok3_mem_count.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 itens ativos} =1{1 item ativo} other{{count} itens ativos}}'**
  String havok3_mem_count(int count);

  /// No description provided for @havok3_mem_empty.
  ///
  /// In pt, this message translates to:
  /// **'O HAVOK ainda não guardou nada. Conforme vocês conversam, ele aprende suas preferências — como horário de treino, equipamentos e dieta — quando você contar.'**
  String get havok3_mem_empty;

  /// No description provided for @havok3_mem_info.
  ///
  /// In pt, this message translates to:
  /// **'Você controla essa memória. Toque em qualquer item para editar ou limpar — ela é apenas contexto e não substitui seus registros de treino ou saúde.'**
  String get havok3_mem_info;

  /// No description provided for @havok3_mem_manage.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar memória'**
  String get havok3_mem_manage;

  /// No description provided for @havok3_mem_manage_done.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get havok3_mem_manage_done;

  /// No description provided for @havok3_mem_clear_all.
  ///
  /// In pt, this message translates to:
  /// **'Limpar toda a memória'**
  String get havok3_mem_clear_all;

  /// No description provided for @havok3_mem_footer.
  ///
  /// In pt, this message translates to:
  /// **'O HAVOK pode interpretar contexto incorretamente. Você pode revisar ou corrigir a qualquer momento.'**
  String get havok3_mem_footer;

  /// No description provided for @havok3_mem_close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get havok3_mem_close;

  /// No description provided for @havok3_mem_edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get havok3_mem_edit;

  /// No description provided for @havok3_mem_forget.
  ///
  /// In pt, this message translates to:
  /// **'Esquecer'**
  String get havok3_mem_forget;

  /// No description provided for @havok3_mem_edit_title.
  ///
  /// In pt, this message translates to:
  /// **'Editar memória'**
  String get havok3_mem_edit_title;

  /// No description provided for @havok3_mem_save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get havok3_mem_save;

  /// No description provided for @havok3_mem_delete_item.
  ///
  /// In pt, this message translates to:
  /// **'Excluir {label}'**
  String havok3_mem_delete_item(String label);

  /// No description provided for @havok3_mem_clear_title.
  ///
  /// In pt, this message translates to:
  /// **'Limpar toda a memória?'**
  String get havok3_mem_clear_title;

  /// No description provided for @havok3_mem_clear_body.
  ///
  /// In pt, this message translates to:
  /// **'O HAVOK deixará de usar todas as suas preferências e contextos salvos. Isso não pode ser desfeito.'**
  String get havok3_mem_clear_body;

  /// No description provided for @havok3_mem_clear_confirm.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get havok3_mem_clear_confirm;

  /// No description provided for @havok3_cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get havok3_cancel;

  /// No description provided for @havok4_now.
  ///
  /// In pt, this message translates to:
  /// **'Agora'**
  String get havok4_now;

  /// No description provided for @havok4_min_ago.
  ///
  /// In pt, this message translates to:
  /// **'há {minutes} min'**
  String havok4_min_ago(int minutes);

  /// No description provided for @havok4_continue.
  ///
  /// In pt, this message translates to:
  /// **'CONTINUAR CONVERSA'**
  String get havok4_continue;

  /// No description provided for @havok4_zero_workouts.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum treino ainda'**
  String get havok4_zero_workouts;

  /// No description provided for @havok4_zero_generic.
  ///
  /// In pt, this message translates to:
  /// **'Nada registrado ainda'**
  String get havok4_zero_generic;

  /// No description provided for @havok4_zero_sub.
  ///
  /// In pt, this message translates to:
  /// **'Comece quando quiser'**
  String get havok4_zero_sub;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
