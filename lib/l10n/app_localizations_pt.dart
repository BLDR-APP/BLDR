// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get common_continue_btn => 'Continuar';

  @override
  String get common_finish_btn => 'Concluir';

  @override
  String get common_back_btn => 'Voltar';

  @override
  String get common_next_btn => 'Avançar';

  @override
  String get common_cancel => 'Cancelar';

  @override
  String get common_ok => 'OK';

  @override
  String get common_resend => 'Reenviar';

  @override
  String get common_or => 'ou';

  @override
  String get common_retry => 'Tentar Novamente';

  @override
  String get common_start_btn => 'Começar';

  @override
  String get common_got_it_btn => 'Entendi';

  @override
  String get login_title => 'Bem-Vindo!';

  @override
  String get login_subtitle => 'Faça login para continuar sua jornada fitness';

  @override
  String get login_email_label => 'Email';

  @override
  String get login_email_hint => 'Insira seu endereço de e-mail';

  @override
  String get login_email_required_error => 'E-mail é obrigatório';

  @override
  String get login_email_invalid_error => 'Insira um endereço de e-mail válido';

  @override
  String get login_password_label => 'Senha';

  @override
  String get login_password_hint => 'Insira sua senha';

  @override
  String get login_password_required_error => 'Senha é obrigatória';

  @override
  String get login_remember_me => 'Lembrar-me';

  @override
  String get login_forgot_password => 'Esqueceu a senha?';

  @override
  String get login_btn => 'Entrar';

  @override
  String get login_apple_btn => 'Continuar com a Apple';

  @override
  String get login_google_btn => 'Continuar com o Google';

  @override
  String get login_no_account => 'Não possui uma conta? ';

  @override
  String get login_create_account_link => 'Criar conta';

  @override
  String get login_email_not_confirmed_title => 'E-mail não confirmado';

  @override
  String get login_email_not_confirmed_body =>
      'Você precisa confirmar seu e-mail antes de fazer login. Verifique sua caixa de entrada e clique no link de confirmação.';

  @override
  String get login_email_confirmation_resent =>
      'E-mail de confirmação reenviado';

  @override
  String login_resend_email_error(String message) {
    return 'Erro ao reenviar e-mail: $message';
  }

  @override
  String get login_recover_password_title => 'Recuperar Senha';

  @override
  String get login_recover_password_body =>
      'Insira seu e-mail para receber um código de 6 dígitos.';

  @override
  String get login_enter_email_hint => 'Insira seu e-mail';

  @override
  String get login_enter_email_error => 'Por favor, insira um e-mail.';

  @override
  String get login_send_code_btn => 'Enviar Código';

  @override
  String login_send_code_error(String message) {
    return 'Erro ao enviar código: $message';
  }

  @override
  String login_error(String message) {
    return 'Falha no login: $message';
  }

  @override
  String get signup_title => 'Criar Conta';

  @override
  String get signup_subtitle =>
      'Junte-se à BLDR e comece sua jornada fitness com treinos personalizados e acompanhamento nutricional.';

  @override
  String get signup_form_title => 'Juntar-se ao BLDR';

  @override
  String get signup_form_subtitle => 'Começe sua transformação fitness hoje';

  @override
  String get signup_full_name_label => 'Nome completo';

  @override
  String get signup_full_name_hint => 'Insira seu nome completo';

  @override
  String get signup_full_name_required_error => 'Nome completo é obrigatório';

  @override
  String get signup_full_name_min_length_error =>
      'Nome completo deve ter pelo menos 2 caractéres';

  @override
  String get signup_password_min_length_error =>
      'Senha deverá conter 8 caractéres';

  @override
  String get signup_password_uppercase_error =>
      'Senha deverá conter pelo menos um caractére em maiúsculo';

  @override
  String get signup_password_number_error =>
      'Senha deverá conter pelo menos um número';

  @override
  String get signup_confirm_password_label => 'Confirmar Senha';

  @override
  String get signup_confirm_password_hint => 'Confirme sua senha';

  @override
  String get signup_confirm_password_required_error =>
      'Por favor confirme sua senha';

  @override
  String get signup_passwords_mismatch_error => 'Senhas não coincidem';

  @override
  String get signup_agree_terms_prefix => 'Eu concordo com os ';

  @override
  String get signup_terms_of_service => 'Termos de Serviço';

  @override
  String get signup_privacy_policy => 'Privacidade';

  @override
  String get signup_must_agree_terms_error =>
      'Por favor concorde com os Termos de Serviço';

  @override
  String signup_error(String message) {
    return 'Erro no cadastro: $message';
  }

  @override
  String get signup_create_account_btn => 'Criar Conta';

  @override
  String get signup_already_have_account => 'Já possui uma conta? ';

  @override
  String get signup_confirm_email_title => 'Confirme seu E-mail';

  @override
  String get signup_confirm_email_sent_to =>
      'Enviamos um e-mail de confirmação para:';

  @override
  String get signup_confirm_email_instruction =>
      'Clique no link do e-mail para confirmar sua conta e continuar.';

  @override
  String get signup_resend_email_btn => 'Reenviar E-mail';

  @override
  String get signup_back_to_login_btn => 'Voltar ao Login';

  @override
  String get wait_confirm_email_body =>
      'Enviamos um link de confirmação para o seu endereço de e-mail. Por favor, clique no link para ativar sua conta.';

  @override
  String get wait_confirm_no_email_error =>
      'Não foi possível encontrar o e-mail do usuário.';

  @override
  String get wait_confirm_email_resent_success =>
      'E-mail de confirmação reenviado com sucesso!';

  @override
  String get wait_confirm_back_to_login_btn => 'Voltar para o Login';

  @override
  String get otp_title => 'Verificar Código';

  @override
  String get otp_heading => 'Digite o Código';

  @override
  String get otp_body => 'Enviamos um código de 6 dígitos para o seu e-mail:';

  @override
  String get otp_validator_error => 'Digite o código de 6 dígitos';

  @override
  String get otp_verify_btn => 'Verificar e Continuar';

  @override
  String get otp_invalid_code_error =>
      'Código inválido ou expirado. Tente novamente.';

  @override
  String get new_password_title => 'Criar Nova Senha';

  @override
  String get new_password_heading => 'Defina sua Nova Senha';

  @override
  String get new_password_body =>
      'Por favor, insira uma nova senha forte para sua conta.';

  @override
  String get new_password_field_label => 'Nova Senha';

  @override
  String get new_password_field_hint => 'Insira sua nova senha';

  @override
  String get new_password_min_length_error =>
      'Senha deverá conter pelo menos 8 caracteres';

  @override
  String get new_password_confirm_label => 'Confirmar Nova Senha';

  @override
  String get new_password_confirm_hint => 'Confirme sua nova senha';

  @override
  String get new_password_passwords_mismatch_error => 'As senhas não coincidem';

  @override
  String get new_password_save_btn => 'Salvar Nova Senha';

  @override
  String get new_password_success => 'Senha atualizada com sucesso!';

  @override
  String new_password_error(String message) {
    return 'Erro ao atualizar senha: $message';
  }

  @override
  String get new_password_confirm_required_error =>
      'Por favor, confirme sua senha';

  @override
  String onboarding_step_indicator(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get onboarding_exit_dialog_title => 'Sair da Configuração?';

  @override
  String get onboarding_exit_dialog_body => 'Seu progresso será perdido.';

  @override
  String get onboarding_exit_dialog_exit_btn => 'Sair';

  @override
  String onboarding_completion_error(String error) {
    return 'Falha ao concluir configuração: $error';
  }

  @override
  String get onboarding_welcome_title => 'Bem-vindo ao BLDR.';

  @override
  String get onboarding_welcome_body =>
      'Vamos configurar seu plano 100% personalizado com a IA HAVOK.';

  @override
  String get onboarding_welcome_bullet_nutrition =>
      'Plano de nutrição personalizado';

  @override
  String get onboarding_welcome_bullet_workout => 'Treino gerado pelo HAVOK';

  @override
  String get onboarding_welcome_bullet_adjustments =>
      'Ajustes contínuos conforme sua evolução';

  @override
  String get onboarding_welcome_duration_hint =>
      'Isso levará apenas alguns minutos.';

  @override
  String get onboarding_goal_title => 'Qual é a sua meta principal?';

  @override
  String get onboarding_goal_body =>
      'Isso definirá a direção do seu plano de nutrição.';

  @override
  String get onboarding_pace_title => 'Em qual ritmo você prefere ir?';

  @override
  String get onboarding_pace_body =>
      'Ritmo agressivo traz resultados mais rápidos, mas exige mais disciplina.';

  @override
  String get onboarding_profile_title => 'Sobre você';

  @override
  String get onboarding_profile_body =>
      'Essencial para calcular suas metas de nutrição.';

  @override
  String get onboarding_profile_age => 'Idade';

  @override
  String get onboarding_profile_height => 'Altura';

  @override
  String get onboarding_profile_weight => 'Peso';

  @override
  String get onboarding_activity_title => 'Como é o seu dia-a-dia?';

  @override
  String get onboarding_activity_body =>
      'Excluindo treinos e esportes — define seu NEAT.';

  @override
  String get onboarding_workout_config_title => 'Configurando seu treino';

  @override
  String get onboarding_workout_config_body =>
      'Essas informações guiam a IA HAVOK na criação do seu plano.';

  @override
  String get onboarding_experience_section_title => 'Nível de experiência';

  @override
  String get onboarding_freq_days_label => 'Dias por semana';

  @override
  String get onboarding_duration_section_title => 'Tempo médio por sessão';

  @override
  String get onboarding_environment_title => 'Onde você vai treinar?';

  @override
  String get onboarding_environment_body =>
      'Isso dirá ao HAVOK quais exercícios incluir.';

  @override
  String get onboarding_equipment_title => 'Quais equipamentos você tem?';

  @override
  String get onboarding_equipment_body => 'Selecione todos que se aplicam.';

  @override
  String get onboarding_activities_title => 'Atividades e foco muscular';

  @override
  String get onboarding_activities_body =>
      'Quais atividades você pratica e onde quer focar.';

  @override
  String get onboarding_activities_section_title => 'Atividades físicas';

  @override
  String get onboarding_muscles_section_title => 'Grupos musculares';

  @override
  String get onboarding_muscles_body =>
      'Selecione os músculos que quer priorizar.';

  @override
  String get onboarding_split_injuries_title => 'Divisão e lesões';

  @override
  String get onboarding_split_injuries_body =>
      'Últimas informações para o HAVOK montar seu treino.';

  @override
  String get onboarding_split_section_title => 'Divisão de treino';

  @override
  String get onboarding_split_body => 'Se não souber, deixe o HAVOK decidir.';

  @override
  String get onboarding_injuries_section_title => 'Lesões ou limitações';

  @override
  String get onboarding_injuries_body =>
      'O HAVOK evitará exercícios que prejudiquem sua recuperação.';

  @override
  String get onboarding_injury_other_hint => 'Descreva sua lesão...';

  @override
  String get onboarding_summary_title => 'Tudo pronto!';

  @override
  String get onboarding_summary_body =>
      'Seu plano personalizado foi calculado.';

  @override
  String get onboarding_summary_nutrition_section => 'Nutrição';

  @override
  String onboarding_summary_tdee(String tdee) {
    return 'TDEE: $tdee kcal/dia';
  }

  @override
  String get onboarding_calorie_goal_label => 'Meta calórica';

  @override
  String get onboarding_protein_label => 'Proteína';

  @override
  String get onboarding_summary_carbs_label => 'Carboidrato';

  @override
  String get onboarding_summary_fat_label => 'Gordura';

  @override
  String get onboarding_summary_hydration_label => 'Hidratação';

  @override
  String get onboarding_summary_workout_section => 'Treino';

  @override
  String get onboarding_summary_goal_label => 'Meta';

  @override
  String get onboarding_summary_level_label => 'Nível';

  @override
  String get onboarding_summary_frequency_label => 'Frequência';

  @override
  String get onboarding_summary_duration_label => 'Duração';

  @override
  String get onboarding_summary_environment_label => 'Ambiente';

  @override
  String get onboarding_summary_split_label => 'Split';

  @override
  String get onboarding_summary_focus_label => 'Foco';

  @override
  String get onboarding_summary_confirm_hint =>
      'Ao confirmar, o HAVOK gerará seu plano de treino personalizado.';

  @override
  String get onboarding_tdee_info_title => 'O que é TDEE?';

  @override
  String get onboarding_tdee_info_body =>
      'TDEE (Total Daily Energy Expenditure) é a quantidade de calorias que seu corpo gasta por dia. Usamos isso como base para calcular suas metas.';

  @override
  String get onboarding_completion_generating_title => 'Montando sua semana';

  @override
  String get onboarding_completion_generating_body =>
      'Estou usando o que você me contou para desenhar seu primeiro plano.';

  @override
  String get onboarding_completion_ready_title => 'Sua semana está pronta';

  @override
  String get onboarding_completion_plan_fallback_desc =>
      'Plano personalizado pelo HAVOK';

  @override
  String get onboarding_completion_starts_today_label => 'Começa hoje';

  @override
  String get onboarding_rest_day => 'Descanso';

  @override
  String get onboarding_completion_adjust_hint =>
      'Pode ajustar tudo depois em Treinos e Configurações.';

  @override
  String get onboarding_completion_regenerate_btn => 'Quero outra divisão';

  @override
  String get onboarding_completion_fallback_title =>
      'Não consegui gerar agora.';

  @override
  String get onboarding_completion_fallback_body_with_plan =>
      'Criei um plano base para você começar — ajuste quando quiser.';

  @override
  String get onboarding_completion_fallback_body_no_plan =>
      'Tente novamente em instantes — você pode montar seu treino manualmente em Treinos.';

  @override
  String get onboarding_completion_today_workout_label => 'Treino de hoje';

  @override
  String get onboarding_summary_review_title => 'Revise suas Escolhas';

  @override
  String get onboarding_summary_perfect_body =>
      'Perfeito! Usaremos essas informações para criar a sua experiência fitness personalizada!';

  @override
  String get onboarding_summary_edit_btn => 'Editar';

  @override
  String get common_loading => 'Carregando…';

  @override
  String get dashboard_greeting_morning => 'Bom Dia';

  @override
  String get dashboard_greeting_afternoon => 'Boa Tarde';

  @override
  String get dashboard_greeting_evening => 'Boa Noite';

  @override
  String get dashboard_guest_user => 'Convidado';

  @override
  String get dashboard_streak_label => 'Streak';

  @override
  String get dashboard_workouts_month_label => 'Treinos/mês';

  @override
  String get dashboard_total_time_label => 'Tempo total';

  @override
  String get dashboard_achievements_label => 'Conquistas';

  @override
  String dashboard_streak_value(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get dashboard_continue_workout_label => 'Continuar';

  @override
  String get dashboard_delete_paused_title => 'Excluir treino pausado?';

  @override
  String get dashboard_delete_paused_body =>
      'Deseja excluir este treino pausado? O progresso não será recuperado.';

  @override
  String get dashboard_delete_btn => 'Excluir';

  @override
  String get dashboard_workout_today_title => 'Treino de hoje';

  @override
  String get dashboard_workout_load_error_title =>
      'Não foi possível carregar os treinos';

  @override
  String get dashboard_workout_load_error_body =>
      'Verifique sua conexão e tente novamente';

  @override
  String get dashboard_welcome_title => 'Bem vindo ao BLDR';

  @override
  String get dashboard_welcome_subtitle => 'Entre para acompanhar seus treinos';

  @override
  String get dashboard_login_btn => 'Entrar';

  @override
  String get dashboard_workout_in_progress => 'Treino em andamento';

  @override
  String get dashboard_finish_workout_btn => 'Finalizar treino';

  @override
  String get dashboard_workout_ready => 'Pronto para treinar?';

  @override
  String get dashboard_workout_havok_generated =>
      'Gerado pelo HAVOK no seu onboarding';

  @override
  String get dashboard_workout_next_session => 'Começar próxima sessão';

  @override
  String get dashboard_workout_start_btn => 'Iniciar treino';

  @override
  String get dashboard_finish_workout_dialog_title => 'Finalizar Treino';

  @override
  String get dashboard_finish_workout_dialog_body =>
      'Você tem certeza que quer completar seu treino atual?';

  @override
  String get dashboard_complete_workout_btn => 'Completar';

  @override
  String get dashboard_workout_completed_success =>
      'Treino finalizado com sucesso!';

  @override
  String get dashboard_workout_done_label => 'Concluído';

  @override
  String get dashboard_done_duration_label => 'Duração';

  @override
  String get dashboard_done_sets_label => 'Séries';

  @override
  String get dashboard_done_volume_label => 'Volume';

  @override
  String dashboard_finish_workout_error(String error) {
    return 'Falha ao finalizar treino: $error';
  }

  @override
  String get dashboard_no_workouts_available =>
      'Nenhum treino disponível no momento';

  @override
  String get dashboard_weight_goal_label => 'Peso alvo';

  @override
  String dashboard_goal_target(String value, String unit) {
    return 'meta $value $unit';
  }

  @override
  String get dashboard_goal_empty_title => 'Defina seu objetivo';

  @override
  String get dashboard_goal_empty_subtitle => 'Crie uma meta na aba Progresso';

  @override
  String get dashboard_calories_label => 'Calorias';

  @override
  String dashboard_calories_of_target(int target) {
    return 'de $target kcal';
  }

  @override
  String get dashboard_macros_label => 'Macros';

  @override
  String get dashboard_macro_protein_abbrev => 'P';

  @override
  String get dashboard_macro_carbs_abbrev => 'C';

  @override
  String get dashboard_macro_fat_abbrev => 'G';

  @override
  String get dashboard_seven_days => '7 dias';

  @override
  String dashboard_workouts_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos',
      one: '$count treino',
    );
    return '$_temp0';
  }

  @override
  String get dashboard_havok_insight_title => 'Sua semana em um relance';

  @override
  String get dashboard_havok_insight_body =>
      'Em breve o HAVOK vai comentar sua aderência ao plano, proteína e streak diretamente aqui.';

  @override
  String get dashboard_havok_insight_action_btn => 'Ver progresso';

  @override
  String dashboard_level_label(String level) {
    return 'Nível $level';
  }

  @override
  String get dashboard_partners_title => 'Parceiros';

  @override
  String get dashboard_partner_view_offer_btn => 'Ver oferta';

  @override
  String get dashboard_partner_copy_coupon_btn => 'Copiar cupom';

  @override
  String get dashboard_partners_view_all_btn => 'Ver todos';

  @override
  String dashboard_partner_coupon_copied(String coupon) {
    return 'Cupom \"$coupon\" copiado!';
  }

  @override
  String get dashboard_quick_log_title => 'Registro Rápido';

  @override
  String get dashboard_quick_log_meal => 'Registrar Refeição';

  @override
  String get dashboard_quick_log_workout => 'Registrar Exercício';

  @override
  String get dashboard_quick_log_weight => 'Registrar Peso';

  @override
  String get dashboard_quick_log_water => 'Registrar Água';

  @override
  String get whoop_card_connect_subtitle =>
      'Conecte seu Whoop para ver Sleep, Recovery e Strain.';

  @override
  String get whoop_card_connect_btn => 'Conectar';

  @override
  String get whoop_card_today => 'Hoje';

  @override
  String get whoop_card_sleep_label => 'SONO';

  @override
  String get whoop_card_recovery_label => 'RECOVERY';

  @override
  String get whoop_card_strain_label => 'STRAIN';

  @override
  String get whoop_card_recovery_tip_low =>
      'Recovery baixo — priorize descanso hoje.';

  @override
  String get whoop_card_recovery_tip_med =>
      'Recovery moderado — treino leve ou técnico.';

  @override
  String get whoop_card_recovery_tip_high =>
      'Recovery alto — dia ideal para esforço intenso.';

  @override
  String get nav_tab_dashboard => 'Dashboard';

  @override
  String get nav_tab_workouts => 'Treinos';

  @override
  String get nav_tab_community => 'Comunidade';

  @override
  String get nav_tab_nutrition => 'Nutrição';

  @override
  String get nav_tab_profile => 'Perfil';

  @override
  String get nav_club_label => 'BLDR Club';

  @override
  String get component_workout_start_btn => 'Iniciar';

  @override
  String component_series_label(int index) {
    return 'Série $index';
  }

  @override
  String get component_current_badge => 'Atual';

  @override
  String component_kcal_label(int calories) {
    return '$calories kcal';
  }

  @override
  String component_macro_detail(
      String protein, String carbs, String fat, String portion) {
    return 'P ${protein}g · C ${carbs}g · G ${fat}g · $portion';
  }

  @override
  String get common_delete => 'Excluir';

  @override
  String get workouts_title => 'Treinos';

  @override
  String get workouts_search_hint => 'Buscar treino…';

  @override
  String get workouts_today_hero_label => 'Treino de hoje';

  @override
  String workouts_today_with_label(String label) {
    return 'Hoje · $label';
  }

  @override
  String get workouts_today_hero_subtitle =>
      'Toque para ver o plano completo da semana';

  @override
  String get workouts_continue_title => 'Continuar';

  @override
  String get workouts_active_banner_text => 'Treino em andamento — continuar';

  @override
  String get workouts_my_workouts => 'Meus treinos';

  @override
  String get workouts_created_by_me => 'Criados por mim';

  @override
  String get workouts_from_my_trainer => 'Do meu personal';

  @override
  String get workouts_empty_state => 'Nenhum treino criado ainda';

  @override
  String get workouts_empty_subtitle =>
      'Crie seu primeiro treino personalizado';

  @override
  String get workouts_create_btn => 'Criar treino';

  @override
  String get workouts_from_photo_btn => 'A partir de foto';

  @override
  String get workouts_photo_camera => 'Câmera';

  @override
  String get workouts_photo_gallery => 'Galeria';

  @override
  String get workouts_photo_no_exercises =>
      'Não foi possível identificar exercícios na imagem. Tente outra foto.';

  @override
  String workouts_photo_error(String error) {
    return 'Erro ao analisar foto: $error';
  }

  @override
  String get workouts_trainer_empty_state =>
      'Treinos do personal — em desenvolvimento';

  @override
  String get workouts_trainer_empty_subtitle =>
      'Em breve você poderá receber treinos direcionados pelo seu personal trainer.';

  @override
  String get workouts_bldr_library => 'Biblioteca BLDR';

  @override
  String get workouts_see_less => 'Ver menos';

  @override
  String get workouts_see_all => 'Ver tudo';

  @override
  String get workouts_bldr_empty => 'Nenhum treino BLDR disponível';

  @override
  String get workouts_start_workout_btn => 'Iniciar treino';

  @override
  String get workouts_exercises_header => 'Exercícios';

  @override
  String workouts_exercises_count(int exercises, int sets) {
    return '$exercises · $sets séries';
  }

  @override
  String workouts_sets(int count) {
    return '$count séries';
  }

  @override
  String workouts_reps(int count) {
    return '$count reps';
  }

  @override
  String get workouts_no_exercises => 'Nenhum exercício';

  @override
  String get workouts_technique_unavailable =>
      'Técnica não disponível para este exercício.';

  @override
  String get workouts_delete_title => 'Excluir treino';

  @override
  String workouts_delete_body(String name) {
    return 'Tem certeza que deseja excluir \"$name\"?\nEsta ação não pode ser desfeita.';
  }

  @override
  String workouts_deleted_snackbar(String name) {
    return '\"$name\" excluído';
  }

  @override
  String workouts_delete_error(String error) {
    return 'Erro ao excluir: $error';
  }

  @override
  String get workouts_start_error => 'Falha ao iniciar treino';

  @override
  String workouts_difficulty_label(int level) {
    return 'Nível $level';
  }

  @override
  String get plan_current_week => 'Semana atual';

  @override
  String get plan_see_plan => 'Ver plano →';

  @override
  String get plan_workout_done => 'Treino realizado';

  @override
  String get plan_workout_not_done => 'Treino não feito';

  @override
  String get plan_no_record => 'Sem registro para este dia.';

  @override
  String get plan_view_week_btn => 'Ver plano da semana';

  @override
  String get plan_title => 'Meu plano';

  @override
  String get plan_change_btn => 'Alterar';

  @override
  String plan_of_total_workouts(int total) {
    return 'de $total treinos';
  }

  @override
  String plan_workouts_count(int count) {
    return '$count treinos';
  }

  @override
  String plan_remaining(int count) {
    return '$count restantes nesta semana';
  }

  @override
  String get plan_streak_singular => 'dia seguido';

  @override
  String get plan_streak_plural => 'dias seguidos';

  @override
  String get plan_xp_week => 'XP esta semana';

  @override
  String plan_xp_earned(int xp) {
    return '+$xp XP';
  }

  @override
  String get plan_edit_sheet_title => 'Editar plano semanal';

  @override
  String get plan_split_section => 'Divisão de treinos';

  @override
  String get plan_days_section => 'Dias da semana';

  @override
  String plan_training_rest_summary(int training, int rest) {
    return '$training treino · $rest descanso';
  }

  @override
  String get plan_days_toggle_hint =>
      'Toque em um dia para alternar entre treino e descanso';

  @override
  String get plan_save_btn => 'Salvar alterações';

  @override
  String get plan_save_success => 'Plano atualizado com sucesso!';

  @override
  String plan_save_error(String error) {
    return 'Erro ao salvar: $error';
  }

  @override
  String get plan_pro_title => 'Desbloqueie o plano premium';

  @override
  String get plan_pro_subtitle => 'Personalize cada dia da sua semana';

  @override
  String get plan_see_plans_btn => 'Ver planos';

  @override
  String get plan_pro_feature_1 => 'Escolher treino específico por dia';

  @override
  String get plan_pro_feature_2 => 'Alterar o plano livremente';

  @override
  String get plan_pro_feature_3 => 'Usar treinos personalizados no plano';

  @override
  String get plan_pro_feature_4 => 'Sincronização com Apple Watch';

  @override
  String get plan_pro_feature_5 => 'Analytics avançados de progresso';

  @override
  String get plan_do_now_btn => 'Fazer agora';

  @override
  String get plan_today_sheet_title => 'Treino de hoje';

  @override
  String get plan_next_workout => 'Ver treino';

  @override
  String get plan_rest_day => 'Descanso';

  @override
  String get plan_not_done => 'Não feito';

  @override
  String get plan_extra_badge => 'Extra';

  @override
  String get plan_extras_label => 'Extras';

  @override
  String get plan_delete_record_btn => 'Excluir registro';

  @override
  String get plan_delete_record_title => 'Excluir registro?';

  @override
  String get plan_delete_record_body =>
      'Deseja excluir este registro de treino? Esta ação não pode ser desfeita.';

  @override
  String get plan_delete_record_error => 'Erro ao excluir registro.';

  @override
  String get plan_edit_btn => 'Editar plano';

  @override
  String get plan_register_extra_btn => 'Registrar extra';

  @override
  String get plan_extra_sheet_title => 'Registrar atividade extra';

  @override
  String get plan_extra_sheet_subtitle => 'Atividade fora do plano · +50 XP';

  @override
  String get plan_extra_type_label => 'Tipo de atividade';

  @override
  String get plan_extra_duration_label => 'Duração';

  @override
  String get plan_extra_notes_label => 'Notas (opcional)';

  @override
  String get plan_extra_notes_hint => 'Ex: partida de futebol com amigos';

  @override
  String get plan_extra_register_btn => 'Registrar + 50 XP';

  @override
  String plan_extra_register_error(String error) {
    return 'Erro ao registrar: $error';
  }

  @override
  String get plan_extra_register_success => 'Atividade registrada! +50 XP';

  @override
  String get plan_paywall_muscle_message =>
      'Desbloqueie a análise muscular completa — BLDR CLUB';

  @override
  String get plan_paywall_muscle_btn => 'Conhecer o BLDR Club';

  @override
  String get workout_stop_title => 'Concluir treino agora?';

  @override
  String get workout_stop_body =>
      'A sessão será concluída com o progresso registrado até aqui.';

  @override
  String get workout_stop_btn => 'Concluir agora';

  @override
  String get workout_stop_label => 'Concluir treino';

  @override
  String get workout_in_progress => 'EM ANDAMENTO';

  @override
  String get workout_time_label => 'TEMPO';

  @override
  String get workout_set_label => 'SÉRIE';

  @override
  String workout_exercise_of(int current, int total) {
    return 'Exercício $current de $total';
  }

  @override
  String workout_percent_done(int percent) {
    return '$percent% concluído';
  }

  @override
  String get workout_see_technique => 'Ver técnica';

  @override
  String get workout_paywall_muscle_message =>
      'Veja quais músculos secundários você está ativando — BLDR Club';

  @override
  String get workout_technique_fallback => 'Técnica';

  @override
  String get workout_execution_label => 'Execução';

  @override
  String get workout_no_instructions => 'Sem instruções disponíveis.';

  @override
  String get workout_load_kg => 'Carga (kg)';

  @override
  String get workout_decrease_load => 'Diminuir carga';

  @override
  String get workout_increase_load => 'Aumentar carga';

  @override
  String get workout_reps_label => 'Repetições';

  @override
  String get workout_decrease_reps => 'Diminuir repetições';

  @override
  String get workout_increase_reps => 'Aumentar repetições';

  @override
  String get workout_resting => 'DESCANSANDO';

  @override
  String workout_next_set(int set, int total) {
    return 'Próxima: série $set de $total';
  }

  @override
  String get workout_add_rest_label => 'Adicionar 15 segundos ao descanso';

  @override
  String get workout_skip_rest => 'Pular descanso';

  @override
  String get workout_exercises_label => 'Exercícios';

  @override
  String get workout_set_current => 'Atual';

  @override
  String get workout_next_up => 'A seguir';

  @override
  String get workout_skip_exercise => 'Pular exercício';

  @override
  String get workout_confirm_set_btn => 'Confirmar série';

  @override
  String get workout_rest_edit_label => 'Editar tempo de descanso';

  @override
  String get workout_rest_sheet_title => 'Tempo de descanso';

  @override
  String get workout_confirm_btn => 'Confirmar';

  @override
  String get workout_finished_title => 'Treino Concluído!';

  @override
  String get workout_stat_time => 'Tempo';

  @override
  String get workout_stat_sets => 'Séries';

  @override
  String get workout_finish_btn => 'Finalizar';

  @override
  String get common_today => 'Hoje';

  @override
  String get common_required_field => 'Campo obrigatório';

  @override
  String get common_invalid_value => 'Valor inválido';

  @override
  String get common_unauthenticated => 'Usuário não autenticado.';

  @override
  String get nutrition_food_removed => 'Comida removida com sucesso!';

  @override
  String get nutrition_remove_error => 'Falha ao remover item.';

  @override
  String get nutrition_daily_summary => 'Resumo diário';

  @override
  String get nutrition_protein => 'Proteína';

  @override
  String get nutrition_carbs => 'Carboidrato';

  @override
  String get nutrition_fat => 'Gordura';

  @override
  String get nutrition_remaining_today => 'Restantes hoje';

  @override
  String get nutrition_goal_exceeded => 'Meta ultrapassada';

  @override
  String get nutrition_iqd_gauge_label => 'IQD · /100';

  @override
  String get nutrition_fiber => 'Fibra';

  @override
  String get nutrition_sodium => 'Sódio';

  @override
  String get nutrition_sugars => 'Açúcares';

  @override
  String get nutrition_iqd_premium_msg =>
      'Análise de qualidade (IQD)\\ndisponível no Premium';

  @override
  String get nutrition_iqd_premium_btn => 'Seja Premium';

  @override
  String get nutrition_meals_section => 'Refeições';

  @override
  String get nutrition_photo_meal_btn => 'Foto do prato';

  @override
  String get nutrition_search_btn => 'Buscar alimento';

  @override
  String get nutrition_no_food => 'Nenhum alimento';

  @override
  String get nutrition_add_btn => 'Adicionar';

  @override
  String get nutrition_unnamed_food => 'Alimento sem nome';

  @override
  String get nutrition_item_id_missing =>
      'ID do item de comida não encontrado.';

  @override
  String get nutrition_item_action_question =>
      'O que você deseja fazer com este item?';

  @override
  String get nutrition_edit_quantity => 'Editar quantidade';

  @override
  String get nutrition_remove_item => 'Remover item';

  @override
  String get nutrition_breakfast => 'Café da manhã';

  @override
  String get nutrition_snack => 'Lanche';

  @override
  String get nutrition_lunch => 'Almoço';

  @override
  String get nutrition_pre_workout => 'Pré-treino';

  @override
  String get nutrition_post_workout => 'Pós-treino';

  @override
  String get nutrition_dinner => 'Jantar';

  @override
  String nutrition_add_to_meal(String mealType) {
    return 'Adicionar em: $mealType';
  }

  @override
  String get nutrition_search_db_hint => 'Buscar comida na base...';

  @override
  String get nutrition_photo_auto_label =>
      'Foto do prato — identificação automática';

  @override
  String get nutrition_coming_soon => 'Em breve';

  @override
  String get nutrition_select_category =>
      'Selecione uma categoria ou pesquise acima.';

  @override
  String get nutrition_cat_meat => 'Carnes & Aves';

  @override
  String get nutrition_cat_fish => 'Peixes & Frutos do Mar';

  @override
  String get nutrition_cat_eggs => 'Ovos';

  @override
  String get nutrition_cat_dairy => 'Laticínios';

  @override
  String get nutrition_cat_fruits => 'Frutas';

  @override
  String get nutrition_cat_vegetables => 'Legumes & Verduras';

  @override
  String get nutrition_cat_grains => 'Grãos & Cereais';

  @override
  String get nutrition_cat_fats => 'Gorduras & Óleos';

  @override
  String get nutrition_cat_nuts => 'Oleaginosas';

  @override
  String get nutrition_cat_sweets => 'Doces & Sobremesas';

  @override
  String get nutrition_cat_drinks => 'Bebidas';

  @override
  String get nutrition_cat_fastfood => 'Fast Food';

  @override
  String get nutrition_cat_processed => 'Industrializados';

  @override
  String get nutrition_cat_readymeals => 'Refeições Prontas';

  @override
  String get nutrition_cat_sauces => 'Molhos & Temperos';

  @override
  String get nutrition_cat_supplements => 'Suplementos';

  @override
  String get hydration_title => 'Hidratação';

  @override
  String get hydration_loading => 'Carregando...';

  @override
  String get hydration_consumed => 'Água consumida';

  @override
  String hydration_remaining(String value) {
    return '${value}L restantes';
  }

  @override
  String get hydration_total_today => 'Total hoje';

  @override
  String get hydration_entries => 'Entradas';

  @override
  String get hydration_goal_percent => '% da meta';

  @override
  String get hydration_custom_amount => 'Quantidade personalizada';

  @override
  String get hydration_remove_last => 'Remover última entrada';

  @override
  String get hydration_log_error => 'Falha ao registrar água';

  @override
  String get hydration_add_btn => 'Adicionar';

  @override
  String get hydration_no_data => 'Você ainda não registrou água hoje.';

  @override
  String get hydration_remove_title => 'Remover água';

  @override
  String get hydration_too_small =>
      'Quantidade muito pequena para remover por aqui.';

  @override
  String hydration_removed(int amount) {
    return 'Removido: ${amount}ml';
  }

  @override
  String get hydration_remove_error => 'Falha ao remover água';

  @override
  String get nutrition_search_error => 'Erro na busca.';

  @override
  String get nutrition_search_type_prompt => 'Digite para buscar alimentos.';

  @override
  String get nutrition_no_results => 'Nenhum resultado encontrado.';

  @override
  String get nutrition_img_not_implemented =>
      'Reconhecimento por imagem ainda não implementado';

  @override
  String get nutrition_search_food_title => 'Buscar Alimento';

  @override
  String get nutrition_search_hint => 'Buscar alimentos...';

  @override
  String get nutrition_popular_foods => 'Alimentos Populares';

  @override
  String nutrition_search_results_count(int count) {
    return 'Resultados da Busca ($count)';
  }

  @override
  String get nutrition_scan_title => 'Escanear Código';

  @override
  String get nutrition_scan_hint => 'Aponte a câmera para o código de barras';

  @override
  String get nutrition_scan_auto => 'O código será detectado automaticamente';

  @override
  String get nutrition_scan_flash => 'Flash';

  @override
  String get nutrition_scan_camera_label => 'Câmera';

  @override
  String get nutrition_tab_recent => 'Recentes';

  @override
  String get nutrition_tab_favorites => 'Favoritos';

  @override
  String get nutrition_tab_manual => 'Manual';

  @override
  String get nutrition_category_empty =>
      'Nenhum alimento encontrado para esta categoria.';

  @override
  String get nutrition_recent_empty => 'Nenhum alimento recente.';

  @override
  String get nutrition_favorites_empty => 'Nenhum favorito salvo ainda.';

  @override
  String get nutrition_favorites_hint =>
      'Use \"Manual\" e marque \"Salvar nos favoritos\".';

  @override
  String get nutrition_iqd_impact_label => 'Impacto no IQD';

  @override
  String get nutrition_saving => 'Salvando...';

  @override
  String nutrition_add_meal_btn(String mealType) {
    return 'Adicionar $mealType';
  }

  @override
  String get nutrition_food_name_label => 'Nome da comida';

  @override
  String get nutrition_essential_label => 'Essencial';

  @override
  String get nutrition_calories => 'Calorias';

  @override
  String get nutrition_carbs_short => 'Carbo';

  @override
  String get nutrition_iqd_quality_data => 'Dados de qualidade (IQD)';

  @override
  String get nutrition_fibers => 'Fibras';

  @override
  String get nutrition_save_favorites => 'Salvar nos favoritos';

  @override
  String get nutrition_set_portion => 'Definir porção';

  @override
  String get nutrition_grams => 'Gramas';

  @override
  String get nutrition_food_label => 'Alimento';

  @override
  String get nutrition_unit => 'Unidade';

  @override
  String get nutrition_unit_weight_label => 'Peso de 1 unidade:';

  @override
  String get nutrition_unit_short => 'Unid.';

  @override
  String get nutrition_quantity_label => 'Quantidade:';

  @override
  String get nutrition_update_quantity => 'Atualizar quantidade';

  @override
  String get nutrition_add_food_btn => 'Adicionar comida';

  @override
  String get nutrition_favorites_load_error =>
      'Não foi possível carregar os favoritos.';

  @override
  String get nutrition_fill_one_macro =>
      'Preencha pelo menos um valor nutricional.';

  @override
  String get nutrition_create_error => 'Falha ao criar item.';

  @override
  String nutrition_save_error(String error) {
    return 'Erro ao salvar: $error';
  }

  @override
  String get nutrition_item_updated => 'Item atualizado com sucesso!';

  @override
  String get nutrition_food_added => 'Comida adicionada com sucesso!';

  @override
  String nutrition_fail(String error) {
    return 'Falha: $error';
  }

  @override
  String get nutrition_scan_hint_qr =>
      'Aponte para o código de barras/QR do alimento';

  @override
  String get progress_title => 'Progresso';

  @override
  String get progress_load_error => 'Falha ao carregar dados do progresso';

  @override
  String get progress_period_7d => 'Últimos 7 dias';

  @override
  String get progress_period_30d => 'Últimos 30 dias';

  @override
  String get progress_period_3m => 'Últimos 3 meses';

  @override
  String get progress_period_1y => 'Último ano';

  @override
  String get progress_tab_general => 'Geral';

  @override
  String get progress_tab_body => 'Corpo';

  @override
  String get progress_tab_workouts => 'Treinos';

  @override
  String get progress_tab_nutrition => 'Nutri';

  @override
  String get progress_loading => 'Carregando dados...';

  @override
  String get progress_export_compiling =>
      'Compilando relatório completo (Corpo, Treino, Nutri)...';

  @override
  String get progress_no_data_period => 'Sem dados neste período.';

  @override
  String get progress_export_error => 'Erro ao gerar relatório.';

  @override
  String get achievements_title => 'Conquistas';

  @override
  String achievements_unlocked_of_total(int unlocked, int total) {
    return '$unlocked de $total desbloqueadas';
  }

  @override
  String get achievements_category_first_steps => 'Primeiros Passos';

  @override
  String get achievements_category_workouts => 'Treinos';

  @override
  String get achievements_category_strength => 'Força';

  @override
  String get achievements_category_milestones => 'Marcos';

  @override
  String get achievements_category_nutrition => 'Nutrição';

  @override
  String get goals_create_dialog_title => 'Criar novo objetivo';

  @override
  String get goals_title_field => 'Título do objetivo';

  @override
  String get goals_description_field => 'Descrição';

  @override
  String get goals_target_value_field => 'Objetivo (valor alvo)';

  @override
  String get goals_unit_field => 'Unidade';

  @override
  String get goals_category_field => 'Categoria';

  @override
  String get goals_category_weight => 'Peso';

  @override
  String get goals_category_workout => 'Treino';

  @override
  String get goals_category_strength => 'Força';

  @override
  String get goals_category_endurance => 'Resistência';

  @override
  String get goals_category_general => 'Geral';

  @override
  String get goals_set_deadline => 'Definir prazo (opcional)';

  @override
  String goals_deadline_set(String date) {
    return 'Prazo: $date';
  }

  @override
  String get goals_fill_required => 'Preencha título, objetivo e unidade';

  @override
  String get goals_create_btn => 'Criar objetivo';

  @override
  String get goals_create_success => 'Objetivo criado com sucesso!';

  @override
  String get goals_section_title => 'Objetivos';

  @override
  String get goals_create_first_btn => 'Criar primeiro objetivo';

  @override
  String get goals_empty_title => 'Sem objetivos ativos';

  @override
  String get goals_empty_instruction =>
      'Crie objetivos para acompanhar sua jornada';

  @override
  String get goals_update_progress_title => 'Atualizar progresso';

  @override
  String get goals_update_progress_btn => 'Atualizar progresso';

  @override
  String goals_current_value_field(String unit) {
    return 'Valor atual ($unit)';
  }

  @override
  String get goals_update_btn => 'Atualizar';

  @override
  String get goals_update_success => 'Progresso atualizado com sucesso!';

  @override
  String get goals_more_options => 'Mais opções';

  @override
  String get goals_pause => 'Pausar objetivo';

  @override
  String get goals_paused => 'Objetivo pausado';

  @override
  String get goals_delete => 'Deletar objetivo';

  @override
  String get goals_deleted => 'Objetivo deletado';

  @override
  String get goals_overdue => 'Atrasado';

  @override
  String get goals_due_today => 'Vence hoje';

  @override
  String goals_days_remaining(int days) {
    return '${days}d restantes';
  }

  @override
  String get photo_progress_title => 'Foto do progresso';

  @override
  String get photo_add_sheet_title => 'Adicionar foto';

  @override
  String get photo_option_camera => 'Câmera';

  @override
  String get photo_option_gallery => 'Galeria';

  @override
  String get photo_permission_title => 'Permissão necessária';

  @override
  String get photo_delete_title => 'Remover foto?';

  @override
  String get photo_delete_message => 'Isso não pode ser desfeito.';

  @override
  String get photo_delete_btn => 'Remover';

  @override
  String get photo_deleted => 'Foto removida.';

  @override
  String get photo_comparison_title => 'Comparação do progresso';

  @override
  String get photo_comparison_before => 'Antes';

  @override
  String get photo_comparison_after => 'Depois';

  @override
  String get photo_close_btn => 'Fechar';

  @override
  String get photo_swap_btn => 'Trocar';

  @override
  String get photo_empty_title => 'Sem fotos ainda';

  @override
  String get photo_empty_instruction =>
      'Tire fotos para acompanhar sua transformação';

  @override
  String get photo_compare_btn => 'Comparar progresso';

  @override
  String get photo_tips_title => 'Dicas';

  @override
  String get photo_tips_content =>
      '• Tire fotos na mesma luz e pose\n• Utilize roupas similares para consistência\n• Tire de frente, lado e de costas\n• Programe fotos semanais';

  @override
  String get photo_saved => 'Foto salva com sucesso!';

  @override
  String get photo_need_two => 'Adicione ao menos 2 fotos para comparar';

  @override
  String get photo_add_semantics => 'Adicionar foto';

  @override
  String get progress_overview_title => 'Resumo do progresso';

  @override
  String progress_overview_period(int days) {
    return 'Últimos $days dias';
  }

  @override
  String get progress_stat_workouts => 'Treinos';

  @override
  String get progress_stat_time => 'Tempo';

  @override
  String get progress_stat_time_unit => 'horas';

  @override
  String get progress_stat_badges => 'Badges';

  @override
  String get progress_stat_badges_unit => 'desbloqueadas';

  @override
  String get progress_stat_streak => 'Streak';

  @override
  String get progress_stat_streak_unit => 'dias';

  @override
  String get progress_stat_total => 'total';

  @override
  String get measurements_label_weight => 'Peso';

  @override
  String get measurements_label_body_fat => 'Gordura Corporal';

  @override
  String get measurements_label_muscle_mass => 'Massa Muscular';

  @override
  String measurements_add_dialog_title(String label) {
    return 'Adicionar $label';
  }

  @override
  String measurements_value_field(String unit) {
    return 'Valor ($unit)';
  }

  @override
  String get measurements_notes_field => 'Notas (opcional)';

  @override
  String get measurements_save_success => 'Dado salvo com sucesso';

  @override
  String get measurements_save_error => 'Falha ao salvar dado';

  @override
  String measurements_empty_title(String label) {
    return 'Sem dados de $label ainda';
  }

  @override
  String get measurements_empty_instruction =>
      'Registre um valor para acompanhar a evolução';

  @override
  String measurements_current_label(String label) {
    return 'Atual · $label';
  }

  @override
  String get measurements_recent_title => 'Últimos registros';

  @override
  String measurements_register_btn(String label) {
    return 'Registrar $label';
  }

  @override
  String measurements_time_days_ago(int days) {
    return '${days}d atrás';
  }

  @override
  String measurements_time_hours_ago(int hours) {
    return '${hours}h atrás';
  }

  @override
  String measurements_time_minutes_ago(int minutes) {
    return '${minutes}m atrás';
  }

  @override
  String get measurements_time_now => 'Agora';

  @override
  String get export_title => 'Exportar Progresso';

  @override
  String get export_subtitle => 'Escolha como deseja visualizar seus dados';

  @override
  String get export_pdf_title => 'Relatório Oficial (PDF)';

  @override
  String get export_pdf_desc =>
      'Documento formatado com histórico e design da marca';

  @override
  String get export_csv_title => 'Planilha de Dados (CSV)';

  @override
  String get export_csv_desc => 'Arquivo bruto para análise externa ou backup';

  @override
  String get export_share_title => 'Compartilhar Resumo';

  @override
  String get export_share_desc => 'Texto rápido para WhatsApp ou Redes Sociais';

  @override
  String get workout_progress_consistency => 'Consistência';

  @override
  String get workout_progress_less => 'Menos';

  @override
  String get workout_progress_more => 'Mais';

  @override
  String workout_progress_tooltip(int count, String date) {
    return '$count treinos em $date';
  }

  @override
  String get workout_progress_completed => 'Completos';

  @override
  String get workout_progress_avg_duration => 'Duração média';

  @override
  String get workout_progress_total_time => 'Tempo total';

  @override
  String get workout_progress_recent_title => 'Treinos recentes';

  @override
  String get workout_progress_empty => 'Ainda sem treinos';

  @override
  String get workout_progress_today => 'Hoje';

  @override
  String get workout_progress_yesterday => 'Ontem';

  @override
  String workout_progress_days_ago(int days) {
    return '${days}d atrás';
  }

  @override
  String get workout_progress_recently => 'Recentemente';

  @override
  String get nutrition_analytics_avg_daily => 'Média diária';

  @override
  String get nutrition_analytics_days_on_target => 'Dias na meta';

  @override
  String get nutrition_analytics_adherence_title => 'Aderência à dieta';

  @override
  String get nutrition_analytics_calorie_goal => 'Meta de calorias';

  @override
  String get nutrition_analytics_no_recent_data => 'Sem dados recentes';

  @override
  String get nutrition_analytics_log_meals_hint =>
      'Registre suas refeições para ver o gráfico';

  @override
  String get nutrition_analytics_calorie_history => 'Histórico de calorias';

  @override
  String get nutrition_analytics_goal_label => 'Meta';

  @override
  String get nutrition_analytics_macros_title => 'Macros no período';

  @override
  String get nutrition_analytics_no_meals =>
      'Sem refeições registradas no período';

  @override
  String get nutrition_analytics_iqd_title => 'Evolução do IQD';

  @override
  String get nutrition_analytics_iqd_subtitle => 'Índice de qualidade da dieta';

  @override
  String get nutrition_analytics_no_iqd => 'Sem dados suficientes para o IQD';

  @override
  String get nutrition_analytics_meals_title => 'Refeições — últimos 7 dias';

  @override
  String get nutrition_analytics_no_meals_7d =>
      'Nenhuma refeição registrada nos últimos 7 dias';

  @override
  String get nutrition_analytics_today => 'Hoje';

  @override
  String get nutrition_analytics_protein => 'Proteína';

  @override
  String get nutrition_analytics_carbs => 'Carboidrato';

  @override
  String get nutrition_analytics_fat => 'Gordura';

  @override
  String get nutrition_analytics_pct_of_goal => '% da meta';

  @override
  String get nutrition_meal_type_cafe => 'Café da manhã';

  @override
  String get nutrition_meal_type_almoco => 'Almoço';

  @override
  String get nutrition_meal_type_lanche => 'Lanche';

  @override
  String get nutrition_meal_type_jantar => 'Jantar';

  @override
  String get nutrition_meal_type_outro => 'Outro';

  @override
  String get profile_title => 'Meu perfil';

  @override
  String get profile_error => 'Erro ao carregar perfil';

  @override
  String get profile_plan_choose_title => 'Escolha seu Plano';

  @override
  String get profile_plan_choose_subtitle =>
      'Desbloqueie todo o potencial do BLDR';

  @override
  String get profile_plan_popular_badge => 'POPULAR';

  @override
  String profile_plan_annual_prefix(String price) {
    return 'ou $price';
  }

  @override
  String get profile_plan_current => 'Plano Atual';

  @override
  String get profile_plan_choose_btn => 'Escolher Plano';

  @override
  String profile_plan_load_error(String error) {
    return 'Erro ao carregar planos: $error';
  }

  @override
  String get profile_photo_change_title => 'Alterar foto de perfil';

  @override
  String get profile_photo_remove_btn => 'Remover Foto';

  @override
  String get profile_measurements_title => 'Medidas Corporais';

  @override
  String get profile_measurements_height => 'Altura (cm)';

  @override
  String get profile_measurements_target_weight => 'Peso Alvo (kg)';

  @override
  String get profile_measurements_saved => 'Medidas salvas!';

  @override
  String get profile_cancel_subscription_title => 'Cancelar Assinatura';

  @override
  String get profile_cancel_subscription_before =>
      'Estamos implementando o cancelamento automático via app de sua assinatura.\n\nSe deseja mesmo cancelar, entre em contato em ';

  @override
  String get profile_cancel_subscription_after =>
      ' que iremos realizar o seu cancelamento.\n\nDesde já agradeçemos a compreensão e sentiremos sua falta na comunidade BLDR CLUB.';

  @override
  String get profile_permission_title => 'Permissão Necessária';

  @override
  String get profile_permission_body =>
      'As notificações foram bloqueadas nas configurações do dispositivo. Para reativá-las, acesse as configurações do app.';

  @override
  String get profile_open_settings_btn => 'Abrir Configurações';

  @override
  String get profile_updated => 'Perfil atualizado com sucesso!';

  @override
  String profile_update_error(String error) {
    return 'Erro ao atualizar perfil: $error';
  }

  @override
  String get profile_photo_updated => 'Foto de perfil atualizada!';

  @override
  String profile_photo_update_error(String error) {
    return 'Erro ao atualizar foto: $error';
  }

  @override
  String get profile_photo_removed => 'Foto de perfil removida!';

  @override
  String profile_photo_remove_error(String error) {
    return 'Erro ao remover foto: $error';
  }

  @override
  String profile_camera_error(String error) {
    return 'Erro ao usar a câmera: $error';
  }

  @override
  String profile_gallery_error(String error) {
    return 'Erro ao escolher imagem: $error';
  }

  @override
  String profile_notifications_error(String error) {
    return 'Erro ao atualizar notificações: $error';
  }

  @override
  String get profile_plan_free => 'Plano Gratuito';

  @override
  String get profile_plan_premium => 'Plano Premium';

  @override
  String profile_xp_bar_level(int level, int xp) {
    return 'Nível $level · $xp XP';
  }

  @override
  String profile_xp_bar_next_level(int nextLevel, int xpNext) {
    return 'Nível $nextLevel em $xpNext XP';
  }

  @override
  String profile_xp_bar_to_next(int toNext) {
    return '+$toNext XP para subir de nível';
  }

  @override
  String get profile_stat_total_workouts => 'Treinos totais';

  @override
  String get profile_stat_hours_trained => 'Horas treinadas';

  @override
  String get profile_stat_current_streak => 'Streak atual';

  @override
  String get profile_stat_achievements => 'Conquistas';

  @override
  String get profile_duels_title => 'Duelos';

  @override
  String get profile_duels_wins => 'Vitórias';

  @override
  String get profile_duels_losses => 'Derrotas';

  @override
  String get profile_duels_win_rate => 'Aproveit.';

  @override
  String get profile_badges_section => 'Conquistas';

  @override
  String get profile_next_achievement => 'Próxima conquista';

  @override
  String get profile_achievement_almost => 'Quase lá!';

  @override
  String profile_achievement_do_workout_singular(int n) {
    return 'Faça mais $n treino';
  }

  @override
  String profile_achievement_do_workout_plural(int n) {
    return 'Faça mais $n treinos';
  }

  @override
  String profile_achievement_maintain_streak_singular(int n) {
    return 'Mantenha o streak por mais $n dia';
  }

  @override
  String profile_achievement_maintain_streak_plural(int n) {
    return 'Mantenha o streak por mais $n dias';
  }

  @override
  String profile_achievement_calorie_goal_singular(int n) {
    return 'Atinja sua meta calórica por mais $n dia';
  }

  @override
  String profile_achievement_calorie_goal_plural(int n) {
    return 'Atinja sua meta calórica por mais $n dias';
  }

  @override
  String profile_achievement_log_meal_singular(int n) {
    return 'Registre mais $n refeição';
  }

  @override
  String profile_achievement_log_meal_plural(int n) {
    return 'Registre mais $n refeições';
  }

  @override
  String profile_achievement_earn_xp(int n) {
    return 'Ganhe mais $n XP';
  }

  @override
  String profile_achievement_reach_level(int n) {
    return 'Alcance o nível $n no Club';
  }

  @override
  String profile_achievement_complete_workout_singular(int n) {
    return 'Complete mais $n treino';
  }

  @override
  String profile_achievement_complete_workout_plural(int n) {
    return 'Complete mais $n treinos';
  }

  @override
  String get profile_achievement_keep_going => 'Continue progredindo!';

  @override
  String get profile_weight_card_title => 'Peso · últimos 30 dias';

  @override
  String get profile_see_all => 'Ver tudo →';

  @override
  String get profile_progress_section => 'Seu progresso';

  @override
  String get profile_stat_total_time => 'Tempo total';

  @override
  String profile_rank_position(int position) {
    return '#$position no ranking';
  }

  @override
  String get profile_sign_in_message =>
      'Confira meu perfil do BLDR!\n\nJunte-se à comunidade BLDR CLUB!';

  @override
  String get profile_notifications_enabled => 'Ativado';

  @override
  String get profile_notifications_disabled => 'Desativado';

  @override
  String get settings_title => 'Configurações';

  @override
  String get settings_section_account => 'Conta';

  @override
  String get settings_edit_profile => 'Editar perfil';

  @override
  String get settings_edit_profile_subtitle => 'Nome, e-mail, telefone';

  @override
  String get settings_share_profile => 'Compartilhar perfil';

  @override
  String get settings_section_plan => 'Plano e assinatura';

  @override
  String get settings_current_plan_row => 'Plano atual';

  @override
  String get settings_manage_subscription => 'Gerenciar assinatura';

  @override
  String get settings_manage_subscription_subtitle =>
      'Pagamento, faturas, cancelar';

  @override
  String get settings_section_workout => 'Treino';

  @override
  String get settings_workout_preferences => 'Preferências de treino';

  @override
  String get settings_workout_preferences_subtitle =>
      'Atualizar suas preferências iniciais';

  @override
  String get settings_goals_row => 'Metas';

  @override
  String get settings_goals_subtitle => 'Peso, calorias, macros';

  @override
  String get settings_section_app => 'Aplicativo';

  @override
  String get settings_notifications_row => 'Notificações';

  @override
  String get settings_notifications_enabled => 'Ativado';

  @override
  String get settings_notifications_disabled => 'Desativado';

  @override
  String get settings_language_row => 'Idioma';

  @override
  String get settings_language_subtitle => 'Português, English, Italiano';

  @override
  String get settings_privacy_row => 'Privacidade';

  @override
  String get settings_privacy_subtitle => 'Visibilidade no ranking e feed';

  @override
  String get settings_section_integrations => 'Integrações';

  @override
  String get settings_whoop_synced => 'Recovery, Strain e Sleep sincronizados';

  @override
  String get settings_whoop_connected_badge => 'Conectado';

  @override
  String get settings_whoop_disconnect_btn => 'Desconectar';

  @override
  String get settings_whoop_connect_subtitle => 'Conecte seu Whoop';

  @override
  String get settings_apple_health => 'Apple Saúde';

  @override
  String get settings_soon_badge => 'Em breve';

  @override
  String get settings_watchables => 'Relógios e wearables';

  @override
  String get settings_section_support => 'Suporte';

  @override
  String get settings_help_center => 'Central de ajuda';

  @override
  String get settings_terms => 'Termos de uso';

  @override
  String get settings_privacy_policy_row => 'Política de privacidade';

  @override
  String get settings_section_about => 'Sobre';

  @override
  String get settings_version_row => 'Versão';

  @override
  String settings_copyright(int year) {
    return '© $year BLDR Fitness. Todos os direitos reservados.';
  }

  @override
  String get settings_sign_out_row => 'Sair da conta';

  @override
  String get settings_delete_account_row => 'Excluir conta';

  @override
  String settings_version_footer(String version) {
    return 'BLDR · versão $version';
  }

  @override
  String get settings_manage_sub_sheet_title => 'Gerenciar assinatura';

  @override
  String get settings_upgrade_btn => 'Fazer upgrade';

  @override
  String get settings_upgrade_subtitle => 'Desbloquear recursos premium';

  @override
  String get settings_cancel_sub_btn => 'Cancelar assinatura';

  @override
  String get settings_cancel_sub_subtitle =>
      'Encerrar sua assinatura BLDR CLUB';

  @override
  String get settings_sign_out_dialog_title => 'Sair';

  @override
  String get settings_sign_out_dialog_message => 'Tem certeza que deseja sair?';

  @override
  String get settings_sign_out_dialog_confirm => 'Sair';

  @override
  String settings_sign_out_error(String error) {
    return 'Erro ao sair: $error';
  }

  @override
  String get settings_delete_account_dialog_title => 'Excluir Conta';

  @override
  String get settings_delete_account_dialog_message =>
      'Tem certeza que deseja excluir sua conta?\n\nTodos os seus dados e sua assinatura serão removidos permanentemente. Esta ação não pode ser desfeita.';

  @override
  String get settings_delete_account_dialog_confirm => 'Sim, Excluir';

  @override
  String settings_delete_account_error(String error) {
    return 'Erro ao excluir conta: $error';
  }

  @override
  String settings_cancel_sub_error(String error) {
    return 'Erro ao carregar planos: $error';
  }

  @override
  String get goals_screen_title => 'Metas';

  @override
  String get goals_macros_exceed => 'Soma dos macros excede a meta calórica.';

  @override
  String get goals_saved => 'Metas salvas com sucesso!';

  @override
  String get goals_section_weight => 'PESO';

  @override
  String get goals_current_weight_label => 'Peso atual';

  @override
  String get goals_editable_in_progress => 'Editável em Progresso';

  @override
  String get goals_target_weight_label => 'Peso alvo';

  @override
  String get goals_pace_title => 'Ritmo';

  @override
  String get goals_pace_subtitle =>
      'Velocidade do progresso em relação ao alvo';

  @override
  String get goals_section_nutrition => 'NUTRIÇÃO';

  @override
  String get goals_calorie_goal_label => 'Meta calórica diária';

  @override
  String get goals_calorie_calculated => 'Calculado pelo HAVOK';

  @override
  String get goals_use_calculated => 'Usar calculado';

  @override
  String get goals_customize => 'Personalizar';

  @override
  String get goals_macros_title => 'Macronutrientes';

  @override
  String get goals_macro_protein => 'Proteína';

  @override
  String get goals_macro_carbs => 'Carboidrato';

  @override
  String get goals_macro_fat => 'Gordura';

  @override
  String goals_macro_pct_calories(String pct) {
    return '$pct% das calorias';
  }

  @override
  String get goals_footer_note =>
      'Alterações afetam Dashboard, Nutrição e o contexto do HAVOK.';

  @override
  String get goals_save_btn => 'Salvar';

  @override
  String get privacy_title => 'Privacidade';

  @override
  String get privacy_nickname_required =>
      'Informe um apelido ou use o nome real.';

  @override
  String get privacy_saved => 'Privacidade atualizada.';

  @override
  String get privacy_section_identity => 'IDENTIDADE NO RANKING E FEED';

  @override
  String get privacy_name_toggle_title => 'Nome no ranking e feed';

  @override
  String get privacy_name_active_label => 'Apelido';

  @override
  String get privacy_name_inactive_label => 'Nome real';

  @override
  String get privacy_name_inactive_subtitle => 'Nome real (padrão)';

  @override
  String get privacy_nickname_hint => 'Apelido (máx. 20 chars)';

  @override
  String get privacy_photo_toggle_title => 'Foto de perfil visível';

  @override
  String get privacy_photo_active_subtitle => 'Visível para todos';

  @override
  String get privacy_photo_inactive_subtitle => 'Só para membros do squad';

  @override
  String get privacy_photo_active_label => 'Todos';

  @override
  String get privacy_photo_inactive_label => 'Squad';

  @override
  String get privacy_section_feed => 'FEED DE ATIVIDADE';

  @override
  String get privacy_feed_toggle_title => 'Aparecer no feed da comunidade';

  @override
  String get privacy_feed_active_subtitle => 'Suas atividades aparecem no feed';

  @override
  String get privacy_feed_inactive_subtitle =>
      'Atividades não aparecem para outros';

  @override
  String get privacy_yes => 'Sim';

  @override
  String get privacy_no => 'Não';

  @override
  String get privacy_reactions_toggle_title => 'Permitir reações';

  @override
  String get privacy_reactions_subtitle =>
      'Outros podem reagir às suas atividades';

  @override
  String get privacy_section_ranking => 'RANKING';

  @override
  String get privacy_ranking_toggle_title => 'Participar do ranking público';

  @override
  String get privacy_ranking_active_subtitle => 'Aparece no ranking geral';

  @override
  String get privacy_ranking_inactive_subtitle =>
      'Oculto no ranking geral (squad não afetado)';

  @override
  String get privacy_legal_text =>
      'Seus dados são processados conforme nossa Política de Privacidade.';

  @override
  String get privacy_legal_link => 'Ver política →';

  @override
  String get privacy_save_btn => 'Salvar';

  @override
  String get language_sheet_title => 'Idioma do app';

  @override
  String get language_havok_note =>
      'O conteúdo gerado pelo HAVOK também será no idioma selecionado.';

  @override
  String get language_pt_region => 'Brasil';

  @override
  String get language_en_region => 'United States';

  @override
  String get language_it_region => 'Italia';

  @override
  String get language_soon_badge => 'Em breve';

  @override
  String get edit_profile_dialog_title => 'Editar Perfil';

  @override
  String get edit_profile_name_label => 'Nome Completo';

  @override
  String get edit_profile_email_label => 'Email';

  @override
  String get edit_profile_email_tooltip => 'Email não pode ser alterado';

  @override
  String get edit_profile_phone_label => 'Telefone (opcional)';

  @override
  String get edit_profile_name_required => 'Nome é obrigatório';

  @override
  String get edit_profile_save_btn => 'Salvar';

  @override
  String get edit_profile_cancel_btn => 'Cancelar';

  @override
  String get common_save => 'Salvar';

  @override
  String get photo_camera_permission_body =>
      'Habilite a câmera nas configurações para registrar seu progresso.';

  @override
  String get photo_gallery_permission_body =>
      'Habilite o acesso às fotos nas configurações.';

  @override
  String get goals_create_semantics => 'Criar objetivo';

  @override
  String get club_events_title => 'Eventos';

  @override
  String get club_announcements_title => 'Anúncios';

  @override
  String get club_workouts_title => 'Treinos';

  @override
  String get club_workouts_subtitle => 'Biblioteca · Programas';

  @override
  String get club_sports_title => 'Esportes';

  @override
  String get club_sports_subtitle => 'Run · Protocolos';

  @override
  String get club_community_title => 'Comunidade';

  @override
  String get club_community_subtitle => 'Feed · Desafios';

  @override
  String get club_competition_title => 'Competição';

  @override
  String get club_competition_subtitle => 'Squads · Operações';

  @override
  String get club_weekly_operation => 'OPERAÇÃO DA SEMANA';

  @override
  String get club_operation_completed => 'CONCLUÍDA ✓';

  @override
  String club_operation_progress(Object current, Object goal, String unit) {
    return '$current de $goal $unit';
  }

  @override
  String club_operation_xp_reward(Object xp) {
    return '+$xp XP ao completar';
  }

  @override
  String club_level(Object level) {
    return 'Nível $level';
  }

  @override
  String club_ranking_badge(Object position) {
    return '#$position no ranking';
  }

  @override
  String club_xp_progress(Object current, Object total) {
    return '$current / $total XP';
  }

  @override
  String get havok_sheet_title => 'HAVOK';

  @override
  String get havok_sheet_subtitle => 'SEU TREINADOR BLDR';

  @override
  String get havok_input_placeholder => 'Pergunte ao HAVOK…';

  @override
  String get havok_disclaimer =>
      'HAVOK é uma IA e pode errar. Não substitui orientação médica ou nutricional.';

  @override
  String get havok_error_open => 'Não consegui abrir a conversa.';

  @override
  String get havok_no_reply => 'O HAVOK não respondeu. Tente de novo.';

  @override
  String havok_workout_exercises_tap(Object count) {
    return '$count exercícios · toque para ver';
  }

  @override
  String get club_competition_hub_title => 'CENTRAL DE OPERAÇÕES';

  @override
  String get club_create_operation => 'CRIAR\nOPERAÇÃO';

  @override
  String get club_be_the_leader => 'Seja o líder.';

  @override
  String get club_join_now => 'ALISTAR-SE\nAGORA';

  @override
  String get club_enter_code => 'Cole o código.';

  @override
  String get club_game_modes_header => 'MODOS DE JOGO';

  @override
  String get club_game_mode_survivor => 'SURVIVOR';

  @override
  String get club_game_mode_alfa => 'ALFA';

  @override
  String get club_game_mode_roadrunner => 'ROADRUNNER';

  @override
  String get club_game_mode_hustle => 'HUSTLE';

  @override
  String get club_survivor_description =>
      'Quem ficar 2 dias sem treinar é eliminado automaticamente.';

  @override
  String get club_alfa_description =>
      'Ganha quem acumular mais XP total — todos os treinos contam.';

  @override
  String get club_roadrunner_description =>
      'Vence quem acumular a maior distância em corridas.';

  @override
  String get club_hustle_description =>
      'Não importa o treino, importa ir. Ganha quem treinar mais dias.';

  @override
  String get club_my_active_squads => 'MEUS SQUADS ATIVOS';

  @override
  String get club_no_active_operation => 'Nenhuma operação ativa.';

  @override
  String get club_community_tab => 'Comunidade';

  @override
  String get club_challenges_tab => 'Desafios';

  @override
  String get club_ranking_week => 'Ranking da semana';

  @override
  String get club_see_all => 'Ver tudo ›';

  @override
  String get club_my_duels => 'SEUS DUELOS';

  @override
  String get club_collective_challenges => 'DESAFIOS COLETIVOS';

  @override
  String get club_create => 'Criar';

  @override
  String get club_duel_history => 'HISTÓRICO DE DUELOS';

  @override
  String get club_no_active_duel => 'Nenhum duelo ativo';

  @override
  String get club_go_to_ranking => 'Vá ao Ranking e desafie alguém!';

  @override
  String get club_no_collective_challenge => 'Nenhum desafio coletivo ativo';

  @override
  String get club_create_first_challenge =>
      'Toque em \"Criar\" e seja o primeiro!';

  @override
  String get club_no_ended_duel => 'Nenhum duelo encerrado ainda.';

  @override
  String get club_recent_activity => 'Atividade recente';

  @override
  String get club_no_recent_activity => 'Nenhuma atividade recente.';

  @override
  String get club_your_position => 'Sua posição';

  @override
  String club_xp_to_next_position(Object xp, Object pos) {
    return '+$xp XP para o #$pos';
  }

  @override
  String club_morale_sent(String name) {
    return 'Você mandou moral para $name! 👊🔥';
  }

  @override
  String get ranking_duel_accepted => 'Desafio ACEITO! A guerra começou. 🔥';

  @override
  String get ranking_duel_refused => 'Desafio recusado.';

  @override
  String get ranking_win_snackbar => 'PARABÉNS! Você venceu o duelo! 🏆';

  @override
  String get ranking_you_suffix => ' (Você)';

  @override
  String get ranking_you_label => 'VOCÊ';

  @override
  String get ranking_rival_label => 'RIVAL';

  @override
  String get ranking_vs => 'VS';

  @override
  String get ranking_challenge_received => 'DESAFIO RECEBIDO';

  @override
  String get ranking_challenge_prompt =>
      ' te chamou para o duelo!\nVai encarar ou correr?';

  @override
  String get ranking_refuse_btn => 'Recusar';

  @override
  String get ranking_accept_btn => 'ACEITAR';

  @override
  String get ranking_yourself_msg =>
      'Esse é você, campeão! Continue focando. 🔥';

  @override
  String get ranking_duel_title => '⚔️ INICIAR DUELO';

  @override
  String get ranking_duel_subtitle => 'Quem bater a meta primeiro vence';

  @override
  String get ranking_xp_goal => 'META EM XP';

  @override
  String get ranking_deadline => 'PRAZO';

  @override
  String get ranking_winner_label => 'Vencedor';

  @override
  String get ranking_deadline_label => 'Prazo';

  @override
  String get ranking_badge_label => 'Badge';

  @override
  String get ranking_duelista => 'Duelista';

  @override
  String ranking_duel_sent(Object xp, String name) {
    return '⚔️ Duelo de $xp XP enviado para $name!';
  }

  @override
  String get ranking_duel_send_error => 'Erro ao enviar desafio.';

  @override
  String ranking_who_bets(Object xp, String prazo) {
    return 'Quem bater $xp xp primeiro em $prazo vence';
  }

  @override
  String ranking_start_duel_btn(Object xp) {
    return 'INICIAR DUELO DE $xp XP';
  }

  @override
  String get havok_loading => 'Carregando...';

  @override
  String havok_hello(String name) {
    return 'Olá, $name';
  }

  @override
  String get havok_tagline => 'Pronto para superar seus limites?';

  @override
  String get havok_generate_training => 'GERAÇÃO DE TREINO';

  @override
  String get havok_generate_btn => 'GERAR TREINO HAVOK';

  @override
  String get havok_error_generate => 'Erro ao gerar treino. Tente novamente.';

  @override
  String get havok_guest => 'Visitante';

  @override
  String get havok_user_default => 'Usuário';

  @override
  String get havok_loading_step1 => 'Buscando informações do seu perfil...';

  @override
  String get havok_loading_step2 => 'Gerando seu treino personalizado...';

  @override
  String get havok_loading_step3 => 'Tudo pronto!';

  @override
  String get free_workout_title => 'TREINO LIVRE';

  @override
  String get free_workout_describe => 'Descreva o treino que você quer';

  @override
  String get free_workout_hint => 'Digite seu comando aqui...';

  @override
  String get free_workout_btn => 'GERAR COM HAVOK';

  @override
  String get workout_library_title => 'BIBLIOTECA HAVOK';

  @override
  String get workout_library_empty => 'Você ainda não gerou nenhum treino.';

  @override
  String get workout_library_go_hub =>
      'Vá para o Hub do HAVOK para criar o seu.';

  @override
  String get workout_library_error => 'Ocorreu um erro ao buscar seus treinos.';

  @override
  String get workout_detail_save => 'Salvar na biblioteca';

  @override
  String get workout_detail_saved => 'Salvo ✓';

  @override
  String get workout_detail_start_now => 'Iniciar agora';

  @override
  String get workout_detail_add_plan => 'Adicionar ao plano';

  @override
  String get workout_detail_which_day => 'Em qual dia da semana?';

  @override
  String get club_my_workouts => 'Meus treinos';

  @override
  String get club_created_by_me => 'Criados por mim';

  @override
  String get club_from_trainer => 'Do meu personal';

  @override
  String get club_start_workout_btn => 'Iniciar treino';

  @override
  String get club_no_workout_created => 'Nenhum treino criado ainda';

  @override
  String get club_create_first_workout =>
      'Crie seu primeiro treino personalizado';

  @override
  String get club_trainer_programs_soon => 'Em breve';

  @override
  String get club_trainer_programs_soon_desc =>
      'Em breve você poderá receber treinos\ndirecionados pelo seu personal trainer.';

  @override
  String get club_programs_title => 'Programas Club';

  @override
  String get club_programs_subtitle =>
      'Sequências estruturadas · Exclusivo BLDR CLUB';

  @override
  String get club_see_all_arrow => 'Ver todos →';

  @override
  String get club_no_workout_found => 'Nenhum treino encontrado.';

  @override
  String get club_fail_start => 'Falha ao iniciar treino';

  @override
  String get club_create_workout => 'Criar treino';

  @override
  String get club_from_photo => 'A partir de foto';

  @override
  String get club_trainer_workouts => 'Treinos do personal';

  @override
  String get club_programs_soon => 'Programas em breve';

  @override
  String get club_cardio_saved => 'Sessão de cardio salva! 🔥';

  @override
  String get club_camera => 'Câmera';

  @override
  String get club_gallery => 'Galeria';

  @override
  String get club_no_exercise_in_photo =>
      'Não foi possível identificar exercícios na imagem. Tente outra foto.';

  @override
  String get club_analyzing_photo => 'Analisando ficha…';

  @override
  String get club_start_btn => 'Iniciar';

  @override
  String get notifications_title => 'Notificações';

  @override
  String get notifications_mark_read => 'Marcar lidas';

  @override
  String get notifications_empty => 'Sem notificações';

  @override
  String get notifications_up_to_date => 'Você está em dia com tudo!';

  @override
  String get notifications_now => 'Agora';

  @override
  String get notifications_today => 'Hoje';

  @override
  String get notifications_yesterday => 'Ontem';

  @override
  String get notifications_this_week => 'Esta semana';

  @override
  String get notifications_older => 'Mais antigo';

  @override
  String get notifications_general => 'Geral';

  @override
  String get notifications_see_duel => 'Ver duelo';

  @override
  String get notifications_see_ranking => 'Ver ranking';

  @override
  String get notifications_see_challenge => 'Ver desafio';

  @override
  String get sports_title => 'Esportes & Performance';

  @override
  String get sports_active_protocols => 'Protocolos ativos';

  @override
  String get sports_trackers => 'Trackers';

  @override
  String get sports_round_timer => 'Round Timer';

  @override
  String get sports_round_timer_subtitle =>
      'Boxe · MMA · Jiu Jitsu · Muay Thai';

  @override
  String get sports_match_tracker => 'Match Tracker';

  @override
  String get sports_match_tracker_subtitle => 'Tênis · Padel · Beach Tennis';

  @override
  String get sports_detected => 'Esportes detectados';

  @override
  String get sports_other => 'Outro';

  @override
  String get sports_recommended => 'Recomendado para você';

  @override
  String get sports_challenge_havok => 'Desafie o HAVOK';

  @override
  String get sports_generate_workout => 'Gerar ficha de treino';

  @override
  String get sports_select_sport => 'Selecione um esporte ou digite outro';

  @override
  String get sports_other_sport_hint => 'Ou digite outro esporte…';

  @override
  String get sports_generate_strategy => 'Gerar estratégia';

  @override
  String get sports_havok_processing => 'HAVOK processando…';

  @override
  String get sports_creating_strategy =>
      'Criando estratégia de performance personalizada.';

  @override
  String get sports_weekly => 'Sua semana';

  @override
  String sports_day_of(Object current, Object total) {
    return 'Dia $current de $total';
  }

  @override
  String sports_active_time(String time) {
    return 'Tempo ativo: $time';
  }

  @override
  String get sports_corridas_sync =>
      'Corridas sincronizadas · outros só neste dispositivo';

  @override
  String get profile_retry => 'Tentar novamente';

  @override
  String get profile_duel => 'Desafiar para duelo';

  @override
  String get profile_react => '👊 Reagir';

  @override
  String get profile_react_sent => '👊 Reação enviada!';

  @override
  String profile_ranking_position(Object pos) {
    return '#$pos Ranking';
  }

  @override
  String get profile_workouts_label => 'Treinos';

  @override
  String get profile_streak_label => 'Streak';

  @override
  String get profile_duels_label => 'Duelos';

  @override
  String get profile_wins => 'Vitórias';

  @override
  String get profile_losses => 'Derrotas';

  @override
  String get profile_winrate => 'Aproveit.';

  @override
  String get profile_achievements => 'CONQUISTAS';

  @override
  String get profile_activity => 'ATIVIDADE RECENTE';

  @override
  String get profile_athlete_bldr => 'Atleta BLDR';

  @override
  String get profile_athlete => 'Atleta';

  @override
  String profile_level(Object level) {
    return 'Nível $level';
  }

  @override
  String profile_xp_to_next(Object next, Object xp) {
    return 'Nível $next em $xp XP';
  }

  @override
  String get join_squad_title => 'Entrar em Operação';

  @override
  String get join_squad_subtitle => 'Cole o código de convite (Ex: K9X-2M1).';

  @override
  String get join_squad_code_label => 'CÓDIGO DE ACESSO';

  @override
  String get join_squad_btn => 'JUNTAR-SE AGORA';

  @override
  String get join_squad_not_found => 'Nenhum Squad encontrado com este código.';

  @override
  String get join_squad_already_member => 'Você já é membro deste Squad!';

  @override
  String join_squad_welcome(String name) {
    return 'Bem-vindo ao Squad $name! 👊';
  }

  @override
  String get squad_settings_saved => 'Configurações salvas! ✅';

  @override
  String get squad_settings_error => 'Erro ao salvar.';

  @override
  String get squad_now_private => 'Squad agora é PRIVADO 🔒';

  @override
  String get squad_now_public => 'Squad agora é PÚBLICO 🌍';

  @override
  String get squad_edit_title => 'Editar Operação';

  @override
  String get squad_name_label => 'Nome do Squad';

  @override
  String get squad_mission_label => 'Missão (Descrição)';

  @override
  String get squad_cancel => 'CANCELAR';

  @override
  String get squad_save => 'SALVAR';

  @override
  String get squad_daily_mission => 'Missão Diária';

  @override
  String get squad_daily_challenge => 'Desafio do Dia';

  @override
  String get squad_define => 'DEFINIR';

  @override
  String get squad_score_limits => 'Limites de Pontuação';

  @override
  String get squad_score_limits_desc =>
      'Limite máximo de XP que um usuário pode ganhar por dia para evitar fraudes.';

  @override
  String get paywall_title => 'Treine no seu limite, não no dos outros';

  @override
  String get paywall_subtitle =>
      'Desbloqueie o BLDR Club: treinos, desafios e comunidade num só lugar.';

  @override
  String paywall_trial_badge(String days) {
    return '$days DIAS GRÁTIS';
  }

  @override
  String paywall_save_percent(String percent) {
    return 'ECONOMIZE $percent%';
  }

  @override
  String get paywall_plan_weekly => 'Semanal';

  @override
  String get paywall_plan_weekly_badge => 'MAIS FLEXÍVEL';

  @override
  String get paywall_per_week => '/semana';

  @override
  String get paywall_best_value => 'MELHOR VALOR';

  @override
  String get paywall_plan_monthly => 'Mensal';

  @override
  String get paywall_plan_annual => 'Anual';

  @override
  String paywall_monthly_equiv(String price) {
    return 'equivale a $price/mês';
  }

  @override
  String get paywall_benefits_title => 'Incluso em todos os planos';

  @override
  String get paywall_subscribe_weekly_btn => 'Assinar plano semanal';

  @override
  String get paywall_subscribe_annual_btn => 'Assinar plano anual';

  @override
  String paywall_start_trial_btn(String days) {
    return 'Começar $days dias grátis';
  }

  @override
  String get paywall_subscribe_monthly_btn => 'Assinar plano mensal';

  @override
  String get paywall_processing => 'Processando…';

  @override
  String get paywall_redeem => 'Resgatar código';

  @override
  String get paywall_restore => 'Restaurar compras';

  @override
  String get paywall_load_error =>
      'Não foi possível carregar os planos agora. Tente novamente em instantes.';

  @override
  String get paywall_billing_title => 'Dados de cobrança';

  @override
  String get paywall_billing_name_label => 'Nome completo';

  @override
  String get paywall_billing_email_label => 'E-mail';

  @override
  String get checkout_screen_title => 'Checkout BLDR';

  @override
  String get checkout_choose_plan_title => 'Escolha seu Plano';

  @override
  String get checkout_choose_plan_subtitle =>
      'Selecione o plano que mais se adequa aos seus objetivos';

  @override
  String get checkout_billing_info_title => 'Informações de Cobrança';

  @override
  String get checkout_billing_info_subtitle =>
      'Preencha seus dados para continuar';

  @override
  String get checkout_name_label => 'Nome Completo';

  @override
  String get checkout_email_label => 'Email';

  @override
  String get checkout_continue_payment_btn => 'Continuar para Pagamento';

  @override
  String get checkout_payment_title => 'Finalizar Pagamento';

  @override
  String get checkout_payment_subtitle =>
      'Confirme os dados e finalize sua assinatura';

  @override
  String get checkout_order_summary => 'Resumo do Pedido';

  @override
  String get checkout_billing_annual => 'Cobrança anual';

  @override
  String get checkout_billing_monthly => 'Cobrança mensal';

  @override
  String get checkout_coupon_title => 'Cupom de Desconto (Opcional)';

  @override
  String get checkout_coupon_label => 'Código do cupom';

  @override
  String get checkout_coupon_apply_btn => 'Aplicar';

  @override
  String checkout_coupon_applied(String code) {
    return 'Cupom \"$code\" aplicado!';
  }

  @override
  String get checkout_apple_payment_title => 'Pagamento via App Store';

  @override
  String get checkout_apple_payment_subtitle =>
      'A cobrança será feita na sua conta Apple.';

  @override
  String get checkout_subscribe_btn => 'Assinar';

  @override
  String get checkout_redeem_btn => 'Resgatar código de oferta';

  @override
  String get checkout_privacy_policy => 'Política de Privacidade';

  @override
  String get checkout_terms_of_use => 'Termos de Uso (EULA)';

  @override
  String get checkout_success_title => 'Sucesso!';

  @override
  String get checkout_success_default_message =>
      'Sua assinatura foi ativada com sucesso!';

  @override
  String get checkout_success_active_message =>
      'Assinatura ativada com sucesso!';

  @override
  String get checkout_apple_success_message =>
      'Assinatura realizada com sucesso!';

  @override
  String checkout_success_plan(String name) {
    return 'Plano: $name';
  }

  @override
  String checkout_field_required(String field) {
    return 'Por favor, preencha o campo $field';
  }

  @override
  String get checkout_email_invalid => 'Por favor, insira um email válido';

  @override
  String get checkout_card_info_title => 'Informações do Cartão';

  @override
  String get checkout_card_data_label => 'Dados do Cartão';

  @override
  String get checkout_card_helper =>
      'Digite o número, validade e CVV do seu cartão';

  @override
  String get checkout_processing => 'Processando...';

  @override
  String get checkout_finalize_btn => 'Finalizar Pagamento';

  @override
  String get checkout_toggle_save_badge => 'ECONOMIZE';

  @override
  String get checkout_plan_popular_badge => 'POPULAR';

  @override
  String get checkout_trial_badge => '🎉 7 DIAS GRÁTIS INCLUÍDOS';

  @override
  String checkout_savings_amount(String amount) {
    return 'Economize $amount';
  }

  @override
  String get splash_tagline => 'CONSTRUA SUA MELHOR VERSÃO';

  @override
  String get splash_connection_error_title => 'Erro de Conexão';

  @override
  String get splash_init_error_msg =>
      'Falha ao inicializar o app. Tente novamente.';

  @override
  String get splash_retry_btn => 'Tentar novamente';

  @override
  String get splash_connection_failed => 'Falha na Conexão';

  @override
  String get splash_retry_shortly =>
      'A opção de tentar novamente aparecerá em breve';

  @override
  String app_init_error(String details) {
    return 'Erro ao iniciar o aplicativo. Detalhes: $details';
  }

  @override
  String get feedback_title => 'Feedback';

  @override
  String get feedback_report_bug => 'Reportar bug';

  @override
  String get feedback_send_suggestion => 'Enviar sugestão';

  @override
  String get feedback_chip_bug => 'Bug';

  @override
  String get feedback_chip_suggestion => 'Sugestão';

  @override
  String get feedback_chip_complaint => 'Reclamação';

  @override
  String get feedback_chip_other => 'Outro';

  @override
  String get feedback_bldr_greeting => 'Olá! Como posso te ajudar hoje?';

  @override
  String get feedback_bldr_select_type =>
      'Escolha o tipo de feedback para começar.';

  @override
  String get feedback_bldr_bug_step1 =>
      'Entendido! Descreva o bug com o máximo de detalhes possível. O que aconteceu?';

  @override
  String get feedback_bldr_bug_step2 =>
      'Quer incluir uma captura de tela? (opcional)';

  @override
  String get feedback_bldr_suggestion_step1 =>
      'Ótimo! Qual é a sua sugestão? Descreva o que você gostaria de ver no app.';

  @override
  String get feedback_bldr_suggestion_step2 =>
      'Quer incluir uma imagem para ilustrar? (opcional)';

  @override
  String get feedback_bldr_complaint_step1 =>
      'Lamentamos que você esteja tendo problemas. Descreva o que aconteceu.';

  @override
  String get feedback_bldr_complaint_step2 =>
      'Quer incluir uma captura de tela? (opcional)';

  @override
  String get feedback_bldr_other_step1 =>
      'Pode falar! O que você gostaria de compartilhar?';

  @override
  String get feedback_bldr_other_step2 => 'Quer incluir uma imagem? (opcional)';

  @override
  String get feedback_bldr_sending => 'Enviando seu feedback...';

  @override
  String get feedback_bldr_success => 'Mensagem enviada!';

  @override
  String feedback_bldr_protocol(String protocolo) {
    return 'Protocolo: #$protocolo';
  }

  @override
  String get feedback_bldr_thanks =>
      'Agradecemos seu feedback. Nossa equipe vai analisá-lo em breve.';

  @override
  String get feedback_hint_message => 'Digite sua mensagem...';

  @override
  String get feedback_add_screenshot => 'Adicionar imagem';

  @override
  String get feedback_remove_screenshot => 'Remover';

  @override
  String get feedback_send => 'Enviar';

  @override
  String get feedback_skip => 'Pular';

  @override
  String get feedback_error_retry => 'Tentar novamente';

  @override
  String feedback_chars_remaining(int count) {
    return '$count / 500';
  }

  @override
  String get paywall_club_logo_semantics => 'Logo do BLDR CLUB';

  @override
  String get paywall_elevate_performance => 'ELEVE SUA PERFORMANCE';

  @override
  String get paywall_performance_subtitle =>
      'Treino, nutrição e inteligência conectados para você evoluir de verdade.';

  @override
  String get paywall_choose_plan => 'Escolha seu plano';

  @override
  String get paywall_weekly_description => 'Acesso completo por uma semana';

  @override
  String get paywall_monthly_description => 'Acesso completo mês a mês';

  @override
  String get paywall_annual_description =>
      'A melhor forma de evoluir o ano todo';

  @override
  String get paywall_per_month => 'por mês';

  @override
  String get paywall_per_year => 'por ano';

  @override
  String get paywall_join_cta => 'Assinar BLDR CLUB';

  @override
  String paywall_selected_price_caption(String price) {
    return '$price · Cancele quando quiser';
  }

  @override
  String get paywall_load_error_title =>
      'Não foi possível carregar os planos agora.';

  @override
  String get paywall_load_error_body => 'Tente novamente em instantes.';

  @override
  String get paywall_feature => 'RECURSO';

  @override
  String get paywall_free => 'GRÁTIS';

  @override
  String get paywall_club => 'CLUB';

  @override
  String get paywall_comparison_semantics =>
      'Comparação entre o plano grátis e o BLDR CLUB';

  @override
  String get paywall_benefit_community => 'Comunidade BLDR';

  @override
  String get paywall_benefit_havok => 'HAVOK AI';

  @override
  String get paywall_benefit_photo_workout => 'Treino por foto';

  @override
  String get paywall_benefit_analytics => 'Analytics';

  @override
  String get paywall_benefit_library => 'Biblioteca';

  @override
  String get paywall_benefit_nutrition => 'Nutrição';

  @override
  String get paywall_limited => 'Limitada';

  @override
  String get paywall_complete => 'Completa';

  @override
  String get paywall_unavailable => '—';

  @override
  String get paywall_available => 'Disponível';

  @override
  String get paywall_basic => 'Básico';

  @override
  String get paywall_advanced => 'Avançado';

  @override
  String get paywall_terms => 'Termos de uso';

  @override
  String get paywall_privacy => 'Política de privacidade';

  @override
  String get bootstrap_init_failed_title => 'Não foi possível iniciar o BLDR.';

  @override
  String get bootstrap_init_failed_body =>
      'Verifique sua conexão e tente novamente.';

  @override
  String get paywall_sign_in_required => 'Entre na sua conta para continuar.';

  @override
  String get paywall_options_unavailable =>
      'As opções de assinatura ainda não estão disponíveis.';

  @override
  String get paywall_options_retry_later =>
      'As opções de assinatura ainda não estão disponíveis. Tente novamente mais tarde.';

  @override
  String get paywall_option_unavailable =>
      'Esta opção de assinatura não está disponível.';

  @override
  String get paywall_access_confirmation_failed =>
      'Não foi possível confirmar o acesso ao BLDR CLUB.';

  @override
  String get paywall_payment_pending =>
      'Seu pagamento está pendente de confirmação pela loja.';

  @override
  String get paywall_redeem_unavailable =>
      'O resgate de código estará disponível quando as opções de assinatura carregarem.';

  @override
  String get paywall_restore_unavailable =>
      'A restauração estará disponível quando as opções de assinatura carregarem.';

  @override
  String get paywall_restore_after_update =>
      'A restauração estará disponível após a atualização de assinaturas.';

  @override
  String get havok_entry_semantics => 'Abrir HAVOK';

  @override
  String dashboard_v2_level_xp(String current, String target) {
    return '$current / $target';
  }

  @override
  String get dashboard_v2_workout_today_label => 'TREINO DE HOJE';

  @override
  String get dashboard_v2_start_workout_cta => 'INICIAR TREINO';

  @override
  String dashboard_v2_exercises_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '$count exercício',
    );
    return '$_temp0';
  }

  @override
  String dashboard_v2_workout_duration(int minutes) {
    return '~$minutes min';
  }

  @override
  String dashboard_v2_calories_of_target(String target) {
    return 'de $target kcal';
  }

  @override
  String get whoop_card_today_caps => 'HOJE';

  @override
  String get wearable_connect_label => 'SUAS INTEGRAÇÕES';

  @override
  String get wearable_connect_title_first => 'Conecte seu wearable';

  @override
  String get wearable_connect_title_other => 'Conecte outro dispositivo';

  @override
  String get wearable_connect_body =>
      'Acompanhe sono, recuperação e atividade com os dados dos seus wearables.';

  @override
  String get wearable_connect_cta => 'CONECTAR DISPOSITIVO';

  @override
  String get whoop_unavailable_title => 'Dados indisponíveis';

  @override
  String get whoop_unavailable_body => 'Ainda não recebemos os dados de hoje.';

  @override
  String get whoop_unavailable_cta => 'VERIFICAR CONEXÃO';

  @override
  String get garmin_body_battery => 'BODY BATTERY';

  @override
  String get garmin_resting_hr => 'FC REPOUSO';

  @override
  String get garmin_sleep => 'SONO';

  @override
  String get garmin_footer => 'Dados da Garmin · atualizados hoje';

  @override
  String get havok_insight_label => 'HAVOK · INSIGHT';

  @override
  String get havok_insight_chat_cta => 'CONVERSAR COM HAVOK';

  @override
  String get havok_insight_dismiss_semantics => 'Dispensar insight';

  @override
  String wearable_stack_position(int index, int total) {
    return 'Cartão $index de $total';
  }

  @override
  String get dashboard_rest_title => 'Dia de descanso';

  @override
  String get dashboard_rest_subtitle =>
      'Hoje é dia de recuperar e voltar mais forte.';

  @override
  String get dashboard_rest_meta => 'Recuperação faz parte da evolução';

  @override
  String get dashboard_rest_cta => 'VER MEU PLANO';

  @override
  String get dashboard_noplan_title => 'Sem treino planejado';

  @override
  String get dashboard_noplan_subtitle => 'Organize sua semana para começar.';

  @override
  String get dashboard_noplan_meta => 'Seu próximo treino começa aqui';

  @override
  String get dashboard_noplan_cta => 'CRIAR MEU PLANO';

  @override
  String get dashboard_v2_in_progress_label => 'TREINO EM ANDAMENTO';

  @override
  String get dashboard_v2_done_label => 'TREINO CONCLUÍDO';

  @override
  String get dashboard_v2_resume_cta => 'RETOMAR TREINO';

  @override
  String dashboard_v2_exercises_progress(int done, int total) {
    return '$done de $total exercícios';
  }

  @override
  String get dashboard_v2_done_duration => 'DURAÇÃO';

  @override
  String get dashboard_v2_done_sets => 'SÉRIES';

  @override
  String get dashboard_v2_done_volume => 'VOLUME';

  @override
  String get dashboard_v2_done_via_whoop => 'Concluído via WHOOP';

  @override
  String get cw_eyebrow => 'CRIAR TREINO';

  @override
  String get cw_title => 'Monte seu treino';

  @override
  String get cw_subtitle =>
      'Comece pelo básico. Você ajusta os detalhes depois.';

  @override
  String get cw_name_label => 'NOME DO TREINO';

  @override
  String get cw_name_hint => 'Nome do treino';

  @override
  String get cw_type_label => 'TIPO DE TREINO';

  @override
  String get cw_type_strength => 'Musculação';

  @override
  String get cw_type_hiit => 'HIIT';

  @override
  String get cw_type_cardio => 'Indoor Cardio';

  @override
  String get cw_type_yoga => 'Yoga';

  @override
  String get cw_type_pilates => 'Pilates';

  @override
  String get cw_type_hyrox => 'Hyrox';

  @override
  String get cw_soon => 'Em breve';

  @override
  String get cw_add_exercises => 'ADICIONAR EXERCÍCIOS';

  @override
  String get cw_setup_hint =>
      'Você configura séries, repetições e descanso após selecionar os exercícios.';

  @override
  String get cw_build_title => 'Montar treino';

  @override
  String cw_build_eyebrow(String name) {
    return '$name · MUSCULAÇÃO';
  }

  @override
  String cw_selected_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selecionados',
      one: '$count selecionado',
    );
    return '$_temp0';
  }

  @override
  String get cw_create => 'CRIAR';

  @override
  String get cw_hud_exercises => 'EXERCÍCIOS';

  @override
  String get cw_hud_sets => 'SÉRIES';

  @override
  String get cw_hud_minutes => 'MINUTOS';

  @override
  String get cw_hud_avg_rest => 'DESC. MÉDIO';

  @override
  String get cw_hud_helper => 'Atualiza conforme exercícios e preferências';

  @override
  String get cw_selected_header => 'SELECIONADOS';

  @override
  String get cw_selected_hint => 'toque nos valores para editar';

  @override
  String get cw_value_sets => 'SÉRIES';

  @override
  String get cw_value_reps => 'REPS';

  @override
  String get cw_value_rest => 'DESC.';

  @override
  String get cw_personalize => 'PERSONALIZAR SÉRIES';

  @override
  String get cw_advanced_hint => 'Ajuste carga e repetições individualmente';

  @override
  String get cw_add_set => 'ADICIONAR SÉRIE';

  @override
  String get cw_add_exercise => 'ADICIONAR EXERCÍCIO';

  @override
  String get cw_add_exercise_hint =>
      'Busque e selecione exercícios na biblioteca';

  @override
  String get cw_sheet_title => 'Adicionar exercícios';

  @override
  String get cw_search_hint => 'Buscar exercício';

  @override
  String get cw_all_exercises => 'TODOS OS EXERCÍCIOS';

  @override
  String cw_exercise_count(int count) {
    return '$count exercícios';
  }

  @override
  String cw_add_n(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ADICIONAR $count EXERCÍCIOS',
      one: 'ADICIONAR $count EXERCÍCIO',
    );
    return '$_temp0';
  }

  @override
  String get cw_filter_all => 'Todos';

  @override
  String get cw_filter_back => 'Costas';

  @override
  String get cw_filter_biceps => 'Bíceps';

  @override
  String get cw_filter_chest => 'Peito';

  @override
  String get cw_filter_shoulders => 'Ombros';

  @override
  String get cw_filter_legs => 'Pernas';

  @override
  String get cw_filter_triceps => 'Tríceps';

  @override
  String get cw_filter_core => 'Core';

  @override
  String get cw_filter_glutes => 'Glúteos';

  @override
  String get cw_set_edit => 'Editar série';

  @override
  String get cw_set_remove => 'Remover série';

  @override
  String get cw_edit_sets_title => 'Séries';

  @override
  String get cw_edit_reps_title => 'Repetições';

  @override
  String get cw_edit_rest_title => 'Descanso';

  @override
  String get cw_confirm => 'Confirmar';

  @override
  String get cw_overwrite_title => 'Substituir séries personalizadas?';

  @override
  String get cw_overwrite_body =>
      'As séries deste exercício têm valores diferentes. O novo valor será aplicado a todas.';

  @override
  String get cw_overwrite_confirm => 'Substituir';

  @override
  String get cw_cancel => 'Cancelar';

  @override
  String get hub_tab_workout => 'Treino';

  @override
  String get hub_tab_sports => 'Esportes';

  @override
  String get hub_search => 'Buscar';

  @override
  String get hub_today_label => 'Treino de Hoje';

  @override
  String get hub_today_hint => 'Toque para alterar o treino';

  @override
  String get hub_start => 'Iniciar treino';

  @override
  String get hub_done => 'Concluído';

  @override
  String get hub_done_sub => 'Treino concluído';

  @override
  String hub_meta(int count, int minutes) {
    return '$count exercícios • ~$minutes min';
  }

  @override
  String get hub_week_title => 'MINHA SEMANA';

  @override
  String get hub_week_see => 'Ver semana';

  @override
  String get hub_week_workouts => 'Treinos';

  @override
  String get hub_week_extras => 'Extras';

  @override
  String get hub_week_xp => 'XP';

  @override
  String get hub_my_workouts => 'MEUS TREINOS';

  @override
  String get hub_create => 'Criar treino';

  @override
  String get hub_from_photo => 'A partir de foto';

  @override
  String hub_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos',
      one: '$count treino',
      zero: '0 treinos',
    );
    return '$_temp0';
  }

  @override
  String hub_card_stats(int count, int minutes) {
    return '$count exercícios · ~$minutes min';
  }

  @override
  String get hub_empty_title => 'Nenhum treino criado ainda';

  @override
  String get hub_empty_sub => 'Crie seu primeiro treino personalizado';

  @override
  String get hub_explore => 'EXPLORAR';

  @override
  String get hub_explore_club => 'BLDR CLUB';

  @override
  String get hub_explore_club_sub => 'Funcionalidades exclusivas';

  @override
  String get hub_explore_library => 'BIBLIOTECA BLDR';

  @override
  String get hub_explore_library_sub => 'Treinos montados pela equipe BLDR';

  @override
  String get hub_explore_programs => 'Programas';

  @override
  String get hub_explore_programs_sub => 'Programas estruturados';

  @override
  String get hub_library_button => 'Biblioteca de treinos';

  @override
  String get hub_library_tip => 'Explore e crie seus treinos aqui.';

  @override
  String get hub_menu_library_title => 'BIBLIOTECA BLDR';

  @override
  String get hub_menu_library_sub =>
      'Biblioteca de treinos criados para você. Selecione, adicione,';

  @override
  String get hub_menu_library_highlight => 'construa';

  @override
  String get hub_menu_programs_title => 'PROGRAMAS DE TREINO';

  @override
  String get hub_menu_programs_sub =>
      'Sequências estruturadas de exercícios com focos específicos.';

  @override
  String get hub_menu_create_title => 'CRIAR TREINO';

  @override
  String get hub_menu_create_sub =>
      'Monte seu próprio treino. Você escolhe como.';

  @override
  String get hub_menu_photo_title => 'IMPORTAR POR FOTO';

  @override
  String get hub_menu_photo_sub => 'Transforme sua ficha em um treino do BLDR.';

  @override
  String hub_card_exercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '$count exercício',
      zero: '0 exercícios',
    );
    return '$_temp0';
  }

  @override
  String hub_card_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get hub_card_options => 'Opções do treino';

  @override
  String get hub_card_edit => 'Editar';

  @override
  String get hub_empty_cta => 'CRIAR TREINO';

  @override
  String get ed_eyebrow => 'EDITAR TREINO';

  @override
  String get ed_save => 'SALVAR';

  @override
  String get ed_name_label => 'NOME DO TREINO';

  @override
  String get ed_category_label => 'CATEGORIA';

  @override
  String get ed_section => 'EXERCÍCIOS';

  @override
  String get ed_default => 'PADRÃO DO EXERCÍCIO';

  @override
  String get ed_sets_header => 'SÉRIES · PERSONALIZAÇÃO OPCIONAL';

  @override
  String ed_chip_sets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '$count série',
      zero: '0 séries',
    );
    return '$_temp0';
  }

  @override
  String ed_chip_reps(String reps) {
    return '$reps reps';
  }

  @override
  String ed_default_rest(String rest) {
    return '$rest descanso';
  }

  @override
  String get ed_remove_exercise => 'Remover exercício';

  @override
  String get ed_edit_name => 'Editar nome';

  @override
  String get ed_options => 'Opções do exercício';

  @override
  String get ed_cat_strength => 'Força';

  @override
  String get ed_cat_hiit => 'HIIT';

  @override
  String get ed_cat_cardio => 'Cardio';

  @override
  String get ed_cat_mobility => 'Mobilidade';

  @override
  String get ed_cat_mixed => 'Misto';

  @override
  String get aw_hr => 'FC';

  @override
  String get aw_bpm => 'BPM';

  @override
  String get aw_kcal => 'KCAL';

  @override
  String aw_set_of(int total) {
    return 'de $total';
  }

  @override
  String get aw_workout => 'TREINO';

  @override
  String get aw_current => 'EXERCÍCIO ATUAL';

  @override
  String aw_set_badge(int current, int total) {
    return 'SÉRIE $current/$total';
  }

  @override
  String get aw_execution => 'EXECUÇÃO';

  @override
  String aw_target(int reps) {
    return 'ALVO  $reps reps';
  }

  @override
  String get aw_next_set => 'SUA PRÓXIMA SÉRIE';

  @override
  String get aw_load => 'CARGA';

  @override
  String get aw_reps => 'REPS';

  @override
  String get aw_rest => 'DESCANSO';

  @override
  String get aw_add15 => '+15 s';

  @override
  String get aw_confirm => 'CONCLUIR SÉRIE';

  @override
  String get aw_next => 'PRÓXIMO';

  @override
  String get aw_last => 'Fim do treino';

  @override
  String get aw_pause => 'Pausar treino';

  @override
  String get aw_sheet_load => 'AJUSTAR CARGA';

  @override
  String get aw_sheet_reps => 'AJUSTAR REPETIÇÕES';

  @override
  String get sm_done_badge => 'CONCLUÍDO';

  @override
  String get sm_message => 'Boa sessão. Aqui está o que você construiu hoje.';

  @override
  String get sm_session => 'RESUMO DA SESSÃO';

  @override
  String get sm_duration => 'DURAÇÃO';

  @override
  String get sm_volume => 'VOLUME';

  @override
  String get sm_kg => 'KG';

  @override
  String get sm_sets => 'SÉRIES';

  @override
  String get sm_exercises => 'EXERCÍCIOS';

  @override
  String get sm_highlights => 'DESTAQUES';

  @override
  String get sm_new_pr => 'NOVO PR';

  @override
  String sm_pr_value(String exercise, String kg) {
    return '$exercise · $kg kg';
  }

  @override
  String sm_pr_delta(String kg) {
    return '+$kg kg vs. melhor anterior';
  }

  @override
  String get sm_xp => 'XP GANHO';

  @override
  String get sm_xp_hint => 'nesta sessão';

  @override
  String get sm_muscles => 'MÚSCULOS TRABALHADOS';

  @override
  String get sm_emphasis_back => 'Ênfase posterior';

  @override
  String get sm_emphasis_front => 'Ênfase anterior';

  @override
  String sm_phrase_two(String a, String b) {
    return '$a e $b concentraram a maior parte do estímulo desta sessão.';
  }

  @override
  String sm_phrase_one(String a) {
    return '$a concentrou a maior parte do estímulo desta sessão.';
  }

  @override
  String get sm_level_high => 'ALTO';

  @override
  String get sm_level_moderate => 'MODERADO';

  @override
  String get sm_share => 'COMPARTILHAR TREINO';

  @override
  String get sm_finish => 'CONCLUIR';

  @override
  String get sh_title => 'COMPARTILHAR';

  @override
  String get sh_subtitle => 'Escolha como seu treino vai para o Story';

  @override
  String get sh_tab_overlay => 'OVERLAY';

  @override
  String get sh_tab_card => 'CARD';

  @override
  String get sh_preview_overlay => 'PREVIEW DO OVERLAY';

  @override
  String get sh_preview_card => 'PREVIEW DO CARD';

  @override
  String get sh_transparent => 'FUNDO TRANSPARENTE';

  @override
  String get sh_transparent_note =>
      'O conteúdo acima é exportado com fundo transparente.';

  @override
  String get sh_card_hint => 'Exportado em 1080 × 1920';

  @override
  String get sh_overlay_title => 'Overlay essencial';

  @override
  String get sh_overlay_body =>
      'Nome, Muscle Map e métricas. Sem card, PR ou informações redundantes.';

  @override
  String get sh_card_title => 'Card editorial BLDR';

  @override
  String get sh_card_body =>
      'Muscle Map em destaque, métricas integradas e menos linguagem de interface.';

  @override
  String get sh_share => 'COMPARTILHAR';

  @override
  String get sh_sharing => 'GERANDO IMAGEM…';

  @override
  String get sh_note => 'Formato otimizado para Instagram Stories';

  @override
  String get sh_publish => 'Publicar na comunidade';

  @override
  String get sh_completed => 'WORKOUT COMPLETED';

  @override
  String get sh_duration => 'DURAÇÃO';

  @override
  String get sh_volume => 'VOLUME';

  @override
  String get sh_sets => 'SÉRIES';

  @override
  String get sh_share_text => 'Treino concluído no BLDR';

  @override
  String get sh_share_error =>
      'A imagem foi gerada, mas não foi possível abrir o compartilhamento.';

  @override
  String get sh_export_error =>
      'Não foi possível gerar a imagem. Tente novamente.';

  @override
  String get wk_extra_done_title => 'Atividade concluída';

  @override
  String wk_workout_done(String name) {
    return '$name — concluído.';
  }

  @override
  String wk_extra_done(String name) {
    return '$name — concluída.';
  }

  @override
  String get wk_extra_also => 'Atividade extra também registrada.';

  @override
  String get wk_workout_fallback => 'Treino';

  @override
  String ed_set_title(int n) {
    return 'SÉRIE $n';
  }

  @override
  String sm_more_prs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n PRs',
      one: '+1 PR',
    );
    return '$_temp0';
  }

  @override
  String get sm_less_prs => 'Mostrar menos';

  @override
  String get wd_eyebrow => 'DETALHES DO TREINO';

  @override
  String get wd_duration => 'DURAÇÃO';

  @override
  String get wd_exercises => 'EXERCÍCIOS';

  @override
  String get wd_volume => 'VOLUME';

  @override
  String get wd_last_time => 'ÚLTIMA VEZ';

  @override
  String get wd_muscle_map => 'MUSCLE MAP';

  @override
  String wd_minutes(int n) {
    return '$n min';
  }

  @override
  String wd_ex_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n exercícios',
      one: '1 exercício',
      zero: '0 exercícios',
    );
    return '$_temp0';
  }

  @override
  String wd_sets_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n séries',
      one: '1 série',
      zero: '0 séries',
    );
    return '$_temp0';
  }

  @override
  String wd_reps(String range) {
    return '$range reps';
  }

  @override
  String get wd_start => 'INICIAR TREINO';

  @override
  String get wd_preview_note => 'Visualização prévia · edição pelo menu';

  @override
  String get wd_edit => 'Editar treino';

  @override
  String get wd_duplicate => 'Duplicar treino';

  @override
  String get wd_delete => 'Excluir treino';

  @override
  String get wd_delete_title => 'Excluir treino?';

  @override
  String wd_delete_body(String name) {
    return 'O treino $name será removido dos seus treinos. Essa ação não pode ser desfeita.';
  }

  @override
  String get wd_error => 'Não foi possível carregar o treino.';

  @override
  String get wd_retry => 'Tentar novamente';

  @override
  String get wd_empty => 'Este treino ainda não tem exercícios.';

  @override
  String get wd_options => 'Opções do treino';

  @override
  String get ex_title => 'EXERCÍCIO';

  @override
  String get ex_equipment => 'EQUIPAMENTO';

  @override
  String get ex_sets => 'SÉRIES';

  @override
  String get ex_how => 'COMO EXECUTAR';

  @override
  String get ex_tip => 'DICA DE EXECUÇÃO';

  @override
  String get ex_back => 'VOLTAR AO TREINO';

  @override
  String wd_copy_name(String name) {
    return '$name (cópia)';
  }

  @override
  String get wd_duplicated => 'Treino duplicado';

  @override
  String get wd_duplicate_error => 'Não foi possível duplicar o treino.';

  @override
  String get ms_title => 'MINHA SEMANA';

  @override
  String get ms_subtitle => 'TOQUE OU ARRASTE PARA AJUSTAR';

  @override
  String ms_workouts_planned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n treinos programados',
      one: '1 treino programado',
      zero: '0 treinos programados',
    );
    return '$_temp0';
  }

  @override
  String ms_rest_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias de descanso',
      one: '1 dia de descanso',
      zero: '0 dias de descanso',
    );
    return '$_temp0';
  }

  @override
  String get ms_instruction => 'ARRASTE OU TOQUE EM UM TREINO PARA REORGANIZAR';

  @override
  String get ms_read_only => 'SEMANA PASSADA · SOMENTE LEITURA';

  @override
  String get ms_club_hint => 'AJUSTES SÓ DESTA SEMANA SÃO DO BLDR CLUB';

  @override
  String get ms_state_today => 'HOJE';

  @override
  String get ms_state_planned => 'PLANEJADO';

  @override
  String get ms_state_free => 'LIVRE';

  @override
  String get ms_state_done => 'CONCLUÍDO';

  @override
  String get ms_state_missed => 'NÃO FEITO';

  @override
  String get ms_state_in_progress => 'EM ANDAMENTO';

  @override
  String get ms_rest => 'DESCANSO';

  @override
  String get ms_free_day => 'Dia livre';

  @override
  String get ms_add_workout => 'Adicionar treino';

  @override
  String get ms_management => 'GERENCIAMENTO';

  @override
  String get ms_edit_plan => 'EDITAR PLANO';

  @override
  String get ms_register_extra => 'REGISTRAR EXTRA';

  @override
  String get ms_footer => 'Toque para gerenciar · segure a alça para arrastar';

  @override
  String get ms_workout_fallback => 'Treino';

  @override
  String get ms_actions_title => 'Ações do dia';

  @override
  String get ms_swap => 'Trocar treino';

  @override
  String get ms_swap_sub => 'Escolher outro treino do plano';

  @override
  String get ms_move => 'Mover para outro dia';

  @override
  String get ms_move_sub => 'Reprogramar este treino';

  @override
  String get ms_rest_action => 'Transformar em descanso';

  @override
  String get ms_rest_action_sub => 'Retirar deste dia sem excluir o treino';

  @override
  String get ms_start => 'Iniciar treino';

  @override
  String get ms_start_sub => 'Começar este treino agora';

  @override
  String get ms_swap_hint => 'escolha um treino do plano';

  @override
  String get ms_confirm_swap => 'CONFIRMAR TROCA';

  @override
  String get ms_add_title => 'Adicionar treino';

  @override
  String get ms_confirm_add => 'ADICIONAR TREINO';

  @override
  String get ms_move_title => 'Mover treino';

  @override
  String get ms_move_hint => 'selecione o dia de destino';

  @override
  String ms_dest_busy(String name) {
    return '$name · ocupado';
  }

  @override
  String get ms_dest_free => 'Descanso · livre';

  @override
  String get ms_dest_note => 'Dia ocupado: os treinos trocarão de posição.';

  @override
  String get ms_scope_title => 'APLICAR EM';

  @override
  String get ms_scope_week => 'Só nesta semana';

  @override
  String get ms_scope_all => 'Todas as semanas';

  @override
  String get ms_no_templates =>
      'Você ainda não tem treinos. Crie um em Treinos.';

  @override
  String get ms_club_section => 'BLDR CLUB';

  @override
  String get ms_saved_title => 'Semana atualizada';

  @override
  String ms_saved_moved(String name, String day) {
    return '$name movido para $day';
  }

  @override
  String ms_saved_swapped(String a, String b) {
    return '$a e $b trocaram de dia';
  }

  @override
  String ms_saved_rest(String day) {
    return '$day virou descanso';
  }

  @override
  String ms_saved_set(String name, String day) {
    return '$name em $day';
  }

  @override
  String get ms_undo => 'DESFAZER';

  @override
  String get ms_save_error =>
      'Não foi possível salvar. Sua semana voltou ao estado anterior.';

  @override
  String get ms_undo_error => 'Não foi possível desfazer.';

  @override
  String get ms_soon => 'Em breve';

  @override
  String get ms_split_label => 'DIVISÃO DE TREINOS';

  @override
  String get ms_days_label => 'DIAS DA SEMANA';

  @override
  String ms_days_summary(int t, int r) {
    return '$t treinos · $r descansos';
  }

  @override
  String get ms_prev_week => 'Semana anterior';

  @override
  String get ms_next_week => 'Próxima semana';

  @override
  String get ms_weekdays_short => 'SEG,TER,QUA,QUI,SEX,SÁB,DOM';

  @override
  String get ms_weekdays_long =>
      'segunda-feira,terça-feira,quarta-feira,quinta-feira,sexta-feira,sábado,domingo';

  @override
  String get ms_weekdays_letter => 'S,T,Q,Q,S,S,D';

  @override
  String get ms_months =>
      'JANEIRO,FEVEREIRO,MARÇO,ABRIL,MAIO,JUNHO,JULHO,AGOSTO,SETEMBRO,OUTUBRO,NOVEMBRO,DEZEMBRO';

  @override
  String get ms_months_short =>
      'JAN,FEV,MAR,ABR,MAI,JUN,JUL,AGO,SET,OUT,NOV,DEZ';

  @override
  String get comm_shortcut_search => 'Buscar na comunidade';

  @override
  String get comm_shortcut_private => 'Posts privados';

  @override
  String get comm_shortcut_challenges => 'Desafios';

  @override
  String get comm_shortcut_ranking => 'Ranking';

  @override
  String get comm_shortcut_notifications => 'Notificações';

  @override
  String get comm_create_post => 'Criar publicação';

  @override
  String get comm_tab_explore => 'Explorar';

  @override
  String get comm_tab_following => 'Seguindo';

  @override
  String get comm_tab_squads => 'Squads';

  @override
  String get comm_new_posts => 'Novas publicações';

  @override
  String get comm_follow => 'SEGUIR';

  @override
  String get comm_following_btn => 'SEGUINDO';

  @override
  String get comm_time_now => 'agora';

  @override
  String comm_time_min(int n) {
    return '$n min';
  }

  @override
  String comm_time_hour(int n) {
    return '$n h';
  }

  @override
  String comm_time_day(int n) {
    return '$n d';
  }

  @override
  String get comm_type_workout => 'TREINO CONCLUÍDO';

  @override
  String get comm_type_pr => 'NOVO PR';

  @override
  String get comm_type_streak => 'SEQUÊNCIA';

  @override
  String get comm_type_activity => 'ATIVIDADE';

  @override
  String get comm_type_imported => 'ATIVIDADE IMPORTADA';

  @override
  String comm_metric_volume(String value) {
    return '$value kg volume';
  }

  @override
  String comm_metric_sets(int n) {
    return '$n séries';
  }

  @override
  String comm_metric_prs(int n) {
    return '$n PRs';
  }

  @override
  String get comm_view_workout => 'Ver treino';

  @override
  String get comm_label_distance => 'DISTÂNCIA';

  @override
  String get comm_label_duration => 'DURAÇÃO';

  @override
  String get comm_label_hr => 'FC MÉDIA';

  @override
  String get comm_label_strain => 'STRAIN';

  @override
  String get comm_label_load => 'CARGA';

  @override
  String get comm_label_reps => 'REPS';

  @override
  String get comm_label_e1rm => '1RM ESTIMADO';

  @override
  String comm_streak_title(int n) {
    return '$n dias seguidos';
  }

  @override
  String get comm_activity_default => 'Atividade';

  @override
  String get comm_empty_title => 'Nenhuma publicação ainda';

  @override
  String get comm_empty_body => 'Seja o primeiro a compartilhar!';

  @override
  String get comm_error_title => 'Erro ao carregar o feed';

  @override
  String get comm_retry => 'TENTAR NOVAMENTE';

  @override
  String get comm_following_empty_title => 'Siga atletas';

  @override
  String get comm_following_empty_body =>
      'Veja aqui as publicações de quem você segue.';

  @override
  String get comm_following_empty_cta => 'BUSCAR ATLETAS';

  @override
  String get comm_my_squad => 'MEU SQUAD';

  @override
  String get comm_my_squads => 'MEUS SQUADS';

  @override
  String comm_squad_meta(String mode, int members) {
    return 'Modo $mode · $members membros';
  }

  @override
  String comm_squad_week(int week) {
    return 'Semana $week';
  }

  @override
  String get comm_mode_alpha => 'Alfa';

  @override
  String get comm_mode_survivor => 'Survivor';

  @override
  String get comm_mode_roadrunner => 'Roadrunner';

  @override
  String get comm_mode_hustle => 'Hustle';

  @override
  String get comm_squad_trained_today => 'TREINARAM HOJE';

  @override
  String get comm_squad_ranking => 'RANKING';

  @override
  String get comm_activity_section => 'ATIVIDADE RECENTE';

  @override
  String get comm_activity_checkin => 'Fez check-in no squad.';

  @override
  String get comm_squad_create_join => '+  CRIAR OU ENTRAR EM UM SQUAD';

  @override
  String get comm_squad_sheet_title => 'CRIAR OU ENTRAR';

  @override
  String get comm_squad_code => 'Tenho um código de convite';

  @override
  String get comm_squad_code_sub => 'Entre em um Squad privado.';

  @override
  String get comm_squad_new => 'Criar novo Squad';

  @override
  String get comm_squad_new_sub => 'Defina as regras e convide seus amigos.';

  @override
  String get comm_squad_empty_title => 'Você não está em nenhum squad';

  @override
  String get comm_squad_empty_body =>
      'Crie ou entre em um squad para competir com amigos.';

  @override
  String get comm_actions_title => 'Ações da publicação';

  @override
  String get comm_action_delete => 'Excluir publicação';

  @override
  String get comm_action_delete_sub =>
      'Remove a publicação, os comentários e as reações';

  @override
  String get comm_action_block => 'Bloquear perfil';

  @override
  String get comm_action_block_sub =>
      'Vocês deixam de ver as publicações um do outro';

  @override
  String get comm_action_report => 'Denunciar';

  @override
  String get comm_action_report_sub =>
      'Conteúdo impróprio ou que viola as regras';

  @override
  String get comm_delete_title => 'Excluir publicação?';

  @override
  String get comm_delete_msg =>
      'A publicação, seus comentários e suas reações serão removidos.';

  @override
  String get comm_delete_confirm => 'Excluir';

  @override
  String get comm_cancel => 'Cancelar';

  @override
  String comm_block_title(String name) {
    return 'Bloquear $name?';
  }

  @override
  String get comm_block_msg =>
      'Vocês deixarão de ver as publicações um do outro na comunidade.';

  @override
  String get comm_block_confirm => 'Bloquear';

  @override
  String get comm_report_title => 'Denunciar publicação';

  @override
  String get comm_report_spam => 'Spam';

  @override
  String get comm_report_spam_sub => 'Conteúdo repetitivo ou propaganda';

  @override
  String get comm_report_harassment => 'Assédio';

  @override
  String get comm_report_harassment_sub => 'Ofensas ou ataques a alguém';

  @override
  String get comm_report_inappropriate => 'Conteúdo impróprio';

  @override
  String get comm_report_inappropriate_sub =>
      'Nudez, violência ou conteúdo sensível';

  @override
  String get comm_report_false => 'Informação falsa';

  @override
  String get comm_report_false_sub => 'Dados ou resultados enganosos';

  @override
  String get comm_report_other => 'Outro motivo';

  @override
  String get comm_report_other_sub => 'Algo que não está na lista';

  @override
  String get comm_deleted => 'Publicação excluída.';

  @override
  String get comm_blocked => 'Perfil bloqueado.';

  @override
  String get comm_reported => 'Denúncia enviada para análise.';

  @override
  String get comm_react_title => 'Reagir';

  @override
  String get comm_react_label => 'Reagir à publicação';

  @override
  String get comm_comments_label => 'Comentários';

  @override
  String get comm_share_label => 'Compartilhar';

  @override
  String get comm_more_label => 'Mais ações';

  @override
  String comm_share_text(String name, String detail) {
    return '$name no BLDR: $detail';
  }

  @override
  String comm_share_text_simple(String name) {
    return 'Confira a publicação de $name no BLDR.';
  }

  @override
  String get comm_view_activity => 'Ver atividade';

  @override
  String get comm_view_evolution => 'Ver evolução';

  @override
  String get comm_action_edit => 'Editar publicação';

  @override
  String get comm_action_edit_sub => 'Altere o texto desta publicação';

  @override
  String get comm_edit_hint => 'Escreva sua legenda';

  @override
  String get comm_edit_save => 'SALVAR';

  @override
  String get comm_edited => 'Publicação atualizada.';

  @override
  String comm_workout_by(String handle) {
    return 'Treino de $handle';
  }

  @override
  String get comm_label_volume => 'VOLUME';

  @override
  String get comm_label_sets => 'SÉRIES';

  @override
  String get comm_section_exercises => 'EXERCÍCIOS';

  @override
  String get comm_exercises_empty => 'Nenhum exercício encontrado.';

  @override
  String get comm_copy_note =>
      'Uma cópia editável será adicionada à seção Meus Treinos.';

  @override
  String get comm_copy_cta => 'ADICIONAR AOS MEUS TREINOS';

  @override
  String get comm_copying => 'ADICIONANDO…';

  @override
  String get comm_copy_done => 'Treino adicionado aos Meus Treinos.';

  @override
  String get comm_copy_limit =>
      'Você atingiu o limite de 3 cópias este mês. Faça upgrade para o Club.';

  @override
  String comm_set_line(int n) {
    return 'Série $n';
  }

  @override
  String comm_imported_by(String handle) {
    return 'Importada por $handle';
  }

  @override
  String get comm_label_pace => 'RITMO MÉDIO';

  @override
  String get comm_label_calories => 'CALORIAS';

  @override
  String get comm_label_hr_max => 'FC MÁXIMA';

  @override
  String get comm_section_details => 'DETALHES';

  @override
  String get comm_detail_source => 'Fonte';

  @override
  String get comm_detail_start => 'Início';

  @override
  String get comm_activity_note =>
      'Dados compartilhados pelo usuário a partir da atividade importada.';

  @override
  String comm_pr_by(String handle) {
    return 'Novo PR de $handle';
  }

  @override
  String comm_pr_delta(String value) {
    return '$value kg vs. PR anterior';
  }

  @override
  String get comm_label_prev_pr => 'PR ANTERIOR';

  @override
  String get comm_label_evolution => 'EVOLUÇÃO';

  @override
  String get comm_section_recent => 'EVOLUÇÃO RECENTE';

  @override
  String get comm_today => 'Hoje';

  @override
  String get comm_pr_note =>
      'PR registrado no histórico de performance do atleta.';

  @override
  String get comm_pr_private => 'O histórico deste atleta não está disponível.';

  @override
  String get comm_compose_prompt => 'O que você quer compartilhar?';

  @override
  String get comm_compose_workout => 'Treino';

  @override
  String get comm_compose_wearable => 'Wearable';

  @override
  String get comm_compose_photo => 'Foto';

  @override
  String get comm_visibility => 'Visibilidade';

  @override
  String get comm_vis_public => 'Comunidade';

  @override
  String get comm_vis_public_sub => 'Qualquer pessoa pode ver';

  @override
  String get comm_vis_squad => 'Um squad';

  @override
  String get comm_vis_squad_sub => 'Escolha um squad do qual você participa';

  @override
  String get comm_vis_private => 'Só eu';

  @override
  String get comm_vis_private_sub => 'Visível apenas para você';

  @override
  String get comm_vis_no_squad => 'Você não participa de nenhum squad.';

  @override
  String get comm_pick_squad => 'Escolher squad';

  @override
  String get comm_publish => 'PUBLICAR';

  @override
  String get comm_change => 'ALTERAR';

  @override
  String get comm_workout_selected => 'TREINO SELECIONADO';

  @override
  String comm_wearable_selected(String source) {
    return '$source · SELECIONADO';
  }

  @override
  String get comm_workout_fallback => 'Treino concluído';

  @override
  String get comm_include_prs => 'Incluir PRs na publicação';

  @override
  String get comm_add_photo => 'Adicionar foto';

  @override
  String get comm_optional => 'Opcional';

  @override
  String get comm_photo_attached => 'FOTO ANEXADA';

  @override
  String get comm_photo_one => '1 foto';

  @override
  String get comm_photo_swap => 'TROCAR';

  @override
  String get comm_photo_remove => 'REMOVER';

  @override
  String get comm_photo_gallery => 'Galeria';

  @override
  String get comm_photo_camera => 'Tirar foto';

  @override
  String get comm_pick_workout => 'Selecionar treino';

  @override
  String get comm_pick_workout_empty => 'Nenhum treino recente.';

  @override
  String get comm_pick_wearable => 'Escolher origem';

  @override
  String get comm_wearable_recent => 'Ver 10 registros recentes';

  @override
  String get comm_wearable_soon => 'Em breve';

  @override
  String get comm_wearable_note =>
      'Ao selecionar uma origem, você vê os 10 treinos e atividades mais recentes registrados nela.';

  @override
  String get comm_records_title => 'Registros recentes';

  @override
  String get comm_records_empty => 'Nenhuma atividade recente.';

  @override
  String get comm_publish_error =>
      'Não foi possível publicar. Tente novamente.';

  @override
  String get comm_post_title => 'Publicação';

  @override
  String get comm_section_comments => 'COMENTÁRIOS';

  @override
  String get comm_comment_hint => 'Adicionar comentário...';

  @override
  String get comm_comment_reply => 'Responder';

  @override
  String get comm_comment_send => 'Enviar comentário';

  @override
  String get comm_comment_edited => 'editado';

  @override
  String get comm_comment_empty => 'Seja o primeiro a comentar.';

  @override
  String get comm_comment_edit => 'Editar comentário';

  @override
  String get comm_comment_edit_sub => 'Altere o texto do seu comentário';

  @override
  String get comm_comment_delete => 'Excluir comentário';

  @override
  String get comm_comment_delete_sub => 'Remove este comentário da publicação';

  @override
  String get comm_comment_delete_msg =>
      'Este comentário será removido da publicação.';

  @override
  String get comm_comment_actions => 'Ações do comentário';

  @override
  String comm_reply_to(String handle) {
    return 'Respondendo a $handle';
  }

  @override
  String get comm_reply_hint => 'Escreva uma resposta...';

  @override
  String get comm_reply_send => 'ENVIAR';

  @override
  String get comm_label_kg_volume => 'KG VOLUME';

  @override
  String get comm_label_prs => 'PRS';

  @override
  String get comm_view_workout_cta => 'VER TREINO';

  @override
  String comm_rank_status(int n) {
    return '#$n RANKING';
  }

  @override
  String comm_followers(int n) {
    return '$n seguidores';
  }

  @override
  String comm_following_count(int n) {
    return '$n seguindo';
  }

  @override
  String get comm_section_performance => 'PERFORMANCE';

  @override
  String get comm_label_workouts => 'TREINOS';

  @override
  String get comm_section_achievements => 'CONQUISTAS';

  @override
  String get comm_section_posts => 'PUBLICAÇÕES';

  @override
  String get comm_profile_no_posts => 'Nenhuma publicação ainda.';

  @override
  String get comm_profile_error => 'Não foi possível carregar este perfil.';

  @override
  String get comm_profile_actions => 'Ações do perfil';

  @override
  String comm_open_profile(String name) {
    return 'Abrir perfil de $name';
  }

  @override
  String get comm_label_active_weeks => 'SEMANAS ATIVAS';

  @override
  String get comm_section_best_prs => 'MELHORES PRS';

  @override
  String get sq_new_title => 'Novo Squad';

  @override
  String get sq_new_heading => 'Crie seu Squad';

  @override
  String get sq_new_sub => 'Defina como vocês vão competir.';

  @override
  String get sq_field_name => 'NOME DO SQUAD';

  @override
  String get sq_field_name_hint => 'Ex: Tropa Élite';

  @override
  String get sq_field_stake => 'APOSTA DO SQUAD · OPCIONAL';

  @override
  String get sq_field_stake_hint => 'Ex: Último colocado paga o açaí.';

  @override
  String get sq_field_desc => 'DESCRIÇÃO · OPCIONAL';

  @override
  String get sq_field_desc_hint => 'Conte o objetivo do Squad.';

  @override
  String get sq_field_mode => 'MODO';

  @override
  String get sq_field_validation => 'VALIDAÇÃO';

  @override
  String get sq_field_duration => 'DURAÇÃO';

  @override
  String sq_duration_days(int n) {
    return '$n DIAS';
  }

  @override
  String get sq_mode_survivor_sub => 'Último de pé';

  @override
  String get sq_mode_alpha_sub => 'XP acumulado';

  @override
  String get sq_mode_roadrunner_sub => 'Maior distância';

  @override
  String get sq_mode_hustle_sub => 'Dias treinados';

  @override
  String get sq_mode_survivor_info =>
      'Quem ficar sem vidas é eliminado. Validação por foto.';

  @override
  String get sq_mode_alpha_info => 'Ganha quem somar mais XP no período.';

  @override
  String get sq_mode_roadrunner_info =>
      'Ganha quem acumular mais quilômetros. Validação por check-in.';

  @override
  String get sq_mode_hustle_info =>
      'Ganha quem treinar mais dias. Validação por check-in.';

  @override
  String get sq_validation_photo => 'FOTO';

  @override
  String get sq_validation_photo_sub => 'Foto obrigatória e votação';

  @override
  String get sq_validation_honor => 'HONRA';

  @override
  String get sq_validation_honor_sub => 'Check-in manual';

  @override
  String get sq_create_cta => 'CRIAR SQUAD';

  @override
  String get sq_name_required => 'Dê um nome para o seu Squad.';

  @override
  String get sq_created => 'Squad criado. Convide a sua equipe.';

  @override
  String get sq_create_error => 'Não foi possível criar o Squad.';

  @override
  String sq_quota_create(int left, int limit) {
    return 'Você tem $left de $limit criações restantes este mês.';
  }

  @override
  String sq_quota_create_full(int limit) {
    return 'Você já usou as $limit criações gratuitas deste mês. Assine o BLDR Club para criar sem limites.';
  }

  @override
  String sq_quota_join(int left, int limit) {
    return 'Você tem $left de $limit participações restantes este mês.';
  }

  @override
  String sq_quota_join_full(int limit) {
    return 'Você já usou as $limit participações gratuitas deste mês. Assine o BLDR Club para continuar.';
  }

  @override
  String get sq_subscribe => 'ASSINAR BLDR CLUB';

  @override
  String get sq_join_title => 'Entrar com código';

  @override
  String get sq_join_sub =>
      'Digite o código de convite enviado pelo administrador do Squad.';

  @override
  String get sq_join_label => 'CÓDIGO DE CONVITE';

  @override
  String get sq_join_hint => 'Ex: BLD-8K2';

  @override
  String get sq_join_cta => 'ENTRAR NO SQUAD';

  @override
  String get sq_join_not_found => 'Nenhum Squad encontrado com este código.';

  @override
  String get sq_join_already => 'Você já é membro deste Squad.';

  @override
  String sq_join_welcome(String name) {
    return 'Bem-vindo ao Squad $name.';
  }

  @override
  String get sq_join_error => 'Não foi possível entrar no Squad.';

  @override
  String get sq_tab_overview => 'VISÃO GERAL';

  @override
  String get sq_tab_feed => 'FEED';

  @override
  String get sq_tab_ranking => 'RANKING';

  @override
  String get sq_label_today => 'HOJE';

  @override
  String sq_days_left(int n) {
    return '$n dias restantes';
  }

  @override
  String get sq_day_left => 'Encerra amanhã';

  @override
  String get sq_last_day => 'Último dia';

  @override
  String get sq_finished => 'Squad encerrado';

  @override
  String get sq_goal_section => 'META DE HOJE';

  @override
  String get sq_goal_default => 'Treine hoje';

  @override
  String get sq_goal_sub => 'Seu check-in mantém a sequência do Squad.';

  @override
  String get sq_status_pending => 'Check-in em análise';

  @override
  String get sq_status_approved => 'Check-in aprovado';

  @override
  String get sq_status_rejected => 'Check-in rejeitado';

  @override
  String get sq_stake_section => 'APOSTA';

  @override
  String get sq_about_section => 'SOBRE';

  @override
  String get sq_activity_section => 'ATIVIDADE DO SQUAD';

  @override
  String get sq_activity_empty => 'Nenhuma atividade ainda.';

  @override
  String get sq_activity_checkin => 'fez check-in';

  @override
  String get sq_tribunal => 'Tribunal';

  @override
  String get sq_tribunal_sub => 'Provas por foto e votação dos membros';

  @override
  String get sq_history => 'Histórico do Squad';

  @override
  String get sq_history_sub => 'Check-ins e pontos registrados';

  @override
  String get sq_feed_section => 'ATIVIDADE RECENTE';

  @override
  String get sq_feed_checkin => 'CHECK-IN';

  @override
  String sq_week(int week) {
    return 'SEMANA $week';
  }

  @override
  String get sq_you => 'Você';

  @override
  String sq_score_days(int n) {
    return '$n dias';
  }

  @override
  String sq_score_points(int n) {
    return '$n pts';
  }

  @override
  String sq_score_km(String value) {
    return '$value km';
  }

  @override
  String sq_lives(int n) {
    return '$n vidas';
  }

  @override
  String get sq_eliminated_section => 'ELIMINADOS';

  @override
  String get sq_chat => 'CHAT';

  @override
  String get sq_checkin => 'CHECK-IN';

  @override
  String get sq_checkin_closed => 'ENCERRADO';

  @override
  String get sq_checkin_done => 'Atividade registrada no Squad.';

  @override
  String get sq_load_error => 'Não foi possível carregar este Squad.';

  @override
  String get sq_settings_label => 'Configurações do Squad';

  @override
  String get sq_share_label => 'Compartilhar Squad';

  @override
  String sq_share_sub(String name) {
    return 'Convide pessoas para $name';
  }

  @override
  String get sq_share_invite => 'Compartilhar convite';

  @override
  String get sq_share_invite_sub => 'Envie pelo seu app preferido.';

  @override
  String get sq_share_link => 'Copiar link';

  @override
  String get sq_share_link_sub => 'Link direto para o Squad.';

  @override
  String get sq_share_code => 'Copiar código';

  @override
  String get sq_copied => 'Copiado.';

  @override
  String sq_invite_text(String name, String link, String code) {
    return 'Entre no Squad $name no BLDR.\n\nLink: $link\nCódigo: $code';
  }

  @override
  String get sq_chat_title => 'Chat do Squad';

  @override
  String get sq_chat_info => 'Mensagens visíveis apenas para membros do Squad.';

  @override
  String get sq_chat_hint => 'Mensagem para o Squad...';

  @override
  String get sq_chat_empty => 'Sem mensagens ainda.';

  @override
  String get sq_chat_send => 'Enviar mensagem';

  @override
  String get sq_chat_error => 'Não foi possível enviar a mensagem.';

  @override
  String get sq_section_general => 'GERAL';

  @override
  String get sq_section_rules => 'REGRAS';

  @override
  String get sq_section_danger => 'ZONA DE PERIGO';

  @override
  String get sq_info => 'Informações do Squad';

  @override
  String get sq_info_sub => 'Nome, aposta e detalhes.';

  @override
  String get sq_info_sheet_sub => 'Edite os dados principais do grupo.';

  @override
  String get sq_members => 'Membros';

  @override
  String sq_members_count(int n) {
    return '$n membros';
  }

  @override
  String get sq_members_sub => 'Gerencie quem participa do Squad.';

  @override
  String get sq_role_admin => 'Administrador';

  @override
  String get sq_role_member => 'Membro';

  @override
  String get sq_role_eliminated => 'Eliminado';

  @override
  String get sq_invite_members => 'CONVIDAR MEMBROS';

  @override
  String get sq_kick => 'Remover do Squad';

  @override
  String sq_kick_sub(String name) {
    return '$name deixa de participar.';
  }

  @override
  String sq_kick_msg(String name) {
    return '$name perde o acesso ao feed, ao chat e ao ranking deste Squad.';
  }

  @override
  String get sq_kick_confirm => 'Remover';

  @override
  String get sq_goal => 'Meta diária';

  @override
  String get sq_goal_none => 'Nenhuma meta personalizada.';

  @override
  String get sq_goal_sheet_sub => 'Defina uma meta opcional para o grupo.';

  @override
  String get sq_goal_label => 'DESCRIÇÃO';

  @override
  String get sq_goal_hint => 'Ex: completar pelo menos um treino.';

  @override
  String get sq_goal_help =>
      'A meta aparece na Visão Geral e pode ser editada a qualquer momento.';

  @override
  String get sq_goal_save => 'SALVAR META';

  @override
  String get sq_rules => 'Regras de pontuação';

  @override
  String get sq_rules_sheet_sub => 'Veja como o ranking do Squad funciona.';

  @override
  String get sq_rules_label => 'MODO ATUAL';

  @override
  String get sq_rules_note =>
      'O modo do Squad não pode ser alterado após a criação.';

  @override
  String get sq_rules_ok => 'ENTENDI';

  @override
  String get sq_rules_alpha =>
      'Check-in +10 XP · por minuto +1 XP · por km +10 XP · atividade diferente no dia +15 XP.';

  @override
  String get sq_rules_survivor =>
      'Cada membro começa com 2 vidas. Foto não aprovada tira 1 vida; com 0 vidas, o membro é eliminado.';

  @override
  String get sq_rules_roadrunner =>
      'Ranking por quilômetros acumulados. Cada check-in registra seus km, no sistema de honra.';

  @override
  String get sq_rules_hustle =>
      'Ranking por dias treinados. Vários treinos no mesmo dia contam 1 ponto.';

  @override
  String get sq_xp_limit => 'TETO DE XP POR DIA';

  @override
  String get sq_xp_limit_hint => '0 = sem limite';

  @override
  String get sq_save => 'SALVAR ALTERAÇÕES';

  @override
  String get sq_saved => 'Alterações salvas.';

  @override
  String get sq_save_error => 'Não foi possível salvar.';

  @override
  String get sq_leave => 'Sair do Squad';

  @override
  String get sq_leave_sub => 'Você deixará de participar.';

  @override
  String get sq_leave_body =>
      'Ao sair, você perde acesso ao feed, chat e ranking deste Squad.';

  @override
  String get sq_leave_note =>
      'Você poderá entrar novamente somente com convite ou código.';

  @override
  String get sq_leave_cta => 'SAIR DO SQUAD';

  @override
  String get sq_end => 'Encerrar Squad';

  @override
  String get sq_end_sub => 'Excluir o Squad permanentemente.';

  @override
  String get sq_end_body =>
      'Encerrar o Squad remove membros, histórico, ranking e mensagens.';

  @override
  String get sq_end_note => 'Esta ação é permanente e não pode ser desfeita.';

  @override
  String get sq_end_cta => 'ENCERRAR SQUAD';

  @override
  String get sq_ended => 'Squad encerrado.';

  @override
  String get chal_title => 'Desafios';

  @override
  String get chal_subtitle => 'Compita, evolua e acompanhe seu progresso.';

  @override
  String get chal_create => 'Criar';

  @override
  String get chal_tab_active => 'ATIVOS';

  @override
  String get chal_tab_discover => 'DESCOBRIR';

  @override
  String get chal_tab_done => 'CONCLUÍDOS';

  @override
  String get chal_sec_featured => 'EM DESTAQUE';

  @override
  String get chal_sec_others => 'OUTROS DESAFIOS';

  @override
  String get chal_sec_ending => 'PRÓXIMOS A TERMINAR';

  @override
  String get chal_sec_recommended => 'RECOMENDADOS PARA VOCÊ';

  @override
  String get chal_sec_trending => 'EM ALTA';

  @override
  String get chal_sec_new => 'NOVOS DESAFIOS';

  @override
  String get chal_sec_last => 'ÚLTIMO RESULTADO';

  @override
  String get chal_sec_history => 'HISTÓRICO';

  @override
  String chal_days_left(int days) {
    return '$days dias restantes';
  }

  @override
  String get chal_last_day => 'Último dia';

  @override
  String chal_participants(String a) {
    return '$a participantes';
  }

  @override
  String chal_ends_in(int days, int pct) {
    return 'Termina em $days dias · $pct% concluído';
  }

  @override
  String get chal_view => 'VER DESAFIO';

  @override
  String chal_prog_xp(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String chal_prog_workouts(String a, String b) {
    return '$a / $b treinos';
  }

  @override
  String chal_prog_streak(String a, String b) {
    return '$a / $b dias';
  }

  @override
  String chal_goal(String a) {
    return 'META · $a';
  }

  @override
  String chal_unit_xp(String a) {
    return '$a XP';
  }

  @override
  String chal_unit_workouts(String a) {
    return '$a treinos';
  }

  @override
  String chal_unit_streak(String a) {
    return '$a dias de streak';
  }

  @override
  String chal_duration_days(int days) {
    return '$days dias';
  }

  @override
  String chal_ended_on(String a) {
    return 'Encerrado em $a';
  }

  @override
  String get chal_ended => 'ENCERRADO';

  @override
  String get chal_position => 'POSIÇÃO';

  @override
  String chal_of_total(String a) {
    return 'de $a';
  }

  @override
  String get chal_empty_active => 'Você ainda não participa de nenhum desafio.';

  @override
  String get chal_empty_discover => 'Nenhum desafio novo por aqui agora.';

  @override
  String get chal_empty_done => 'Seus desafios encerrados aparecem aqui.';

  @override
  String get chal_load_error => 'Não foi possível carregar os desafios.';

  @override
  String get chal_retry => 'TENTAR NOVAMENTE';

  @override
  String get chal_how => 'COMO FUNCIONA';

  @override
  String get chal_how_xp =>
      'Cada XP ganho durante o desafio soma para a meta do grupo.';

  @override
  String get chal_how_workouts =>
      'Cada treino concluído durante o desafio soma para a meta do grupo.';

  @override
  String get chal_how_streak =>
      'Sua maior sequência de dias treinados durante o desafio soma para a meta do grupo.';

  @override
  String get chal_join => 'PARTICIPAR DO DESAFIO';

  @override
  String get chal_see_all => 'VER TUDO';

  @override
  String get chal_new_title => 'Criar desafio';

  @override
  String get chal_step1 => '1 DE 3 · DETALHES';

  @override
  String get chal_step2 => '2 DE 3 · REGRAS';

  @override
  String get chal_step3 => '3 DE 3 · REVISÃO';

  @override
  String get chal_cover => 'IMAGEM DE CAPA';

  @override
  String get chal_cover_add => 'Adicionar imagem de capa';

  @override
  String get chal_cover_hint => 'JPG ou PNG · até 5 MB';

  @override
  String get chal_cover_big => 'A imagem precisa ter até 5 MB.';

  @override
  String get chal_cover_note =>
      'A capa aparecerá no Hub e no detalhe do desafio.';

  @override
  String get chal_name => 'NOME DO DESAFIO';

  @override
  String get chal_name_hint => 'Ex.: 30 dias sem falhar';

  @override
  String get chal_desc => 'DESCRIÇÃO';

  @override
  String get chal_desc_hint => 'Explique a proposta do desafio...';

  @override
  String get chal_continue => 'CONTINUAR';

  @override
  String get chal_counts => 'O QUE CONTA?';

  @override
  String get chal_metric_workouts => 'Treinos concluídos';

  @override
  String get chal_metric_workouts_sub => 'Cada treino finalizado no BLDR';

  @override
  String get chal_metric_streak => 'Maior streak';

  @override
  String get chal_metric_streak_sub => 'Consistência por dias seguidos';

  @override
  String get chal_metric_xp => 'XP acumulado';

  @override
  String get chal_metric_xp_sub => 'Todo XP ganho durante o desafio';

  @override
  String get chal_goal_label => 'META';

  @override
  String get chal_duration => 'Duração';

  @override
  String get chal_duration_upper => 'DURAÇÃO';

  @override
  String get chal_who => 'QUEM PODE PARTICIPAR?';

  @override
  String get chal_public => 'PÚBLICO';

  @override
  String get chal_friends_soon => 'AMIGOS · EM BREVE';

  @override
  String get chal_squad_soon => 'SQUAD · EM BREVE';

  @override
  String get chal_public_note =>
      'Desafios públicos podem aparecer em Descobrir.';

  @override
  String get chal_metrics_title => 'Métricas disponíveis';

  @override
  String get chal_metrics_list =>
      'Treinos concluídos · Maior streak · XP acumulado';

  @override
  String chal_review_meta(String a, int days) {
    return '$a · $days dias de duração';
  }

  @override
  String get chal_before => 'ANTES DE PUBLICAR';

  @override
  String get chal_before_title => 'O desafio começa quando você publicar.';

  @override
  String get chal_before_body =>
      'Depois de publicar, você poderá ajustar a meta na tela do desafio. A métrica principal não muda.';

  @override
  String get chal_publish => 'PUBLICAR DESAFIO';

  @override
  String get chal_publishing => 'PUBLICANDO...';

  @override
  String get rank_title => 'Ranking';

  @override
  String get rank_subtitle => 'Compare sua performance com a comunidade.';

  @override
  String get rank_tab_global => 'GLOBAL';

  @override
  String get rank_period => 'PERÍODO';

  @override
  String get rank_week => 'SEMANA';

  @override
  String get rank_month => 'MÊS';

  @override
  String get rank_all => 'GERAL';

  @override
  String get rank_metric => 'MÉTRICA';

  @override
  String get rank_volume => 'VOLUME';

  @override
  String get rank_consistency => 'CONSISTÊNCIA';

  @override
  String get rank_progression => 'PROGRESSÃO';

  @override
  String get rank_mine => 'SUA POSIÇÃO';

  @override
  String get rank_top3 => 'TOP 3';

  @override
  String get rank_list => 'CLASSIFICAÇÃO';

  @override
  String get rank_you => 'Você';

  @override
  String rank_workouts(String a) {
    return '$a treinos';
  }

  @override
  String get rank_lock => 'Veja o top 50 no Club';

  @override
  String get rank_empty => 'Nenhum dado neste período.';

  @override
  String get rank_error => 'Não foi possível carregar o ranking.';

  @override
  String get notif_mark_all => 'Marcar como lidas';

  @override
  String get notif_tab_all => 'TODAS';

  @override
  String get notif_tab_social => 'SOCIAL';

  @override
  String get notif_tab_perf => 'PERFORMANCE';

  @override
  String get notif_today => 'HOJE';

  @override
  String get notif_yesterday => 'ONTEM';

  @override
  String get notif_week => 'ESTA SEMANA';

  @override
  String get notif_older => 'ANTERIORES';

  @override
  String notif_yesterday_at(String a) {
    return 'ontem, $a';
  }

  @override
  String get notif_empty_tab => 'Nada por aqui nesta aba.';

  @override
  String get notif_confirm_workout => 'Confirmar treino';

  @override
  String get notif_welcome => 'Dar boas-vindas';

  @override
  String get priv_title => 'Posts privados';

  @override
  String get priv_subtitle => 'Visíveis somente para você';

  @override
  String get priv_recent => 'RECENTES';

  @override
  String get priv_about => 'SOBRE POSTS PRIVADOS';

  @override
  String get priv_about_body =>
      'Escolha \"Só eu\" ao criar um post para guardá-lo aqui, longe do feed.';

  @override
  String get priv_empty => 'Você ainda não publicou posts privados.';

  @override
  String comm_pick_workout_sub(int n) {
    return '$n treinos mais recentes';
  }

  @override
  String get comm_photo_sheet_sub => 'Adicionar uma foto à publicação';

  @override
  String get comm_photo_gallery_sub => 'Escolher uma foto existente';

  @override
  String get comm_photo_camera_sub => 'Abrir a câmera';

  @override
  String get comm_add_photo_record => 'Adicionar foto ao registro';

  @override
  String get comm_squad_sheet_sub =>
      'Escolha como você quer participar de um Squad.';

  @override
  String get comm_squad_cancel => 'CANCELAR';

  @override
  String get toast_undo => 'Desfazer';

  @override
  String get toast_dismiss_hint => 'Deslize para cima para dispensar';

  @override
  String get toast_offline => 'Você está offline';

  @override
  String get toast_back_online => 'Conexão restabelecida';

  @override
  String get nutri2_eyebrow => 'NUTRIÇÃO';

  @override
  String get nutri2_title => 'Seu dia';

  @override
  String nutri2_date_today(String date) {
    return 'Hoje, $date';
  }

  @override
  String nutri2_date_yesterday(String date) {
    return 'Ontem, $date';
  }

  @override
  String get nutri2_pill_today => 'HOJE';

  @override
  String nutri2_kcal_goal(String goal) {
    return 'de $goal kcal';
  }

  @override
  String nutri2_macro_goal(String goal) {
    return 'de ${goal}g';
  }

  @override
  String get nutri2_protein => 'Proteína';

  @override
  String get nutri2_carbs => 'Carboidratos';

  @override
  String get nutri2_fat => 'Gorduras';

  @override
  String get nutri2_iqd_title => 'ÍNDICE DE QUALIDADE DE DIETA • IQD';

  @override
  String get nutri2_iqd_very_good => 'MUITO BOM';

  @override
  String get nutri2_iqd_regular => 'REGULAR';

  @override
  String get nutri2_iqd_poor => 'RUIM';

  @override
  String nutri2_iqd_delta_up(int n) {
    return '$n pontos em relação à média da semana';
  }

  @override
  String nutri2_iqd_delta_down(int n) {
    return '$n pontos em relação à média da semana';
  }

  @override
  String get nutri2_iqd_delta_same => 'Igual à média da semana';

  @override
  String get nutri2_iqd_locked => 'IQD disponível no BLDR CLUB';

  @override
  String get nutri2_hydration => 'HIDRATAÇÃO';

  @override
  String nutri2_water_goal(String liters) {
    return 'de $liters L';
  }

  @override
  String get nutri2_water_add => 'Adicionar água';

  @override
  String get nutri2_meals_today => 'REFEIÇÕES DE HOJE';

  @override
  String get nutri2_meals_day => 'REFEIÇÕES DO DIA';

  @override
  String get nutri2_edit_meals => 'Editar alimentos';

  @override
  String get nutri2_edit_done => 'Concluir edição';

  @override
  String get nutri2_add_food => 'ADICIONAR ALIMENTO';

  @override
  String get nutri2_add_food_a11y => 'Adicionar alimento';

  @override
  String get nutri2_meal_empty => 'Nenhum alimento adicionado';

  @override
  String get nutri2_macro_protein => 'PROTEÍNA';

  @override
  String get nutri2_macro_carbs => 'CARBOIDRATOS';

  @override
  String get nutri2_macro_fat => 'GORDURAS';

  @override
  String nutri2_food_macros(String kcal, String p, String c, String f) {
    return '$kcal kcal   P ${p}g   C ${c}g   G ${f}g';
  }

  @override
  String get nutri2_edit_food => 'Editar alimento';

  @override
  String get nutri2_remove_food => 'Remover alimento';

  @override
  String get nutri2_date_sheet_title => 'Escolher dia';

  @override
  String get nutri2_today => 'Hoje';

  @override
  String get nutri2_yesterday => 'Ontem';

  @override
  String get nutri2_water_sheet_eyebrow => 'HIDRATAÇÃO';

  @override
  String get nutri2_water_sheet_title => 'Adicionar água';

  @override
  String get nutri2_water_sheet_subtitle => 'Registre quanto você bebeu agora.';

  @override
  String get nutri2_water_quick => 'ADICIONAR RÁPIDO';

  @override
  String get nutri2_water_custom => 'PERSONALIZADO';

  @override
  String get nutri2_water_today => 'HOJE';

  @override
  String nutri2_water_today_value(String value, String goal) {
    return '$value L de $goal L';
  }

  @override
  String get nutri2_water_cta => 'ADICIONAR ÁGUA';

  @override
  String get nutri2_water_less => 'Diminuir';

  @override
  String get nutri2_water_more => 'Aumentar';

  @override
  String get nutri2_water_remove_title => 'Remover água';

  @override
  String nutri2_toast_added(String meal) {
    return 'Alimento adicionado ao $meal';
  }

  @override
  String get nutri2_toast_updated => 'Alimento atualizado';

  @override
  String get nutri2_toast_removed => 'Alimento removido';

  @override
  String get nutri2_toast_remove_error => 'Não foi possível remover o alimento';

  @override
  String get nutri2_toast_save_error =>
      'Não foi possível salvar. Tente novamente.';

  @override
  String nutri2_toast_water_added(String ml) {
    return '+$ml ml de água';
  }

  @override
  String nutri2_toast_water_removed(String ml) {
    return '−$ml ml de água';
  }

  @override
  String get nutri2_toast_water_error => 'Não foi possível registrar a água';

  @override
  String get nutri2_toast_goal_title => 'Meta diária atingida!';

  @override
  String get nutri2_toast_water_goal => 'Meta de hidratação atingida!';

  @override
  String get nutri2_toast_water_goal_desc =>
      'Você alcançou seu objetivo de hidratação.';

  @override
  String get nutri2_toast_water_goal_label => 'Hidratação diária';

  @override
  String get nutri2_toast_protein_goal => 'Meta de proteína atingida!';

  @override
  String get nutri2_toast_protein_goal_desc =>
      'Você alcançou sua meta diária de proteína.';

  @override
  String get nutri2_toast_protein_goal_label => 'Proteína diária';

  @override
  String get nutri2_toast_targets_updated => 'Metas atualizadas';

  @override
  String get nutri2_copy_eyebrow => 'NUTRIÇÃO  /  COPIAR REFEIÇÃO';

  @override
  String get nutri2_copy_menu => 'Copiar refeição';

  @override
  String get nutri2_copy_dest_title => 'Escolher destino';

  @override
  String nutri2_copy_desc(String meal, String kcal, int count) {
    return 'Copiar $meal · $kcal kcal · $count alimentos';
  }

  @override
  String get nutri2_copy_date_label => 'DATA DE DESTINO';

  @override
  String get nutri2_copy_meal_label => 'REFEIÇÃO DE DESTINO';

  @override
  String get nutri2_copy_continue => 'CONTINUAR';

  @override
  String get nutri2_copy_review_title => 'Revisar cópia';

  @override
  String get nutri2_copy_list_label => 'ALIMENTOS A COPIAR';

  @override
  String nutri2_copy_food_meta(String grams, String kcal) {
    return '${grams}g · $kcal kcal';
  }

  @override
  String get nutri2_copy_behavior =>
      'Os alimentos serão adicionados à refeição, sem substituir os itens existentes.';

  @override
  String get nutri2_copy_confirm => 'CONFIRMAR CÓPIA';

  @override
  String get nutri2_copy_done_title => 'Refeição copiada';

  @override
  String nutri2_copy_done_text(int count, String meal) {
    return '$count alimentos adicionados ao $meal';
  }

  @override
  String get nutri2_copy_done_sub =>
      'Quantidades originais preservadas. Valores nutricionais atualizados.';

  @override
  String get nutri2_copy_finish => 'CONCLUIR';

  @override
  String get nutri2_close => 'Fechar';

  @override
  String get nutri2_copy_error => 'Não foi possível copiar a refeição';

  @override
  String get nutri2_add_title => 'Adicionar Alimentos';

  @override
  String get nutri2_search_hint => 'Buscar alimento';

  @override
  String get nutri2_search_list_hint => 'Buscar nesta lista';

  @override
  String get nutri2_sc_recent_fav => 'REC. E FAVORITOS';

  @override
  String get nutri2_sc_saved_meals => 'REFEIÇÕES SALVAS';

  @override
  String get nutri2_sc_barcode => 'CÓD. BARRAS';

  @override
  String get nutri2_sc_photo => 'FOTO / IA';

  @override
  String get nutri2_coming_soon => 'EM BREVE';

  @override
  String get nutri2_cat_all => 'TODOS';

  @override
  String get nutri2_recent => 'RECENTES';

  @override
  String get nutri2_view_all => 'VER TODOS';

  @override
  String get nutri2_results => 'RESULTADOS';

  @override
  String nutri2_food_meta(String grams, String p, String c, String f) {
    return '$grams g  ·  P ${p}g  ·  C ${c}g  ·  G ${f}g';
  }

  @override
  String get nutri2_empty_list => 'Nenhum alimento encontrado.';

  @override
  String get nutri2_create_food => 'Cadastrar alimento';

  @override
  String get nutri2_add_food_eyebrow => 'ADICIONAR ALIMENTO';

  @override
  String get nutri2_tab_recent => 'Recentes';

  @override
  String get nutri2_tab_favorites => 'Favoritos';

  @override
  String get nutri2_last_foods => 'ÚLTIMOS ALIMENTOS';

  @override
  String get nutri2_fav_foods => 'FAVORITOS';

  @override
  String get nutri2_qty => 'QUANTIDADE';

  @override
  String get nutri2_portion_type => 'TIPO DE PORÇÃO';

  @override
  String get nutri2_portion => 'PORÇÃO';

  @override
  String get nutri2_unit => 'UNIDADE';

  @override
  String get nutri2_measure => 'UNIDADE DE MEDIDA';

  @override
  String get nutri2_measure_hint => 'Base de cálculo do alimento';

  @override
  String get nutri2_unit_weight => 'PESO DE 1 UNIDADE (g)';

  @override
  String get nutri2_nutrition_info => 'INFORMAÇÃO NUTRICIONAL';

  @override
  String nutri2_per_grams(String grams) {
    return 'por $grams g';
  }

  @override
  String get nutri2_p_short => 'PROTEÍNA';

  @override
  String get nutri2_c_short => 'CARBO';

  @override
  String get nutri2_f_short => 'GORDURA';

  @override
  String get nutri2_add_in => 'ADICIONAR EM';

  @override
  String get nutri2_add_in_hint =>
      'Pós-treino e outras refeições disponíveis ao deslizar';

  @override
  String get nutri2_add_cta => 'ADICIONAR ALIMENTO';

  @override
  String nutri2_edit_subtitle(String meal) {
    return '$meal · alimento registrado';
  }

  @override
  String get nutri2_save_changes => 'SALVAR ALTERAÇÕES';

  @override
  String get nutri2_remove_cta => 'REMOVER ALIMENTO';

  @override
  String get nutri2_remove_title => 'Remover alimento?';

  @override
  String nutri2_remove_subtitle(String food, String meal) {
    return '$food será removido do $meal';
  }

  @override
  String get nutri2_remove_warning =>
      'Essa ação atualizará calorias, macros e IQD do dia.';

  @override
  String get nutri2_cancel => 'CANCELAR';

  @override
  String get nutri2_create_title => 'Cadastrar alimento';

  @override
  String get nutri2_create_basic => 'Dados básicos';

  @override
  String nutri2_step(int n) {
    return '$n DE 2';
  }

  @override
  String get nutri2_create_name => 'NOME DO ALIMENTO';

  @override
  String get nutri2_create_name_hint => 'Ex: Iogurte natural integral';

  @override
  String get nutri2_create_brand => 'MARCA · OPCIONAL';

  @override
  String get nutri2_create_brand_hint => 'Ex: Nome da marca';

  @override
  String get nutri2_create_standard => 'PADRÃO';

  @override
  String get nutri2_create_per_unit => 'POR UNIDADE';

  @override
  String get nutri2_create_base => 'BASE NUTRICIONAL';

  @override
  String get nutri2_create_base_value => '100 g   ·   FIXO';

  @override
  String get nutri2_create_type => 'TIPO DE ALIMENTO';

  @override
  String get nutri2_create_solid => 'SÓLIDO';

  @override
  String get nutri2_create_liquid => 'LÍQUIDO';

  @override
  String get nutri2_create_help =>
      'Base padronizada pelo BLDR em 100 g ou 100 ml para manter os cálculos nutricionais consistentes.';

  @override
  String get nutri2_create_continue => 'CONTINUAR';

  @override
  String get nutri2_create_info_title => 'Informação nutricional';

  @override
  String nutri2_create_info_sub(String name) {
    return '$name · base de 100 g';
  }

  @override
  String get nutri2_create_kcal => 'CALORIAS';

  @override
  String get nutri2_create_protein => 'PROTEÍNAS';

  @override
  String get nutri2_create_carbs => 'CARBOIDRATOS';

  @override
  String get nutri2_create_fat => 'GORDURAS';

  @override
  String get nutri2_create_fiber => 'FIBRAS · OPCIONAL';

  @override
  String get nutri2_create_sodium => 'SÓDIO · OPCIONAL';

  @override
  String get nutri2_create_sugar => 'AÇÚCARES · OPCIONAL';

  @override
  String get nutri2_create_note =>
      'Informe os valores referentes a 100 g. Para líquidos, use a base de 100 ml.';

  @override
  String get nutri2_create_save => 'SALVAR E ADICIONAR';

  @override
  String get nutri2_create_back => 'VOLTAR';

  @override
  String get nutri2_create_need_name => 'Informe o nome do alimento';

  @override
  String get nutri2_create_need_value =>
      'Preencha calorias ou pelo menos um macro';

  @override
  String get nutri2_toast_food_created => 'Alimento salvo nos favoritos';

  @override
  String get toast_achievement_title => 'Nova conquista!';

  @override
  String get toast_achievement_details => 'VER DETALHES';

  @override
  String get toast_challenge_joined => 'Você entrou no desafio!';

  @override
  String get toast_challenge_join_error => 'Não foi possível entrar no desafio';

  @override
  String get nutri2_toast_kcal_goal => 'Meta de calorias atingida!';

  @override
  String get nutri2_toast_kcal_goal_desc =>
      'Você alcançou sua meta diária de calorias.';

  @override
  String get nutri2_toast_kcal_goal_label => 'Calorias do dia';

  @override
  String get nutri2_meal_menu_title => 'Refeição';

  @override
  String get nutri2_save_meal_menu => 'Salvar como refeição';

  @override
  String get nutri2_save_meal_title => 'Salvar refeição';

  @override
  String get nutri2_save_meal_name => 'NOME DA REFEIÇÃO';

  @override
  String get nutri2_save_meal_hint => 'Ex: Almoço completo';

  @override
  String get nutri2_save_meal_cta => 'SALVAR REFEIÇÃO';

  @override
  String nutri2_save_meal_desc(int count, String kcal) {
    return '$count alimentos · $kcal kcal';
  }

  @override
  String get nutri2_toast_meal_saved => 'Refeição salva';

  @override
  String get nutri2_saved_eyebrow => 'MINHA NUTRIÇÃO';

  @override
  String get nutri2_saved_title => 'Refeições Salvas';

  @override
  String get nutri2_saved_search => 'Buscar refeição salva';

  @override
  String get nutri2_saved_list => 'REFEIÇÕES CADASTRADAS';

  @override
  String get nutri2_saved_empty =>
      'Nenhuma refeição salva. Use \"⋯\" numa refeição do dia e \"Salvar como refeição\".';

  @override
  String nutri2_saved_macros(String p, String c, String f) {
    return 'P ${p}g  ·  C ${c}g  ·  G ${f}g';
  }

  @override
  String get nutri2_saved_detail_eyebrow => 'REFEIÇÃO SALVA';

  @override
  String nutri2_saved_detail_sub(String desc, int count) {
    return '$desc  ·  $count alimentos';
  }

  @override
  String get nutri2_saved_items => 'ALIMENTOS DA REFEIÇÃO';

  @override
  String get nutri2_saved_add => 'ADICIONAR AO DIÁRIO';

  @override
  String get nutri2_saved_confirm_eyebrow => 'CONFIRMAR ADIÇÃO';

  @override
  String get nutri2_saved_confirm_title => 'Adicionar refeição';

  @override
  String nutri2_saved_confirm_note(int count) {
    return 'Os $count alimentos serão adicionados ao diário.';
  }

  @override
  String get nutri2_saved_confirm_cta => 'CONFIRMAR ADIÇÃO';

  @override
  String get nutri2_back => 'Voltar';

  @override
  String nutri2_toast_saved_added(int count, String meal) {
    return '$count alimentos adicionados ao $meal';
  }

  @override
  String get nutri2_create_unit_weight => 'PESO DE 1 UNIDADE';

  @override
  String get nutri2_create_unit_measure => 'UNIDADE DE MEDIDA';

  @override
  String get nutri2_create_unit_help =>
      'Informe o peso de 1 unidade. O BLDR usa esse valor para calcular automaticamente qualquer quantidade consumida.';

  @override
  String get nutri2_create_unit_desc => 'DESCRIÇÃO DA UNIDADE · OPCIONAL';

  @override
  String get nutri2_create_unit_desc_hint => 'Ex: 1 ovo, 1 barra, 1 pote';

  @override
  String get nutri2_create_need_unit => 'Informe o peso de 1 unidade';

  @override
  String get nutri2_create_base_value_ml => '100 ml   ·   FIXO';

  @override
  String nutri2_create_info_sub_ml(String name) {
    return '$name · base de 100 ml';
  }

  @override
  String nutri2_per_ml(String ml) {
    return 'por $ml ml';
  }

  @override
  String get nutri2_unit_weight_ml => 'VOLUME DE 1 UNIDADE (ml)';

  @override
  String nutri2_food_meta_ml(String ml, String p, String c, String f) {
    return '$ml ml  ·  P ${p}g  ·  C ${c}g  ·  G ${f}g';
  }

  @override
  String nutri2_qty_kcal(String qty, String kcal) {
    return '$qty · $kcal kcal';
  }

  @override
  String get nutri2_country_title => 'BANCO DE ALIMENTOS';

  @override
  String get nutri2_country_br => 'Brasil';

  @override
  String get nutri2_country_us => 'Estados Unidos';

  @override
  String get nutri2_country_ca => 'Canadá';

  @override
  String get nutri2_country_it => 'Itália';

  @override
  String nutri2_country_a11y(String country) {
    return 'Banco de alimentos: $country';
  }

  @override
  String get cat_int_baked => 'Panificados';

  @override
  String get cat_int_beef => 'Carne bovina';

  @override
  String get cat_int_beverages => 'Bebidas';

  @override
  String get cat_int_breakfast => 'Cereais matinais';

  @override
  String get cat_int_grains => 'Grãos e massas';

  @override
  String get cat_int_dairy => 'Laticínios e ovos';

  @override
  String get cat_int_fastfood => 'Fast food';

  @override
  String get cat_int_fats => 'Gorduras e óleos';

  @override
  String get cat_int_fish => 'Peixes e frutos do mar';

  @override
  String get cat_int_fruits => 'Frutas e sucos';

  @override
  String get cat_int_lamb => 'Cordeiro, vitela e caça';

  @override
  String get cat_int_legumes => 'Leguminosas';

  @override
  String get cat_int_meals => 'Pratos e acompanhamentos';

  @override
  String get cat_int_mixed => 'Pratos mistos';

  @override
  String get cat_int_nuts => 'Oleaginosas e sementes';

  @override
  String get cat_int_pork => 'Carne suína';

  @override
  String get cat_int_poultry => 'Aves';

  @override
  String get cat_int_sausages => 'Embutidos e frios';

  @override
  String get cat_int_snacks => 'Petiscos';

  @override
  String get cat_int_soups => 'Sopas e molhos';

  @override
  String get cat_int_spices => 'Temperos e ervas';

  @override
  String get cat_int_sweets => 'Doces';

  @override
  String get cat_int_vegetables => 'Vegetais';

  @override
  String get nutri2_saved_delete => 'EXCLUIR REFEIÇÃO';

  @override
  String get nutri2_saved_delete_title => 'Excluir refeição salva?';

  @override
  String nutri2_saved_delete_msg(String name) {
    return '\"$name\" sairá das suas refeições salvas. O diário não muda.';
  }

  @override
  String get nutri2_saved_delete_confirm => 'Excluir';

  @override
  String get nutri2_toast_saved_deleted => 'Refeição salva excluída';

  @override
  String get nutri2_toast_saved_delete_error =>
      'Não foi possível excluir a refeição';

  @override
  String get nutri2_ml_note => '1 ml ≈ 1 g (cálculo aproximado)';

  @override
  String get nutri2_unit_weight_g => 'PESO DE 1 UNIDADE (g)';

  @override
  String nav_minimized_semantics(String tab) {
    return 'Navegação, aba atual: $tab';
  }

  @override
  String get nav_expand_hint => 'Toque duas vezes para expandir a navegação';

  @override
  String get home_load_error =>
      'Não foi possível carregar a Home. Puxe para atualizar.';

  @override
  String get nutri2_refresh_error =>
      'Não foi possível atualizar. Mostrando os últimos dados.';

  @override
  String get common_load_error =>
      'Não foi possível carregar os dados. Tente novamente.';

  @override
  String get wlib_title => 'BIBLIOTECA DE TREINOS';

  @override
  String get wlib_subtitle => 'Encontre seu próximo treino';

  @override
  String wlib_count_available(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichas disponíveis',
      one: '1 ficha disponível',
    );
    return '$_temp0';
  }

  @override
  String wlib_count_filtered(int visible, int total) {
    return '$visible de $total fichas';
  }

  @override
  String get wlib_section_classic => 'Clássicos';

  @override
  String get wlib_section_goat => 'GOAT';

  @override
  String get wlib_section_home => 'Em casa';

  @override
  String get wlib_tap_hint => 'Clique no card para ver detalhes';

  @override
  String get wlib_goal_hypertrophy => 'Hipertrofia';

  @override
  String get wlib_goal_strength => 'Força';

  @override
  String get wlib_goal_conditioning => 'Condicionamento';

  @override
  String get wlib_level_beginner => 'Iniciante';

  @override
  String get wlib_level_intermediate => 'Intermediário';

  @override
  String get wlib_level_advanced => 'Avançado';

  @override
  String wlib_days_per_week(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias na semana',
      one: '1 dia na semana',
    );
    return '$_temp0';
  }

  @override
  String wlib_cycle_days(int count) {
    return 'Ciclo de $count dias';
  }

  @override
  String wlib_split(String label) {
    return 'Divisão $label';
  }

  @override
  String wlib_minutes(int minutes) {
    return '~${minutes}min';
  }

  @override
  String get wlib_filter_button => 'Filtrar fichas';

  @override
  String get wlib_filter_active => 'Filtros ativos';

  @override
  String get wlib_back => 'Voltar';

  @override
  String get wlib_empty_title => 'Em breve';

  @override
  String get wlib_empty_body =>
      'As fichas da Biblioteca BLDR estão sendo preparadas.';

  @override
  String get wlib_error_title => 'Não foi possível carregar a Biblioteca';

  @override
  String get wlib_error_body => 'Verifique sua conexão e tente novamente.';

  @override
  String get wlib_retry => 'Tentar novamente';

  @override
  String get wlib_no_results_title => 'Nenhuma ficha com esses filtros';

  @override
  String get wlib_clear_filters => 'Limpar filtros';

  @override
  String get wlib_dev_badge => 'DEV';

  @override
  String get wlib_card_open_hint => 'Abrir detalhes';

  @override
  String get wlib_filter_title => 'Filtrar fichas';

  @override
  String get wlib_filter_subtitle => 'Refine sua busca';

  @override
  String get wlib_filter_days => 'Dias por semana';

  @override
  String get wlib_filter_goal => 'Objetivo';

  @override
  String get wlib_filter_level => 'Nível';

  @override
  String get wlib_filter_equipment => 'Equipamentos';

  @override
  String get wlib_equipment_all => 'Todos os equipamentos';

  @override
  String get wlib_equipment_gym => 'Academia completa';

  @override
  String get wlib_equipment_home => 'Em casa / equipamentos limitados';

  @override
  String get wlib_filter_clear => 'Limpar';

  @override
  String get wlib_filter_apply => 'Aplicar filtros';

  @override
  String get wlib_close => 'Fechar';

  @override
  String get wlib_no_results_body =>
      'Ajuste ou limpe os filtros para ver mais fichas.';

  @override
  String get wlib_muscle_chest => 'Peito';

  @override
  String get wlib_muscle_back => 'Costas';

  @override
  String get wlib_muscle_shoulders => 'Ombros';

  @override
  String get wlib_muscle_rear_delts => 'Posterior de ombro';

  @override
  String get wlib_muscle_biceps => 'Bíceps';

  @override
  String get wlib_muscle_triceps => 'Tríceps';

  @override
  String get wlib_muscle_forearms => 'Antebraços';

  @override
  String get wlib_muscle_quads => 'Quadríceps';

  @override
  String get wlib_muscle_hamstrings => 'Posteriores';

  @override
  String get wlib_muscle_glutes => 'Glúteos';

  @override
  String get wlib_muscle_calves => 'Panturrilhas';

  @override
  String get wlib_muscle_core => 'Core';

  @override
  String get wlib_muscle_adductors => 'Adutores';

  @override
  String wlib_exercise_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '1 exercício',
    );
    return '$_temp0';
  }

  @override
  String get wlib_how_to_use => 'Como usar essa ficha';

  @override
  String get wlib_add_to_my_workouts => 'Adicionar a Meus Treinos';

  @override
  String get wlib_gif => 'GIF';

  @override
  String get wlib_gif_unavailable => 'Demonstração indisponível';

  @override
  String get wlib_or => 'ou';

  @override
  String get wlib_per_side => '/lado';

  @override
  String wlib_rir(String value) {
    return 'RIR $value';
  }

  @override
  String wlib_warmup_sets(int count) {
    return '+$count aquec.';
  }

  @override
  String wlib_seconds(int value) {
    return '${value}s';
  }

  @override
  String wlib_minutes_short(int value) {
    return '${value}min';
  }

  @override
  String get wlib_muscles_worked => 'Músculos trabalhados';

  @override
  String get wlib_primary => 'Primários';

  @override
  String get wlib_secondary => 'Secundários';

  @override
  String get wlib_open_muscle_map => 'Ver músculos trabalhados';

  @override
  String get wlib_equipment_label_gym => 'Academia';

  @override
  String get wlib_equipment_label_bodyweight => 'Peso corporal';

  @override
  String get wlib_equipment_label_dumbbells => 'Halteres';

  @override
  String get wlib_equipment_label_bands => 'Elásticos';

  @override
  String get wlib_edition_adapted => 'Adaptada';

  @override
  String get wlib_edition_historical => 'Histórica';

  @override
  String get wlib_editions_title => 'Edições';

  @override
  String get wlib_edition_unavailable => 'indisponível';

  @override
  String get wlib_edition_select_hint => 'Trocar edição';

  @override
  String get wlib_edition_adapted_desc =>
      'Ajustada pela BLDR para treino atual.';

  @override
  String get wlib_edition_historical_desc => 'Como documentada na época.';

  @override
  String get wlib_references => 'Referências';

  @override
  String get wlib_source_documented => 'Documentada';

  @override
  String get wlib_source_editorial => 'Reconstrução editorial';

  @override
  String get wlib_source_adaptation => 'Adaptação BLDR';

  @override
  String get wlib_source_unavailable => 'Fonte indisponível';

  @override
  String get wlib_source_primary => 'Fonte primária';

  @override
  String get wlib_source_secondary => 'Fonte secundária';

  @override
  String get wlib_source_editorial_kind => 'Editorial';

  @override
  String get wlib_selected => 'Selecionada';

  @override
  String get wlib_import_added => 'Adicionada';

  @override
  String get wlib_import_add_again => 'Adicionar novamente';

  @override
  String get wlib_import_adding => 'Adicionando…';

  @override
  String get wlib_import_success => 'Ficha adicionada a Meus Treinos';

  @override
  String get wlib_import_error => 'Não foi possível adicionar a ficha';

  @override
  String get wlib_import_dup_title => 'Ficha já adicionada';

  @override
  String get wlib_import_dup_message =>
      'Você já adicionou esta ficha. Adicionar uma nova cópia independente?';

  @override
  String get wlib_import_dup_confirm => 'Adicionar cópia';

  @override
  String get wlib_cancel => 'Cancelar';

  @override
  String get wlib_import_unavailable => 'Edição indisponível';

  @override
  String get wlib_import_incompatible => 'Em breve em Meus Treinos';

  @override
  String get wlib_import_incompatible_hint =>
      'Esta ficha usa recursos que Meus Treinos ainda não suporta.';

  @override
  String get wlib_import_unavailable_hint => 'Selecione uma edição disponível.';

  @override
  String get wlib_added_badge => 'ADICIONADA';

  @override
  String get pv2_title => 'Meu Perfil';

  @override
  String get pv2_followers => 'Seguidores';

  @override
  String get pv2_following => 'Seguindo';

  @override
  String get pv2_unit_workouts => 'treinos';

  @override
  String get pv2_unit_time => 'tempo';

  @override
  String get pv2_unit_days => 'dias';

  @override
  String get pv2_unit_achievements => 'conquistas';

  @override
  String pv2_hours(int n) {
    return '${n}h';
  }

  @override
  String get pv2_progress => 'SEU PROGRESSO';

  @override
  String get pv2_see_all => 'Ver tudo →';

  @override
  String get pv2_weight_30d => 'PESO · ÚLTIMOS 30 DIAS';

  @override
  String pv2_weight_value(String v) {
    return '$v kg';
  }

  @override
  String get pv2_weight_empty => 'Registre seu peso para ver a evolução.';

  @override
  String get pv2_bldr_progression => 'PROGRESSÃO BLDR';

  @override
  String pv2_level(int n) {
    return 'Nível $n';
  }

  @override
  String pv2_rank(int n) {
    return '#$n no ranking';
  }

  @override
  String pv2_xp(String xp) {
    return '$xp XP';
  }

  @override
  String get pv2_achievements => 'CONQUISTAS';

  @override
  String pv2_achievements_count(int a, int b) {
    return '$a/$b →';
  }

  @override
  String get pv2_achievements_empty => 'Suas conquistas aparecem aqui.';

  @override
  String get pv2_consistency => 'CONSISTÊNCIA';

  @override
  String pv2_streak_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return '$_temp0';
  }

  @override
  String pv2_best(int n) {
    return 'Melhor $n';
  }

  @override
  String pv2_best_lower(int n) {
    return 'Melhor $n+';
  }

  @override
  String get pv2_wd_1 => 'S';

  @override
  String get pv2_wd_2 => 'T';

  @override
  String get pv2_wd_3 => 'Q';

  @override
  String get pv2_wd_4 => 'Q';

  @override
  String get pv2_wd_5 => 'S';

  @override
  String get pv2_wd_6 => 'S';

  @override
  String get pv2_wd_7 => 'D';

  @override
  String pv2_day_done(String day) {
    return '$day: treinou';
  }

  @override
  String pv2_day_missed(String day) {
    return '$day: sem treino';
  }

  @override
  String get pv2_edit_label => 'Editar perfil';

  @override
  String get pv2_settings_label => 'Configurações';

  @override
  String get pv2_share_label => 'Compartilhar perfil';

  @override
  String get pv2_load_error => 'Não foi possível carregar seu perfil.';

  @override
  String get pv2_section_error => 'Não foi possível carregar esta seção.';

  @override
  String get pv2_followers_title => 'Seguidores';

  @override
  String get pv2_following_title => 'Seguindo';

  @override
  String get pv2_follow_empty_followers => 'Ninguém segue você ainda.';

  @override
  String get pv2_follow_empty_following => 'Você ainda não segue ninguém.';

  @override
  String get pv2_follow_unavailable => 'Lista indisponível no momento.';

  @override
  String get pv2_share_title => 'Compartilhar perfil';

  @override
  String get pv2_share_card => 'Card do perfil';

  @override
  String get pv2_share_card_sub => 'Imagem com seus números';

  @override
  String get pv2_share_text => 'Convite em texto';

  @override
  String get pv2_share_text_sub => 'Mensagem para chamar amigos';

  @override
  String get pv2_share_message =>
      'Confira meu perfil do BLDR!\n\nJunte-se à comunidade BLDR CLUB!';

  @override
  String pv2_share_subject(String name) {
    return 'Perfil BLDR de $name';
  }

  @override
  String get pv2_share_error => 'Não foi possível gerar o card.';

  @override
  String get pv2_share_preview => 'Prévia do card';

  @override
  String get pv2_share_send => 'COMPARTILHAR';

  @override
  String pv2_card_level(int n) {
    return 'NÍVEL $n';
  }

  @override
  String get pv2_card_footer => 'bldrapp.com.br';

  @override
  String get pv2_edit_title => 'Editar perfil';

  @override
  String get pv2_edit_subtitle => 'Atualize como seu perfil aparece no BLDR';

  @override
  String get pv2_edit_change_photo => 'Alterar foto';

  @override
  String get pv2_edit_photo_camera => 'Tirar foto';

  @override
  String get pv2_edit_photo_gallery => 'Escolher da galeria';

  @override
  String get pv2_edit_photo_remove => 'Remover foto';

  @override
  String get pv2_edit_photo_sub => 'A foto aparece no seu perfil';

  @override
  String get pv2_edit_name => 'Nome';

  @override
  String get pv2_edit_username => 'Username';

  @override
  String get pv2_edit_bio => 'Bio';

  @override
  String get pv2_edit_bio_hint => 'Conte em poucas palavras quem você é';

  @override
  String get pv2_edit_bio_unavailable =>
      'A bio fica disponível após a próxima atualização do servidor.';

  @override
  String pv2_edit_counter(int n, int max) {
    return '$n / $max';
  }

  @override
  String get pv2_edit_username_taken => 'Username já em uso';

  @override
  String get pv2_edit_username_ok => 'Username disponível';

  @override
  String get pv2_edit_username_checking => 'Verificando…';

  @override
  String get pv2_edit_username_invalid =>
      'Use 3 a 30 letras minúsculas, números, ponto ou _';

  @override
  String get pv2_edit_name_invalid => 'Informe um nome com pelo menos 2 letras';

  @override
  String get pv2_edit_info_title => 'PERFIL';

  @override
  String get pv2_edit_info_1 =>
      'Nome e username aparecem no seu perfil público.';

  @override
  String get pv2_edit_info_2 =>
      'Você poderá alterar esses dados novamente quando quiser.';

  @override
  String get pv2_edit_save => 'Salvar alterações';

  @override
  String get pv2_edit_saved => 'Perfil atualizado';

  @override
  String get pv2_edit_discard_title => 'Descartar alterações?';

  @override
  String get pv2_edit_discard_msg =>
      'As alterações que você fez não foram salvas.';

  @override
  String get pv2_edit_discard => 'Descartar';

  @override
  String get pv2_edit_keep => 'Continuar editando';

  @override
  String get pv2_edit_photo_updated => 'Foto atualizada';

  @override
  String get pv2_edit_photo_removed => 'Foto removida';

  @override
  String get pv2_edit_photo_error => 'Não foi possível acessar a foto.';

  @override
  String get pv2_settings_title => 'Configurações';

  @override
  String get pv2_settings_subtitle => 'Sua conta, preferências e conexões';

  @override
  String get pv2_settings_account => 'Conta';

  @override
  String get pv2_settings_preferences => 'Preferências';

  @override
  String get pv2_settings_training => 'Treino';

  @override
  String get pv2_settings_connections => 'Conexões';

  @override
  String get pv2_settings_support => 'Suporte';

  @override
  String get pv2_settings_legal => 'Legal';

  @override
  String get pv2_settings_danger => 'Zona Crítica';

  @override
  String get pv2_settings_plan => 'Plano e assinatura';

  @override
  String get pv2_settings_notifications => 'Notificações';

  @override
  String get pv2_settings_language => 'Idioma';

  @override
  String get pv2_settings_privacy => 'Privacidade';

  @override
  String get pv2_settings_privacy_sub => 'Nome, foto e visibilidade';

  @override
  String get pv2_settings_onboarding => 'Onboarding';

  @override
  String get pv2_settings_onboarding_sub => 'Atualize seu onboarding';

  @override
  String get pv2_settings_goals => 'Metas';

  @override
  String get pv2_settings_goals_sub => 'Peso, calorias e macros';

  @override
  String get pv2_settings_integrations => 'Integrações';

  @override
  String get pv2_settings_report => 'Relatar problema';

  @override
  String get pv2_settings_suggest => 'Sugerir funcionalidade';

  @override
  String get pv2_settings_feedback => 'Enviar feedback';

  @override
  String get pv2_settings_help => 'Central de ajuda';

  @override
  String get pv2_settings_policy => 'Política de Privacidade';

  @override
  String get pv2_settings_terms => 'Termos de Uso';

  @override
  String get pv2_settings_sign_out => 'Sair';

  @override
  String get pv2_settings_delete => 'Excluir conta';

  @override
  String pv2_settings_version(String v) {
    return 'versão $v';
  }

  @override
  String get pv2_settings_free => 'Gratuito';

  @override
  String get pv2_settings_sign_out_title => 'Sair da conta?';

  @override
  String get pv2_settings_sign_out_msg =>
      'Você poderá entrar de novo quando quiser.';

  @override
  String get pv2_settings_delete_title => 'Excluir sua conta?';

  @override
  String get pv2_settings_delete_msg =>
      'Seus dados e seu histórico serão apagados de forma permanente. Assinaturas da App Store precisam ser canceladas nos Ajustes do iPhone.';

  @override
  String get pv2_settings_delete_confirm => 'Continuar';

  @override
  String get pv2_settings_cancel => 'Cancelar';

  @override
  String get pv2_settings_sign_out_error =>
      'Não foi possível sair. Tente de novo.';

  @override
  String get pv2_settings_delete_error =>
      'Não foi possível excluir a conta. Tente de novo.';

  @override
  String get pv2_plan_sheet_title => 'Plano e assinatura';

  @override
  String get pv2_plan_upgrade => 'Assinar o BLDR CLUB';

  @override
  String get pv2_plan_upgrade_sub => 'Treinos, HAVOK e comunidade completos';

  @override
  String get pv2_plan_cancel => 'Cancelar assinatura';

  @override
  String get pv2_plan_cancel_sub => 'Veja como cancelar';

  @override
  String get pv2_plan_cancel_info =>
      'Para cancelar, escreva para contato@bldrapp.com.br. Assinaturas da App Store são canceladas em Ajustes > Apple ID > Assinaturas.';

  @override
  String get pv2_notif_title => 'Notificações';

  @override
  String get pv2_notif_subtitle => 'Escolha quais avisos você quer receber.';

  @override
  String get pv2_notif_all => 'Todas as notificações';

  @override
  String get pv2_notif_all_sub =>
      'Desligar pausa os avisos opcionais e guarda suas escolhas';

  @override
  String get pv2_notif_workout => 'Lembretes de treino';

  @override
  String get pv2_notif_rest => 'Descanso e timers';

  @override
  String get pv2_notif_progress => 'Progresso e conquistas';

  @override
  String get pv2_notif_community => 'Comunidade';

  @override
  String get pv2_notif_hydration => 'Lembretes de Hidratação';

  @override
  String get pv2_notif_havok => 'Havok';

  @override
  String get pv2_notif_system => 'Ajustes do sistema';

  @override
  String get pv2_notif_system_sub => 'Gerencie permissões de notificações';

  @override
  String get pv2_notif_unavailable =>
      'As categorias ficam disponíveis após a próxima atualização do servidor.';

  @override
  String get pv2_notif_blocked =>
      'As notificações estão bloqueadas nos ajustes do aparelho.';

  @override
  String get pv2_notif_open_settings => 'Abrir ajustes';

  @override
  String get pv2_notif_on => 'Ativadas';

  @override
  String get pv2_notif_off => 'Desativadas';

  @override
  String get pv2_lang_title => 'Idioma';

  @override
  String get pv2_lang_subtitle => 'Selecione o idioma usado no BLDR.';

  @override
  String get pv2_integrations_title => 'Integrações';

  @override
  String get pv2_integrations_subtitle => 'Wearables e apps conectados';

  @override
  String get pv2_integrations_whoop_connected =>
      'Conectado · dados sincronizados';

  @override
  String get pv2_integrations_whoop_connect =>
      'Conecte para sincronizar recovery e strain';

  @override
  String get pv2_integrations_disconnect => 'Desconectar';

  @override
  String get pv2_integrations_health_connected =>
      'FC, calorias e treinos sincronizados';

  @override
  String get pv2_integrations_health_connect =>
      'Conecte para sincronizar FC e calorias';

  @override
  String get pv2_integrations_soon => 'Em breve';

  @override
  String get pv2_integrations_others => 'Outros relógios';

  @override
  String get pv2_privacy_title => 'Privacidade';

  @override
  String get pv2_privacy_subtitle => 'Controle o que aparece para a comunidade';

  @override
  String get pv2_help_title => 'Central de ajuda';

  @override
  String get pv2_help_subtitle => 'Fale com o time BLDR';

  @override
  String get pv2_help_email => 'Enviar e-mail';

  @override
  String get pv2_help_email_sub => 'suporte@bldrapp.com.br';

  @override
  String get pv2_help_email_error =>
      'Nenhum app de e-mail disponível. Escreva para suporte@bldrapp.com.br.';

  @override
  String get pv2_saved => 'Preferência salva';

  @override
  String get pv2_goals_subtitle => 'Peso, calorias e macronutrientes';

  @override
  String get pv2_goals_current_sub => 'Registrado em Progresso';

  @override
  String get pv2_goals_target_sub => 'Meta corporal';

  @override
  String get pv2_goals_pace_light => 'Leve';

  @override
  String get pv2_goals_pace_moderate => 'Moderado';

  @override
  String get pv2_goals_pace_aggressive => 'Agressivo';

  @override
  String get pv2_goals_custom_sub => 'Definida por você';

  @override
  String get pv2_goals_edit_target_title => 'Editar peso alvo';

  @override
  String get pv2_goals_edit_target_sub =>
      'Defina o peso que você deseja alcançar.';

  @override
  String get pv2_goals_edit_target_label => 'PESO ALVO';

  @override
  String get pv2_goals_edit_target_help =>
      'Use um valor realista para acompanhar sua evolução.';

  @override
  String get pv2_goals_edit_cal_title => 'Editar meta calórica';

  @override
  String get pv2_goals_edit_cal_sub =>
      'Sua meta atual foi calculada pelo HAVOK.';

  @override
  String get pv2_goals_edit_cal_sub_custom =>
      'Sua meta atual foi definida por você.';

  @override
  String get pv2_goals_edit_cal_label => 'META DIÁRIA';

  @override
  String get pv2_goals_edit_cal_help =>
      'Ao definir uma meta manual, a recomendação do HAVOK será substituída.';

  @override
  String get pv2_goals_use_havok => 'Usar recomendação do HAVOK';

  @override
  String pv2_goals_edit_macro_title(String macro) {
    return 'Editar $macro';
  }

  @override
  String get pv2_goals_edit_macro_sub => 'Quantidade diária em gramas.';

  @override
  String get pv2_goals_edit_macro_label => 'GRAMAS POR DIA';

  @override
  String get pv2_goals_update => 'Atualizar meta';

  @override
  String get pv2_goals_invalid => 'Informe um valor válido.';

  @override
  String get pv2_goals_discard_title => 'Descartar alterações?';

  @override
  String get pv2_goals_discard_msg => 'Suas metas não foram salvas.';

  @override
  String get pv2_goals_discard => 'Descartar';

  @override
  String get pv2_goals_keep => 'Continuar editando';

  @override
  String get pv2_privacy_nickname_title => 'Usar apelido';

  @override
  String get pv2_privacy_nickname_sub => 'Exibe seu apelido em vez do nome';

  @override
  String get pv2_privacy_nickname_label => 'Apelido';

  @override
  String get pv2_privacy_photo_squad => 'Visível só para o seu squad';

  @override
  String get pv2_privacy_feed_on => 'Suas atividades aparecem para outros';

  @override
  String get pv2_privacy_feed_off => 'Suas atividades não aparecem para outros';

  @override
  String get pv2_privacy_ranking_off => 'Não aparece no ranking geral';

  @override
  String get pv2_privacy_policy_link => 'Ver política de privacidade →';

  @override
  String get pv2_privacy_discard => 'Descartar alterações?';

  @override
  String get pv2_privacy_discard_body =>
      'As alterações de privacidade não foram salvas.';

  @override
  String get pv2_privacy_discard_cta => 'DESCARTAR';

  @override
  String get pv2_privacy_keep_cta => 'CONTINUAR EDITANDO';

  @override
  String get pv2_privacy_nickname_invalid =>
      'Use de 2 a 20 caracteres no apelido.';

  @override
  String get pv2_privacy_section_data => 'Seus dados';

  @override
  String get pv2_privacy_header_sub => 'Controle como você aparece no BLDR';

  @override
  String get pv2_integrations_garmin_connect =>
      'Conecte para receber suas atividades';

  @override
  String get pv2_integrations_garmin_connected =>
      'Conectado · atividades recebidas';

  @override
  String get pv2_integrations_garmin_reauth =>
      'Reconecte para continuar recebendo';

  @override
  String get pv2_integrations_garmin_disconnect_title => 'Desconectar Garmin?';

  @override
  String get pv2_integrations_garmin_disconnect_body =>
      'O BLDR deixa de receber suas atividades e o acesso é revogado na Garmin. Atividades já confirmadas continuam no seu histórico.';

  @override
  String get pv2_integrations_garmin_connected_toast => 'Garmin conectado';

  @override
  String get pv2_integrations_cancel => 'Cancelar';

  @override
  String get pv2_settings_delete_msg_base =>
      'Seus dados e seu histórico serão apagados de forma permanente.';

  @override
  String get pv2_settings_delete_notice_stripe =>
      'Sua assinatura BLDR Club paga pelo site será cancelada junto com a conta.';

  @override
  String get pv2_settings_delete_notice_ios =>
      'A assinatura da App Store não é cancelada automaticamente: cancele em Ajustes > seu nome > Assinaturas.';

  @override
  String get pv2_settings_delete_notice_android =>
      'A assinatura do Google Play não é cancelada automaticamente: cancele no app Play Store > Pagamentos e assinaturas.';

  @override
  String get pv2_settings_reauth_title => 'Confirme sua identidade';

  @override
  String get pv2_settings_reauth_body =>
      'Por segurança, digite sua senha para excluir a conta.';

  @override
  String get pv2_settings_reauth_password => 'Senha';

  @override
  String get pv2_settings_reauth_confirm => 'Confirmar exclusão';

  @override
  String get pv2_int_subtitle => 'Conecte seus dados de saúde e performance';

  @override
  String get pv2_int_connected_section => 'CONECTADAS';

  @override
  String get pv2_int_available_section => 'DISPONÍVEIS';

  @override
  String get pv2_int_sync_section => 'SINCRONIZAÇÃO';

  @override
  String get pv2_int_wearables => 'Wearables';

  @override
  String get pv2_int_wearables_sub => 'Dispositivos e fontes compatíveis';

  @override
  String get pv2_int_configure => 'Configurar';

  @override
  String get pv2_int_sync_title => 'Sincronização de dados';

  @override
  String get pv2_int_sync_now => 'Sincronizar agora';

  @override
  String get pv2_int_sync_never => 'Nenhuma sincronização registrada';

  @override
  String pv2_int_sync_ago(String time) {
    return 'Última sincronização $time';
  }

  @override
  String get pv2_int_sync_done => 'Dados sincronizados';

  @override
  String get pv2_int_helper1 =>
      'O BLDR usa somente os dados autorizados por você.';

  @override
  String get pv2_int_helper2 =>
      'Permissões podem ser alteradas a qualquer momento.';

  @override
  String get pv2_int_load_error => 'Não foi possível carregar as integrações.';

  @override
  String get pv2_int_retry => 'Tentar novamente';

  @override
  String get pv2_wear_subtitle =>
      'Conecte dispositivos e fontes compatíveis ao BLDR';

  @override
  String get pv2_wear_helper1 =>
      'A disponibilidade pode variar conforme o dispositivo e';

  @override
  String get pv2_wear_helper2 => 'as permissões concedidas ao BLDR.';

  @override
  String get pv2_wear_desc_whoop => 'Recovery, strain, sono e atividades';

  @override
  String get pv2_wear_desc_health => 'Atividade, saúde e treinos';

  @override
  String get pv2_wear_desc_garmin => 'Atividade, treinos e métricas de saúde';

  @override
  String get pv2_wear_desc_polar =>
      'Treinos, frequência cardíaca e recuperação';

  @override
  String get pv2_wear_desc_coros => 'Treinos, corrida e dados de performance';

  @override
  String get pv2_wear_desc_fitbit =>
      'Atividade diária, sono e frequência cardíaca';

  @override
  String get pv2_wear_state_connected => 'Conectado';

  @override
  String get pv2_wear_state_disconnected => 'Desconectado';

  @override
  String get pv2_wear_state_reauth => 'Autorização expirada';

  @override
  String get pv2_wear_state_partial => 'Permissões parciais';

  @override
  String get pv2_wear_state_setup => 'Configuração pendente';

  @override
  String get pv2_wear_state_unavailable => 'Indisponível neste aparelho';

  @override
  String get pv2_wear_state_soon => 'Em breve';

  @override
  String get pv2_wear_state_error => 'Erro ao verificar';

  @override
  String get pv2_wear_state_health_on => 'Acesso permitido';

  @override
  String get pv2_wear_connect => 'Conectar';

  @override
  String get pv2_wear_manage_sub =>
      'Gerencie sua conexão e os dados sincronizados';

  @override
  String get pv2_wear_data_section => 'DADOS SINCRONIZADOS';

  @override
  String get pv2_wear_connection_section => 'CONEXÃO';

  @override
  String get pv2_wear_permissions_section => 'PERMISSÕES';

  @override
  String get pv2_wear_data_recovery => 'Recovery';

  @override
  String get pv2_wear_data_recovery_sub => 'Recuperação diária';

  @override
  String get pv2_wear_data_strain => 'Strain';

  @override
  String get pv2_wear_data_strain_sub => 'Carga e esforço';

  @override
  String get pv2_wear_data_sleep => 'Sono';

  @override
  String get pv2_wear_data_sleep_sub => 'Duração e qualidade';

  @override
  String get pv2_wear_data_hr => 'Frequência cardíaca';

  @override
  String get pv2_wear_data_hr_sub => 'FC e métricas relacionadas';

  @override
  String get pv2_wear_data_activities => 'Atividades';

  @override
  String get pv2_wear_data_activities_sub => 'Treinos e atividades registradas';

  @override
  String get pv2_wear_data_energy => 'Calorias ativas';

  @override
  String get pv2_wear_data_energy_sub => 'Gravadas no app Saúde';

  @override
  String pv2_wear_disconnect(String name) {
    return 'Desconectar $name';
  }

  @override
  String pv2_wear_reconnect(String name) {
    return 'Reconectar $name';
  }

  @override
  String pv2_wear_connect_name(String name) {
    return 'Conectar $name';
  }

  @override
  String pv2_wear_disconnect_title(String name) {
    return 'Desconectar $name?';
  }

  @override
  String get pv2_wear_disconnect_whoop_body =>
      'O BLDR deixa de sincronizar seus dados do WHOOP. Dados já sincronizados continuam no seu histórico.';

  @override
  String get pv2_wear_push_note =>
      'A Garmin envia suas atividades automaticamente após cada sincronização do relógio.';

  @override
  String get pv2_wear_setup_note =>
      'A integração está pronta no BLDR e aguarda a liberação da Garmin. Você poderá conectar assim que estiver disponível.';

  @override
  String get pv2_wear_partial_note =>
      'Permita o compartilhamento de atividades na Garmin para que o BLDR receba seus treinos.';

  @override
  String get pv2_wear_soon_note => 'Esta integração ainda não está disponível.';

  @override
  String get pv2_wear_health_read_note =>
      'O iOS não informa ao BLDR se a leitura foi permitida. Se algum dado não aparecer, confira em Ajustes > Saúde > Acesso a Dados.';

  @override
  String get pv2_wear_health_allow => 'Permitir acesso ao Apple Health';

  @override
  String get pv2_wear_health_manage => 'Gerenciar permissões';

  @override
  String get pv2_wear_health_manage_sub =>
      'Para parar de compartilhar, desative o acesso do BLDR em Ajustes > Saúde.';

  @override
  String get pv2_wear_unknown => 'Não informado pelo iOS';

  @override
  String get pv2_wear_action_error =>
      'Não foi possível concluir. Tente novamente.';

  @override
  String get pv2_planv2_title => 'Plano e assinatura';

  @override
  String get pv2_planv2_subtitle => 'Gerencie seu acesso ao BLDR';

  @override
  String get pv2_planv2_current => 'PLANO ATUAL';

  @override
  String get pv2_planv2_free_name => 'BLDR Free';

  @override
  String get pv2_planv2_club_name => 'BLDR CLUB';

  @override
  String get pv2_planv2_state_free => 'Plano gratuito';

  @override
  String get pv2_planv2_state_active => 'Plano ativo';

  @override
  String get pv2_planv2_state_trial => 'Período de teste';

  @override
  String get pv2_planv2_state_canceled =>
      'Cancelado · acesso até o fim do período';

  @override
  String get pv2_planv2_state_expired => 'Assinatura expirada';

  @override
  String get pv2_planv2_state_billing => 'Problema na cobrança';

  @override
  String get pv2_planv2_badge_active => 'ATIVO';

  @override
  String get pv2_planv2_badge_trial => 'TESTE';

  @override
  String get pv2_planv2_badge_canceled => 'CANCELADO';

  @override
  String get pv2_planv2_badge_expired => 'EXPIRADO';

  @override
  String get pv2_planv2_badge_billing => 'PENDENTE';

  @override
  String get pv2_planv2_badge_free => 'FREE';

  @override
  String get pv2_planv2_renewal => 'Renovação';

  @override
  String get pv2_planv2_monthly => 'Mensal';

  @override
  String get pv2_planv2_annual => 'Anual';

  @override
  String get pv2_planv2_next_charge => 'Próxima cobrança';

  @override
  String get pv2_planv2_access_until => 'Acesso até';

  @override
  String get pv2_planv2_trial_until => 'Teste termina em';

  @override
  String get pv2_planv2_benefits => 'SEU PLANO';

  @override
  String get pv2_planv2_benefits_club => 'O BLDR CLUB INCLUI';

  @override
  String get pv2_planv2_b1 => 'Acesso completo ao BLDR CLUB';

  @override
  String get pv2_planv2_b1_sub => 'Treinos e experiências premium';

  @override
  String get pv2_planv2_b2 => 'HAVOK com contexto avançado';

  @override
  String get pv2_planv2_b2_sub => 'Análises e recomendações personalizadas';

  @override
  String get pv2_planv2_b3 => 'Comunidade BLDR';

  @override
  String get pv2_planv2_b3_sub => 'Ranking, desafios e recursos sociais';

  @override
  String get pv2_planv2_subscription => 'ASSINATURA';

  @override
  String get pv2_planv2_manage => 'Gerenciar assinatura';

  @override
  String get pv2_planv2_manage_sub => 'Cobrança, renovação e cancelamento';

  @override
  String get pv2_planv2_upgrade => 'Assinar o BLDR CLUB';

  @override
  String get pv2_planv2_upgrade_sub => 'Treinos, HAVOK e comunidade completos';

  @override
  String get pv2_planv2_restore => 'Restaurar compras';

  @override
  String get pv2_planv2_restore_sub => 'Recupere uma assinatura feita na loja';

  @override
  String get pv2_planv2_restore_ok => 'Assinatura restaurada';

  @override
  String get pv2_planv2_restore_none => 'Nenhuma assinatura ativa encontrada';

  @override
  String get pv2_planv2_info1 =>
      'A assinatura é gerenciada pela loja onde foi contratada.';

  @override
  String get pv2_planv2_info2 =>
      'Você mantém seus dados mesmo ao cancelar o plano.';

  @override
  String get pv2_planv2_billing_note =>
      'Atualize a forma de pagamento para manter o acesso.';

  @override
  String get pv2_planv2_unavailable => 'Indisponível';

  @override
  String get pv2_planv2_error => 'Não foi possível carregar sua assinatura.';

  @override
  String get pv2_planv2_manage_store => 'Abrir assinaturas da loja';

  @override
  String get pv2_planv2_manage_store_sub =>
      'Cobrança, renovação e cancelamento na loja';

  @override
  String get paywall_already_subscribed =>
      'Você já tem uma assinatura BLDR CLUB ativa. Veja em Configurações › Plano e assinatura.';

  @override
  String get paywall_already_subscribed_stripe =>
      'Sua assinatura BLDR CLUB pelo site continua ativa. Gerencie ou cancele em Configurações › Plano e assinatura; depois do fim do período, você poderá assinar pela loja.';

  @override
  String get paywall_eligibility_check_failed =>
      'Não foi possível confirmar sua assinatura agora. Tente novamente em instantes.';

  @override
  String get pv2_wear_health_expand => 'Ampliar acesso';

  @override
  String get pv2_wear_health_expand_sub =>
      'Escolha outros dados do app Saúde que o BLDR pode ler.';

  @override
  String get pv2_health_expand_title => 'Ampliar acesso';

  @override
  String get pv2_health_expand_sub =>
      'Escolha um grupo. O iOS mostra a permissão de cada dado, e você liga só o que quiser.';

  @override
  String get pv2_health_expand_sleep => 'Sono e recuperação';

  @override
  String get pv2_health_expand_sleep_sub =>
      'Sono, HRV, FC de repouso, respiração e SpO₂, para acompanhar sua recuperação.';

  @override
  String get pv2_health_expand_body => 'Composição corporal';

  @override
  String get pv2_health_expand_body_sub =>
      'Peso, altura, IMC, % de gordura e massa magra, para acompanhar sua evolução.';

  @override
  String get pv2_health_expand_activity => 'Atividade';

  @override
  String get pv2_health_expand_activity_sub =>
      'Passos, distâncias, minutos de exercício e escadas, para ver sua atividade do dia.';

  @override
  String get pv2_health_expand_done =>
      'Pedido enviado. Para revisar, acesse Ajustes > Saúde > Acesso a Dados e Dispositivos > BLDR.';

  @override
  String get pv2_report_subtitle =>
      'Conte o que aconteceu para podermos investigar.';

  @override
  String get pv2_report_category => 'Categoria';

  @override
  String get pv2_report_category_hint => 'Selecione uma categoria';

  @override
  String get pv2_report_cat_problem => 'Relatar problema';

  @override
  String get pv2_report_cat_suggestion => 'Enviar sugestão';

  @override
  String get pv2_report_cat_general => 'Feedback geral';

  @override
  String get pv2_report_description => 'Descrição';

  @override
  String get pv2_report_description_hint => 'Descreva o problema…';

  @override
  String get pv2_report_description_required => 'Descreva sua solicitação.';

  @override
  String get pv2_report_attach => 'Anexar captura de tela (opcional)';

  @override
  String get pv2_report_attach_remove => 'Remover anexo';

  @override
  String get pv2_report_attach_error => 'Não foi possível carregar a imagem.';

  @override
  String get pv2_report_submit => 'Enviar relatório';

  @override
  String get pv2_report_sending => 'Enviando…';

  @override
  String get pv2_report_error =>
      'Não foi possível enviar agora. Tente novamente.';

  @override
  String pv2_report_sent(String protocolo) {
    return 'Recebemos sua mensagem. Protocolo $protocolo.';
  }

  @override
  String get auth2_back => 'Voltar';

  @override
  String get auth2_login_title => 'Bem-vindo de volta';

  @override
  String get auth2_login_subtitle => 'Entre para continuar sua jornada.';

  @override
  String get auth2_apple => 'Continuar com a Apple';

  @override
  String get auth2_google => 'Fazer login com o Google';

  @override
  String get auth2_or => 'ou';

  @override
  String get auth2_email_label => 'E-mail';

  @override
  String get auth2_email_hint => 'seu@email.com';

  @override
  String get auth2_password_label => 'Senha';

  @override
  String get auth2_password_hint => '••••••••';

  @override
  String get auth2_show_password => 'Mostrar senha';

  @override
  String get auth2_hide_password => 'Ocultar senha';

  @override
  String get auth2_forgot => 'Esqueci minha senha';

  @override
  String get auth2_login_cta => 'Entrar';

  @override
  String get auth2_no_account => 'Ainda não tem uma conta?';

  @override
  String get auth2_create_account => 'Criar conta';

  @override
  String get auth2_login_legal_prefix => 'Ao continuar, você concorda com os';

  @override
  String get auth2_signup_legal_prefix => 'Li e concordo com os';

  @override
  String get auth2_terms => 'Termos de Uso';

  @override
  String get auth2_and => 'e a';

  @override
  String get auth2_privacy => 'Política de Privacidade';

  @override
  String get auth2_legal_suffix => '.';

  @override
  String get auth2_link_error => 'Não foi possível abrir o link.';

  @override
  String get auth2_email_invalid => 'Informe um e-mail válido.';

  @override
  String get auth2_password_required => 'Informe sua senha.';

  @override
  String get auth2_name_invalid => 'Informe um nome com pelo menos 2 letras.';

  @override
  String get auth2_username_invalid =>
      '3 a 30 caracteres: letras minúsculas, números, ponto ou _.';

  @override
  String get auth2_password_weak => 'A senha não atende aos requisitos.';

  @override
  String get auth2_password_mismatch => 'As senhas não coincidem.';

  @override
  String get auth2_terms_required =>
      'Aceite os Termos de Uso e a Política de Privacidade para continuar.';

  @override
  String get auth2_apple_canceled => 'Login com a Apple cancelado.';

  @override
  String get auth2_signup_title => 'Crie sua conta';

  @override
  String get auth2_signup_subtitle => 'Defina seus dados de acesso ao BLDR.';

  @override
  String get auth2_name_label => 'Nome';

  @override
  String get auth2_name_hint => 'Seu nome';

  @override
  String get auth2_username_label => 'Username';

  @override
  String get auth2_username_hint => 'seuusername';

  @override
  String get auth2_username_helper =>
      'Será como outros usuários encontrarão você no BLDR.';

  @override
  String get auth2_confirm_password_label => 'Confirmar senha';

  @override
  String get auth2_req_length => '8+ caracteres';

  @override
  String get auth2_req_upper => '1 letra maiúscula';

  @override
  String get auth2_req_digit => '1 número';

  @override
  String get auth2_signup_cta => 'Criar conta';

  @override
  String get auth2_have_account => 'Já possui uma conta?';

  @override
  String get auth2_login_link => 'Entrar';

  @override
  String get auth2_verify_eyebrow => 'Verifique seu e-mail';

  @override
  String get auth2_verify_title => 'Confirme seu e-mail';

  @override
  String get auth2_verify_subtitle =>
      'Enviamos um código de 6 dígitos para confirmar que este e-mail é seu.';

  @override
  String get auth2_verify_cta => 'Confirmar e-mail';

  @override
  String get auth2_resend_prompt => 'Não recebeu?';

  @override
  String get auth2_resend_action => 'Reenviar código';

  @override
  String get auth2_wrong_email_prompt => 'E-mail incorreto?';

  @override
  String get auth2_wrong_email_action => 'Alterar e-mail';

  @override
  String get auth2_code_resent => 'Código reenviado.';

  @override
  String get auth2_code_invalid => 'Código inválido ou expirado.';

  @override
  String get auth2_code_incomplete => 'Digite os 6 dígitos do código.';

  @override
  String get auth2_email_verified => 'E-mail confirmado.';

  @override
  String get auth2_username_taken =>
      'Esse username já está em uso. Você pode escolher outro no seu perfil.';

  @override
  String get auth2_forgot_eyebrow => 'Recuperar senha';

  @override
  String get auth2_forgot_title => 'Recupere sua senha';

  @override
  String get auth2_forgot_subtitle =>
      'Informe o e-mail da sua conta. Enviaremos um código de verificação para você.';

  @override
  String get auth2_forgot_cta => 'Enviar código';

  @override
  String get auth2_remember_prompt => 'Lembrou sua senha?';

  @override
  String get auth2_back_to_login => 'Voltar ao login';

  @override
  String get auth2_code_eyebrow => 'Verificação';

  @override
  String get auth2_code_title => 'Digite o código';

  @override
  String get auth2_code_subtitle =>
      'Enviamos um código de 6 dígitos para seu e-mail.';

  @override
  String get auth2_code_cta => 'Verificar código';

  @override
  String get auth2_newpass_eyebrow => 'Nova senha';

  @override
  String get auth2_newpass_title => 'Crie uma nova senha';

  @override
  String get auth2_newpass_subtitle =>
      'Escolha uma senha diferente da anterior para proteger sua conta.';

  @override
  String get auth2_newpass_label => 'Nova senha';

  @override
  String get auth2_newpass_cta => 'Alterar senha';

  @override
  String get auth2_newpass_success => 'Senha alterada.';

  @override
  String get auth2_recovery_expired =>
      'Sua sessão de recuperação expirou. Solicite um novo código.';

  @override
  String auth2_resend_in(String time) {
    return 'Reenviar em $time';
  }

  @override
  String get auth2_username_not_applied =>
      'Não foi possível usar o username escolhido. Você pode definir um no seu perfil.';

  @override
  String get auth2_apple_manual_title => 'Desconecte o BLDR da Apple';

  @override
  String get auth2_apple_manual_body =>
      'Sua conta foi excluída. Para remover também o acesso do BLDR ao seu Apple ID, abra Ajustes > [seu nome] > Iniciar Sessão com a Apple > BLDR e toque em Parar de usar o ID Apple.';

  @override
  String get auth2_apple_manual_ok => 'ENTENDI';

  @override
  String get auth2_apple_authorize_title => 'Desconectar o Apple ID';

  @override
  String get auth2_apple_authorize_body =>
      'Sua conta tem o Apple ID vinculado. Confirme com a Apple para o BLDR revogar esse acesso junto com a exclusão.';

  @override
  String get auth2_apple_authorize_confirm => 'CONTINUAR COM A APPLE';

  @override
  String get auth2_apple_authorize_skip => 'Pular';

  @override
  String get workout_unavailable_title => 'Treino indisponível';

  @override
  String get workout_unavailable_body =>
      'O treino planejado não está mais disponível.';

  @override
  String get workout_unavailable_cta => 'AJUSTAR PLANEJAMENTO';

  @override
  String get workout_unavailable_tag => 'Indisponível';

  @override
  String get workout_delete_linked_title => 'Excluir treino?';

  @override
  String workout_delete_linked_body(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return 'Este treino está em $_temp0 do seu planejamento semanal. Ao excluí-lo, esses dias ficarão como “Treino indisponível” até você ajustar o planejamento. Seu histórico não é alterado.';
  }

  @override
  String get workout_delete_linked_confirm => 'Excluir treino';

  @override
  String get garmin_connect_name => 'Garmin Connect™';

  @override
  String garmin_status_updated_at(String time) {
    return 'Dados Garmin · atualizado às $time';
  }

  @override
  String garmin_status_updated_on(String date, String time) {
    return 'Dados Garmin · atualizado em $date, $time';
  }

  @override
  String get garmin_status_awaiting =>
      'Aguardando a primeira sincronização da Garmin';

  @override
  String garmin_status_stale(String date) {
    return 'Última sincronização Garmin: $date';
  }

  @override
  String get garmin_status_reauth => 'Reconecte sua conta Garmin Connect™';

  @override
  String get garmin_status_permissions =>
      'Ative o compartilhamento no Garmin Connect™';

  @override
  String get garmin_status_error => 'Dados Garmin indisponíveis no momento';

  @override
  String get garmin_ai_section => 'HAVOK E DADOS GARMIN';

  @override
  String get garmin_ai_allow => 'Permitir que o HAVOK use dados Garmin';

  @override
  String get garmin_ai_allow_sub =>
      'Desativado. A integração Garmin funciona normalmente sem isso.';

  @override
  String get garmin_ai_on => 'HAVOK autorizado a usar dados Garmin';

  @override
  String get garmin_ai_on_sub =>
      'Ativado. Toque para revogar a qualquer momento.';

  @override
  String get garmin_ai_unavailable_sub =>
      'Disponível após a liberação da Garmin. Você poderá autorizar aqui.';

  @override
  String get garmin_ai_sheet_title => 'HAVOK e seus dados Garmin';

  @override
  String get garmin_ai_sheet_data =>
      'Dados usados: sono (Sleep Score e duração), Body Battery, nível de estresse, FC de repouso, passos e resumos de atividades. Nada de GPS.';

  @override
  String get garmin_ai_sheet_purpose =>
      'Finalidade: o HAVOK, assistente de IA do BLDR, usa esses dados só para responder às suas perguntas com orientações de treino e bem-estar. Não é diagnóstico médico.';

  @override
  String get garmin_ai_sheet_how =>
      'Como funciona: o BLDR calcula médias e tendências e envia ao modelo apenas o resumo necessário para cada pergunta. Seus dados Garmin não treinam nem melhoram modelos de IA e não viram memória do HAVOK.';

  @override
  String get garmin_ai_sheet_third =>
      'Terceiros: o modelo é operado pela Anthropic (EUA), como processador do BLDR, sem uso para treinamento.';

  @override
  String get garmin_ai_sheet_revoke =>
      'Revogação: desative aqui a qualquer momento. O HAVOK para de acessar seus dados Garmin na hora; a integração Garmin continua funcionando.';

  @override
  String get garmin_ai_accept => 'AUTORIZAR';

  @override
  String get garmin_ai_revoke_title => 'Revogar autorização do HAVOK?';

  @override
  String get garmin_ai_revoke_body =>
      'O HAVOK deixará de usar seus dados Garmin imediatamente. Sua conexão Garmin e o card na Home continuam.';

  @override
  String get garmin_ai_revoke => 'Revogar';

  @override
  String get garmin_ai_saved => 'Autorização salva.';

  @override
  String get garmin_ai_revoked => 'Autorização revogada.';

  @override
  String get havok_memory_load_error =>
      'Não foi possível carregar as memórias.';

  @override
  String get havok_memory_retry => 'Tentar de novo';

  @override
  String get havok_memory_write_error =>
      'Não foi possível salvar a alteração. Tente de novo.';

  @override
  String get havok_mem_training_time => 'Horário de treino';

  @override
  String get havok_mem_music => 'Música durante o treino';

  @override
  String get havok_mem_equipment => 'Equipamentos';

  @override
  String get havok_mem_location => 'Local de treino';

  @override
  String get havok_mem_diet => 'Alimentação';

  @override
  String get havok_mem_communication => 'Comunicação';

  @override
  String get havok_mem_goal => 'Objetivo';

  @override
  String get havok_mem_routine => 'Rotina';

  @override
  String get havok_mem_training_preference => 'Treino';

  @override
  String get havok_mem_preference => 'Preferência';

  @override
  String get havok_mem_constraint => 'Restrição';

  @override
  String get havok_mem_other => 'Outros';

  @override
  String get havok_new_conversation => 'Nova conversa';

  @override
  String get havok_new_conversation_error =>
      'Não foi possível iniciar uma nova conversa.';

  @override
  String get garmin_internal_section => 'Análises do HAVOK';

  @override
  String get garmin_internal_allow => 'Permitir análises no HAVOK';

  @override
  String get garmin_internal_allow_sub =>
      'O BLDR calcula seus dados Garmin internamente, sem IA externa.';

  @override
  String get garmin_internal_on => 'Análises no HAVOK ativadas';

  @override
  String get garmin_internal_sheet_title => 'Análises Garmin no HAVOK';

  @override
  String get garmin_internal_sheet_data =>
      'Dados: sono, Body Battery, FC de repouso, estresse, passos e atividades dos últimos 7 dias.';

  @override
  String get garmin_internal_sheet_how =>
      'Como: o BLDR Analytics Engine calcula médias e tendências nos servidores do BLDR e o HAVOK mostra o resultado em um card.';

  @override
  String get garmin_internal_sheet_no_ai =>
      'Seus dados Garmin não são enviados a nenhum fornecedor de IA, nem usados para treinar modelos.';

  @override
  String get garmin_internal_revoke_title =>
      'Desativar análises Garmin no HAVOK?';

  @override
  String get garmin_internal_revoke_body =>
      'O HAVOK deixa de mostrar resumos com seus dados Garmin. A conexão com a Garmin continua.';

  @override
  String get havok_garmin_sleep_score => 'Sleep Score';

  @override
  String get havok_garmin_sleep_duration => 'Sono';

  @override
  String get havok_garmin_body_battery => 'Body Battery';

  @override
  String get havok_garmin_resting_hr => 'FC de repouso';

  @override
  String get havok_garmin_stress => 'Estresse médio';

  @override
  String get havok_garmin_steps => 'Passos/dia';

  @override
  String havok_garmin_period(int days) {
    return 'Média dos últimos $days dias';
  }

  @override
  String havok_garmin_activities(int count, int minutes) {
    return '$count atividades · $minutes min';
  }

  @override
  String get havok_garmin_corr_sleep_battery =>
      'Sono e Body Battery variaram juntos no período (correlação, não causa).';

  @override
  String get havok_garmin_corr_stress_sleep =>
      'Estresse e Sleep Score variaram em sentidos opostos no período (correlação, não causa).';

  @override
  String get havok_garmin_computed_by =>
      'Calculado pelo BLDR Analytics · sem IA externa';

  @override
  String get sport2_tagline => 'SEU ESPORTE. SEU RITMO.';

  @override
  String get sport2_hub_subtitle => 'Tudo pronto para sua próxima atividade.';

  @override
  String get sport2_outdoor_label => 'ATIVIDADE AO AR LIVRE';

  @override
  String get sport2_run_caption => 'Corrida, caminhada e ciclismo';

  @override
  String get sport2_kind_run => 'Corrida';

  @override
  String get sport2_kind_walk => 'Caminhada';

  @override
  String get sport2_kind_ride => 'Ciclismo';

  @override
  String get sport2_kind_rounds => 'Round Timer';

  @override
  String get sport2_kind_match => 'Match Tracker';

  @override
  String get sport2_start_run => 'Iniciar corrida';

  @override
  String get sport2_start_walk => 'Iniciar caminhada';

  @override
  String get sport2_start_ride => 'Iniciar pedalada';

  @override
  String get sport2_modality_choose => 'Escolher modalidade';

  @override
  String get sport2_modality_sheet_title => 'Modalidade';

  @override
  String get sport2_more_sports => 'Mais esportes';

  @override
  String get sport2_explore => 'Explore';

  @override
  String get sport2_round_caption => 'Combate e intervalos';

  @override
  String get sport2_match_caption => 'Placar e partidas';

  @override
  String get sport2_your_activities => 'Suas atividades';

  @override
  String get sport2_your_activities_caption =>
      'Acompanhe seus registros esportivos.';

  @override
  String get sport2_explore_more => 'Explore mais';

  @override
  String get sport2_agenda => 'Agenda';

  @override
  String get sport2_agenda_caption => 'Planeje atividades';

  @override
  String get sport2_routes => 'Rotas';

  @override
  String get sport2_routes_caption => 'Seus percursos';

  @override
  String get sport2_stats => 'Estatísticas';

  @override
  String get sport2_stats_caption => 'Veja sua evolução';

  @override
  String get sport2_back => 'Voltar';

  @override
  String get sport2_activities_title => 'Suas atividades';

  @override
  String get sport2_activities_subtitle => 'Seu histórico de performance';

  @override
  String get sport2_last_30_days => 'Últimos 30 dias';

  @override
  String get sport2_sessions => 'Sessões';

  @override
  String get sport2_distance => 'Distância';

  @override
  String get sport2_time => 'Tempo';

  @override
  String get sport2_filter_by => 'Filtrar por modalidade';

  @override
  String get sport2_filter_all => 'Todas';

  @override
  String get sport2_filter_timer => 'Timer';

  @override
  String get sport2_filter_match => 'Match';

  @override
  String get sport2_recent => 'Recentes';

  @override
  String get sport2_see_all => 'Ver tudo';

  @override
  String get sport2_show_less => 'Ver menos';

  @override
  String get sport2_load_more => 'Carregar mais';

  @override
  String get sport2_today => 'Hoje';

  @override
  String get sport2_yesterday => 'Ontem';

  @override
  String get sport2_status_done_f => 'Concluída';

  @override
  String get sport2_status_done_m => 'Concluído';

  @override
  String sport2_rounds_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String sport2_work_seconds(String value) {
    return '$value de trabalho';
  }

  @override
  String sport2_intensity(int value) {
    return 'Intensidade $value/10';
  }

  @override
  String get sport2_result_win => 'Vitória';

  @override
  String get sport2_result_loss => 'Derrota';

  @override
  String get sport2_result_draw => 'Empate';

  @override
  String get sport2_activities_empty =>
      'Nenhuma atividade registrada ainda. Comece pelo BLDR RUN, Round Timer ou Match Tracker.';

  @override
  String get sport2_activities_filter_empty =>
      'Nenhuma atividade desta modalidade.';

  @override
  String get sport2_search_hint => 'Buscar atividades';

  @override
  String get sport2_load_error => 'Não foi possível carregar suas atividades.';

  @override
  String get sport2_retry => 'Tentar novamente';

  @override
  String get sport2_delete_activity => 'Excluir atividade';

  @override
  String get sport2_delete_activity_body =>
      'A atividade será removida do seu histórico. Isso não pode ser desfeito.';

  @override
  String get sport2_deleted => 'Atividade excluída.';

  @override
  String get sport2_delete_error => 'Não foi possível excluir a atividade.';

  @override
  String get sport2_cancel => 'Cancelar';

  @override
  String get sport2_delete => 'Excluir';

  @override
  String get sport2_evolution_title => 'Evolução';

  @override
  String get sport2_evolution_subtitle => 'Seu desempenho nos esportes';

  @override
  String get sport2_period_7d => '7D';

  @override
  String get sport2_period_30d => '30D';

  @override
  String get sport2_period_90d => '90D';

  @override
  String get sport2_period_1y => '1A';

  @override
  String get sport2_active_time => 'Tempo ativo';

  @override
  String get sport2_avg_pace => 'Pace médio';

  @override
  String get sport2_distance_chart => 'Distância percorrida';

  @override
  String sport2_chart_last_days(int count) {
    return 'Últimos $count dias';
  }

  @override
  String sport2_chart_last_weeks(int count) {
    return 'Últimas $count semanas';
  }

  @override
  String sport2_chart_last_months(int count) {
    return 'Últimos $count meses';
  }

  @override
  String sport2_week_short(int n) {
    return 'Sem $n';
  }

  @override
  String get sport2_by_sport => 'Atividade por esporte';

  @override
  String sport2_sessions_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões',
      one: '1 sessão',
      zero: '0 sessões',
    );
    return '$_temp0';
  }

  @override
  String sport2_vs_previous(String delta) {
    return '$delta sessões vs. período anterior';
  }

  @override
  String get sport2_evolution_empty =>
      'Sem atividades neste período. Suas métricas aparecem aqui assim que você registrar uma atividade.';

  @override
  String get sport2_no_data => '—';

  @override
  String get sport2_speed_avg => 'Velocidade média';

  @override
  String get sport2_share_title_run => 'Compartilhar corrida';

  @override
  String get sport2_share_title_walk => 'Compartilhar caminhada';

  @override
  String get sport2_share_title_ride => 'Compartilhar pedalada';

  @override
  String get sport2_share_title_rounds => 'Compartilhar Round Timer';

  @override
  String get sport2_share_title_match => 'Compartilhar partida';

  @override
  String get sport2_share_overlay => 'Overlay';

  @override
  String get sport2_share_card => 'Card';

  @override
  String get sport2_share_transparent => 'Área transparente';

  @override
  String get sport2_share_caption_overlay_gps =>
      'PNG transparente · percurso + métricas';

  @override
  String get sport2_share_caption_card_gps =>
      'Card completo · mapa + percurso + métricas';

  @override
  String get sport2_share_caption_overlay =>
      'PNG transparente · métricas da sessão';

  @override
  String get sport2_share_caption_card => 'Card BLDR · métricas da sessão';

  @override
  String get sport2_share_save => 'Salvar imagem';

  @override
  String get sport2_share_share => 'Compartilhar';

  @override
  String get sport2_share_saved => 'Imagem salva na galeria.';

  @override
  String get sport2_share_error =>
      'Não foi possível gerar a imagem. Tente novamente.';

  @override
  String get sport2_share_permission =>
      'Permita o acesso às Fotos nos Ajustes para salvar a imagem.';

  @override
  String get sport2_share_rounds_done => 'Rounds concluídos';

  @override
  String get sport2_share_total => 'Sessão total';

  @override
  String get sport2_work => 'Trabalho';

  @override
  String get sport2_rest => 'Descanso';

  @override
  String get sport2_pace => 'Pace';

  @override
  String get sport2_speed => 'Velocidade';

  @override
  String get sport2_intensity_label => 'Intensidade';

  @override
  String get sport2_route_map => 'Mapa do percurso';

  @override
  String get sport2_favorite => 'Favoritar rota';

  @override
  String get sport2_unfavorite => 'Remover favorita';

  @override
  String get sport2_favorite_added => 'Rota adicionada às favoritas.';

  @override
  String get sport2_favorite_removed => 'Rota removida das favoritas.';

  @override
  String get sport2_favorite_error => 'Não foi possível atualizar a favorita.';

  @override
  String get sport2_routes_title => 'Rotas';

  @override
  String get sport2_routes_subtitle => 'Seus percursos do BLDR RUN';

  @override
  String get sport2_routes_recent => 'Recentes';

  @override
  String get sport2_routes_favorites => 'Favoritas';

  @override
  String get sport2_routes_empty =>
      'Seus percursos com GPS aparecem aqui depois da primeira atividade no BLDR RUN.';

  @override
  String get sport2_routes_fav_empty =>
      'Nenhuma rota favorita ainda. Abra um percurso e toque em Favoritar rota.';

  @override
  String get sport2_routes_start => 'Correr esta rota';

  @override
  String get sport2_agenda_prev => 'Mês anterior';

  @override
  String get sport2_agenda_next => 'Próximo mês';

  @override
  String get sport2_agenda_empty =>
      'Nada neste dia. Toque em Agendar atividade para planejar.';

  @override
  String get sport2_agenda_schedule => 'Agendar atividade';

  @override
  String get sport2_agenda_sheet_subtitle =>
      'Escolha uma modalidade e defina o horário.';

  @override
  String get sport2_agenda_modality => 'Modalidade';

  @override
  String get sport2_agenda_date => 'Data';

  @override
  String get sport2_agenda_time => 'Horário';

  @override
  String get sport2_agenda_goal => 'Meta';

  @override
  String get sport2_agenda_goal_optional => 'Meta de distância (opcional)';

  @override
  String get sport2_agenda_goal_hint => 'Ex.: 5';

  @override
  String sport2_agenda_goal_value(String value) {
    return 'Meta: $value';
  }

  @override
  String get sport2_agenda_notes => 'Observação (opcional)';

  @override
  String get sport2_agenda_notes_hint => 'Ex.: Tênis com o João';

  @override
  String get sport2_agenda_save => 'Salvar agendamento';

  @override
  String get sport2_agenda_saving => 'Salvando…';

  @override
  String get sport2_agenda_saved => 'Atividade agendada.';

  @override
  String get sport2_agenda_save_error =>
      'Não foi possível salvar. Tente novamente.';

  @override
  String get sport2_agenda_err_past => 'Escolha um horário a partir de agora.';

  @override
  String get sport2_agenda_err_goal => 'Informe a meta em km (0,1 a 500).';

  @override
  String get sport2_agenda_err_notes => 'Observação muito longa (máx. 280).';

  @override
  String get sport2_agenda_planned_eyebrow => 'Atividade planejada';

  @override
  String get sport2_agenda_start => 'Iniciar atividade';

  @override
  String get sport2_agenda_edit => 'Editar agendamento';

  @override
  String get sport2_agenda_cancel => 'Cancelar atividade';

  @override
  String get sport2_agenda_cancel_title => 'Cancelar atividade?';

  @override
  String get sport2_agenda_cancel_body =>
      'O agendamento será removido da sua agenda.';

  @override
  String get sport2_agenda_cancelled => 'Atividade cancelada.';

  @override
  String get sport2_agenda_status_planned => 'Planejada';

  @override
  String get sport2_agenda_status_done => 'Concluída';

  @override
  String get sport2_agenda_status_overdue => 'Pendente';

  @override
  String get sport2_run_gps_off =>
      'Ative a localização do aparelho para rastrear a atividade.';

  @override
  String get sport2_run_perm_title => 'Localização necessária';

  @override
  String get sport2_run_perm_body =>
      'O BLDR RUN usa sua localização só durante a atividade para medir percurso, distância e ritmo. Permita o acesso nos Ajustes.';

  @override
  String get sport2_run_perm_open => 'Abrir Ajustes';

  @override
  String get sport2_run_notif_title => 'BLDR RUN em andamento';

  @override
  String get sport2_run_notif_body => 'Registrando seu percurso.';

  @override
  String get sport2_run_live => 'Em andamento';

  @override
  String get sport2_run_paused => 'Atividade pausada';

  @override
  String get sport2_run_weak_signal => 'Sinal de GPS fraco';

  @override
  String get sport2_run_pause => 'Pausar';

  @override
  String get sport2_run_resume => 'Retomar';

  @override
  String get sport2_run_finish => 'Finalizar';

  @override
  String get sport2_run_recenter => 'Centralizar no mapa';

  @override
  String get sport2_run_done_run => 'Corrida concluída';

  @override
  String get sport2_run_done_walk => 'Caminhada concluída';

  @override
  String get sport2_run_done_ride => 'Pedalada concluída';

  @override
  String get sport2_run_done_subtitle =>
      'Seu percurso está pronto para compartilhar';

  @override
  String get sport2_run_save => 'Salvar atividade';

  @override
  String get sport2_run_saved_label => 'Salva';

  @override
  String get sport2_run_saved => 'Atividade salva no seu histórico.';

  @override
  String get sport2_run_discard_title => 'Descartar atividade?';

  @override
  String get sport2_run_discard_body =>
      'O percurso ainda não foi salvo e será perdido.';

  @override
  String get sport2_run_discard => 'Descartar';

  @override
  String get sport2_close => 'Fechar';

  @override
  String get sport2_tracker_saved => 'Sessão salva no seu histórico.';

  @override
  String get sport2_rt_ready => 'Pronto para começar';

  @override
  String get sport2_rt_prep => 'Preparar';

  @override
  String get sport2_rt_round_live => 'Round em andamento';

  @override
  String get sport2_rt_rest_live => 'Descanso';

  @override
  String get sport2_rt_paused => 'Pausado';

  @override
  String get sport2_rt_done => 'Sessão finalizada';

  @override
  String sport2_rt_round_of(int current, int total) {
    return 'Round $current de $total';
  }

  @override
  String get sport2_rt_round => 'Round';

  @override
  String get sport2_rt_rounds => 'Rounds';

  @override
  String get sport2_rt_less => 'Diminuir';

  @override
  String get sport2_rt_more => 'Aumentar';

  @override
  String get sport2_rt_history => 'Últimas sessões';

  @override
  String sport2_rt_history_row(String rounds, String time) {
    return '$rounds rounds · $time';
  }

  @override
  String get sport2_rt_restart => 'Reiniciar';

  @override
  String get sport2_rt_start => 'Iniciar';

  @override
  String get sport2_rt_summary_title => 'Sessão concluída';

  @override
  String get sport2_rt_save => 'Salvar sessão';

  @override
  String get sport2_tracker_leave_title => 'Sair da sessão?';

  @override
  String get sport2_tracker_leave_body => 'A sessão em andamento será perdida.';

  @override
  String get sport2_mt_waiting => 'Aguardando início';

  @override
  String get sport2_mt_live => 'Partida em andamento';

  @override
  String get sport2_mt_done => 'Partida finalizada';

  @override
  String get sport2_mt_score => 'Placar da partida';

  @override
  String sport2_mt_set_live(int n) {
    return 'Set $n  ·  em andamento';
  }

  @override
  String get sport2_mt_you => 'Você';

  @override
  String get sport2_mt_opponent => 'Adversário';

  @override
  String get sport2_mt_add_set => 'Adicionar set';

  @override
  String get sport2_mt_intensity => 'Intensidade percebida';

  @override
  String get sport2_mt_summary_title => 'Partida concluída';

  @override
  String sport2_mt_summary_subtitle(
      String modality, String result, int won, int lost) {
    return '$modality  ·  $result  ·  $won a $lost';
  }

  @override
  String get sport2_mt_sets_played => 'Sets jogados';

  @override
  String get sport2_mt_result => 'Resultado';

  @override
  String get sport2_mt_duration => 'Duração';

  @override
  String sport2_mt_set_n(int n) {
    return 'Set $n';
  }

  @override
  String get sport2_mt_new => 'Nova partida';

  @override
  String havok2_status_context(String screen) {
    return 'Contexto BLDR ativo • $screen';
  }

  @override
  String get havok2_new_chat => 'Nova conversa';

  @override
  String get havok2_memory => 'Memória do HAVOK';

  @override
  String get havok2_hero_title => 'O que vamos analisar hoje?';

  @override
  String get havok2_hero_sub =>
      'Sua nutrição, macros e treinos cruzados em tempo real.';

  @override
  String get havok2_ctx_remaining => 'Restante';

  @override
  String havok2_ctx_kcal(String value) {
    return '$value kcal';
  }

  @override
  String get havok2_ctx_protein => 'Proteína';

  @override
  String havok2_ctx_protein_left(String grams) {
    return '${grams}g faltam';
  }

  @override
  String get havok2_ctx_protein_done => 'Meta batida';

  @override
  String get havok2_ctx_iqd => 'IQD hoje';

  @override
  String havok2_ctx_iqd_value(String score, String label) {
    return '$score · $label';
  }

  @override
  String get havok2_suggestions => 'Sugestões para hoje';

  @override
  String get havok2_prompt_nutri_1 => 'Montar refeição pro que falta hoje';

  @override
  String get havok2_prompt_nutri_2 => 'Lanche rápido com 30g de proteína';

  @override
  String get havok2_prompt_nutri_3 => 'Como melhorar meu IQD hoje?';

  @override
  String havok2_free_counter(int remaining, int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'mensagens restantes',
      one: 'mensagem restante',
    );
    return 'Plano grátis · $remaining/$limit $_temp0 hoje';
  }

  @override
  String get havok2_club_cta => 'BLDR CLUB →';

  @override
  String get havok2_hint => 'Pergunte ao HAVOK...';

  @override
  String get havok2_hint_listening => 'Ouvindo...';

  @override
  String get havok2_camera => 'Enviar foto';

  @override
  String get havok2_mic => 'Falar com o HAVOK';

  @override
  String get havok2_send => 'Enviar';

  @override
  String get havok2_photo_title => 'Enviar foto ao HAVOK';

  @override
  String get havok2_photo_camera => 'Tirar foto';

  @override
  String get havok2_photo_gallery => 'Escolher da galeria';

  @override
  String get havok2_photo_default => 'Analise esta foto.';

  @override
  String get havok2_photo_meal_default => 'Estime os macros desta refeição.';

  @override
  String get havok2_image_error => 'Não foi possível usar essa imagem.';

  @override
  String get havok2_mic_unavailable =>
      'Microfone indisponível. Verifique a permissão.';

  @override
  String get havok2_recipe_badge => 'Receita sugerida';

  @override
  String get havok2_recipe_photo_badge => 'Refeição estimada';

  @override
  String get havok2_kcal => 'kcal';

  @override
  String get havok2_protein => 'Proteína';

  @override
  String get havok2_carbs => 'Carbo';

  @override
  String get havok2_fat => 'Gordura';

  @override
  String get havok2_register => 'Registrar no diário';

  @override
  String havok2_logged(String meal) {
    return 'Registrado em $meal';
  }

  @override
  String get havok2_meal_title => 'Em qual refeição registrar?';

  @override
  String havok2_meal_sub(String name, String kcal, String protein) {
    return '$name · $kcal kcal · ${protein}g P';
  }

  @override
  String havok2_meal_hours(String start, String end) {
    return '${start}h–${end}h';
  }

  @override
  String get havok2_meal_suggested => 'Sugerida agora';

  @override
  String havok2_meal_confirm(String meal) {
    return 'Confirmar em $meal';
  }

  @override
  String get havok2_save_error => 'Não foi possível registrar. Tente de novo.';

  @override
  String havok2_limit_title(int used, int limit) {
    return 'Limite diário atingido ($used/$limit)';
  }

  @override
  String havok2_limit_body(int limit) {
    return 'Você usou as $limit mensagens grátis de hoje. Com o BLDR CLUB, o HAVOK fica ilimitado — ou volte amanhã.';
  }

  @override
  String get havok2_unlock => 'Desbloquear BLDR CLUB';

  @override
  String get havok2_error => 'O HAVOK não respondeu. Tente de novo.';

  @override
  String onb2_step_of(int step, int total) {
    return 'ETAPA $step DE $total';
  }

  @override
  String get onb2_skip => 'Pular';

  @override
  String get onb2_back => 'Voltar';

  @override
  String get onb2_continue => 'CONTINUAR';

  @override
  String get onb2_start_now => 'COMEÇAR AGORA';

  @override
  String get onb2_generate => 'GERAR MEU PLANO';

  @override
  String get onb2_welcome_pill => 'LEVA MENOS DE 1 MINUTO';

  @override
  String get onb2_welcome_title =>
      'Seu plano de treino e dieta pronto em 1 minuto';

  @override
  String get onb2_welcome_subtitle =>
      'A IA HAVOK analisa seu corpo, rotina e objetivo para montar sua semana sob medida.';

  @override
  String get onb2_benefit_workouts => 'Treinos personalizados';

  @override
  String get onb2_benefit_workouts_sub =>
      'Divisão, volume e exercícios adaptados ao seu nível.';

  @override
  String get onb2_benefit_macros => 'Macros e calorias exatas';

  @override
  String get onb2_benefit_macros_sub =>
      'Meta diária de proteína, carboidratos, gordura e água.';

  @override
  String get onb2_benefit_havok => 'Evolução contínua com HAVOK';

  @override
  String get onb2_benefit_havok_sub =>
      'Ajustes inteligentes conforme seu progresso real.';

  @override
  String get onb2_goal_title => 'Qual é o seu objetivo?';

  @override
  String get onb2_goal_subtitle =>
      'Definimos suas calorias e o volume de treino a partir daqui.';

  @override
  String get onb2_goal_lose => 'Perder Gordura';

  @override
  String get onb2_goal_lose_sub => 'Déficit calórico preservando massa magra.';

  @override
  String get onb2_goal_maintain => 'Manter o Peso';

  @override
  String get onb2_goal_maintain_sub => 'Recomposição corporal e consistência.';

  @override
  String get onb2_goal_gain => 'Ganhar Massa Muscular';

  @override
  String get onb2_goal_gain_sub => 'Superávit controlado para hipertrofia.';

  @override
  String get onb2_pace_label => 'RITMO DESEJADO';

  @override
  String get onb2_pace_adjustable => 'Ajustável depois';

  @override
  String get onb2_pace_light => 'Leve';

  @override
  String get onb2_pace_moderate => 'Moderado';

  @override
  String get onb2_pace_aggressive => 'Agressivo';

  @override
  String get onb2_pace_light_sub => 'Mais flexível';

  @override
  String get onb2_pace_moderate_sub => 'Recomendado';

  @override
  String get onb2_pace_aggressive_sub => 'Mais intenso';

  @override
  String onb2_rate_per_week(String value) {
    return '$value/sem';
  }

  @override
  String get onb2_profile_title => 'Seu perfil';

  @override
  String get onb2_profile_subtitle =>
      'Usamos esses dados para calcular seu gasto calórico diário com precisão.';

  @override
  String get onb2_units_metric => 'kg · cm';

  @override
  String get onb2_units_imperial => 'lb · ft';

  @override
  String get onb2_gender_male => 'Masculino';

  @override
  String get onb2_gender_female => 'Feminino';

  @override
  String get onb2_age => 'IDADE';

  @override
  String get onb2_age_unit => 'anos';

  @override
  String get onb2_height => 'ALTURA';

  @override
  String get onb2_weight => 'PESO ATUAL';

  @override
  String get onb2_decrease => 'Diminuir';

  @override
  String get onb2_increase => 'Aumentar';

  @override
  String get onb2_target_title => 'Qual é o seu peso alvo?';

  @override
  String get onb2_target_subtitle =>
      'Usamos sua meta para acompanhar sua evolução no card da Home.';

  @override
  String onb2_target_current(String current, String delta) {
    return 'Atual $current  →  $delta';
  }

  @override
  String onb2_target_weeks(int weeks) {
    return 'Meta estimada em ~$weeks semanas';
  }

  @override
  String onb2_target_forecast(String pace, String rate, String date) {
    return 'Ritmo $pace (~$rate) · Previsão: $date';
  }

  @override
  String get onb2_routine_title => 'Experiência e rotina';

  @override
  String get onb2_routine_subtitle =>
      'Calibra intensidade dos treinos e gasto fora da academia.';

  @override
  String get onb2_level_label => 'NÍVEL DE TREINO';

  @override
  String get onb2_level_beginner => 'Iniciante';

  @override
  String get onb2_level_beginner_sub => '0 – 6 meses';

  @override
  String get onb2_level_intermediate => 'Intermediário';

  @override
  String get onb2_level_intermediate_sub => '6m – 2 anos';

  @override
  String get onb2_level_advanced => 'Avançado';

  @override
  String get onb2_level_advanced_sub => '+2 anos';

  @override
  String get onb2_activity_label => 'ATIVIDADE DIÁRIA (FORA DO TREINO)';

  @override
  String get onb2_activity_sedentary => 'Sedentário';

  @override
  String get onb2_activity_sedentary_sub =>
      'Trabalho sentado, pouca caminhada no dia.';

  @override
  String get onb2_activity_light => 'Levemente Ativo';

  @override
  String get onb2_activity_light_sub => 'Caminhadas curtas e rotina moderada.';

  @override
  String get onb2_activity_active => 'Ativo';

  @override
  String get onb2_activity_active_sub => 'Em movimento boa parte do dia.';

  @override
  String get onb2_activity_very => 'Muito Ativo';

  @override
  String get onb2_activity_very_sub =>
      'Trabalho físico intenso ou esportes diários.';

  @override
  String get onb2_week_title => 'Como será sua semana?';

  @override
  String get onb2_week_subtitle =>
      'A HAVOK distribui seus treinos para caber na sua agenda real.';

  @override
  String get onb2_days_label => 'DIAS DE TREINO POR SEMANA';

  @override
  String get onb2_days_unit => 'dias';

  @override
  String get onb2_days_hint_2 =>
      '2 dias · ideal para começar ou rotina corrida';

  @override
  String get onb2_days_hint_3 => '3 dias · base sólida com boa recuperação';

  @override
  String get onb2_days_hint_4 =>
      '4 dias · equilíbrio ideal entre estímulo e recuperação';

  @override
  String get onb2_days_hint_5 => '5 dias · mais volume para evoluir rápido';

  @override
  String get onb2_days_hint_6 =>
      '6 dias · alta frequência para quem já tem base';

  @override
  String get onb2_duration_label => 'DURAÇÃO MÉDIA POR TREINO';

  @override
  String get onb2_duration_30 => '30 – 45 min';

  @override
  String get onb2_duration_45 => '45 – 60 min';

  @override
  String get onb2_duration_60 => '60 – 90 min';

  @override
  String get onb2_duration_90 => '90+ min';

  @override
  String get onb2_duration_30_sub => 'Rápido e direto';

  @override
  String get onb2_duration_45_sub => 'Mais escolhido';

  @override
  String get onb2_duration_60_sub => 'Volume completo';

  @override
  String get onb2_duration_90_sub => 'Sessão longa';

  @override
  String get onb2_place_title => 'Onde você treina?';

  @override
  String get onb2_place_subtitle =>
      'Só escolhemos exercícios com o que você realmente tem disponível.';

  @override
  String get onb2_place_gym => 'Academia Completa';

  @override
  String get onb2_place_gym_sub => 'Máquinas, cabos, barras e halteres livres.';

  @override
  String get onb2_place_home => 'Casa com Equipamentos';

  @override
  String get onb2_place_home_sub =>
      'Treinos adaptados ao que você tem em casa.';

  @override
  String get onb2_place_bodyweight => 'Apenas Peso Corporal';

  @override
  String get onb2_place_bodyweight_sub =>
      'Sem equipamentos, em qualquer lugar.';

  @override
  String get onb2_equipment_label => 'EQUIPAMENTOS DISPONÍVEIS';

  @override
  String get onb2_eq_dumbbells => 'Halteres';

  @override
  String get onb2_eq_kettlebell => 'Kettlebell';

  @override
  String get onb2_eq_bands => 'Elásticos';

  @override
  String get onb2_eq_pullup => 'Barra de Pull-up';

  @override
  String get onb2_eq_bench => 'Banco';

  @override
  String get onb2_other => 'Outro';

  @override
  String get onb2_sports_title => 'Esportes e foco muscular';

  @override
  String get onb2_sports_subtitle =>
      'Opcional — ajuda a HAVOK a equilibrar volume e prioridades.';

  @override
  String get onb2_sports_label => 'ATIVIDADES REGULARES';

  @override
  String get onb2_sport_weights => 'Musculação';

  @override
  String get onb2_sport_crossfit => 'Crossfit';

  @override
  String get onb2_sport_running => 'Corrida';

  @override
  String get onb2_sport_cycling => 'Ciclismo';

  @override
  String get onb2_sport_soccer => 'Futebol';

  @override
  String get onb2_sport_swimming => 'Natação';

  @override
  String get onb2_muscle_label => 'FOCO MUSCULAR';

  @override
  String get onb2_muscle_all => 'Todos os músculos (equilibrado)';

  @override
  String get onb2_muscle_or => 'Ou marque grupos específicos para dar ênfase:';

  @override
  String get onb2_muscle_chest => 'Peito';

  @override
  String get onb2_muscle_back => 'Costas';

  @override
  String get onb2_muscle_shoulders => 'Ombros';

  @override
  String get onb2_muscle_biceps => 'Bíceps';

  @override
  String get onb2_muscle_triceps => 'Tríceps';

  @override
  String get onb2_muscle_abs => 'Abdômen';

  @override
  String get onb2_muscle_quads => 'Quadríceps';

  @override
  String get onb2_muscle_hamstrings => 'Posteriores';

  @override
  String get onb2_muscle_glutes => 'Glúteos';

  @override
  String get onb2_muscle_lower_back => 'Lombar';

  @override
  String get onb2_muscle_calves => 'Panturrilhas';

  @override
  String get onb2_muscle_forearm => 'Antebraço';

  @override
  String get onb2_injury_title => 'Alguma lesão ou restrição?';

  @override
  String get onb2_injury_subtitle =>
      'A HAVOK adapta os exercícios automaticamente para você treinar com segurança.';

  @override
  String get onb2_injury_none => 'Nenhuma lesão atual';

  @override
  String get onb2_injury_none_sub => 'Posso executar movimentos normalmente.';

  @override
  String get onb2_injury_regions => 'OU SELECIONE REGIÕES SENSÍVEIS';

  @override
  String get onb2_injury_shoulder => 'Ombro / Rotador';

  @override
  String get onb2_injury_knee => 'Joelho';

  @override
  String get onb2_injury_lower_back => 'Lombar / Coluna';

  @override
  String get onb2_injury_hip => 'Quadril';

  @override
  String get onb2_injury_elbow => 'Cotovelo / Pulso';

  @override
  String get onb2_injury_ankle => 'Tornozelo / Pé';

  @override
  String get onb2_injury_other_hint =>
      'Outro: descreva sua restrição (opcional)...';

  @override
  String get onb2_split_label => 'Divisão de treino:';

  @override
  String get onb2_split_havok => 'HAVOK decide (padrão)';

  @override
  String get onb2_split_full => 'Full Body';

  @override
  String get onb2_split_upper => 'Upper/Lower';

  @override
  String get onb2_split_ppl => 'Push/Pull/Legs';

  @override
  String get onb2_split_abcde => 'ABCDE';

  @override
  String get onb2_save_error =>
      'Não foi possível salvar suas respostas. Tente de novo.';

  @override
  String get onb2_gen_title => 'HAVOK montando seu plano';

  @override
  String onb2_gen_subtitle_target(String target, int days) {
    return 'Cruzando seu perfil, meta de $target e $days treinos por semana.';
  }

  @override
  String onb2_gen_subtitle(int days) {
    return 'Cruzando seu perfil, objetivo e $days treinos por semana.';
  }

  @override
  String get onb2_gen_step1 => 'Calculando TDEE, calorias e macros diários';

  @override
  String onb2_gen_step2(int days) {
    return 'Definindo divisão ideal para $days dias/semana';
  }

  @override
  String get onb2_gen_step3 => 'Selecionando exercícios seguros e eficazes';

  @override
  String get onb2_gen_step4 => 'Organizando sua semana de treinos';

  @override
  String get onb2_gen_error_title => 'Não conseguimos gerar seu plano';

  @override
  String get onb2_gen_error_subtitle =>
      'Verifique sua conexão e tente de novo. Suas respostas já estão salvas.';

  @override
  String get onb2_retry => 'TENTAR NOVAMENTE';

  @override
  String get onb2_continue_without_plan => 'Continuar sem plano';

  @override
  String get onb2_ready_badge => 'PLANO PERSONALIZADO PRONTO';

  @override
  String get onb2_ready_title => 'Tudo pronto para começar';

  @override
  String get onb2_ready_subtitle =>
      'Sua semana de treinos e suas metas diárias foram calibradas pela HAVOK.';

  @override
  String onb2_ready_weeks(int weeks) {
    return '~$weeks semanas';
  }

  @override
  String get onb2_ready_daily => 'METAS DIÁRIAS';

  @override
  String get onb2_ready_kcal => 'kcal / dia';

  @override
  String get onb2_ready_protein => 'proteína';

  @override
  String get onb2_ready_water => 'água';

  @override
  String onb2_ready_macros(String carbs, String fat, String tdee) {
    return 'Carboidratos: $carbs g  ·  Gorduras: $fat g  ·  TDEE: $tdee kcal';
  }

  @override
  String onb2_ready_today(String name) {
    return 'COMEÇA HOJE · $name';
  }

  @override
  String onb2_ready_next(String day) {
    return 'PRÓXIMO TREINO · $day';
  }

  @override
  String onb2_ready_today_meta(int exercises, int sets, int minutes) {
    return '$exercises exercícios · $sets séries · ~$minutes min';
  }

  @override
  String get onb2_ready_week => 'SUA SEMANA (TOQUE PARA VER EXERCÍCIOS)';

  @override
  String get onb2_ready_off => 'Off';

  @override
  String onb2_ready_regenerate(int left) {
    return 'Regenerar plano ($left restantes)';
  }

  @override
  String get onb2_ready_fallback =>
      'Montamos um treino inicial da biblioteca BLDR. A HAVOK ajusta seu plano depois.';

  @override
  String get onb2_continue_free => 'Continuar no plano grátis';

  @override
  String get onb2_wd_mon => 'Seg';

  @override
  String get onb2_wd_tue => 'Ter';

  @override
  String get onb2_wd_wed => 'Qua';

  @override
  String get onb2_wd_thu => 'Qui';

  @override
  String get onb2_wd_fri => 'Sex';

  @override
  String get onb2_wd_sat => 'Sáb';

  @override
  String get onb2_wd_sun => 'Dom';

  @override
  String get havok3_sugg_nutrition_1 => 'Quanto falta de proteína hoje?';

  @override
  String get havok3_sugg_nutrition_2 =>
      'Sugere uma refeição dentro da minha meta';

  @override
  String get havok3_sugg_progress_1 => 'Como está minha evolução?';

  @override
  String get havok3_sugg_progress_2 => 'Minha tendência de peso está boa?';

  @override
  String get havok3_sugg_plan_1 => 'Reorganiza minha semana';

  @override
  String get havok3_sugg_plan_2 => 'Por que esse treino está hoje?';

  @override
  String get havok3_sugg_workouts_1 => 'Ajusta o volume do meu treino';

  @override
  String get havok3_sugg_workouts_2 =>
      'Qual grupo muscular estou negligenciando?';

  @override
  String get havok3_sugg_club_workouts_1 =>
      'Como está minha aderência no Club?';

  @override
  String get havok3_sugg_club_workouts_2 =>
      'Sugere um ajuste no meu treino de hoje';

  @override
  String get havok3_sugg_club_sports_1 => 'Monta um treino pro meu esporte';

  @override
  String get havok3_sugg_club_sports_2 => 'Como ajusto o protocolo ativo?';

  @override
  String get havok3_sugg_club_community_1 => 'Como estou no ranking da semana?';

  @override
  String get havok3_sugg_club_community_2 => 'Bora bater uma meta em grupo?';

  @override
  String get havok3_sugg_dashboard_1 => 'Como está minha semana?';

  @override
  String get havok3_sugg_dashboard_2 => 'O que eu ajusto no meu plano hoje?';

  @override
  String get havok3_sugg_dashboard_3 =>
      'Monta uma refeição para bater minha proteína';

  @override
  String get havok3_status_thinking => 'Analisando seu contexto BLDR...';

  @override
  String get havok3_status_typing => 'Respondendo com seu contexto BLDR';

  @override
  String get havok3_thinking => 'Pensando';

  @override
  String get havok3_typing => 'Digitando';

  @override
  String get havok3_hint_thinking => 'HAVOK está analisando...';

  @override
  String get havok3_hint_typing => 'Gerando resposta...';

  @override
  String get havok3_stop => 'Parar';

  @override
  String get havok3_cross_title => 'CRUZANDO SEU CONTEXTO BLDR';

  @override
  String get havok3_cross_reading => 'Lendo seu contexto BLDR...';

  @override
  String get havok3_cross_preparing => 'Preparando sua resposta...';

  @override
  String get havok3_sig_workouts => 'Treinos desta semana';

  @override
  String havok3_sig_workouts_value(int done, int planned) {
    return '$done de $planned';
  }

  @override
  String havok3_sig_workouts_count(int done) {
    return '$done concluídos';
  }

  @override
  String get havok3_sig_nutrition => 'Nutrição de hoje';

  @override
  String havok3_sig_nutrition_value(String protein, String goal) {
    return '$protein de $goal g proteína';
  }

  @override
  String havok3_sig_sleep(String source) {
    return 'Sono recente ($source)';
  }

  @override
  String get havok3_sig_streak => 'Sequência de treinos';

  @override
  String havok3_sig_streak_value(int days) {
    return '$days dias';
  }

  @override
  String get havok3_short_workouts => 'treinos';

  @override
  String get havok3_short_nutrition => 'nutrição';

  @override
  String get havok3_short_sleep => 'sono';

  @override
  String get havok3_short_streak => 'sequência';

  @override
  String get havok3_context_done => 'Contexto analisado';

  @override
  String havok3_context_done_with(String list) {
    return 'Contexto analisado · $list';
  }

  @override
  String get havok3_preparing_cards => 'PREPARANDO RESUMO E SUGESTÃO';

  @override
  String get havok3_mem_title => 'Memória do HAVOK';

  @override
  String get havok3_mem_subtitle =>
      'Contexto que o HAVOK usa para personalizar suas respostas.';

  @override
  String get havok3_mem_section => 'O QUE O HAVOK LEMBRA';

  @override
  String havok3_mem_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens ativos',
      one: '1 item ativo',
      zero: '0 itens ativos',
    );
    return '$_temp0';
  }

  @override
  String get havok3_mem_empty =>
      'O HAVOK ainda não guardou nada. Conforme vocês conversam, ele aprende suas preferências — como horário de treino, equipamentos e dieta — quando você contar.';

  @override
  String get havok3_mem_info =>
      'Você controla essa memória. Toque em qualquer item para editar ou limpar — ela é apenas contexto e não substitui seus registros de treino ou saúde.';

  @override
  String get havok3_mem_manage => 'Gerenciar memória';

  @override
  String get havok3_mem_manage_done => 'Concluir';

  @override
  String get havok3_mem_clear_all => 'Limpar toda a memória';

  @override
  String get havok3_mem_footer =>
      'O HAVOK pode interpretar contexto incorretamente. Você pode revisar ou corrigir a qualquer momento.';

  @override
  String get havok3_mem_close => 'Fechar';

  @override
  String get havok3_mem_edit => 'Editar';

  @override
  String get havok3_mem_forget => 'Esquecer';

  @override
  String get havok3_mem_edit_title => 'Editar memória';

  @override
  String get havok3_mem_save => 'Salvar';

  @override
  String havok3_mem_delete_item(String label) {
    return 'Excluir $label';
  }

  @override
  String get havok3_mem_clear_title => 'Limpar toda a memória?';

  @override
  String get havok3_mem_clear_body =>
      'O HAVOK deixará de usar todas as suas preferências e contextos salvos. Isso não pode ser desfeito.';

  @override
  String get havok3_mem_clear_confirm => 'Limpar';

  @override
  String get havok3_cancel => 'Cancelar';

  @override
  String get havok4_now => 'Agora';

  @override
  String havok4_min_ago(int minutes) {
    return 'há $minutes min';
  }

  @override
  String get havok4_continue => 'CONTINUAR CONVERSA';

  @override
  String get havok4_zero_workouts => 'Nenhum treino ainda';

  @override
  String get havok4_zero_generic => 'Nada registrado ainda';

  @override
  String get havok4_zero_sub => 'Comece quando quiser';
}
