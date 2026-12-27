// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get common_continue_btn => 'Continue';

  @override
  String get common_finish_btn => 'Finish';

  @override
  String get common_back_btn => 'Back';

  @override
  String get common_next_btn => 'Next';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_ok => 'OK';

  @override
  String get common_resend => 'Resend';

  @override
  String get common_or => 'or';

  @override
  String get common_retry => 'Try Again';

  @override
  String get common_start_btn => 'Start';

  @override
  String get common_got_it_btn => 'Got It';

  @override
  String get login_title => 'Welcome!';

  @override
  String get login_subtitle => 'Log in to continue your fitness journey';

  @override
  String get login_email_label => 'Email';

  @override
  String get login_email_hint => 'Enter your email address';

  @override
  String get login_email_required_error => 'Email is required';

  @override
  String get login_email_invalid_error => 'Enter a valid email address';

  @override
  String get login_password_label => 'Password';

  @override
  String get login_password_hint => 'Enter your password';

  @override
  String get login_password_required_error => 'Password is required';

  @override
  String get login_remember_me => 'Remember me';

  @override
  String get login_forgot_password => 'Forgot password?';

  @override
  String get login_btn => 'Log In';

  @override
  String get login_apple_btn => 'Continue with Apple';

  @override
  String get login_google_btn => 'Continue with Google';

  @override
  String get login_no_account => 'Don\'t have an account? ';

  @override
  String get login_create_account_link => 'Create account';

  @override
  String get login_email_not_confirmed_title => 'Email not confirmed';

  @override
  String get login_email_not_confirmed_body =>
      'You need to confirm your email before logging in. Check your inbox and click the confirmation link.';

  @override
  String get login_email_confirmation_resent => 'Confirmation email resent';

  @override
  String login_resend_email_error(String message) {
    return 'Error resending email: $message';
  }

  @override
  String get login_recover_password_title => 'Recover Password';

  @override
  String get login_recover_password_body =>
      'Enter your email to receive a 6-digit code.';

  @override
  String get login_enter_email_hint => 'Enter your email';

  @override
  String get login_enter_email_error => 'Please enter an email.';

  @override
  String get login_send_code_btn => 'Send Code';

  @override
  String login_send_code_error(String message) {
    return 'Error sending code: $message';
  }

  @override
  String login_error(String message) {
    return 'Login failed: $message';
  }

  @override
  String get signup_title => 'Create Account';

  @override
  String get signup_subtitle =>
      'Join BLDR and start your fitness journey with personalized workouts and nutrition tracking.';

  @override
  String get signup_form_title => 'Join BLDR';

  @override
  String get signup_form_subtitle => 'Start your fitness transformation today';

  @override
  String get signup_full_name_label => 'Full name';

  @override
  String get signup_full_name_hint => 'Enter your full name';

  @override
  String get signup_full_name_required_error => 'Full name is required';

  @override
  String get signup_full_name_min_length_error =>
      'Full name must be at least 2 characters';

  @override
  String get signup_password_min_length_error =>
      'Password must be at least 8 characters';

  @override
  String get signup_password_uppercase_error =>
      'Password must contain at least one uppercase letter';

  @override
  String get signup_password_number_error =>
      'Password must contain at least one number';

  @override
  String get signup_confirm_password_label => 'Confirm Password';

  @override
  String get signup_confirm_password_hint => 'Confirm your password';

  @override
  String get signup_confirm_password_required_error =>
      'Please confirm your password';

  @override
  String get signup_passwords_mismatch_error => 'Passwords do not match';

  @override
  String get signup_agree_terms_prefix => 'I agree to the ';

  @override
  String get signup_terms_of_service => 'Terms of Service';

  @override
  String get signup_privacy_policy => 'Privacy Policy';

  @override
  String get signup_must_agree_terms_error =>
      'Please agree to the Terms of Service';

  @override
  String signup_error(String message) {
    return 'Signup error: $message';
  }

  @override
  String get signup_create_account_btn => 'Create Account';

  @override
  String get signup_already_have_account => 'Already have an account? ';

  @override
  String get signup_confirm_email_title => 'Confirm Your Email';

  @override
  String get signup_confirm_email_sent_to => 'We sent a confirmation email to:';

  @override
  String get signup_confirm_email_instruction =>
      'Click the link in the email to confirm your account and continue.';

  @override
  String get signup_resend_email_btn => 'Resend Email';

  @override
  String get signup_back_to_login_btn => 'Back to Login';

  @override
  String get wait_confirm_email_body =>
      'We sent a confirmation link to your email address. Please click the link to activate your account.';

  @override
  String get wait_confirm_no_email_error => 'Could not find the user\'s email.';

  @override
  String get wait_confirm_email_resent_success =>
      'Confirmation email resent successfully!';

  @override
  String get wait_confirm_back_to_login_btn => 'Back to Login';

  @override
  String get otp_title => 'Verify Code';

  @override
  String get otp_heading => 'Enter the Code';

  @override
  String get otp_body => 'We sent a 6-digit code to your email:';

  @override
  String get otp_validator_error => 'Enter the 6-digit code';

  @override
  String get otp_verify_btn => 'Verify & Continue';

  @override
  String get otp_invalid_code_error =>
      'Invalid or expired code. Please try again.';

  @override
  String get new_password_title => 'Create New Password';

  @override
  String get new_password_heading => 'Set Your New Password';

  @override
  String get new_password_body =>
      'Please enter a strong new password for your account.';

  @override
  String get new_password_field_label => 'New Password';

  @override
  String get new_password_field_hint => 'Enter your new password';

  @override
  String get new_password_min_length_error =>
      'Password must be at least 8 characters';

  @override
  String get new_password_confirm_label => 'Confirm New Password';

  @override
  String get new_password_confirm_hint => 'Confirm your new password';

  @override
  String get new_password_passwords_mismatch_error => 'Passwords do not match';

  @override
  String get new_password_save_btn => 'Save New Password';

  @override
  String get new_password_success => 'Password updated successfully!';

  @override
  String new_password_error(String message) {
    return 'Error updating password: $message';
  }

  @override
  String get new_password_confirm_required_error =>
      'Please confirm your password';

  @override
  String onboarding_step_indicator(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboarding_exit_dialog_title => 'Exit Setup?';

  @override
  String get onboarding_exit_dialog_body => 'Your progress will be lost.';

  @override
  String get onboarding_exit_dialog_exit_btn => 'Exit';

  @override
  String onboarding_completion_error(String error) {
    return 'Failed to complete setup: $error';
  }

  @override
  String get onboarding_welcome_title => 'Welcome to BLDR.';

  @override
  String get onboarding_welcome_body =>
      'Let\'s build your 100% personalized plan with HAVOK AI.';

  @override
  String get onboarding_welcome_bullet_nutrition =>
      'Personalized nutrition plan';

  @override
  String get onboarding_welcome_bullet_workout => 'Workout generated by HAVOK';

  @override
  String get onboarding_welcome_bullet_adjustments =>
      'Continuous adjustments as you progress';

  @override
  String get onboarding_welcome_duration_hint =>
      'This will only take a few minutes.';

  @override
  String get onboarding_goal_title => 'What is your main goal?';

  @override
  String get onboarding_goal_body =>
      'This will set the direction of your nutrition plan.';

  @override
  String get onboarding_pace_title => 'What pace do you prefer?';

  @override
  String get onboarding_pace_body =>
      'Aggressive pace brings faster results but requires more discipline.';

  @override
  String get onboarding_profile_title => 'About you';

  @override
  String get onboarding_profile_body =>
      'Essential for calculating your nutrition goals.';

  @override
  String get onboarding_profile_age => 'Age';

  @override
  String get onboarding_profile_height => 'Height';

  @override
  String get onboarding_profile_weight => 'Weight';

  @override
  String get onboarding_activity_title => 'How active is your daily life?';

  @override
  String get onboarding_activity_body =>
      'Excluding workouts and sports — defines your NEAT.';

  @override
  String get onboarding_workout_config_title => 'Configuring your workout';

  @override
  String get onboarding_workout_config_body =>
      'This information guides HAVOK AI in creating your plan.';

  @override
  String get onboarding_experience_section_title => 'Experience level';

  @override
  String get onboarding_freq_days_label => 'Days per week';

  @override
  String get onboarding_duration_section_title => 'Average session length';

  @override
  String get onboarding_environment_title => 'Where will you train?';

  @override
  String get onboarding_environment_body =>
      'This tells HAVOK which exercises to include.';

  @override
  String get onboarding_equipment_title => 'What equipment do you have?';

  @override
  String get onboarding_equipment_body => 'Select all that apply.';

  @override
  String get onboarding_activities_title => 'Activities & muscle focus';

  @override
  String get onboarding_activities_body =>
      'What activities you do and where you want to focus.';

  @override
  String get onboarding_activities_section_title => 'Physical activities';

  @override
  String get onboarding_muscles_section_title => 'Muscle groups';

  @override
  String get onboarding_muscles_body =>
      'Select the muscles you want to prioritize.';

  @override
  String get onboarding_split_injuries_title => 'Split & injuries';

  @override
  String get onboarding_split_injuries_body =>
      'Last details for HAVOK to build your workout.';

  @override
  String get onboarding_split_section_title => 'Workout split';

  @override
  String get onboarding_split_body => 'If unsure, let HAVOK decide.';

  @override
  String get onboarding_injuries_section_title => 'Injuries or limitations';

  @override
  String get onboarding_injuries_body =>
      'HAVOK will avoid exercises that hinder your recovery.';

  @override
  String get onboarding_injury_other_hint => 'Describe your injury…';

  @override
  String get onboarding_summary_title => 'All set!';

  @override
  String get onboarding_summary_body =>
      'Your personalized plan has been calculated.';

  @override
  String get onboarding_summary_nutrition_section => 'Nutrition';

  @override
  String onboarding_summary_tdee(String tdee) {
    return 'TDEE: $tdee kcal/day';
  }

  @override
  String get onboarding_calorie_goal_label => 'Calorie goal';

  @override
  String get onboarding_protein_label => 'Protein';

  @override
  String get onboarding_summary_carbs_label => 'Carbs';

  @override
  String get onboarding_summary_fat_label => 'Fat';

  @override
  String get onboarding_summary_hydration_label => 'Hydration';

  @override
  String get onboarding_summary_workout_section => 'Workout';

  @override
  String get onboarding_summary_goal_label => 'Goal';

  @override
  String get onboarding_summary_level_label => 'Level';

  @override
  String get onboarding_summary_frequency_label => 'Frequency';

  @override
  String get onboarding_summary_duration_label => 'Duration';

  @override
  String get onboarding_summary_environment_label => 'Environment';

  @override
  String get onboarding_summary_split_label => 'Split';

  @override
  String get onboarding_summary_focus_label => 'Focus';

  @override
  String get onboarding_summary_confirm_hint =>
      'By confirming, HAVOK will generate your personalized workout plan.';

  @override
  String get onboarding_tdee_info_title => 'What is TDEE?';

  @override
  String get onboarding_tdee_info_body =>
      'TDEE (Total Daily Energy Expenditure) is the number of calories your body burns per day. We use this as a baseline to calculate your goals.';

  @override
  String get onboarding_completion_generating_title => 'Building your week';

  @override
  String get onboarding_completion_generating_body =>
      'I\'m using what you told me to design your first plan.';

  @override
  String get onboarding_completion_ready_title => 'Your week is ready';

  @override
  String get onboarding_completion_plan_fallback_desc =>
      'Personalized plan by HAVOK';

  @override
  String get onboarding_completion_starts_today_label => 'Starts today';

  @override
  String get onboarding_rest_day => 'Rest';

  @override
  String get onboarding_completion_adjust_hint =>
      'You can adjust everything later in Workouts and Settings.';

  @override
  String get onboarding_completion_regenerate_btn => 'Try a different split';

  @override
  String get onboarding_completion_fallback_title =>
      'Couldn\'t generate right now.';

  @override
  String get onboarding_completion_fallback_body_with_plan =>
      'I created a base plan to get you started — adjust whenever you want.';

  @override
  String get onboarding_completion_fallback_body_no_plan =>
      'Try again in a moment — you can build your workout manually in Workouts.';

  @override
  String get onboarding_completion_today_workout_label => 'Today\'s workout';

  @override
  String get onboarding_summary_review_title => 'Review Your Choices';

  @override
  String get onboarding_summary_perfect_body =>
      'Perfect! We\'ll use this information to create your personalized fitness experience!';

  @override
  String get onboarding_summary_edit_btn => 'Edit';

  @override
  String get common_loading => 'Loading…';

  @override
  String get dashboard_greeting_morning => 'Good Morning';

  @override
  String get dashboard_greeting_afternoon => 'Good Afternoon';

  @override
  String get dashboard_greeting_evening => 'Good Evening';

  @override
  String get dashboard_guest_user => 'Guest';

  @override
  String get dashboard_streak_label => 'Streak';

  @override
  String get dashboard_workouts_month_label => 'Workouts/month';

  @override
  String get dashboard_total_time_label => 'Total time';

  @override
  String get dashboard_achievements_label => 'Achievements';

  @override
  String dashboard_streak_value(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get dashboard_continue_workout_label => 'Continue';

  @override
  String get dashboard_delete_paused_title => 'Delete paused workout?';

  @override
  String get dashboard_delete_paused_body =>
      'Do you want to delete this paused workout? Progress will not be recovered.';

  @override
  String get dashboard_delete_btn => 'Delete';

  @override
  String get dashboard_workout_today_title => 'Today\'s workout';

  @override
  String get dashboard_workout_load_error_title => 'Could not load workouts';

  @override
  String get dashboard_workout_load_error_body =>
      'Check your connection and try again';

  @override
  String get dashboard_welcome_title => 'Welcome to BLDR';

  @override
  String get dashboard_welcome_subtitle => 'Log in to track your workouts';

  @override
  String get dashboard_login_btn => 'Log In';

  @override
  String get dashboard_workout_in_progress => 'Workout in progress';

  @override
  String get dashboard_finish_workout_btn => 'Finish workout';

  @override
  String get dashboard_workout_ready => 'Ready to train?';

  @override
  String get dashboard_workout_havok_generated =>
      'Generated by HAVOK during onboarding';

  @override
  String get dashboard_workout_next_session => 'Start next session';

  @override
  String get dashboard_workout_start_btn => 'Start workout';

  @override
  String get dashboard_finish_workout_dialog_title => 'Finish Workout';

  @override
  String get dashboard_finish_workout_dialog_body =>
      'Are you sure you want to complete your current workout?';

  @override
  String get dashboard_complete_workout_btn => 'Complete';

  @override
  String get dashboard_workout_completed_success =>
      'Workout finished successfully!';

  @override
  String get dashboard_workout_done_label => 'Completed';

  @override
  String get dashboard_done_duration_label => 'Duration';

  @override
  String get dashboard_done_sets_label => 'Sets';

  @override
  String get dashboard_done_volume_label => 'Volume';

  @override
  String dashboard_finish_workout_error(String error) {
    return 'Failed to finish workout: $error';
  }

  @override
  String get dashboard_no_workouts_available =>
      'No workouts available right now';

  @override
  String get dashboard_weight_goal_label => 'Target weight';

  @override
  String dashboard_goal_target(String value, String unit) {
    return 'goal $value $unit';
  }

  @override
  String get dashboard_goal_empty_title => 'Set your goal';

  @override
  String get dashboard_goal_empty_subtitle =>
      'Create a goal in the Progress tab';

  @override
  String get dashboard_calories_label => 'Calories';

  @override
  String dashboard_calories_of_target(int target) {
    return 'of $target kcal';
  }

  @override
  String get dashboard_macros_label => 'Macros';

  @override
  String get dashboard_macro_protein_abbrev => 'P';

  @override
  String get dashboard_macro_carbs_abbrev => 'C';

  @override
  String get dashboard_macro_fat_abbrev => 'F';

  @override
  String get dashboard_seven_days => '7 days';

  @override
  String dashboard_workouts_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '$count workout',
    );
    return '$_temp0';
  }

  @override
  String get dashboard_havok_insight_title => 'Your week at a glance';

  @override
  String get dashboard_havok_insight_body =>
      'Soon HAVOK will comment on your plan adherence, protein, and streak right here.';

  @override
  String get dashboard_havok_insight_action_btn => 'View progress';

  @override
  String dashboard_level_label(String level) {
    return 'Level $level';
  }

  @override
  String get dashboard_partners_title => 'Partners';

  @override
  String get dashboard_partner_view_offer_btn => 'View offer';

  @override
  String get dashboard_partner_copy_coupon_btn => 'Copy coupon';

  @override
  String get dashboard_partners_view_all_btn => 'View all';

  @override
  String dashboard_partner_coupon_copied(String coupon) {
    return 'Coupon \"$coupon\" copied!';
  }

  @override
  String get dashboard_quick_log_title => 'Quick Log';

  @override
  String get dashboard_quick_log_meal => 'Log Meal';

  @override
  String get dashboard_quick_log_workout => 'Log Exercise';

  @override
  String get dashboard_quick_log_weight => 'Log Weight';

  @override
  String get dashboard_quick_log_water => 'Log Water';

  @override
  String get whoop_card_connect_subtitle =>
      'Connect your Whoop to see Sleep, Recovery, and Strain.';

  @override
  String get whoop_card_connect_btn => 'Connect';

  @override
  String get whoop_card_today => 'Today';

  @override
  String get whoop_card_sleep_label => 'SLEEP';

  @override
  String get whoop_card_recovery_label => 'RECOVERY';

  @override
  String get whoop_card_strain_label => 'STRAIN';

  @override
  String get whoop_card_recovery_tip_low =>
      'Low recovery — prioritize rest today.';

  @override
  String get whoop_card_recovery_tip_med =>
      'Moderate recovery — light or technical workout.';

  @override
  String get whoop_card_recovery_tip_high =>
      'High recovery — ideal day for intense effort.';

  @override
  String get nav_tab_dashboard => 'Dashboard';

  @override
  String get nav_tab_workouts => 'Workouts';

  @override
  String get nav_tab_community => 'Community';

  @override
  String get nav_tab_nutrition => 'Nutrition';

  @override
  String get nav_tab_profile => 'Profile';

  @override
  String get nav_club_label => 'BLDR Club';

  @override
  String get component_workout_start_btn => 'Start';

  @override
  String component_series_label(int index) {
    return 'Set $index';
  }

  @override
  String get component_current_badge => 'Current';

  @override
  String component_kcal_label(int calories) {
    return '$calories kcal';
  }

  @override
  String component_macro_detail(
      String protein, String carbs, String fat, String portion) {
    return 'P ${protein}g · C ${carbs}g · F ${fat}g · $portion';
  }

  @override
  String get common_delete => 'Delete';

  @override
  String get workouts_title => 'Workouts';

  @override
  String get workouts_search_hint => 'Search workout…';

  @override
  String get workouts_today_hero_label => 'Today\'s workout';

  @override
  String workouts_today_with_label(String label) {
    return 'Today · $label';
  }

  @override
  String get workouts_today_hero_subtitle => 'Tap to see the full weekly plan';

  @override
  String get workouts_continue_title => 'Continue';

  @override
  String get workouts_active_banner_text => 'Workout in progress — continue';

  @override
  String get workouts_my_workouts => 'My workouts';

  @override
  String get workouts_created_by_me => 'Created by me';

  @override
  String get workouts_from_my_trainer => 'From my trainer';

  @override
  String get workouts_empty_state => 'No workouts created yet';

  @override
  String get workouts_empty_subtitle =>
      'Create your first personalized workout';

  @override
  String get workouts_create_btn => 'Create workout';

  @override
  String get workouts_from_photo_btn => 'From photo';

  @override
  String get workouts_photo_camera => 'Camera';

  @override
  String get workouts_photo_gallery => 'Gallery';

  @override
  String get workouts_photo_no_exercises =>
      'Could not identify exercises in the image. Try another photo.';

  @override
  String workouts_photo_error(String error) {
    return 'Error analyzing photo: $error';
  }

  @override
  String get workouts_trainer_empty_state => 'Trainer workouts — coming soon';

  @override
  String get workouts_trainer_empty_subtitle =>
      'Soon you\'ll be able to receive workouts from your personal trainer.';

  @override
  String get workouts_bldr_library => 'BLDR Library';

  @override
  String get workouts_see_less => 'See less';

  @override
  String get workouts_see_all => 'See all';

  @override
  String get workouts_bldr_empty => 'No BLDR workouts available';

  @override
  String get workouts_start_workout_btn => 'Start workout';

  @override
  String get workouts_exercises_header => 'Exercises';

  @override
  String workouts_exercises_count(int exercises, int sets) {
    return '$exercises · $sets sets';
  }

  @override
  String workouts_sets(int count) {
    return '$count sets';
  }

  @override
  String workouts_reps(int count) {
    return '$count reps';
  }

  @override
  String get workouts_no_exercises => 'No exercises';

  @override
  String get workouts_technique_unavailable =>
      'Technique not available for this exercise.';

  @override
  String get workouts_delete_title => 'Delete workout';

  @override
  String workouts_delete_body(String name) {
    return 'Are you sure you want to delete \"$name\"?\nThis action cannot be undone.';
  }

  @override
  String workouts_deleted_snackbar(String name) {
    return '\"$name\" deleted';
  }

  @override
  String workouts_delete_error(String error) {
    return 'Error deleting: $error';
  }

  @override
  String get workouts_start_error => 'Failed to start workout';

  @override
  String workouts_difficulty_label(int level) {
    return 'Level $level';
  }

  @override
  String get plan_current_week => 'Current week';

  @override
  String get plan_see_plan => 'See plan →';

  @override
  String get plan_workout_done => 'Workout done';

  @override
  String get plan_workout_not_done => 'Workout not done';

  @override
  String get plan_no_record => 'No record for this day.';

  @override
  String get plan_view_week_btn => 'View weekly plan';

  @override
  String get plan_title => 'My plan';

  @override
  String get plan_change_btn => 'Change';

  @override
  String plan_of_total_workouts(int total) {
    return 'of $total workouts';
  }

  @override
  String plan_workouts_count(int count) {
    return '$count workouts';
  }

  @override
  String plan_remaining(int count) {
    return '$count remaining this week';
  }

  @override
  String get plan_streak_singular => 'day in a row';

  @override
  String get plan_streak_plural => 'days in a row';

  @override
  String get plan_xp_week => 'XP this week';

  @override
  String plan_xp_earned(int xp) {
    return '+$xp XP';
  }

  @override
  String get plan_edit_sheet_title => 'Edit weekly plan';

  @override
  String get plan_split_section => 'Workout split';

  @override
  String get plan_days_section => 'Days of the week';

  @override
  String plan_training_rest_summary(int training, int rest) {
    return '$training workout · $rest rest';
  }

  @override
  String get plan_days_toggle_hint =>
      'Tap a day to toggle between workout and rest';

  @override
  String get plan_save_btn => 'Save changes';

  @override
  String get plan_save_success => 'Plan updated successfully!';

  @override
  String plan_save_error(String error) {
    return 'Error saving: $error';
  }

  @override
  String get plan_pro_title => 'Unlock the premium plan';

  @override
  String get plan_pro_subtitle => 'Customize each day of your week';

  @override
  String get plan_see_plans_btn => 'View plans';

  @override
  String get plan_pro_feature_1 => 'Choose a specific workout per day';

  @override
  String get plan_pro_feature_2 => 'Change the plan freely';

  @override
  String get plan_pro_feature_3 => 'Use custom workouts in your plan';

  @override
  String get plan_pro_feature_4 => 'Apple Watch sync';

  @override
  String get plan_pro_feature_5 => 'Advanced progress analytics';

  @override
  String get plan_do_now_btn => 'Do now';

  @override
  String get plan_today_sheet_title => 'Today\'s workout';

  @override
  String get plan_next_workout => 'View workout';

  @override
  String get plan_rest_day => 'Rest';

  @override
  String get plan_not_done => 'Not done';

  @override
  String get plan_extra_badge => 'Extra';

  @override
  String get plan_extras_label => 'Extras';

  @override
  String get plan_delete_record_btn => 'Delete record';

  @override
  String get plan_delete_record_title => 'Delete record?';

  @override
  String get plan_delete_record_body =>
      'Do you want to delete this workout record? This action cannot be undone.';

  @override
  String get plan_delete_record_error => 'Error deleting record.';

  @override
  String get plan_edit_btn => 'Edit plan';

  @override
  String get plan_register_extra_btn => 'Log extra';

  @override
  String get plan_extra_sheet_title => 'Log extra activity';

  @override
  String get plan_extra_sheet_subtitle => 'Activity outside the plan · +50 XP';

  @override
  String get plan_extra_type_label => 'Activity type';

  @override
  String get plan_extra_duration_label => 'Duration';

  @override
  String get plan_extra_notes_label => 'Notes (optional)';

  @override
  String get plan_extra_notes_hint => 'e.g. pickup soccer game with friends';

  @override
  String get plan_extra_register_btn => 'Log + 50 XP';

  @override
  String plan_extra_register_error(String error) {
    return 'Error logging: $error';
  }

  @override
  String get plan_extra_register_success => 'Activity logged! +50 XP';

  @override
  String get plan_paywall_muscle_message =>
      'Unlock full muscle analysis — BLDR CLUB';

  @override
  String get plan_paywall_muscle_btn => 'Explore BLDR Club';

  @override
  String get workout_stop_title => 'Finish workout now?';

  @override
  String get workout_stop_body =>
      'The session will be completed with the progress recorded so far.';

  @override
  String get workout_stop_btn => 'Finish now';

  @override
  String get workout_stop_label => 'Finish workout';

  @override
  String get workout_in_progress => 'IN PROGRESS';

  @override
  String get workout_time_label => 'TIME';

  @override
  String get workout_set_label => 'SET';

  @override
  String workout_exercise_of(int current, int total) {
    return 'Exercise $current of $total';
  }

  @override
  String workout_percent_done(int percent) {
    return '$percent% done';
  }

  @override
  String get workout_see_technique => 'View technique';

  @override
  String get workout_paywall_muscle_message =>
      'See which secondary muscles you\'re activating — BLDR Club';

  @override
  String get workout_technique_fallback => 'Technique';

  @override
  String get workout_execution_label => 'Execution';

  @override
  String get workout_no_instructions => 'No instructions available.';

  @override
  String get workout_load_kg => 'Load (kg)';

  @override
  String get workout_decrease_load => 'Decrease load';

  @override
  String get workout_increase_load => 'Increase load';

  @override
  String get workout_reps_label => 'Reps';

  @override
  String get workout_decrease_reps => 'Decrease reps';

  @override
  String get workout_increase_reps => 'Increase reps';

  @override
  String get workout_resting => 'RESTING';

  @override
  String workout_next_set(int set, int total) {
    return 'Next: set $set of $total';
  }

  @override
  String get workout_add_rest_label => 'Add 15 seconds to rest';

  @override
  String get workout_skip_rest => 'Skip rest';

  @override
  String get workout_exercises_label => 'Exercises';

  @override
  String get workout_set_current => 'Current';

  @override
  String get workout_next_up => 'Up next';

  @override
  String get workout_skip_exercise => 'Skip exercise';

  @override
  String get workout_confirm_set_btn => 'Confirm set';

  @override
  String get workout_rest_edit_label => 'Edit rest time';

  @override
  String get workout_rest_sheet_title => 'Rest time';

  @override
  String get workout_confirm_btn => 'Confirm';

  @override
  String get workout_finished_title => 'Workout Complete!';

  @override
  String get workout_stat_time => 'Time';

  @override
  String get workout_stat_sets => 'Sets';

  @override
  String get workout_finish_btn => 'Finish';

  @override
  String get common_today => 'Today';

  @override
  String get common_required_field => 'Required field';

  @override
  String get common_invalid_value => 'Invalid value';

  @override
  String get common_unauthenticated => 'User not authenticated.';

  @override
  String get nutrition_food_removed => 'Food removed successfully!';

  @override
  String get nutrition_remove_error => 'Failed to remove item.';

  @override
  String get nutrition_daily_summary => 'Daily summary';

  @override
  String get nutrition_protein => 'Protein';

  @override
  String get nutrition_carbs => 'Carbs';

  @override
  String get nutrition_fat => 'Fat';

  @override
  String get nutrition_remaining_today => 'Remaining today';

  @override
  String get nutrition_goal_exceeded => 'Goal exceeded';

  @override
  String get nutrition_iqd_gauge_label => 'DQI · /100';

  @override
  String get nutrition_fiber => 'Fiber';

  @override
  String get nutrition_sodium => 'Sodium';

  @override
  String get nutrition_sugars => 'Sugars';

  @override
  String get nutrition_iqd_premium_msg =>
      'Diet quality analysis (DQI)\\navailable on Premium';

  @override
  String get nutrition_iqd_premium_btn => 'Go Premium';

  @override
  String get nutrition_meals_section => 'Meals';

  @override
  String get nutrition_photo_meal_btn => 'Photo of meal';

  @override
  String get nutrition_search_btn => 'Search food';

  @override
  String get nutrition_no_food => 'No food';

  @override
  String get nutrition_add_btn => 'Add';

  @override
  String get nutrition_unnamed_food => 'Unnamed food';

  @override
  String get nutrition_item_id_missing => 'Food item ID not found.';

  @override
  String get nutrition_item_action_question =>
      'What do you want to do with this item?';

  @override
  String get nutrition_edit_quantity => 'Edit quantity';

  @override
  String get nutrition_remove_item => 'Remove item';

  @override
  String get nutrition_breakfast => 'Breakfast';

  @override
  String get nutrition_snack => 'Snack';

  @override
  String get nutrition_lunch => 'Lunch';

  @override
  String get nutrition_pre_workout => 'Pre-workout';

  @override
  String get nutrition_post_workout => 'Post-workout';

  @override
  String get nutrition_dinner => 'Dinner';

  @override
  String nutrition_add_to_meal(String mealType) {
    return 'Add to: $mealType';
  }

  @override
  String get nutrition_search_db_hint => 'Search food database...';

  @override
  String get nutrition_photo_auto_label =>
      'Meal photo — automatic identification';

  @override
  String get nutrition_coming_soon => 'Coming soon';

  @override
  String get nutrition_select_category => 'Select a category or search above.';

  @override
  String get nutrition_cat_meat => 'Meat & Poultry';

  @override
  String get nutrition_cat_fish => 'Fish & Seafood';

  @override
  String get nutrition_cat_eggs => 'Eggs';

  @override
  String get nutrition_cat_dairy => 'Dairy';

  @override
  String get nutrition_cat_fruits => 'Fruits';

  @override
  String get nutrition_cat_vegetables => 'Vegetables';

  @override
  String get nutrition_cat_grains => 'Grains & Cereals';

  @override
  String get nutrition_cat_fats => 'Fats & Oils';

  @override
  String get nutrition_cat_nuts => 'Nuts & Seeds';

  @override
  String get nutrition_cat_sweets => 'Sweets & Desserts';

  @override
  String get nutrition_cat_drinks => 'Beverages';

  @override
  String get nutrition_cat_fastfood => 'Fast Food';

  @override
  String get nutrition_cat_processed => 'Processed Foods';

  @override
  String get nutrition_cat_readymeals => 'Ready Meals';

  @override
  String get nutrition_cat_sauces => 'Sauces & Seasonings';

  @override
  String get nutrition_cat_supplements => 'Supplements';

  @override
  String get hydration_title => 'Hydration';

  @override
  String get hydration_loading => 'Loading...';

  @override
  String get hydration_consumed => 'Water consumed';

  @override
  String hydration_remaining(String value) {
    return '${value}L remaining';
  }

  @override
  String get hydration_total_today => 'Total today';

  @override
  String get hydration_entries => 'Entries';

  @override
  String get hydration_goal_percent => '% of goal';

  @override
  String get hydration_custom_amount => 'Custom amount';

  @override
  String get hydration_remove_last => 'Remove last entry';

  @override
  String get hydration_log_error => 'Failed to log water';

  @override
  String get hydration_add_btn => 'Add';

  @override
  String get hydration_no_data => 'You haven\'t logged any water today.';

  @override
  String get hydration_remove_title => 'Remove water';

  @override
  String get hydration_too_small => 'Amount too small to remove here.';

  @override
  String hydration_removed(int amount) {
    return 'Removed: ${amount}ml';
  }

  @override
  String get hydration_remove_error => 'Failed to remove water';

  @override
  String get nutrition_search_error => 'Search error.';

  @override
  String get nutrition_search_type_prompt => 'Type to search foods.';

  @override
  String get nutrition_no_results => 'No results found.';

  @override
  String get nutrition_img_not_implemented =>
      'Image recognition not yet implemented';

  @override
  String get nutrition_search_food_title => 'Search Food';

  @override
  String get nutrition_search_hint => 'Search foods...';

  @override
  String get nutrition_popular_foods => 'Popular Foods';

  @override
  String nutrition_search_results_count(int count) {
    return 'Search Results ($count)';
  }

  @override
  String get nutrition_scan_title => 'Scan Barcode';

  @override
  String get nutrition_scan_hint => 'Point the camera at the barcode';

  @override
  String get nutrition_scan_auto => 'The code will be detected automatically';

  @override
  String get nutrition_scan_flash => 'Flash';

  @override
  String get nutrition_scan_camera_label => 'Camera';

  @override
  String get nutrition_tab_recent => 'Recent';

  @override
  String get nutrition_tab_favorites => 'Favorites';

  @override
  String get nutrition_tab_manual => 'Manual';

  @override
  String get nutrition_category_empty => 'No food found for this category.';

  @override
  String get nutrition_recent_empty => 'No recent foods.';

  @override
  String get nutrition_favorites_empty => 'No favorites saved yet.';

  @override
  String get nutrition_favorites_hint =>
      'Use \"Manual\" and check \"Save to favorites\".';

  @override
  String get nutrition_iqd_impact_label => 'DQI impact';

  @override
  String get nutrition_saving => 'Saving...';

  @override
  String nutrition_add_meal_btn(String mealType) {
    return 'Add $mealType';
  }

  @override
  String get nutrition_food_name_label => 'Food name';

  @override
  String get nutrition_essential_label => 'Essential';

  @override
  String get nutrition_calories => 'Calories';

  @override
  String get nutrition_carbs_short => 'Carbs';

  @override
  String get nutrition_iqd_quality_data => 'Quality data (DQI)';

  @override
  String get nutrition_fibers => 'Fiber';

  @override
  String get nutrition_save_favorites => 'Save to favorites';

  @override
  String get nutrition_set_portion => 'Set portion';

  @override
  String get nutrition_grams => 'Grams';

  @override
  String get nutrition_food_label => 'Food';

  @override
  String get nutrition_unit => 'Unit';

  @override
  String get nutrition_unit_weight_label => 'Weight of 1 unit:';

  @override
  String get nutrition_unit_short => 'Unit';

  @override
  String get nutrition_quantity_label => 'Quantity:';

  @override
  String get nutrition_update_quantity => 'Update quantity';

  @override
  String get nutrition_add_food_btn => 'Add food';

  @override
  String get nutrition_favorites_load_error => 'Could not load favorites.';

  @override
  String get nutrition_fill_one_macro =>
      'Fill in at least one nutritional value.';

  @override
  String get nutrition_create_error => 'Failed to create item.';

  @override
  String nutrition_save_error(String error) {
    return 'Error saving: $error';
  }

  @override
  String get nutrition_item_updated => 'Item updated successfully!';

  @override
  String get nutrition_food_added => 'Food added successfully!';

  @override
  String nutrition_fail(String error) {
    return 'Failed: $error';
  }

  @override
  String get nutrition_scan_hint_qr => 'Point at the food barcode/QR code';

  @override
  String get progress_title => 'Progress';

  @override
  String get progress_load_error => 'Failed to load progress data';

  @override
  String get progress_period_7d => 'Last 7 days';

  @override
  String get progress_period_30d => 'Last 30 days';

  @override
  String get progress_period_3m => 'Last 3 months';

  @override
  String get progress_period_1y => 'Last year';

  @override
  String get progress_tab_general => 'General';

  @override
  String get progress_tab_body => 'Body';

  @override
  String get progress_tab_workouts => 'Workouts';

  @override
  String get progress_tab_nutrition => 'Nutrition';

  @override
  String get progress_loading => 'Loading data...';

  @override
  String get progress_export_compiling =>
      'Compiling full report (Body, Workout, Nutrition)...';

  @override
  String get progress_no_data_period => 'No data for this period.';

  @override
  String get progress_export_error => 'Error generating report.';

  @override
  String get achievements_title => 'Achievements';

  @override
  String achievements_unlocked_of_total(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String get achievements_category_first_steps => 'First Steps';

  @override
  String get achievements_category_workouts => 'Workouts';

  @override
  String get achievements_category_strength => 'Strength';

  @override
  String get achievements_category_milestones => 'Milestones';

  @override
  String get achievements_category_nutrition => 'Nutrition';

  @override
  String get goals_create_dialog_title => 'Create new goal';

  @override
  String get goals_title_field => 'Goal title';

  @override
  String get goals_description_field => 'Description';

  @override
  String get goals_target_value_field => 'Goal (target value)';

  @override
  String get goals_unit_field => 'Unit';

  @override
  String get goals_category_field => 'Category';

  @override
  String get goals_category_weight => 'Weight';

  @override
  String get goals_category_workout => 'Workout';

  @override
  String get goals_category_strength => 'Strength';

  @override
  String get goals_category_endurance => 'Endurance';

  @override
  String get goals_category_general => 'General';

  @override
  String get goals_set_deadline => 'Set deadline (optional)';

  @override
  String goals_deadline_set(String date) {
    return 'Deadline: $date';
  }

  @override
  String get goals_fill_required => 'Fill in title, goal, and unit';

  @override
  String get goals_create_btn => 'Create goal';

  @override
  String get goals_create_success => 'Goal created successfully!';

  @override
  String get goals_section_title => 'Goals';

  @override
  String get goals_create_first_btn => 'Create first goal';

  @override
  String get goals_empty_title => 'No active goals';

  @override
  String get goals_empty_instruction => 'Create goals to track your journey';

  @override
  String get goals_update_progress_title => 'Update progress';

  @override
  String get goals_update_progress_btn => 'Update progress';

  @override
  String goals_current_value_field(String unit) {
    return 'Current value ($unit)';
  }

  @override
  String get goals_update_btn => 'Update';

  @override
  String get goals_update_success => 'Progress updated successfully!';

  @override
  String get goals_more_options => 'More options';

  @override
  String get goals_pause => 'Pause goal';

  @override
  String get goals_paused => 'Goal paused';

  @override
  String get goals_delete => 'Delete goal';

  @override
  String get goals_deleted => 'Goal deleted';

  @override
  String get goals_overdue => 'Overdue';

  @override
  String get goals_due_today => 'Due today';

  @override
  String goals_days_remaining(int days) {
    return '${days}d remaining';
  }

  @override
  String get photo_progress_title => 'Progress photo';

  @override
  String get photo_add_sheet_title => 'Add photo';

  @override
  String get photo_option_camera => 'Camera';

  @override
  String get photo_option_gallery => 'Gallery';

  @override
  String get photo_permission_title => 'Permission required';

  @override
  String get photo_delete_title => 'Remove photo?';

  @override
  String get photo_delete_message => 'This cannot be undone.';

  @override
  String get photo_delete_btn => 'Remove';

  @override
  String get photo_deleted => 'Photo removed.';

  @override
  String get photo_comparison_title => 'Progress comparison';

  @override
  String get photo_comparison_before => 'Before';

  @override
  String get photo_comparison_after => 'After';

  @override
  String get photo_close_btn => 'Close';

  @override
  String get photo_swap_btn => 'Swap';

  @override
  String get photo_empty_title => 'No photos yet';

  @override
  String get photo_empty_instruction =>
      'Take photos to track your transformation';

  @override
  String get photo_compare_btn => 'Compare progress';

  @override
  String get photo_tips_title => 'Tips';

  @override
  String get photo_tips_content =>
      '• Take photos in the same lighting and pose\n• Wear similar clothes for consistency\n• Shoot from front, side, and back\n• Schedule weekly photos';

  @override
  String get photo_saved => 'Photo saved successfully!';

  @override
  String get photo_need_two => 'Add at least 2 photos to compare';

  @override
  String get photo_add_semantics => 'Add photo';

  @override
  String get progress_overview_title => 'Progress summary';

  @override
  String progress_overview_period(int days) {
    return 'Last $days days';
  }

  @override
  String get progress_stat_workouts => 'Workouts';

  @override
  String get progress_stat_time => 'Time';

  @override
  String get progress_stat_time_unit => 'hours';

  @override
  String get progress_stat_badges => 'Badges';

  @override
  String get progress_stat_badges_unit => 'unlocked';

  @override
  String get progress_stat_streak => 'Streak';

  @override
  String get progress_stat_streak_unit => 'days';

  @override
  String get progress_stat_total => 'total';

  @override
  String get measurements_label_weight => 'Weight';

  @override
  String get measurements_label_body_fat => 'Body Fat';

  @override
  String get measurements_label_muscle_mass => 'Muscle Mass';

  @override
  String measurements_add_dialog_title(String label) {
    return 'Add $label';
  }

  @override
  String measurements_value_field(String unit) {
    return 'Value ($unit)';
  }

  @override
  String get measurements_notes_field => 'Notes (optional)';

  @override
  String get measurements_save_success => 'Data saved successfully';

  @override
  String get measurements_save_error => 'Failed to save data';

  @override
  String measurements_empty_title(String label) {
    return 'No $label data yet';
  }

  @override
  String get measurements_empty_instruction =>
      'Log a value to track your progress';

  @override
  String measurements_current_label(String label) {
    return 'Current · $label';
  }

  @override
  String get measurements_recent_title => 'Recent entries';

  @override
  String measurements_register_btn(String label) {
    return 'Log $label';
  }

  @override
  String measurements_time_days_ago(int days) {
    return '${days}d ago';
  }

  @override
  String measurements_time_hours_ago(int hours) {
    return '${hours}h ago';
  }

  @override
  String measurements_time_minutes_ago(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String get measurements_time_now => 'Now';

  @override
  String get export_title => 'Export Progress';

  @override
  String get export_subtitle => 'Choose how you want to view your data';

  @override
  String get export_pdf_title => 'Official Report (PDF)';

  @override
  String get export_pdf_desc =>
      'Formatted document with history and brand design';

  @override
  String get export_csv_title => 'Data Spreadsheet (CSV)';

  @override
  String get export_csv_desc => 'Raw file for external analysis or backup';

  @override
  String get export_share_title => 'Share Summary';

  @override
  String get export_share_desc => 'Quick text for WhatsApp or social media';

  @override
  String get workout_progress_consistency => 'Consistency';

  @override
  String get workout_progress_less => 'Less';

  @override
  String get workout_progress_more => 'More';

  @override
  String workout_progress_tooltip(int count, String date) {
    return '$count workouts on $date';
  }

  @override
  String get workout_progress_completed => 'Completed';

  @override
  String get workout_progress_avg_duration => 'Avg duration';

  @override
  String get workout_progress_total_time => 'Total time';

  @override
  String get workout_progress_recent_title => 'Recent workouts';

  @override
  String get workout_progress_empty => 'No workouts yet';

  @override
  String get workout_progress_today => 'Today';

  @override
  String get workout_progress_yesterday => 'Yesterday';

  @override
  String workout_progress_days_ago(int days) {
    return '${days}d ago';
  }

  @override
  String get workout_progress_recently => 'Recently';

  @override
  String get nutrition_analytics_avg_daily => 'Daily average';

  @override
  String get nutrition_analytics_days_on_target => 'Days on target';

  @override
  String get nutrition_analytics_adherence_title => 'Diet adherence';

  @override
  String get nutrition_analytics_calorie_goal => 'Calorie goal';

  @override
  String get nutrition_analytics_no_recent_data => 'No recent data';

  @override
  String get nutrition_analytics_log_meals_hint =>
      'Log your meals to see the chart';

  @override
  String get nutrition_analytics_calorie_history => 'Calorie history';

  @override
  String get nutrition_analytics_goal_label => 'Goal';

  @override
  String get nutrition_analytics_macros_title => 'Macros for the period';

  @override
  String get nutrition_analytics_no_meals => 'No meals logged for this period';

  @override
  String get nutrition_analytics_iqd_title => 'DQI evolution';

  @override
  String get nutrition_analytics_iqd_subtitle => 'Diet quality index';

  @override
  String get nutrition_analytics_no_iqd => 'Not enough data for DQI';

  @override
  String get nutrition_analytics_meals_title => 'Meals — last 7 days';

  @override
  String get nutrition_analytics_no_meals_7d =>
      'No meals logged in the last 7 days';

  @override
  String get nutrition_analytics_today => 'Today';

  @override
  String get nutrition_analytics_protein => 'Protein';

  @override
  String get nutrition_analytics_carbs => 'Carbs';

  @override
  String get nutrition_analytics_fat => 'Fat';

  @override
  String get nutrition_analytics_pct_of_goal => '% of goal';

  @override
  String get nutrition_meal_type_cafe => 'Breakfast';

  @override
  String get nutrition_meal_type_almoco => 'Lunch';

  @override
  String get nutrition_meal_type_lanche => 'Snack';

  @override
  String get nutrition_meal_type_jantar => 'Dinner';

  @override
  String get nutrition_meal_type_outro => 'Other';

  @override
  String get profile_title => 'My profile';

  @override
  String get profile_error => 'Error loading profile';

  @override
  String get profile_plan_choose_title => 'Choose Your Plan';

  @override
  String get profile_plan_choose_subtitle => 'Unlock BLDR\'s full potential';

  @override
  String get profile_plan_popular_badge => 'POPULAR';

  @override
  String profile_plan_annual_prefix(String price) {
    return 'or $price';
  }

  @override
  String get profile_plan_current => 'Current Plan';

  @override
  String get profile_plan_choose_btn => 'Choose Plan';

  @override
  String profile_plan_load_error(String error) {
    return 'Error loading plans: $error';
  }

  @override
  String get profile_photo_change_title => 'Change profile photo';

  @override
  String get profile_photo_remove_btn => 'Remove Photo';

  @override
  String get profile_measurements_title => 'Body Measurements';

  @override
  String get profile_measurements_height => 'Height (cm)';

  @override
  String get profile_measurements_target_weight => 'Target Weight (kg)';

  @override
  String get profile_measurements_saved => 'Measurements saved!';

  @override
  String get profile_cancel_subscription_title => 'Cancel Subscription';

  @override
  String get profile_cancel_subscription_before =>
      'We\'re implementing automatic in-app cancellation for your subscription.\n\nIf you\'d like to cancel, please contact us at ';

  @override
  String get profile_cancel_subscription_after =>
      ' and we\'ll process your cancellation.\n\nThank you for your understanding — we\'ll miss you in the BLDR CLUB community.';

  @override
  String get profile_permission_title => 'Permission Required';

  @override
  String get profile_permission_body =>
      'Notifications are blocked in device settings. To re-enable them, go to the app settings.';

  @override
  String get profile_open_settings_btn => 'Open Settings';

  @override
  String get profile_updated => 'Profile updated successfully!';

  @override
  String profile_update_error(String error) {
    return 'Error updating profile: $error';
  }

  @override
  String get profile_photo_updated => 'Profile photo updated!';

  @override
  String profile_photo_update_error(String error) {
    return 'Error updating photo: $error';
  }

  @override
  String get profile_photo_removed => 'Profile photo removed!';

  @override
  String profile_photo_remove_error(String error) {
    return 'Error removing photo: $error';
  }

  @override
  String profile_camera_error(String error) {
    return 'Error using camera: $error';
  }

  @override
  String profile_gallery_error(String error) {
    return 'Error choosing image: $error';
  }

  @override
  String profile_notifications_error(String error) {
    return 'Error updating notifications: $error';
  }

  @override
  String get profile_plan_free => 'Free Plan';

  @override
  String get profile_plan_premium => 'Premium Plan';

  @override
  String profile_xp_bar_level(int level, int xp) {
    return 'Level $level · $xp XP';
  }

  @override
  String profile_xp_bar_next_level(int nextLevel, int xpNext) {
    return 'Level $nextLevel in $xpNext XP';
  }

  @override
  String profile_xp_bar_to_next(int toNext) {
    return '+$toNext XP to level up';
  }

  @override
  String get profile_stat_total_workouts => 'Total workouts';

  @override
  String get profile_stat_hours_trained => 'Hours trained';

  @override
  String get profile_stat_current_streak => 'Current streak';

  @override
  String get profile_stat_achievements => 'Achievements';

  @override
  String get profile_duels_title => 'Duels';

  @override
  String get profile_duels_wins => 'Wins';

  @override
  String get profile_duels_losses => 'Losses';

  @override
  String get profile_duels_win_rate => 'Win rate';

  @override
  String get profile_badges_section => 'Achievements';

  @override
  String get profile_next_achievement => 'Next achievement';

  @override
  String get profile_achievement_almost => 'Almost there!';

  @override
  String profile_achievement_do_workout_singular(int n) {
    return 'Do $n more workout';
  }

  @override
  String profile_achievement_do_workout_plural(int n) {
    return 'Do $n more workouts';
  }

  @override
  String profile_achievement_maintain_streak_singular(int n) {
    return 'Keep your streak for $n more day';
  }

  @override
  String profile_achievement_maintain_streak_plural(int n) {
    return 'Keep your streak for $n more days';
  }

  @override
  String profile_achievement_calorie_goal_singular(int n) {
    return 'Hit your calorie goal for $n more day';
  }

  @override
  String profile_achievement_calorie_goal_plural(int n) {
    return 'Hit your calorie goal for $n more days';
  }

  @override
  String profile_achievement_log_meal_singular(int n) {
    return 'Log $n more meal';
  }

  @override
  String profile_achievement_log_meal_plural(int n) {
    return 'Log $n more meals';
  }

  @override
  String profile_achievement_earn_xp(int n) {
    return 'Earn $n more XP';
  }

  @override
  String profile_achievement_reach_level(int n) {
    return 'Reach level $n in the Club';
  }

  @override
  String profile_achievement_complete_workout_singular(int n) {
    return 'Complete $n more workout';
  }

  @override
  String profile_achievement_complete_workout_plural(int n) {
    return 'Complete $n more workouts';
  }

  @override
  String get profile_achievement_keep_going => 'Keep pushing!';

  @override
  String get profile_weight_card_title => 'Weight · last 30 days';

  @override
  String get profile_see_all => 'See all →';

  @override
  String get profile_progress_section => 'Your progress';

  @override
  String get profile_stat_total_time => 'Total time';

  @override
  String profile_rank_position(int position) {
    return '#$position in ranking';
  }

  @override
  String get profile_sign_in_message =>
      'Check out my BLDR profile!\n\nJoin the BLDR CLUB community!';

  @override
  String get profile_notifications_enabled => 'Enabled';

  @override
  String get profile_notifications_disabled => 'Disabled';

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_section_account => 'Account';

  @override
  String get settings_edit_profile => 'Edit profile';

  @override
  String get settings_edit_profile_subtitle => 'Name, email, phone';

  @override
  String get settings_share_profile => 'Share profile';

  @override
  String get settings_section_plan => 'Plan & subscription';

  @override
  String get settings_current_plan_row => 'Current plan';

  @override
  String get settings_manage_subscription => 'Manage subscription';

  @override
  String get settings_manage_subscription_subtitle =>
      'Payment, invoices, cancel';

  @override
  String get settings_section_workout => 'Workout';

  @override
  String get settings_workout_preferences => 'Workout preferences';

  @override
  String get settings_workout_preferences_subtitle =>
      'Update your initial preferences';

  @override
  String get settings_goals_row => 'Goals';

  @override
  String get settings_goals_subtitle => 'Weight, calories, macros';

  @override
  String get settings_section_app => 'App';

  @override
  String get settings_notifications_row => 'Notifications';

  @override
  String get settings_notifications_enabled => 'Enabled';

  @override
  String get settings_notifications_disabled => 'Disabled';

  @override
  String get settings_language_row => 'Language';

  @override
  String get settings_language_subtitle => 'Português, English, Italiano';

  @override
  String get settings_privacy_row => 'Privacy';

  @override
  String get settings_privacy_subtitle => 'Ranking and feed visibility';

  @override
  String get settings_section_integrations => 'Integrations';

  @override
  String get settings_whoop_synced => 'Recovery, Strain, and Sleep synced';

  @override
  String get settings_whoop_connected_badge => 'Connected';

  @override
  String get settings_whoop_disconnect_btn => 'Disconnect';

  @override
  String get settings_whoop_connect_subtitle => 'Connect your Whoop';

  @override
  String get settings_apple_health => 'Apple Health';

  @override
  String get settings_soon_badge => 'Coming soon';

  @override
  String get settings_watchables => 'Watches & wearables';

  @override
  String get settings_section_support => 'Support';

  @override
  String get settings_help_center => 'Help center';

  @override
  String get settings_terms => 'Terms of use';

  @override
  String get settings_privacy_policy_row => 'Privacy policy';

  @override
  String get settings_section_about => 'About';

  @override
  String get settings_version_row => 'Version';

  @override
  String settings_copyright(int year) {
    return '© $year BLDR Fitness. All rights reserved.';
  }

  @override
  String get settings_sign_out_row => 'Sign out';

  @override
  String get settings_delete_account_row => 'Delete account';

  @override
  String settings_version_footer(String version) {
    return 'BLDR · version $version';
  }

  @override
  String get settings_manage_sub_sheet_title => 'Manage subscription';

  @override
  String get settings_upgrade_btn => 'Upgrade';

  @override
  String get settings_upgrade_subtitle => 'Unlock premium features';

  @override
  String get settings_cancel_sub_btn => 'Cancel subscription';

  @override
  String get settings_cancel_sub_subtitle => 'End your BLDR CLUB subscription';

  @override
  String get settings_sign_out_dialog_title => 'Sign out';

  @override
  String get settings_sign_out_dialog_message =>
      'Are you sure you want to sign out?';

  @override
  String get settings_sign_out_dialog_confirm => 'Sign out';

  @override
  String settings_sign_out_error(String error) {
    return 'Error signing out: $error';
  }

  @override
  String get settings_delete_account_dialog_title => 'Delete Account';

  @override
  String get settings_delete_account_dialog_message =>
      'Are you sure you want to delete your account?\n\nAll your data and your subscription will be permanently removed. This action cannot be undone.';

  @override
  String get settings_delete_account_dialog_confirm => 'Yes, Delete';

  @override
  String settings_delete_account_error(String error) {
    return 'Error deleting account: $error';
  }

  @override
  String settings_cancel_sub_error(String error) {
    return 'Error loading plans: $error';
  }

  @override
  String get goals_screen_title => 'Goals';

  @override
  String get goals_macros_exceed => 'Sum of macros exceeds calorie goal.';

  @override
  String get goals_saved => 'Goals saved successfully!';

  @override
  String get goals_section_weight => 'WEIGHT';

  @override
  String get goals_current_weight_label => 'Current weight';

  @override
  String get goals_editable_in_progress => 'Editable in Progress';

  @override
  String get goals_target_weight_label => 'Target weight';

  @override
  String get goals_pace_title => 'Pace';

  @override
  String get goals_pace_subtitle => 'Speed of progress toward target';

  @override
  String get goals_section_nutrition => 'NUTRITION';

  @override
  String get goals_calorie_goal_label => 'Daily calorie goal';

  @override
  String get goals_calorie_calculated => 'Calculated by HAVOK';

  @override
  String get goals_use_calculated => 'Use calculated';

  @override
  String get goals_customize => 'Customize';

  @override
  String get goals_macros_title => 'Macronutrients';

  @override
  String get goals_macro_protein => 'Protein';

  @override
  String get goals_macro_carbs => 'Carbs';

  @override
  String get goals_macro_fat => 'Fat';

  @override
  String goals_macro_pct_calories(String pct) {
    return '$pct% of calories';
  }

  @override
  String get goals_footer_note =>
      'Changes affect Dashboard, Nutrition, and HAVOK context.';

  @override
  String get goals_save_btn => 'Save';

  @override
  String get privacy_title => 'Privacy';

  @override
  String get privacy_nickname_required =>
      'Enter a nickname or use your real name.';

  @override
  String get privacy_saved => 'Privacy updated.';

  @override
  String get privacy_section_identity => 'IDENTITY IN RANKING AND FEED';

  @override
  String get privacy_name_toggle_title => 'Name in ranking and feed';

  @override
  String get privacy_name_active_label => 'Nickname';

  @override
  String get privacy_name_inactive_label => 'Real name';

  @override
  String get privacy_name_inactive_subtitle => 'Real name (default)';

  @override
  String get privacy_nickname_hint => 'Nickname (max. 20 chars)';

  @override
  String get privacy_photo_toggle_title => 'Profile photo visible';

  @override
  String get privacy_photo_active_subtitle => 'Visible to everyone';

  @override
  String get privacy_photo_inactive_subtitle => 'Squad members only';

  @override
  String get privacy_photo_active_label => 'Everyone';

  @override
  String get privacy_photo_inactive_label => 'Squad';

  @override
  String get privacy_section_feed => 'ACTIVITY FEED';

  @override
  String get privacy_feed_toggle_title => 'Appear in community feed';

  @override
  String get privacy_feed_active_subtitle =>
      'Your activities appear in the feed';

  @override
  String get privacy_feed_inactive_subtitle =>
      'Activities don\'t appear to others';

  @override
  String get privacy_yes => 'Yes';

  @override
  String get privacy_no => 'No';

  @override
  String get privacy_reactions_toggle_title => 'Allow reactions';

  @override
  String get privacy_reactions_subtitle =>
      'Others can react to your activities';

  @override
  String get privacy_section_ranking => 'RANKING';

  @override
  String get privacy_ranking_toggle_title => 'Participate in public ranking';

  @override
  String get privacy_ranking_active_subtitle => 'Appears in global ranking';

  @override
  String get privacy_ranking_inactive_subtitle =>
      'Hidden from global ranking (squad not affected)';

  @override
  String get privacy_legal_text =>
      'Your data is processed in accordance with our Privacy Policy.';

  @override
  String get privacy_legal_link => 'View policy →';

  @override
  String get privacy_save_btn => 'Save';

  @override
  String get language_sheet_title => 'App language';

  @override
  String get language_havok_note =>
      'Content generated by HAVOK will also be in the selected language.';

  @override
  String get language_pt_region => 'Brazil';

  @override
  String get language_en_region => 'United States';

  @override
  String get language_it_region => 'Italy';

  @override
  String get language_soon_badge => 'Coming soon';

  @override
  String get edit_profile_dialog_title => 'Edit Profile';

  @override
  String get edit_profile_name_label => 'Full Name';

  @override
  String get edit_profile_email_label => 'Email';

  @override
  String get edit_profile_email_tooltip => 'Email cannot be changed';

  @override
  String get edit_profile_phone_label => 'Phone (optional)';

  @override
  String get edit_profile_name_required => 'Name is required';

  @override
  String get edit_profile_save_btn => 'Save';

  @override
  String get edit_profile_cancel_btn => 'Cancel';

  @override
  String get common_save => 'Save';

  @override
  String get photo_camera_permission_body =>
      'Enable camera access in settings to record your progress.';

  @override
  String get photo_gallery_permission_body =>
      'Enable photo access in settings.';

  @override
  String get goals_create_semantics => 'Create goal';

  @override
  String get club_events_title => 'Events';

  @override
  String get club_announcements_title => 'Announcements';

  @override
  String get club_workouts_title => 'Workouts';

  @override
  String get club_workouts_subtitle => 'Library · Programs';

  @override
  String get club_sports_title => 'Sports';

  @override
  String get club_sports_subtitle => 'Run · Protocols';

  @override
  String get club_community_title => 'Community';

  @override
  String get club_community_subtitle => 'Feed · Challenges';

  @override
  String get club_competition_title => 'Competition';

  @override
  String get club_competition_subtitle => 'Squads · Operations';

  @override
  String get club_weekly_operation => 'WEEKLY OPERATION';

  @override
  String get club_operation_completed => 'COMPLETED ✓';

  @override
  String club_operation_progress(Object current, Object goal, String unit) {
    return '$current of $goal $unit';
  }

  @override
  String club_operation_xp_reward(Object xp) {
    return '+$xp XP on completion';
  }

  @override
  String club_level(Object level) {
    return 'Level $level';
  }

  @override
  String club_ranking_badge(Object position) {
    return '#$position in ranking';
  }

  @override
  String club_xp_progress(Object current, Object total) {
    return '$current / $total XP';
  }

  @override
  String get havok_sheet_title => 'HAVOK';

  @override
  String get havok_sheet_subtitle => 'YOUR BLDR COACH';

  @override
  String get havok_input_placeholder => 'Ask HAVOK…';

  @override
  String get havok_disclaimer =>
      'HAVOK is an AI and can make mistakes. It does not replace medical or nutritional guidance.';

  @override
  String get havok_error_open => 'Couldn\'t open the conversation.';

  @override
  String get havok_no_reply => 'HAVOK didn\'t respond. Try again.';

  @override
  String havok_workout_exercises_tap(Object count) {
    return '$count exercises · tap to view';
  }

  @override
  String get club_competition_hub_title => 'OPERATIONS CENTER';

  @override
  String get club_create_operation => 'CREATE\nOPERATION';

  @override
  String get club_be_the_leader => 'Be the leader.';

  @override
  String get club_join_now => 'JOIN\nNOW';

  @override
  String get club_enter_code => 'Paste the code.';

  @override
  String get club_game_modes_header => 'GAME MODES';

  @override
  String get club_game_mode_survivor => 'SURVIVOR';

  @override
  String get club_game_mode_alfa => 'ALPHA';

  @override
  String get club_game_mode_roadrunner => 'ROADRUNNER';

  @override
  String get club_game_mode_hustle => 'HUSTLE';

  @override
  String get club_survivor_description =>
      'Anyone who goes 2 days without training is automatically eliminated.';

  @override
  String get club_alfa_description =>
      'Whoever accumulates the most total XP wins — all workouts count.';

  @override
  String get club_roadrunner_description =>
      'Whoever accumulates the most distance running wins.';

  @override
  String get club_hustle_description =>
      'The workout doesn\'t matter, showing up does. Most training days wins.';

  @override
  String get club_my_active_squads => 'MY ACTIVE SQUADS';

  @override
  String get club_no_active_operation => 'No active operation.';

  @override
  String get club_community_tab => 'Community';

  @override
  String get club_challenges_tab => 'Challenges';

  @override
  String get club_ranking_week => 'Weekly ranking';

  @override
  String get club_see_all => 'See all ›';

  @override
  String get club_my_duels => 'YOUR DUELS';

  @override
  String get club_collective_challenges => 'COLLECTIVE CHALLENGES';

  @override
  String get club_create => 'Create';

  @override
  String get club_duel_history => 'DUEL HISTORY';

  @override
  String get club_no_active_duel => 'No active duel';

  @override
  String get club_go_to_ranking => 'Go to Ranking and challenge someone!';

  @override
  String get club_no_collective_challenge => 'No active collective challenge';

  @override
  String get club_create_first_challenge => 'Tap \"Create\" and be the first!';

  @override
  String get club_no_ended_duel => 'No ended duels yet.';

  @override
  String get club_recent_activity => 'Recent activity';

  @override
  String get club_no_recent_activity => 'No recent activity.';

  @override
  String get club_your_position => 'Your position';

  @override
  String club_xp_to_next_position(Object xp, Object pos) {
    return '+$xp XP for #$pos';
  }

  @override
  String club_morale_sent(String name) {
    return 'You sent some hype to $name! 👊🔥';
  }

  @override
  String get ranking_duel_accepted =>
      'Challenge ACCEPTED! The battle has begun. 🔥';

  @override
  String get ranking_duel_refused => 'Challenge refused.';

  @override
  String get ranking_win_snackbar => 'CONGRATS! You won the duel! 🏆';

  @override
  String get ranking_you_suffix => ' (You)';

  @override
  String get ranking_you_label => 'YOU';

  @override
  String get ranking_rival_label => 'RIVAL';

  @override
  String get ranking_vs => 'VS';

  @override
  String get ranking_challenge_received => 'CHALLENGE RECEIVED';

  @override
  String get ranking_challenge_prompt =>
      ' challenged you to a duel!\nAre you in or out?';

  @override
  String get ranking_refuse_btn => 'Refuse';

  @override
  String get ranking_accept_btn => 'ACCEPT';

  @override
  String get ranking_yourself_msg => 'That\'s you, champ! Keep focused. 🔥';

  @override
  String get ranking_duel_title => '⚔️ START DUEL';

  @override
  String get ranking_duel_subtitle => 'First to hit the goal wins';

  @override
  String get ranking_xp_goal => 'XP GOAL';

  @override
  String get ranking_deadline => 'DEADLINE';

  @override
  String get ranking_winner_label => 'Winner';

  @override
  String get ranking_deadline_label => 'Deadline';

  @override
  String get ranking_badge_label => 'Badge';

  @override
  String get ranking_duelista => 'Duelist';

  @override
  String ranking_duel_sent(Object xp, String name) {
    return '⚔️ $xp XP duel sent to $name!';
  }

  @override
  String get ranking_duel_send_error => 'Error sending challenge.';

  @override
  String ranking_who_bets(Object xp, String prazo) {
    return 'First to hit $xp XP in $prazo wins';
  }

  @override
  String ranking_start_duel_btn(Object xp) {
    return 'START $xp XP DUEL';
  }

  @override
  String get havok_loading => 'Loading...';

  @override
  String havok_hello(String name) {
    return 'Hey, $name';
  }

  @override
  String get havok_tagline => 'Ready to push your limits?';

  @override
  String get havok_generate_training => 'WORKOUT GENERATION';

  @override
  String get havok_generate_btn => 'GENERATE HAVOK WORKOUT';

  @override
  String get havok_error_generate => 'Error generating workout. Try again.';

  @override
  String get havok_guest => 'Guest';

  @override
  String get havok_user_default => 'User';

  @override
  String get havok_loading_step1 => 'Fetching your profile info...';

  @override
  String get havok_loading_step2 => 'Generating your personalized workout...';

  @override
  String get havok_loading_step3 => 'All done!';

  @override
  String get free_workout_title => 'FREE WORKOUT';

  @override
  String get free_workout_describe => 'Describe the workout you want';

  @override
  String get free_workout_hint => 'Type your command here...';

  @override
  String get free_workout_btn => 'GENERATE WITH HAVOK';

  @override
  String get workout_library_title => 'HAVOK LIBRARY';

  @override
  String get workout_library_empty =>
      'You haven\'t generated any workouts yet.';

  @override
  String get workout_library_go_hub => 'Go to the HAVOK Hub to create one.';

  @override
  String get workout_library_error =>
      'An error occurred while fetching your workouts.';

  @override
  String get workout_detail_save => 'Save to library';

  @override
  String get workout_detail_saved => 'Saved ✓';

  @override
  String get workout_detail_start_now => 'Start now';

  @override
  String get workout_detail_add_plan => 'Add to plan';

  @override
  String get workout_detail_which_day => 'Which day of the week?';

  @override
  String get club_my_workouts => 'My workouts';

  @override
  String get club_created_by_me => 'Created by me';

  @override
  String get club_from_trainer => 'From my trainer';

  @override
  String get club_start_workout_btn => 'Start workout';

  @override
  String get club_no_workout_created => 'No workouts created yet';

  @override
  String get club_create_first_workout =>
      'Create your first personalized workout';

  @override
  String get club_trainer_programs_soon => 'Coming soon';

  @override
  String get club_trainer_programs_soon_desc =>
      'Soon you\'ll be able to receive\nworkouts from your personal trainer.';

  @override
  String get club_programs_title => 'Club Programs';

  @override
  String get club_programs_subtitle =>
      'Structured sequences · Exclusive to BLDR CLUB';

  @override
  String get club_see_all_arrow => 'See all →';

  @override
  String get club_no_workout_found => 'No workout found.';

  @override
  String get club_fail_start => 'Failed to start workout';

  @override
  String get club_create_workout => 'Create workout';

  @override
  String get club_from_photo => 'From photo';

  @override
  String get club_trainer_workouts => 'Trainer workouts';

  @override
  String get club_programs_soon => 'Programs coming soon';

  @override
  String get club_cardio_saved => 'Cardio session saved! 🔥';

  @override
  String get club_camera => 'Camera';

  @override
  String get club_gallery => 'Gallery';

  @override
  String get club_no_exercise_in_photo =>
      'Could not identify exercises in the image. Try another photo.';

  @override
  String get club_analyzing_photo => 'Analyzing workout sheet…';

  @override
  String get club_start_btn => 'Start';

  @override
  String get notifications_title => 'Notifications';

  @override
  String get notifications_mark_read => 'Mark as read';

  @override
  String get notifications_empty => 'No notifications';

  @override
  String get notifications_up_to_date => 'You\'re all caught up!';

  @override
  String get notifications_now => 'Now';

  @override
  String get notifications_today => 'Today';

  @override
  String get notifications_yesterday => 'Yesterday';

  @override
  String get notifications_this_week => 'This week';

  @override
  String get notifications_older => 'Older';

  @override
  String get notifications_general => 'General';

  @override
  String get notifications_see_duel => 'View duel';

  @override
  String get notifications_see_ranking => 'View ranking';

  @override
  String get notifications_see_challenge => 'View challenge';

  @override
  String get sports_title => 'Sports & Performance';

  @override
  String get sports_active_protocols => 'Active protocols';

  @override
  String get sports_trackers => 'Trackers';

  @override
  String get sports_round_timer => 'Round Timer';

  @override
  String get sports_round_timer_subtitle =>
      'Boxing · MMA · Jiu-Jitsu · Muay Thai';

  @override
  String get sports_match_tracker => 'Match Tracker';

  @override
  String get sports_match_tracker_subtitle => 'Tennis · Padel · Beach Tennis';

  @override
  String get sports_detected => 'Detected sports';

  @override
  String get sports_other => 'Other';

  @override
  String get sports_recommended => 'Recommended for you';

  @override
  String get sports_challenge_havok => 'Challenge HAVOK';

  @override
  String get sports_generate_workout => 'Generate workout plan';

  @override
  String get sports_select_sport => 'Select a sport or type another';

  @override
  String get sports_other_sport_hint => 'Or type another sport…';

  @override
  String get sports_generate_strategy => 'Generate strategy';

  @override
  String get sports_havok_processing => 'HAVOK processing…';

  @override
  String get sports_creating_strategy =>
      'Creating a personalized performance strategy.';

  @override
  String get sports_weekly => 'Your week';

  @override
  String sports_day_of(Object current, Object total) {
    return 'Day $current of $total';
  }

  @override
  String sports_active_time(String time) {
    return 'Active time: $time';
  }

  @override
  String get sports_corridas_sync => 'Runs synced · others on this device only';

  @override
  String get profile_retry => 'Try again';

  @override
  String get profile_duel => 'Challenge to duel';

  @override
  String get profile_react => '👊 React';

  @override
  String get profile_react_sent => '👊 Reaction sent!';

  @override
  String profile_ranking_position(Object pos) {
    return '#$pos Ranking';
  }

  @override
  String get profile_workouts_label => 'Workouts';

  @override
  String get profile_streak_label => 'Streak';

  @override
  String get profile_duels_label => 'Duels';

  @override
  String get profile_wins => 'Wins';

  @override
  String get profile_losses => 'Losses';

  @override
  String get profile_winrate => 'Win rate';

  @override
  String get profile_achievements => 'ACHIEVEMENTS';

  @override
  String get profile_activity => 'RECENT ACTIVITY';

  @override
  String get profile_athlete_bldr => 'BLDR Athlete';

  @override
  String get profile_athlete => 'Athlete';

  @override
  String profile_level(Object level) {
    return 'Level $level';
  }

  @override
  String profile_xp_to_next(Object next, Object xp) {
    return 'Level $next in $xp XP';
  }

  @override
  String get join_squad_title => 'Join Operation';

  @override
  String get join_squad_subtitle => 'Paste the invite code (e.g. K9X-2M1).';

  @override
  String get join_squad_code_label => 'ACCESS CODE';

  @override
  String get join_squad_btn => 'JOIN NOW';

  @override
  String get join_squad_not_found => 'No Squad found with this code.';

  @override
  String get join_squad_already_member =>
      'You\'re already a member of this Squad!';

  @override
  String join_squad_welcome(String name) {
    return 'Welcome to Squad $name! 👊';
  }

  @override
  String get squad_settings_saved => 'Settings saved! ✅';

  @override
  String get squad_settings_error => 'Error saving.';

  @override
  String get squad_now_private => 'Squad is now PRIVATE 🔒';

  @override
  String get squad_now_public => 'Squad is now PUBLIC 🌍';

  @override
  String get squad_edit_title => 'Edit Operation';

  @override
  String get squad_name_label => 'Squad name';

  @override
  String get squad_mission_label => 'Mission (Description)';

  @override
  String get squad_cancel => 'CANCEL';

  @override
  String get squad_save => 'SAVE';

  @override
  String get squad_daily_mission => 'Daily Mission';

  @override
  String get squad_daily_challenge => 'Daily Challenge';

  @override
  String get squad_define => 'SET';

  @override
  String get squad_score_limits => 'Score Limits';

  @override
  String get squad_score_limits_desc =>
      'Maximum XP a user can earn per day to prevent abuse.';

  @override
  String get paywall_title => 'Train at your limit, not others\'';

  @override
  String get paywall_subtitle =>
      'Unlock BLDR Club: workouts, challenges, and community all in one place.';

  @override
  String paywall_trial_badge(String days) {
    return '$days DAYS FREE';
  }

  @override
  String paywall_save_percent(String percent) {
    return 'SAVE $percent%';
  }

  @override
  String get paywall_plan_weekly => 'Weekly';

  @override
  String get paywall_plan_weekly_badge => 'MOST FLEXIBLE';

  @override
  String get paywall_per_week => '/week';

  @override
  String get paywall_best_value => 'BEST VALUE';

  @override
  String get paywall_plan_monthly => 'Monthly';

  @override
  String get paywall_plan_annual => 'Annual';

  @override
  String paywall_monthly_equiv(String price) {
    return 'equivalent to $price/month';
  }

  @override
  String get paywall_benefits_title => 'Included in all plans';

  @override
  String get paywall_subscribe_weekly_btn => 'Subscribe to weekly plan';

  @override
  String get paywall_subscribe_annual_btn => 'Subscribe to annual plan';

  @override
  String paywall_start_trial_btn(String days) {
    return 'Start $days days free';
  }

  @override
  String get paywall_subscribe_monthly_btn => 'Subscribe to monthly plan';

  @override
  String get paywall_processing => 'Processing…';

  @override
  String get paywall_redeem => 'Redeem code';

  @override
  String get paywall_restore => 'Restore purchases';

  @override
  String get paywall_load_error =>
      'Could not load plans right now. Please try again in a moment.';

  @override
  String get paywall_billing_title => 'Billing details';

  @override
  String get paywall_billing_name_label => 'Full name';

  @override
  String get paywall_billing_email_label => 'Email';

  @override
  String get checkout_screen_title => 'BLDR Checkout';

  @override
  String get checkout_choose_plan_title => 'Choose Your Plan';

  @override
  String get checkout_choose_plan_subtitle =>
      'Select the plan that best fits your goals';

  @override
  String get checkout_billing_info_title => 'Billing Information';

  @override
  String get checkout_billing_info_subtitle =>
      'Fill in your details to continue';

  @override
  String get checkout_name_label => 'Full Name';

  @override
  String get checkout_email_label => 'Email';

  @override
  String get checkout_continue_payment_btn => 'Continue to Payment';

  @override
  String get checkout_payment_title => 'Complete Payment';

  @override
  String get checkout_payment_subtitle =>
      'Confirm your details and finalize your subscription';

  @override
  String get checkout_order_summary => 'Order Summary';

  @override
  String get checkout_billing_annual => 'Annual billing';

  @override
  String get checkout_billing_monthly => 'Monthly billing';

  @override
  String get checkout_coupon_title => 'Discount Coupon (Optional)';

  @override
  String get checkout_coupon_label => 'Coupon code';

  @override
  String get checkout_coupon_apply_btn => 'Apply';

  @override
  String checkout_coupon_applied(String code) {
    return 'Coupon \"$code\" applied!';
  }

  @override
  String get checkout_apple_payment_title => 'Payment via App Store';

  @override
  String get checkout_apple_payment_subtitle =>
      'You\'ll be charged through your Apple account.';

  @override
  String get checkout_subscribe_btn => 'Subscribe';

  @override
  String get checkout_redeem_btn => 'Redeem offer code';

  @override
  String get checkout_privacy_policy => 'Privacy Policy';

  @override
  String get checkout_terms_of_use => 'Terms of Use (EULA)';

  @override
  String get checkout_success_title => 'Success!';

  @override
  String get checkout_success_default_message =>
      'Your subscription has been activated successfully!';

  @override
  String get checkout_success_active_message =>
      'Subscription activated successfully!';

  @override
  String get checkout_apple_success_message =>
      'Subscription completed successfully!';

  @override
  String checkout_success_plan(String name) {
    return 'Plan: $name';
  }

  @override
  String checkout_field_required(String field) {
    return 'Please fill in the $field field';
  }

  @override
  String get checkout_email_invalid => 'Please enter a valid email';

  @override
  String get checkout_card_info_title => 'Card Information';

  @override
  String get checkout_card_data_label => 'Card Details';

  @override
  String get checkout_card_helper => 'Enter your card number, expiry, and CVV';

  @override
  String get checkout_processing => 'Processing...';

  @override
  String get checkout_finalize_btn => 'Complete Payment';

  @override
  String get checkout_toggle_save_badge => 'SAVE';

  @override
  String get checkout_plan_popular_badge => 'POPULAR';

  @override
  String get checkout_trial_badge => '🎉 7 DAYS FREE INCLUDED';

  @override
  String checkout_savings_amount(String amount) {
    return 'Save $amount';
  }

  @override
  String get splash_tagline => 'BUILD YOUR BEST SELF';

  @override
  String get splash_connection_error_title => 'Connection Error';

  @override
  String get splash_init_error_msg =>
      'Failed to initialize the app. Please try again.';

  @override
  String get splash_retry_btn => 'Try again';

  @override
  String get splash_connection_failed => 'Connection Failed';

  @override
  String get splash_retry_shortly => 'The retry option will appear shortly';

  @override
  String app_init_error(String details) {
    return 'Error starting the app. Details: $details';
  }

  @override
  String get feedback_title => 'Feedback';

  @override
  String get feedback_report_bug => 'Report a bug';

  @override
  String get feedback_send_suggestion => 'Send a suggestion';

  @override
  String get feedback_chip_bug => 'Bug';

  @override
  String get feedback_chip_suggestion => 'Suggestion';

  @override
  String get feedback_chip_complaint => 'Complaint';

  @override
  String get feedback_chip_other => 'Other';

  @override
  String get feedback_bldr_greeting => 'Hi! How can I help you today?';

  @override
  String get feedback_bldr_select_type =>
      'Choose the type of feedback to get started.';

  @override
  String get feedback_bldr_bug_step1 =>
      'Got it! Describe the bug in as much detail as possible. What happened?';

  @override
  String get feedback_bldr_bug_step2 =>
      'Would you like to include a screenshot? (optional)';

  @override
  String get feedback_bldr_suggestion_step1 =>
      'Great! What is your suggestion? Describe what you\'d like to see in the app.';

  @override
  String get feedback_bldr_suggestion_step2 =>
      'Would you like to include an image to illustrate? (optional)';

  @override
  String get feedback_bldr_complaint_step1 =>
      'We\'re sorry you\'re having issues. Describe what happened.';

  @override
  String get feedback_bldr_complaint_step2 =>
      'Would you like to include a screenshot? (optional)';

  @override
  String get feedback_bldr_other_step1 =>
      'Go ahead! What would you like to share?';

  @override
  String get feedback_bldr_other_step2 =>
      'Would you like to include an image? (optional)';

  @override
  String get feedback_bldr_sending => 'Sending your feedback...';

  @override
  String get feedback_bldr_success => 'Message sent!';

  @override
  String feedback_bldr_protocol(String protocolo) {
    return 'Protocol: #$protocolo';
  }

  @override
  String get feedback_bldr_thanks =>
      'Thank you for your feedback. Our team will review it shortly.';

  @override
  String get feedback_hint_message => 'Type your message...';

  @override
  String get feedback_add_screenshot => 'Add image';

  @override
  String get feedback_remove_screenshot => 'Remove';

  @override
  String get feedback_send => 'Send';

  @override
  String get feedback_skip => 'Skip';

  @override
  String get feedback_error_retry => 'Try again';

  @override
  String feedback_chars_remaining(int count) {
    return '$count / 500';
  }

  @override
  String get paywall_club_logo_semantics => 'BLDR CLUB logo';

  @override
  String get paywall_elevate_performance => 'ELEVATE YOUR PERFORMANCE';

  @override
  String get paywall_performance_subtitle =>
      'Training, nutrition and intelligence connected so you can make real progress.';

  @override
  String get paywall_choose_plan => 'Choose your plan';

  @override
  String get paywall_weekly_description => 'Full access for one week';

  @override
  String get paywall_monthly_description => 'Full access, month to month';

  @override
  String get paywall_annual_description => 'The best way to progress all year';

  @override
  String get paywall_per_month => 'per month';

  @override
  String get paywall_per_year => 'per year';

  @override
  String get paywall_join_cta => 'Join BLDR CLUB';

  @override
  String paywall_selected_price_caption(String price) {
    return '$price · Cancel anytime';
  }

  @override
  String get paywall_load_error_title => 'We couldn\'t load plans right now.';

  @override
  String get paywall_load_error_body => 'Please try again in a moment.';

  @override
  String get paywall_feature => 'FEATURE';

  @override
  String get paywall_free => 'FREE';

  @override
  String get paywall_club => 'CLUB';

  @override
  String get paywall_comparison_semantics =>
      'Comparison between the free plan and BLDR CLUB';

  @override
  String get paywall_benefit_community => 'BLDR Community';

  @override
  String get paywall_benefit_havok => 'HAVOK AI';

  @override
  String get paywall_benefit_photo_workout => 'Workout from photo';

  @override
  String get paywall_benefit_analytics => 'Analytics';

  @override
  String get paywall_benefit_library => 'Library';

  @override
  String get paywall_benefit_nutrition => 'Nutrition';

  @override
  String get paywall_limited => 'Limited';

  @override
  String get paywall_complete => 'Full';

  @override
  String get paywall_unavailable => '—';

  @override
  String get paywall_available => 'Available';

  @override
  String get paywall_basic => 'Basic';

  @override
  String get paywall_advanced => 'Advanced';

  @override
  String get paywall_terms => 'Terms of use';

  @override
  String get paywall_privacy => 'Privacy policy';

  @override
  String get bootstrap_init_failed_title => 'BLDR couldn\'t start.';

  @override
  String get bootstrap_init_failed_body =>
      'Check your connection and try again.';

  @override
  String get paywall_sign_in_required => 'Sign in to continue.';

  @override
  String get paywall_options_unavailable =>
      'Subscription options aren\'t available yet.';

  @override
  String get paywall_options_retry_later =>
      'Subscription options aren\'t available yet. Please try again later.';

  @override
  String get paywall_option_unavailable =>
      'This subscription option isn\'t available.';

  @override
  String get paywall_access_confirmation_failed =>
      'We couldn\'t confirm your BLDR CLUB access.';

  @override
  String get paywall_payment_pending =>
      'Your payment is pending confirmation from the store.';

  @override
  String get paywall_redeem_unavailable =>
      'Code redemption will be available once subscription options finish loading.';

  @override
  String get paywall_restore_unavailable =>
      'Restore will be available once subscription options finish loading.';

  @override
  String get paywall_restore_after_update =>
      'Restore will be available after subscriptions are updated.';

  @override
  String get havok_entry_semantics => 'Open HAVOK';

  @override
  String dashboard_v2_level_xp(String current, String target) {
    return '$current / $target';
  }

  @override
  String get dashboard_v2_workout_today_label => 'TODAY\'S WORKOUT';

  @override
  String get dashboard_v2_start_workout_cta => 'START WORKOUT';

  @override
  String dashboard_v2_exercises_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '$count exercise',
    );
    return '$_temp0';
  }

  @override
  String dashboard_v2_workout_duration(int minutes) {
    return '~$minutes min';
  }

  @override
  String dashboard_v2_calories_of_target(String target) {
    return 'of $target kcal';
  }

  @override
  String get whoop_card_today_caps => 'TODAY';

  @override
  String get wearable_connect_label => 'YOUR INTEGRATIONS';

  @override
  String get wearable_connect_title_first => 'Connect your wearable';

  @override
  String get wearable_connect_title_other => 'Connect another device';

  @override
  String get wearable_connect_body =>
      'Track sleep, recovery and activity with data from your wearables.';

  @override
  String get wearable_connect_cta => 'CONNECT DEVICE';

  @override
  String get whoop_unavailable_title => 'Data unavailable';

  @override
  String get whoop_unavailable_body =>
      'We haven\'t received today\'s data yet.';

  @override
  String get whoop_unavailable_cta => 'CHECK CONNECTION';

  @override
  String get garmin_body_battery => 'BODY BATTERY';

  @override
  String get garmin_resting_hr => 'RESTING HR';

  @override
  String get garmin_sleep => 'SLEEP';

  @override
  String get garmin_footer => 'Garmin data · updated today';

  @override
  String get havok_insight_label => 'HAVOK · INSIGHT';

  @override
  String get havok_insight_chat_cta => 'CHAT WITH HAVOK';

  @override
  String get havok_insight_dismiss_semantics => 'Dismiss insight';

  @override
  String wearable_stack_position(int index, int total) {
    return 'Card $index of $total';
  }

  @override
  String get dashboard_rest_title => 'Rest day';

  @override
  String get dashboard_rest_subtitle =>
      'Today is for recovering and coming back stronger.';

  @override
  String get dashboard_rest_meta => 'Recovery is part of progress';

  @override
  String get dashboard_rest_cta => 'SEE MY PLAN';

  @override
  String get dashboard_noplan_title => 'No workout planned';

  @override
  String get dashboard_noplan_subtitle => 'Plan your week to get started.';

  @override
  String get dashboard_noplan_meta => 'Your next workout starts here';

  @override
  String get dashboard_noplan_cta => 'CREATE MY PLAN';

  @override
  String get dashboard_v2_in_progress_label => 'WORKOUT IN PROGRESS';

  @override
  String get dashboard_v2_done_label => 'WORKOUT COMPLETED';

  @override
  String get dashboard_v2_resume_cta => 'RESUME WORKOUT';

  @override
  String dashboard_v2_exercises_progress(int done, int total) {
    return '$done of $total exercises';
  }

  @override
  String get dashboard_v2_done_duration => 'DURATION';

  @override
  String get dashboard_v2_done_sets => 'SETS';

  @override
  String get dashboard_v2_done_volume => 'VOLUME';

  @override
  String get dashboard_v2_done_via_whoop => 'Completed via WHOOP';

  @override
  String get cw_eyebrow => 'CREATE WORKOUT';

  @override
  String get cw_title => 'Build your workout';

  @override
  String get cw_subtitle => 'Start with the basics. You can fine-tune later.';

  @override
  String get cw_name_label => 'WORKOUT NAME';

  @override
  String get cw_name_hint => 'Workout name';

  @override
  String get cw_type_label => 'WORKOUT TYPE';

  @override
  String get cw_type_strength => 'Strength';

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
  String get cw_soon => 'Coming soon';

  @override
  String get cw_add_exercises => 'ADD EXERCISES';

  @override
  String get cw_setup_hint =>
      'You set sets, reps and rest after selecting the exercises.';

  @override
  String get cw_build_title => 'Build workout';

  @override
  String cw_build_eyebrow(String name) {
    return '$name · STRENGTH';
  }

  @override
  String cw_selected_count(int count) {
    return '$count selected';
  }

  @override
  String get cw_create => 'CREATE';

  @override
  String get cw_hud_exercises => 'EXERCISES';

  @override
  String get cw_hud_sets => 'SETS';

  @override
  String get cw_hud_minutes => 'MINUTES';

  @override
  String get cw_hud_avg_rest => 'AVG. REST';

  @override
  String get cw_hud_helper => 'Updates with exercises and preferences';

  @override
  String get cw_selected_header => 'SELECTED';

  @override
  String get cw_selected_hint => 'tap values to edit';

  @override
  String get cw_value_sets => 'SETS';

  @override
  String get cw_value_reps => 'REPS';

  @override
  String get cw_value_rest => 'REST';

  @override
  String get cw_personalize => 'CUSTOMIZE SETS';

  @override
  String get cw_advanced_hint => 'Adjust load and reps per set';

  @override
  String get cw_add_set => 'ADD SET';

  @override
  String get cw_add_exercise => 'ADD EXERCISE';

  @override
  String get cw_add_exercise_hint =>
      'Search and select exercises in the library';

  @override
  String get cw_sheet_title => 'Add exercises';

  @override
  String get cw_search_hint => 'Search exercise';

  @override
  String get cw_all_exercises => 'ALL EXERCISES';

  @override
  String cw_exercise_count(int count) {
    return '$count exercises';
  }

  @override
  String cw_add_n(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ADD $count EXERCISES',
      one: 'ADD $count EXERCISE',
    );
    return '$_temp0';
  }

  @override
  String get cw_filter_all => 'All';

  @override
  String get cw_filter_back => 'Back';

  @override
  String get cw_filter_biceps => 'Biceps';

  @override
  String get cw_filter_chest => 'Chest';

  @override
  String get cw_filter_shoulders => 'Shoulders';

  @override
  String get cw_filter_legs => 'Legs';

  @override
  String get cw_filter_triceps => 'Triceps';

  @override
  String get cw_filter_core => 'Core';

  @override
  String get cw_filter_glutes => 'Glutes';

  @override
  String get cw_set_edit => 'Edit set';

  @override
  String get cw_set_remove => 'Remove set';

  @override
  String get cw_edit_sets_title => 'Sets';

  @override
  String get cw_edit_reps_title => 'Reps';

  @override
  String get cw_edit_rest_title => 'Rest';

  @override
  String get cw_confirm => 'Confirm';

  @override
  String get cw_overwrite_title => 'Replace custom sets?';

  @override
  String get cw_overwrite_body =>
      'This exercise\'s sets have different values. The new value will apply to all of them.';

  @override
  String get cw_overwrite_confirm => 'Replace';

  @override
  String get cw_cancel => 'Cancel';

  @override
  String get hub_tab_workout => 'Workout';

  @override
  String get hub_tab_sports => 'Sports';

  @override
  String get hub_search => 'Search';

  @override
  String get hub_today_label => 'Today\'s Workout';

  @override
  String get hub_today_hint => 'Tap to change the workout';

  @override
  String get hub_start => 'Start workout';

  @override
  String get hub_done => 'Completed';

  @override
  String get hub_done_sub => 'Workout completed';

  @override
  String hub_meta(int count, int minutes) {
    return '$count exercises • ~$minutes min';
  }

  @override
  String get hub_week_title => 'MY WEEK';

  @override
  String get hub_week_see => 'See week';

  @override
  String get hub_week_workouts => 'Workouts';

  @override
  String get hub_week_extras => 'Extras';

  @override
  String get hub_week_xp => 'XP';

  @override
  String get hub_my_workouts => 'MY WORKOUTS';

  @override
  String get hub_create => 'Create workout';

  @override
  String get hub_from_photo => 'From photo';

  @override
  String hub_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '$count workout',
    );
    return '$_temp0';
  }

  @override
  String hub_card_stats(int count, int minutes) {
    return '$count exercises · ~$minutes min';
  }

  @override
  String get hub_empty_title => 'No workouts created yet';

  @override
  String get hub_empty_sub => 'Create your first custom workout';

  @override
  String get hub_explore => 'EXPLORE';

  @override
  String get hub_explore_club => 'BLDR CLUB';

  @override
  String get hub_explore_club_sub => 'Exclusive features';

  @override
  String get hub_explore_library => 'BLDR LIBRARY';

  @override
  String get hub_explore_library_sub => 'Workouts built by the BLDR team';

  @override
  String get hub_explore_programs => 'Programs';

  @override
  String get hub_explore_programs_sub => 'Structured programs';

  @override
  String get hub_library_button => 'Workout library';

  @override
  String get hub_library_tip => 'Explore and create your workouts here.';

  @override
  String get hub_menu_library_title => 'BLDR LIBRARY';

  @override
  String get hub_menu_library_sub =>
      'A library of workouts made for you. Pick, add,';

  @override
  String get hub_menu_library_highlight => 'build';

  @override
  String get hub_menu_programs_title => 'TRAINING PROGRAMS';

  @override
  String get hub_menu_programs_sub =>
      'Structured exercise sequences with specific goals.';

  @override
  String get hub_menu_create_title => 'CREATE WORKOUT';

  @override
  String get hub_menu_create_sub => 'Build your own workout. You choose how.';

  @override
  String get hub_menu_photo_title => 'IMPORT FROM PHOTO';

  @override
  String get hub_menu_photo_sub =>
      'Turn your workout sheet into a BLDR workout.';

  @override
  String hub_card_exercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '$count exercise',
    );
    return '$_temp0';
  }

  @override
  String hub_card_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get hub_card_options => 'Workout options';

  @override
  String get hub_card_edit => 'Edit';

  @override
  String get hub_empty_cta => 'CREATE WORKOUT';

  @override
  String get ed_eyebrow => 'EDIT WORKOUT';

  @override
  String get ed_save => 'SAVE';

  @override
  String get ed_name_label => 'WORKOUT NAME';

  @override
  String get ed_category_label => 'CATEGORY';

  @override
  String get ed_section => 'EXERCISES';

  @override
  String get ed_default => 'EXERCISE DEFAULT';

  @override
  String get ed_sets_header => 'SETS · OPTIONAL CUSTOMIZATION';

  @override
  String ed_chip_sets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '$count set',
    );
    return '$_temp0';
  }

  @override
  String ed_chip_reps(String reps) {
    return '$reps reps';
  }

  @override
  String ed_default_rest(String rest) {
    return '$rest rest';
  }

  @override
  String get ed_remove_exercise => 'Remove exercise';

  @override
  String get ed_edit_name => 'Edit name';

  @override
  String get ed_options => 'Exercise options';

  @override
  String get ed_cat_strength => 'Strength';

  @override
  String get ed_cat_hiit => 'HIIT';

  @override
  String get ed_cat_cardio => 'Cardio';

  @override
  String get ed_cat_mobility => 'Mobility';

  @override
  String get ed_cat_mixed => 'Mixed';

  @override
  String get aw_hr => 'HR';

  @override
  String get aw_bpm => 'BPM';

  @override
  String get aw_kcal => 'KCAL';

  @override
  String aw_set_of(int total) {
    return 'of $total';
  }

  @override
  String get aw_workout => 'WORKOUT';

  @override
  String get aw_current => 'CURRENT EXERCISE';

  @override
  String aw_set_badge(int current, int total) {
    return 'SET $current/$total';
  }

  @override
  String get aw_execution => 'EXECUTION';

  @override
  String aw_target(int reps) {
    return 'TARGET  $reps reps';
  }

  @override
  String get aw_next_set => 'YOUR NEXT SET';

  @override
  String get aw_load => 'LOAD';

  @override
  String get aw_reps => 'REPS';

  @override
  String get aw_rest => 'REST';

  @override
  String get aw_add15 => '+15 s';

  @override
  String get aw_confirm => 'COMPLETE SET';

  @override
  String get aw_next => 'NEXT';

  @override
  String get aw_last => 'End of workout';

  @override
  String get aw_pause => 'Pause workout';

  @override
  String get aw_sheet_load => 'ADJUST LOAD';

  @override
  String get aw_sheet_reps => 'ADJUST REPS';

  @override
  String get sm_done_badge => 'COMPLETED';

  @override
  String get sm_message => 'Great session. Here\'s what you built today.';

  @override
  String get sm_session => 'SESSION SUMMARY';

  @override
  String get sm_duration => 'DURATION';

  @override
  String get sm_volume => 'VOLUME';

  @override
  String get sm_kg => 'KG';

  @override
  String get sm_sets => 'SETS';

  @override
  String get sm_exercises => 'EXERCISES';

  @override
  String get sm_highlights => 'HIGHLIGHTS';

  @override
  String get sm_new_pr => 'NEW PR';

  @override
  String sm_pr_value(String exercise, String kg) {
    return '$exercise · $kg kg';
  }

  @override
  String sm_pr_delta(String kg) {
    return '+$kg kg vs. previous best';
  }

  @override
  String get sm_xp => 'XP EARNED';

  @override
  String get sm_xp_hint => 'this session';

  @override
  String get sm_muscles => 'MUSCLES WORKED';

  @override
  String get sm_emphasis_back => 'Posterior emphasis';

  @override
  String get sm_emphasis_front => 'Anterior emphasis';

  @override
  String sm_phrase_two(String a, String b) {
    return '$a and $b took most of the stimulus this session.';
  }

  @override
  String sm_phrase_one(String a) {
    return '$a took most of the stimulus this session.';
  }

  @override
  String get sm_level_high => 'HIGH';

  @override
  String get sm_level_moderate => 'MODERATE';

  @override
  String get sm_share => 'SHARE WORKOUT';

  @override
  String get sm_finish => 'DONE';

  @override
  String get sh_title => 'SHARE';

  @override
  String get sh_subtitle => 'Choose how your workout goes to your Story';

  @override
  String get sh_tab_overlay => 'OVERLAY';

  @override
  String get sh_tab_card => 'CARD';

  @override
  String get sh_preview_overlay => 'OVERLAY PREVIEW';

  @override
  String get sh_preview_card => 'CARD PREVIEW';

  @override
  String get sh_transparent => 'TRANSPARENT BACKGROUND';

  @override
  String get sh_transparent_note =>
      'The content above is exported with a transparent background.';

  @override
  String get sh_card_hint => 'Exported at 1080 × 1920';

  @override
  String get sh_overlay_title => 'Essential overlay';

  @override
  String get sh_overlay_body =>
      'Name, Muscle Map and metrics. No card, PRs or redundant info.';

  @override
  String get sh_card_title => 'BLDR editorial card';

  @override
  String get sh_card_body =>
      'Muscle Map up front, integrated metrics and less interface language.';

  @override
  String get sh_share => 'SHARE';

  @override
  String get sh_sharing => 'GENERATING IMAGE…';

  @override
  String get sh_note => 'Optimized for Instagram Stories';

  @override
  String get sh_publish => 'Post to community';

  @override
  String get sh_completed => 'WORKOUT COMPLETED';

  @override
  String get sh_duration => 'DURATION';

  @override
  String get sh_volume => 'VOLUME';

  @override
  String get sh_sets => 'SETS';

  @override
  String get sh_share_text => 'Workout completed on BLDR';

  @override
  String get sh_share_error =>
      'The image was created, but sharing could not be opened.';

  @override
  String get sh_export_error => 'Could not create the image. Try again.';

  @override
  String get wk_extra_done_title => 'Activity completed';

  @override
  String wk_workout_done(String name) {
    return '$name — completed.';
  }

  @override
  String wk_extra_done(String name) {
    return '$name — completed.';
  }

  @override
  String get wk_extra_also => 'Extra activity also logged.';

  @override
  String get wk_workout_fallback => 'Workout';

  @override
  String ed_set_title(int n) {
    return 'SET $n';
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
  String get sm_less_prs => 'Show less';

  @override
  String get wd_eyebrow => 'WORKOUT DETAILS';

  @override
  String get wd_duration => 'DURATION';

  @override
  String get wd_exercises => 'EXERCISES';

  @override
  String get wd_volume => 'VOLUME';

  @override
  String get wd_last_time => 'LAST TIME';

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
      other: '$n exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String wd_sets_count(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String wd_reps(String range) {
    return '$range reps';
  }

  @override
  String get wd_start => 'START WORKOUT';

  @override
  String get wd_preview_note => 'Preview · edit from the menu';

  @override
  String get wd_edit => 'Edit workout';

  @override
  String get wd_duplicate => 'Duplicate workout';

  @override
  String get wd_delete => 'Delete workout';

  @override
  String get wd_delete_title => 'Delete workout?';

  @override
  String wd_delete_body(String name) {
    return '$name will be removed from your workouts. This can\'t be undone.';
  }

  @override
  String get wd_error => 'Couldn\'t load the workout.';

  @override
  String get wd_retry => 'Try again';

  @override
  String get wd_empty => 'This workout has no exercises yet.';

  @override
  String get wd_options => 'Workout options';

  @override
  String get ex_title => 'EXERCISE';

  @override
  String get ex_equipment => 'EQUIPMENT';

  @override
  String get ex_sets => 'SETS';

  @override
  String get ex_how => 'HOW TO DO IT';

  @override
  String get ex_tip => 'EXECUTION TIP';

  @override
  String get ex_back => 'BACK TO WORKOUT';

  @override
  String wd_copy_name(String name) {
    return '$name (copy)';
  }

  @override
  String get wd_duplicated => 'Workout duplicated';

  @override
  String get wd_duplicate_error => 'Couldn\'t duplicate the workout.';

  @override
  String get ms_title => 'MY WEEK';

  @override
  String get ms_subtitle => 'TAP OR DRAG TO ADJUST';

  @override
  String ms_workouts_planned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n workouts planned',
      one: '1 workout planned',
    );
    return '$_temp0';
  }

  @override
  String ms_rest_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rest days',
      one: '1 rest day',
    );
    return '$_temp0';
  }

  @override
  String get ms_instruction => 'DRAG OR TAP A WORKOUT TO REORGANIZE';

  @override
  String get ms_read_only => 'PAST WEEK · READ ONLY';

  @override
  String get ms_club_hint => 'THIS-WEEK ADJUSTMENTS ARE BLDR CLUB';

  @override
  String get ms_state_today => 'TODAY';

  @override
  String get ms_state_planned => 'PLANNED';

  @override
  String get ms_state_free => 'FREE';

  @override
  String get ms_state_done => 'DONE';

  @override
  String get ms_state_missed => 'MISSED';

  @override
  String get ms_state_in_progress => 'IN PROGRESS';

  @override
  String get ms_rest => 'REST';

  @override
  String get ms_free_day => 'Free day';

  @override
  String get ms_add_workout => 'Add workout';

  @override
  String get ms_management => 'MANAGE';

  @override
  String get ms_edit_plan => 'EDIT PLAN';

  @override
  String get ms_register_extra => 'LOG EXTRA';

  @override
  String get ms_footer => 'Tap to manage · hold the handle to drag';

  @override
  String get ms_workout_fallback => 'Workout';

  @override
  String get ms_actions_title => 'Day actions';

  @override
  String get ms_swap => 'Swap workout';

  @override
  String get ms_swap_sub => 'Pick another workout from the plan';

  @override
  String get ms_move => 'Move to another day';

  @override
  String get ms_move_sub => 'Reschedule this workout';

  @override
  String get ms_rest_action => 'Make it a rest day';

  @override
  String get ms_rest_action_sub =>
      'Remove from this day without deleting the workout';

  @override
  String get ms_start => 'Start workout';

  @override
  String get ms_start_sub => 'Start this workout now';

  @override
  String get ms_swap_hint => 'pick a workout from the plan';

  @override
  String get ms_confirm_swap => 'CONFIRM SWAP';

  @override
  String get ms_add_title => 'Add workout';

  @override
  String get ms_confirm_add => 'ADD WORKOUT';

  @override
  String get ms_move_title => 'Move workout';

  @override
  String get ms_move_hint => 'select the target day';

  @override
  String ms_dest_busy(String name) {
    return '$name · taken';
  }

  @override
  String get ms_dest_free => 'Rest · free';

  @override
  String get ms_dest_note => 'Taken day: the workouts will swap places.';

  @override
  String get ms_scope_title => 'APPLY TO';

  @override
  String get ms_scope_week => 'This week only';

  @override
  String get ms_scope_all => 'Every week';

  @override
  String get ms_no_templates =>
      'You don\'t have workouts yet. Create one in Workouts.';

  @override
  String get ms_club_section => 'BLDR CLUB';

  @override
  String get ms_saved_title => 'Week updated';

  @override
  String ms_saved_moved(String name, String day) {
    return '$name moved to $day';
  }

  @override
  String ms_saved_swapped(String a, String b) {
    return '$a and $b swapped days';
  }

  @override
  String ms_saved_rest(String day) {
    return '$day is now a rest day';
  }

  @override
  String ms_saved_set(String name, String day) {
    return '$name on $day';
  }

  @override
  String get ms_undo => 'UNDO';

  @override
  String get ms_save_error => 'Couldn\'t save. Your week was restored.';

  @override
  String get ms_undo_error => 'Couldn\'t undo.';

  @override
  String get ms_soon => 'Coming soon';

  @override
  String get ms_split_label => 'TRAINING SPLIT';

  @override
  String get ms_days_label => 'DAYS OF THE WEEK';

  @override
  String ms_days_summary(int t, int r) {
    return '$t workouts · $r rest';
  }

  @override
  String get ms_prev_week => 'Previous week';

  @override
  String get ms_next_week => 'Next week';

  @override
  String get ms_weekdays_short => 'MON,TUE,WED,THU,FRI,SAT,SUN';

  @override
  String get ms_weekdays_long =>
      'Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday';

  @override
  String get ms_weekdays_letter => 'M,T,W,T,F,S,S';

  @override
  String get ms_months =>
      'JANUARY,FEBRUARY,MARCH,APRIL,MAY,JUNE,JULY,AUGUST,SEPTEMBER,OCTOBER,NOVEMBER,DECEMBER';

  @override
  String get ms_months_short =>
      'JAN,FEB,MAR,APR,MAY,JUN,JUL,AUG,SEP,OCT,NOV,DEC';

  @override
  String get comm_shortcut_search => 'Search community';

  @override
  String get comm_shortcut_private => 'Private posts';

  @override
  String get comm_shortcut_challenges => 'Challenges';

  @override
  String get comm_shortcut_ranking => 'Leaderboard';

  @override
  String get comm_shortcut_notifications => 'Notifications';

  @override
  String get comm_create_post => 'Create post';

  @override
  String get comm_tab_explore => 'Explore';

  @override
  String get comm_tab_following => 'Following';

  @override
  String get comm_tab_squads => 'Squads';

  @override
  String get comm_new_posts => 'New posts';

  @override
  String get comm_follow => 'FOLLOW';

  @override
  String get comm_following_btn => 'FOLLOWING';

  @override
  String get comm_time_now => 'now';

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
  String get comm_type_workout => 'WORKOUT COMPLETED';

  @override
  String get comm_type_pr => 'NEW PR';

  @override
  String get comm_type_streak => 'STREAK';

  @override
  String get comm_type_activity => 'ACTIVITY';

  @override
  String get comm_type_imported => 'IMPORTED ACTIVITY';

  @override
  String comm_metric_volume(String value) {
    return '$value kg volume';
  }

  @override
  String comm_metric_sets(int n) {
    return '$n sets';
  }

  @override
  String comm_metric_prs(int n) {
    return '$n PRs';
  }

  @override
  String get comm_view_workout => 'View workout';

  @override
  String get comm_label_distance => 'DISTANCE';

  @override
  String get comm_label_duration => 'DURATION';

  @override
  String get comm_label_hr => 'AVG HR';

  @override
  String get comm_label_strain => 'STRAIN';

  @override
  String get comm_label_load => 'LOAD';

  @override
  String get comm_label_reps => 'REPS';

  @override
  String get comm_label_e1rm => 'EST. 1RM';

  @override
  String comm_streak_title(int n) {
    return '$n days in a row';
  }

  @override
  String get comm_activity_default => 'Activity';

  @override
  String get comm_empty_title => 'No posts yet';

  @override
  String get comm_empty_body => 'Be the first to share!';

  @override
  String get comm_error_title => 'Couldn\'t load the feed';

  @override
  String get comm_retry => 'TRY AGAIN';

  @override
  String get comm_following_empty_title => 'Follow athletes';

  @override
  String get comm_following_empty_body =>
      'See posts from people you follow here.';

  @override
  String get comm_following_empty_cta => 'FIND ATHLETES';

  @override
  String get comm_my_squad => 'MY SQUAD';

  @override
  String get comm_my_squads => 'MY SQUADS';

  @override
  String comm_squad_meta(String mode, int members) {
    return '$mode mode · $members members';
  }

  @override
  String comm_squad_week(int week) {
    return 'Week $week';
  }

  @override
  String get comm_mode_alpha => 'Alpha';

  @override
  String get comm_mode_survivor => 'Survivor';

  @override
  String get comm_mode_roadrunner => 'Roadrunner';

  @override
  String get comm_mode_hustle => 'Hustle';

  @override
  String get comm_squad_trained_today => 'TRAINED TODAY';

  @override
  String get comm_squad_ranking => 'RANKING';

  @override
  String get comm_activity_section => 'RECENT ACTIVITY';

  @override
  String get comm_activity_checkin => 'Checked in to the squad.';

  @override
  String get comm_squad_create_join => '+  CREATE OR JOIN A SQUAD';

  @override
  String get comm_squad_sheet_title => 'CREATE OR JOIN';

  @override
  String get comm_squad_code => 'I have an invite code';

  @override
  String get comm_squad_code_sub => 'Join a private Squad.';

  @override
  String get comm_squad_new => 'Create a new Squad';

  @override
  String get comm_squad_new_sub => 'Set the rules and invite your friends.';

  @override
  String get comm_squad_empty_title => 'You\'re not in any squad';

  @override
  String get comm_squad_empty_body =>
      'Create or join a squad to compete with friends.';

  @override
  String get comm_actions_title => 'Post actions';

  @override
  String get comm_action_delete => 'Delete post';

  @override
  String get comm_action_delete_sub =>
      'Removes the post, comments and reactions';

  @override
  String get comm_action_block => 'Block profile';

  @override
  String get comm_action_block_sub => 'You\'ll stop seeing each other\'s posts';

  @override
  String get comm_action_report => 'Report';

  @override
  String get comm_action_report_sub =>
      'Inappropriate content or rule violation';

  @override
  String get comm_delete_title => 'Delete post?';

  @override
  String get comm_delete_msg =>
      'The post, its comments and reactions will be removed.';

  @override
  String get comm_delete_confirm => 'Delete';

  @override
  String get comm_cancel => 'Cancel';

  @override
  String comm_block_title(String name) {
    return 'Block $name?';
  }

  @override
  String get comm_block_msg =>
      'You\'ll stop seeing each other\'s posts in the community.';

  @override
  String get comm_block_confirm => 'Block';

  @override
  String get comm_report_title => 'Report post';

  @override
  String get comm_report_spam => 'Spam';

  @override
  String get comm_report_spam_sub => 'Repetitive content or advertising';

  @override
  String get comm_report_harassment => 'Harassment';

  @override
  String get comm_report_harassment_sub => 'Insults or attacks on someone';

  @override
  String get comm_report_inappropriate => 'Inappropriate content';

  @override
  String get comm_report_inappropriate_sub =>
      'Nudity, violence or sensitive content';

  @override
  String get comm_report_false => 'False information';

  @override
  String get comm_report_false_sub => 'Misleading data or results';

  @override
  String get comm_report_other => 'Other reason';

  @override
  String get comm_report_other_sub => 'Something not on the list';

  @override
  String get comm_deleted => 'Post deleted.';

  @override
  String get comm_blocked => 'Profile blocked.';

  @override
  String get comm_reported => 'Report sent for review.';

  @override
  String get comm_react_title => 'React';

  @override
  String get comm_react_label => 'React to post';

  @override
  String get comm_comments_label => 'Comments';

  @override
  String get comm_share_label => 'Share';

  @override
  String get comm_more_label => 'More actions';

  @override
  String comm_share_text(String name, String detail) {
    return '$name on BLDR: $detail';
  }

  @override
  String comm_share_text_simple(String name) {
    return 'Check out $name\'s post on BLDR.';
  }

  @override
  String get comm_view_activity => 'View activity';

  @override
  String get comm_view_evolution => 'View progress';

  @override
  String get comm_action_edit => 'Edit post';

  @override
  String get comm_action_edit_sub => 'Change the text of this post';

  @override
  String get comm_edit_hint => 'Write your caption';

  @override
  String get comm_edit_save => 'SAVE';

  @override
  String get comm_edited => 'Post updated.';

  @override
  String comm_workout_by(String handle) {
    return 'Workout by $handle';
  }

  @override
  String get comm_label_volume => 'VOLUME';

  @override
  String get comm_label_sets => 'SETS';

  @override
  String get comm_section_exercises => 'EXERCISES';

  @override
  String get comm_exercises_empty => 'No exercises found.';

  @override
  String get comm_copy_note => 'An editable copy will be added to My Workouts.';

  @override
  String get comm_copy_cta => 'ADD TO MY WORKOUTS';

  @override
  String get comm_copying => 'ADDING…';

  @override
  String get comm_copy_done => 'Workout added to My Workouts.';

  @override
  String get comm_copy_limit =>
      'You reached the limit of 3 copies this month. Upgrade to Club.';

  @override
  String comm_set_line(int n) {
    return 'Set $n';
  }

  @override
  String comm_imported_by(String handle) {
    return 'Imported by $handle';
  }

  @override
  String get comm_label_pace => 'AVG PACE';

  @override
  String get comm_label_calories => 'CALORIES';

  @override
  String get comm_label_hr_max => 'MAX HR';

  @override
  String get comm_section_details => 'DETAILS';

  @override
  String get comm_detail_source => 'Source';

  @override
  String get comm_detail_start => 'Start';

  @override
  String get comm_activity_note =>
      'Data shared by the user from the imported activity.';

  @override
  String comm_pr_by(String handle) {
    return 'New PR by $handle';
  }

  @override
  String comm_pr_delta(String value) {
    return '$value kg vs. previous PR';
  }

  @override
  String get comm_label_prev_pr => 'PREVIOUS PR';

  @override
  String get comm_label_evolution => 'PROGRESS';

  @override
  String get comm_section_recent => 'RECENT PROGRESS';

  @override
  String get comm_today => 'Today';

  @override
  String get comm_pr_note =>
      'PR recorded in the athlete\'s performance history.';

  @override
  String get comm_pr_private => 'This athlete\'s history isn\'t available.';

  @override
  String get comm_compose_prompt => 'What do you want to share?';

  @override
  String get comm_compose_workout => 'Workout';

  @override
  String get comm_compose_wearable => 'Wearable';

  @override
  String get comm_compose_photo => 'Photo';

  @override
  String get comm_visibility => 'Visibility';

  @override
  String get comm_vis_public => 'Community';

  @override
  String get comm_vis_public_sub => 'Anyone can see it';

  @override
  String get comm_vis_squad => 'A squad';

  @override
  String get comm_vis_squad_sub => 'Choose a squad you belong to';

  @override
  String get comm_vis_private => 'Only me';

  @override
  String get comm_vis_private_sub => 'Visible only to you';

  @override
  String get comm_vis_no_squad => 'You\'re not in any squad.';

  @override
  String get comm_pick_squad => 'Choose squad';

  @override
  String get comm_publish => 'PUBLISH';

  @override
  String get comm_change => 'CHANGE';

  @override
  String get comm_workout_selected => 'SELECTED WORKOUT';

  @override
  String comm_wearable_selected(String source) {
    return '$source · SELECTED';
  }

  @override
  String get comm_workout_fallback => 'Completed workout';

  @override
  String get comm_include_prs => 'Include PRs in the post';

  @override
  String get comm_add_photo => 'Add photo';

  @override
  String get comm_optional => 'Optional';

  @override
  String get comm_photo_attached => 'PHOTO ATTACHED';

  @override
  String get comm_photo_one => '1 photo';

  @override
  String get comm_photo_swap => 'SWAP';

  @override
  String get comm_photo_remove => 'REMOVE';

  @override
  String get comm_photo_gallery => 'Gallery';

  @override
  String get comm_photo_camera => 'Take photo';

  @override
  String get comm_pick_workout => 'Select workout';

  @override
  String get comm_pick_workout_empty => 'No recent workouts.';

  @override
  String get comm_pick_wearable => 'Choose source';

  @override
  String get comm_wearable_recent => 'View 10 recent records';

  @override
  String get comm_wearable_soon => 'Coming soon';

  @override
  String get comm_wearable_note =>
      'When you select a source, you\'ll see its 10 most recent workouts and activities.';

  @override
  String get comm_records_title => 'Recent records';

  @override
  String get comm_records_empty => 'No recent activity.';

  @override
  String get comm_publish_error => 'Couldn\'t publish. Try again.';

  @override
  String get comm_post_title => 'Post';

  @override
  String get comm_section_comments => 'COMMENTS';

  @override
  String get comm_comment_hint => 'Add a comment...';

  @override
  String get comm_comment_reply => 'Reply';

  @override
  String get comm_comment_send => 'Send comment';

  @override
  String get comm_comment_edited => 'edited';

  @override
  String get comm_comment_empty => 'Be the first to comment.';

  @override
  String get comm_comment_edit => 'Edit comment';

  @override
  String get comm_comment_edit_sub => 'Change your comment\'s text';

  @override
  String get comm_comment_delete => 'Delete comment';

  @override
  String get comm_comment_delete_sub => 'Removes this comment from the post';

  @override
  String get comm_comment_delete_msg =>
      'This comment will be removed from the post.';

  @override
  String get comm_comment_actions => 'Comment actions';

  @override
  String comm_reply_to(String handle) {
    return 'Replying to $handle';
  }

  @override
  String get comm_reply_hint => 'Write a reply...';

  @override
  String get comm_reply_send => 'SEND';

  @override
  String get comm_label_kg_volume => 'KG VOLUME';

  @override
  String get comm_label_prs => 'PRS';

  @override
  String get comm_view_workout_cta => 'VIEW WORKOUT';

  @override
  String comm_rank_status(int n) {
    return '#$n RANKING';
  }

  @override
  String comm_followers(int n) {
    return '$n followers';
  }

  @override
  String comm_following_count(int n) {
    return '$n following';
  }

  @override
  String get comm_section_performance => 'PERFORMANCE';

  @override
  String get comm_label_workouts => 'WORKOUTS';

  @override
  String get comm_section_achievements => 'ACHIEVEMENTS';

  @override
  String get comm_section_posts => 'POSTS';

  @override
  String get comm_profile_no_posts => 'No posts yet.';

  @override
  String get comm_profile_error => 'Couldn\'t load this profile.';

  @override
  String get comm_profile_actions => 'Profile actions';

  @override
  String comm_open_profile(String name) {
    return 'Open $name\'s profile';
  }

  @override
  String get comm_label_active_weeks => 'ACTIVE WEEKS';

  @override
  String get comm_section_best_prs => 'BEST PRS';

  @override
  String get sq_new_title => 'New Squad';

  @override
  String get sq_new_heading => 'Create your Squad';

  @override
  String get sq_new_sub => 'Define how you\'ll compete.';

  @override
  String get sq_field_name => 'SQUAD NAME';

  @override
  String get sq_field_name_hint => 'E.g. Elite Crew';

  @override
  String get sq_field_stake => 'SQUAD STAKE · OPTIONAL';

  @override
  String get sq_field_stake_hint => 'E.g. Last place buys the smoothies.';

  @override
  String get sq_field_desc => 'DESCRIPTION · OPTIONAL';

  @override
  String get sq_field_desc_hint => 'Tell the Squad\'s goal.';

  @override
  String get sq_field_mode => 'MODE';

  @override
  String get sq_field_validation => 'VALIDATION';

  @override
  String get sq_field_duration => 'DURATION';

  @override
  String sq_duration_days(int n) {
    return '$n DAYS';
  }

  @override
  String get sq_mode_survivor_sub => 'Last one standing';

  @override
  String get sq_mode_alpha_sub => 'Accumulated XP';

  @override
  String get sq_mode_roadrunner_sub => 'Longest distance';

  @override
  String get sq_mode_hustle_sub => 'Days trained';

  @override
  String get sq_mode_survivor_info =>
      'Run out of lives and you\'re out. Photo validation.';

  @override
  String get sq_mode_alpha_info => 'Most XP in the period wins.';

  @override
  String get sq_mode_roadrunner_info =>
      'Most kilometers wins. Check-in validation.';

  @override
  String get sq_mode_hustle_info =>
      'Most days trained wins. Check-in validation.';

  @override
  String get sq_validation_photo => 'PHOTO';

  @override
  String get sq_validation_photo_sub => 'Required photo and voting';

  @override
  String get sq_validation_honor => 'HONOR';

  @override
  String get sq_validation_honor_sub => 'Manual check-in';

  @override
  String get sq_create_cta => 'CREATE SQUAD';

  @override
  String get sq_name_required => 'Give your Squad a name.';

  @override
  String get sq_created => 'Squad created. Invite your crew.';

  @override
  String get sq_create_error => 'Couldn\'t create the Squad.';

  @override
  String sq_quota_create(int left, int limit) {
    return 'You have $left of $limit creations left this month.';
  }

  @override
  String sq_quota_create_full(int limit) {
    return 'You\'ve used your $limit free creations this month. Join BLDR Club for unlimited Squads.';
  }

  @override
  String sq_quota_join(int left, int limit) {
    return 'You have $left of $limit joins left this month.';
  }

  @override
  String sq_quota_join_full(int limit) {
    return 'You\'ve used your $limit free joins this month. Join BLDR Club to continue.';
  }

  @override
  String get sq_subscribe => 'JOIN BLDR CLUB';

  @override
  String get sq_join_title => 'Join with code';

  @override
  String get sq_join_sub => 'Enter the invite code sent by the Squad admin.';

  @override
  String get sq_join_label => 'INVITE CODE';

  @override
  String get sq_join_hint => 'E.g. BLD-8K2';

  @override
  String get sq_join_cta => 'JOIN SQUAD';

  @override
  String get sq_join_not_found => 'No Squad found with this code.';

  @override
  String get sq_join_already => 'You\'re already in this Squad.';

  @override
  String sq_join_welcome(String name) {
    return 'Welcome to Squad $name.';
  }

  @override
  String get sq_join_error => 'Couldn\'t join the Squad.';

  @override
  String get sq_tab_overview => 'OVERVIEW';

  @override
  String get sq_tab_feed => 'FEED';

  @override
  String get sq_tab_ranking => 'RANKING';

  @override
  String get sq_label_today => 'TODAY';

  @override
  String sq_days_left(int n) {
    return '$n days left';
  }

  @override
  String get sq_day_left => 'Ends tomorrow';

  @override
  String get sq_last_day => 'Last day';

  @override
  String get sq_finished => 'Squad ended';

  @override
  String get sq_goal_section => 'TODAY\'S GOAL';

  @override
  String get sq_goal_default => 'Train today';

  @override
  String get sq_goal_sub => 'Your check-in keeps the Squad\'s streak.';

  @override
  String get sq_status_pending => 'Check-in under review';

  @override
  String get sq_status_approved => 'Check-in approved';

  @override
  String get sq_status_rejected => 'Check-in rejected';

  @override
  String get sq_stake_section => 'STAKE';

  @override
  String get sq_about_section => 'ABOUT';

  @override
  String get sq_activity_section => 'SQUAD ACTIVITY';

  @override
  String get sq_activity_empty => 'No activity yet.';

  @override
  String get sq_activity_checkin => 'checked in';

  @override
  String get sq_tribunal => 'Tribunal';

  @override
  String get sq_tribunal_sub => 'Photo proofs and member voting';

  @override
  String get sq_history => 'Squad history';

  @override
  String get sq_history_sub => 'Recorded check-ins and points';

  @override
  String get sq_feed_section => 'RECENT ACTIVITY';

  @override
  String get sq_feed_checkin => 'CHECK-IN';

  @override
  String sq_week(int week) {
    return 'WEEK $week';
  }

  @override
  String get sq_you => 'You';

  @override
  String sq_score_days(int n) {
    return '$n days';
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
    return '$n lives';
  }

  @override
  String get sq_eliminated_section => 'ELIMINATED';

  @override
  String get sq_chat => 'CHAT';

  @override
  String get sq_checkin => 'CHECK-IN';

  @override
  String get sq_checkin_closed => 'ENDED';

  @override
  String get sq_checkin_done => 'Activity logged to the Squad.';

  @override
  String get sq_load_error => 'Couldn\'t load this Squad.';

  @override
  String get sq_settings_label => 'Squad settings';

  @override
  String get sq_share_label => 'Share Squad';

  @override
  String sq_share_sub(String name) {
    return 'Invite people to $name';
  }

  @override
  String get sq_share_invite => 'Share invite';

  @override
  String get sq_share_invite_sub => 'Send with your favorite app.';

  @override
  String get sq_share_link => 'Copy link';

  @override
  String get sq_share_link_sub => 'Direct link to the Squad.';

  @override
  String get sq_share_code => 'Copy code';

  @override
  String get sq_copied => 'Copied.';

  @override
  String sq_invite_text(String name, String link, String code) {
    return 'Join Squad $name on BLDR.\n\nLink: $link\nCode: $code';
  }

  @override
  String get sq_chat_title => 'Squad chat';

  @override
  String get sq_chat_info => 'Messages visible only to Squad members.';

  @override
  String get sq_chat_hint => 'Message the Squad...';

  @override
  String get sq_chat_empty => 'No messages yet.';

  @override
  String get sq_chat_send => 'Send message';

  @override
  String get sq_chat_error => 'Couldn\'t send the message.';

  @override
  String get sq_section_general => 'GENERAL';

  @override
  String get sq_section_rules => 'RULES';

  @override
  String get sq_section_danger => 'DANGER ZONE';

  @override
  String get sq_info => 'Squad information';

  @override
  String get sq_info_sub => 'Name, stake and details.';

  @override
  String get sq_info_sheet_sub => 'Edit the group\'s main details.';

  @override
  String get sq_members => 'Members';

  @override
  String sq_members_count(int n) {
    return '$n members';
  }

  @override
  String get sq_members_sub => 'Manage who is in the Squad.';

  @override
  String get sq_role_admin => 'Admin';

  @override
  String get sq_role_member => 'Member';

  @override
  String get sq_role_eliminated => 'Eliminated';

  @override
  String get sq_invite_members => 'INVITE MEMBERS';

  @override
  String get sq_kick => 'Remove from Squad';

  @override
  String sq_kick_sub(String name) {
    return '$name will leave the Squad.';
  }

  @override
  String sq_kick_msg(String name) {
    return '$name loses access to this Squad\'s feed, chat and ranking.';
  }

  @override
  String get sq_kick_confirm => 'Remove';

  @override
  String get sq_goal => 'Daily goal';

  @override
  String get sq_goal_none => 'No custom goal.';

  @override
  String get sq_goal_sheet_sub => 'Set an optional goal for the group.';

  @override
  String get sq_goal_label => 'DESCRIPTION';

  @override
  String get sq_goal_hint => 'E.g. complete at least one workout.';

  @override
  String get sq_goal_help =>
      'The goal shows in the Overview and can be edited anytime.';

  @override
  String get sq_goal_save => 'SAVE GOAL';

  @override
  String get sq_rules => 'Scoring rules';

  @override
  String get sq_rules_sheet_sub => 'See how the Squad ranking works.';

  @override
  String get sq_rules_label => 'CURRENT MODE';

  @override
  String get sq_rules_note =>
      'The Squad mode can\'t be changed after creation.';

  @override
  String get sq_rules_ok => 'GOT IT';

  @override
  String get sq_rules_alpha =>
      'Check-in +10 XP · per minute +1 XP · per km +10 XP · different activity that day +15 XP.';

  @override
  String get sq_rules_survivor =>
      'Everyone starts with 2 lives. A rejected photo costs 1 life; at 0 lives you\'re eliminated.';

  @override
  String get sq_rules_roadrunner =>
      'Ranking by accumulated kilometers. Each check-in logs your km on the honor system.';

  @override
  String get sq_rules_hustle =>
      'Ranking by days trained. Several workouts in a day count as 1 point.';

  @override
  String get sq_xp_limit => 'DAILY XP CAP';

  @override
  String get sq_xp_limit_hint => '0 = no limit';

  @override
  String get sq_save => 'SAVE CHANGES';

  @override
  String get sq_saved => 'Changes saved.';

  @override
  String get sq_save_error => 'Couldn\'t save.';

  @override
  String get sq_leave => 'Leave Squad';

  @override
  String get sq_leave_sub => 'You\'ll stop participating.';

  @override
  String get sq_leave_body =>
      'If you leave, you lose access to this Squad\'s feed, chat and ranking.';

  @override
  String get sq_leave_note => 'You can only rejoin with an invite or code.';

  @override
  String get sq_leave_cta => 'LEAVE SQUAD';

  @override
  String get sq_end => 'End Squad';

  @override
  String get sq_end_sub => 'Delete the Squad permanently.';

  @override
  String get sq_end_body =>
      'Ending the Squad removes members, history, ranking and messages.';

  @override
  String get sq_end_note => 'This action is permanent and can\'t be undone.';

  @override
  String get sq_end_cta => 'END SQUAD';

  @override
  String get sq_ended => 'Squad ended.';

  @override
  String get chal_title => 'Challenges';

  @override
  String get chal_subtitle => 'Compete, improve and track your progress.';

  @override
  String get chal_create => 'Create';

  @override
  String get chal_tab_active => 'ACTIVE';

  @override
  String get chal_tab_discover => 'DISCOVER';

  @override
  String get chal_tab_done => 'COMPLETED';

  @override
  String get chal_sec_featured => 'FEATURED';

  @override
  String get chal_sec_others => 'OTHER CHALLENGES';

  @override
  String get chal_sec_ending => 'ENDING SOON';

  @override
  String get chal_sec_recommended => 'RECOMMENDED FOR YOU';

  @override
  String get chal_sec_trending => 'TRENDING';

  @override
  String get chal_sec_new => 'NEW CHALLENGES';

  @override
  String get chal_sec_last => 'LATEST RESULT';

  @override
  String get chal_sec_history => 'HISTORY';

  @override
  String chal_days_left(int days) {
    return '$days days left';
  }

  @override
  String get chal_last_day => 'Last day';

  @override
  String chal_participants(String a) {
    return '$a participants';
  }

  @override
  String chal_ends_in(int days, int pct) {
    return 'Ends in $days days · $pct% complete';
  }

  @override
  String get chal_view => 'VIEW CHALLENGE';

  @override
  String chal_prog_xp(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String chal_prog_workouts(String a, String b) {
    return '$a / $b workouts';
  }

  @override
  String chal_prog_streak(String a, String b) {
    return '$a / $b days';
  }

  @override
  String chal_goal(String a) {
    return 'GOAL · $a';
  }

  @override
  String chal_unit_xp(String a) {
    return '$a XP';
  }

  @override
  String chal_unit_workouts(String a) {
    return '$a workouts';
  }

  @override
  String chal_unit_streak(String a) {
    return '$a streak days';
  }

  @override
  String chal_duration_days(int days) {
    return '$days days';
  }

  @override
  String chal_ended_on(String a) {
    return 'Ended on $a';
  }

  @override
  String get chal_ended => 'ENDED';

  @override
  String get chal_position => 'POSITION';

  @override
  String chal_of_total(String a) {
    return 'of $a';
  }

  @override
  String get chal_empty_active => 'You haven\'t joined any challenge yet.';

  @override
  String get chal_empty_discover => 'No new challenges right now.';

  @override
  String get chal_empty_done => 'Your finished challenges show up here.';

  @override
  String get chal_load_error => 'Couldn\'t load challenges.';

  @override
  String get chal_retry => 'TRY AGAIN';

  @override
  String get chal_how => 'HOW IT WORKS';

  @override
  String get chal_how_xp =>
      'Every XP earned during the challenge counts toward the group goal.';

  @override
  String get chal_how_workouts =>
      'Every workout completed during the challenge counts toward the group goal.';

  @override
  String get chal_how_streak =>
      'Your longest training streak during the challenge counts toward the group goal.';

  @override
  String get chal_join => 'JOIN CHALLENGE';

  @override
  String get chal_see_all => 'SEE ALL';

  @override
  String get chal_new_title => 'Create challenge';

  @override
  String get chal_step1 => '1 OF 3 · DETAILS';

  @override
  String get chal_step2 => '2 OF 3 · RULES';

  @override
  String get chal_step3 => '3 OF 3 · REVIEW';

  @override
  String get chal_cover => 'COVER IMAGE';

  @override
  String get chal_cover_add => 'Add cover image';

  @override
  String get chal_cover_hint => 'JPG or PNG · up to 5 MB';

  @override
  String get chal_cover_big => 'The image must be 5 MB or less.';

  @override
  String get chal_cover_note =>
      'The cover appears in the Hub and on the challenge details.';

  @override
  String get chal_name => 'CHALLENGE NAME';

  @override
  String get chal_name_hint => 'E.g. 30 days without missing';

  @override
  String get chal_desc => 'DESCRIPTION';

  @override
  String get chal_desc_hint => 'Explain what the challenge is about...';

  @override
  String get chal_continue => 'CONTINUE';

  @override
  String get chal_counts => 'WHAT COUNTS?';

  @override
  String get chal_metric_workouts => 'Completed workouts';

  @override
  String get chal_metric_workouts_sub => 'Each workout finished in BLDR';

  @override
  String get chal_metric_streak => 'Longest streak';

  @override
  String get chal_metric_streak_sub => 'Consistency over consecutive days';

  @override
  String get chal_metric_xp => 'Accumulated XP';

  @override
  String get chal_metric_xp_sub => 'All XP earned during the challenge';

  @override
  String get chal_goal_label => 'GOAL';

  @override
  String get chal_duration => 'Duration';

  @override
  String get chal_duration_upper => 'DURATION';

  @override
  String get chal_who => 'WHO CAN JOIN?';

  @override
  String get chal_public => 'PUBLIC';

  @override
  String get chal_friends_soon => 'FRIENDS · SOON';

  @override
  String get chal_squad_soon => 'SQUAD · SOON';

  @override
  String get chal_public_note => 'Public challenges may appear in Discover.';

  @override
  String get chal_metrics_title => 'Available metrics';

  @override
  String get chal_metrics_list =>
      'Completed workouts · Longest streak · Accumulated XP';

  @override
  String chal_review_meta(String a, int days) {
    return '$a · $days days long';
  }

  @override
  String get chal_before => 'BEFORE PUBLISHING';

  @override
  String get chal_before_title => 'The challenge starts when you publish.';

  @override
  String get chal_before_body =>
      'After publishing you can adjust the goal on the challenge screen. The main metric can\'t change.';

  @override
  String get chal_publish => 'PUBLISH CHALLENGE';

  @override
  String get chal_publishing => 'PUBLISHING...';

  @override
  String get rank_title => 'Ranking';

  @override
  String get rank_subtitle => 'Compare your performance with the community.';

  @override
  String get rank_tab_global => 'GLOBAL';

  @override
  String get rank_period => 'PERIOD';

  @override
  String get rank_week => 'WEEK';

  @override
  String get rank_month => 'MONTH';

  @override
  String get rank_all => 'ALL TIME';

  @override
  String get rank_metric => 'METRIC';

  @override
  String get rank_volume => 'VOLUME';

  @override
  String get rank_consistency => 'CONSISTENCY';

  @override
  String get rank_progression => 'PROGRESSION';

  @override
  String get rank_mine => 'YOUR POSITION';

  @override
  String get rank_top3 => 'TOP 3';

  @override
  String get rank_list => 'STANDINGS';

  @override
  String get rank_you => 'You';

  @override
  String rank_workouts(String a) {
    return '$a workouts';
  }

  @override
  String get rank_lock => 'See the top 50 with Club';

  @override
  String get rank_empty => 'No data for this period.';

  @override
  String get rank_error => 'Couldn\'t load the ranking.';

  @override
  String get notif_mark_all => 'Mark as read';

  @override
  String get notif_tab_all => 'ALL';

  @override
  String get notif_tab_social => 'SOCIAL';

  @override
  String get notif_tab_perf => 'PERFORMANCE';

  @override
  String get notif_today => 'TODAY';

  @override
  String get notif_yesterday => 'YESTERDAY';

  @override
  String get notif_week => 'THIS WEEK';

  @override
  String get notif_older => 'EARLIER';

  @override
  String notif_yesterday_at(String a) {
    return 'yesterday, $a';
  }

  @override
  String get notif_empty_tab => 'Nothing here in this tab.';

  @override
  String get notif_confirm_workout => 'Confirm workout';

  @override
  String get notif_welcome => 'Say welcome';

  @override
  String get priv_title => 'Private posts';

  @override
  String get priv_subtitle => 'Visible only to you';

  @override
  String get priv_recent => 'RECENT';

  @override
  String get priv_about => 'ABOUT PRIVATE POSTS';

  @override
  String get priv_about_body =>
      'Choose \"Only me\" when creating a post to keep it here, away from the feed.';

  @override
  String get priv_empty => 'You haven\'t published private posts yet.';

  @override
  String comm_pick_workout_sub(int n) {
    return '$n most recent workouts';
  }

  @override
  String get comm_photo_sheet_sub => 'Add a photo to the post';

  @override
  String get comm_photo_gallery_sub => 'Pick an existing photo';

  @override
  String get comm_photo_camera_sub => 'Open the camera';

  @override
  String get comm_add_photo_record => 'Add photo to the record';

  @override
  String get comm_squad_sheet_sub => 'Choose how you want to join a Squad.';

  @override
  String get comm_squad_cancel => 'CANCEL';

  @override
  String get toast_undo => 'Undo';

  @override
  String get toast_dismiss_hint => 'Swipe up to dismiss';

  @override
  String get toast_offline => 'You are offline';

  @override
  String get toast_back_online => 'Back online';

  @override
  String get nutri2_eyebrow => 'NUTRITION';

  @override
  String get nutri2_title => 'Your day';

  @override
  String nutri2_date_today(String date) {
    return 'Today, $date';
  }

  @override
  String nutri2_date_yesterday(String date) {
    return 'Yesterday, $date';
  }

  @override
  String get nutri2_pill_today => 'TODAY';

  @override
  String nutri2_kcal_goal(String goal) {
    return 'of $goal kcal';
  }

  @override
  String nutri2_macro_goal(String goal) {
    return 'of ${goal}g';
  }

  @override
  String get nutri2_protein => 'Protein';

  @override
  String get nutri2_carbs => 'Carbs';

  @override
  String get nutri2_fat => 'Fat';

  @override
  String get nutri2_iqd_title => 'DIET QUALITY INDEX • DQI';

  @override
  String get nutri2_iqd_very_good => 'VERY GOOD';

  @override
  String get nutri2_iqd_regular => 'FAIR';

  @override
  String get nutri2_iqd_poor => 'POOR';

  @override
  String nutri2_iqd_delta_up(int n) {
    return '$n points above the weekly average';
  }

  @override
  String nutri2_iqd_delta_down(int n) {
    return '$n points below the weekly average';
  }

  @override
  String get nutri2_iqd_delta_same => 'Same as the weekly average';

  @override
  String get nutri2_iqd_locked => 'DQI available in BLDR CLUB';

  @override
  String get nutri2_hydration => 'HYDRATION';

  @override
  String nutri2_water_goal(String liters) {
    return 'of $liters L';
  }

  @override
  String get nutri2_water_add => 'Add water';

  @override
  String get nutri2_meals_today => 'TODAY\'S MEALS';

  @override
  String get nutri2_meals_day => 'MEALS OF THE DAY';

  @override
  String get nutri2_edit_meals => 'Edit foods';

  @override
  String get nutri2_edit_done => 'Finish editing';

  @override
  String get nutri2_add_food => 'ADD FOOD';

  @override
  String get nutri2_add_food_a11y => 'Add food';

  @override
  String get nutri2_meal_empty => 'No food added';

  @override
  String get nutri2_macro_protein => 'PROTEIN';

  @override
  String get nutri2_macro_carbs => 'CARBS';

  @override
  String get nutri2_macro_fat => 'FAT';

  @override
  String nutri2_food_macros(String kcal, String p, String c, String f) {
    return '$kcal kcal   P ${p}g   C ${c}g   F ${f}g';
  }

  @override
  String get nutri2_edit_food => 'Edit food';

  @override
  String get nutri2_remove_food => 'Remove food';

  @override
  String get nutri2_date_sheet_title => 'Choose day';

  @override
  String get nutri2_today => 'Today';

  @override
  String get nutri2_yesterday => 'Yesterday';

  @override
  String get nutri2_water_sheet_eyebrow => 'HYDRATION';

  @override
  String get nutri2_water_sheet_title => 'Add water';

  @override
  String get nutri2_water_sheet_subtitle => 'Log how much you just drank.';

  @override
  String get nutri2_water_quick => 'QUICK ADD';

  @override
  String get nutri2_water_custom => 'CUSTOM';

  @override
  String get nutri2_water_today => 'TODAY';

  @override
  String nutri2_water_today_value(String value, String goal) {
    return '$value L of $goal L';
  }

  @override
  String get nutri2_water_cta => 'ADD WATER';

  @override
  String get nutri2_water_less => 'Decrease';

  @override
  String get nutri2_water_more => 'Increase';

  @override
  String get nutri2_water_remove_title => 'Remove water';

  @override
  String nutri2_toast_added(String meal) {
    return 'Food added to $meal';
  }

  @override
  String get nutri2_toast_updated => 'Food updated';

  @override
  String get nutri2_toast_removed => 'Food removed';

  @override
  String get nutri2_toast_remove_error => 'Could not remove the food';

  @override
  String get nutri2_toast_save_error => 'Could not save. Try again.';

  @override
  String nutri2_toast_water_added(String ml) {
    return '+$ml ml of water';
  }

  @override
  String nutri2_toast_water_removed(String ml) {
    return '−$ml ml of water';
  }

  @override
  String get nutri2_toast_water_error => 'Could not log water';

  @override
  String get nutri2_toast_goal_title => 'Daily goal reached!';

  @override
  String get nutri2_toast_water_goal => 'Hydration goal reached!';

  @override
  String get nutri2_toast_water_goal_desc => 'You reached your hydration goal.';

  @override
  String get nutri2_toast_water_goal_label => 'Daily hydration';

  @override
  String get nutri2_toast_protein_goal => 'Protein goal reached!';

  @override
  String get nutri2_toast_protein_goal_desc =>
      'You reached your daily protein goal.';

  @override
  String get nutri2_toast_protein_goal_label => 'Daily protein';

  @override
  String get nutri2_toast_targets_updated => 'Goals updated';

  @override
  String get nutri2_copy_eyebrow => 'NUTRITION  /  COPY MEAL';

  @override
  String get nutri2_copy_menu => 'Copy meal';

  @override
  String get nutri2_copy_dest_title => 'Choose destination';

  @override
  String nutri2_copy_desc(String meal, String kcal, int count) {
    return 'Copy $meal · $kcal kcal · $count foods';
  }

  @override
  String get nutri2_copy_date_label => 'DESTINATION DATE';

  @override
  String get nutri2_copy_meal_label => 'DESTINATION MEAL';

  @override
  String get nutri2_copy_continue => 'CONTINUE';

  @override
  String get nutri2_copy_review_title => 'Review copy';

  @override
  String get nutri2_copy_list_label => 'FOODS TO COPY';

  @override
  String nutri2_copy_food_meta(String grams, String kcal) {
    return '${grams}g · $kcal kcal';
  }

  @override
  String get nutri2_copy_behavior =>
      'Foods will be added to the meal without replacing existing items.';

  @override
  String get nutri2_copy_confirm => 'CONFIRM COPY';

  @override
  String get nutri2_copy_done_title => 'Meal copied';

  @override
  String nutri2_copy_done_text(int count, String meal) {
    return '$count foods added to $meal';
  }

  @override
  String get nutri2_copy_done_sub =>
      'Original quantities kept. Nutrition values updated.';

  @override
  String get nutri2_copy_finish => 'DONE';

  @override
  String get nutri2_close => 'Close';

  @override
  String get nutri2_copy_error => 'Could not copy the meal';

  @override
  String get nutri2_add_title => 'Add Foods';

  @override
  String get nutri2_search_hint => 'Search food';

  @override
  String get nutri2_search_list_hint => 'Search this list';

  @override
  String get nutri2_sc_recent_fav => 'RECENT & FAVORITES';

  @override
  String get nutri2_sc_saved_meals => 'SAVED MEALS';

  @override
  String get nutri2_sc_barcode => 'BARCODE';

  @override
  String get nutri2_sc_photo => 'PHOTO / AI';

  @override
  String get nutri2_coming_soon => 'SOON';

  @override
  String get nutri2_cat_all => 'ALL';

  @override
  String get nutri2_recent => 'RECENT';

  @override
  String get nutri2_view_all => 'VIEW ALL';

  @override
  String get nutri2_results => 'RESULTS';

  @override
  String nutri2_food_meta(String grams, String p, String c, String f) {
    return '$grams g  ·  P ${p}g  ·  C ${c}g  ·  F ${f}g';
  }

  @override
  String get nutri2_empty_list => 'No foods found.';

  @override
  String get nutri2_create_food => 'Create food';

  @override
  String get nutri2_add_food_eyebrow => 'ADD FOOD';

  @override
  String get nutri2_tab_recent => 'Recent';

  @override
  String get nutri2_tab_favorites => 'Favorites';

  @override
  String get nutri2_last_foods => 'LAST FOODS';

  @override
  String get nutri2_fav_foods => 'FAVORITES';

  @override
  String get nutri2_qty => 'QUANTITY';

  @override
  String get nutri2_portion_type => 'PORTION TYPE';

  @override
  String get nutri2_portion => 'PORTION';

  @override
  String get nutri2_unit => 'UNIT';

  @override
  String get nutri2_measure => 'MEASURE';

  @override
  String get nutri2_measure_hint => 'Food calculation base';

  @override
  String get nutri2_unit_weight => 'WEIGHT OF 1 UNIT (g)';

  @override
  String get nutri2_nutrition_info => 'NUTRITION FACTS';

  @override
  String nutri2_per_grams(String grams) {
    return 'per $grams g';
  }

  @override
  String get nutri2_p_short => 'PROTEIN';

  @override
  String get nutri2_c_short => 'CARBS';

  @override
  String get nutri2_f_short => 'FAT';

  @override
  String get nutri2_add_in => 'ADD TO';

  @override
  String get nutri2_add_in_hint =>
      'Post-workout and other meals available by swiping';

  @override
  String get nutri2_add_cta => 'ADD FOOD';

  @override
  String nutri2_edit_subtitle(String meal) {
    return '$meal · logged food';
  }

  @override
  String get nutri2_save_changes => 'SAVE CHANGES';

  @override
  String get nutri2_remove_cta => 'REMOVE FOOD';

  @override
  String get nutri2_remove_title => 'Remove food?';

  @override
  String nutri2_remove_subtitle(String food, String meal) {
    return '$food will be removed from $meal';
  }

  @override
  String get nutri2_remove_warning =>
      'This updates the day\'s calories, macros and DQI.';

  @override
  String get nutri2_cancel => 'CANCEL';

  @override
  String get nutri2_create_title => 'Create food';

  @override
  String get nutri2_create_basic => 'Basic info';

  @override
  String nutri2_step(int n) {
    return '$n OF 2';
  }

  @override
  String get nutri2_create_name => 'FOOD NAME';

  @override
  String get nutri2_create_name_hint => 'E.g. Whole plain yogurt';

  @override
  String get nutri2_create_brand => 'BRAND · OPTIONAL';

  @override
  String get nutri2_create_brand_hint => 'E.g. Brand name';

  @override
  String get nutri2_create_standard => 'STANDARD';

  @override
  String get nutri2_create_per_unit => 'PER UNIT';

  @override
  String get nutri2_create_base => 'NUTRITION BASE';

  @override
  String get nutri2_create_base_value => '100 g   ·   FIXED';

  @override
  String get nutri2_create_type => 'FOOD TYPE';

  @override
  String get nutri2_create_solid => 'SOLID';

  @override
  String get nutri2_create_liquid => 'LIQUID';

  @override
  String get nutri2_create_help =>
      'BLDR standardizes on 100 g or 100 ml to keep nutrition math consistent.';

  @override
  String get nutri2_create_continue => 'CONTINUE';

  @override
  String get nutri2_create_info_title => 'Nutrition facts';

  @override
  String nutri2_create_info_sub(String name) {
    return '$name · per 100 g';
  }

  @override
  String get nutri2_create_kcal => 'CALORIES';

  @override
  String get nutri2_create_protein => 'PROTEIN';

  @override
  String get nutri2_create_carbs => 'CARBS';

  @override
  String get nutri2_create_fat => 'FAT';

  @override
  String get nutri2_create_fiber => 'FIBER · OPTIONAL';

  @override
  String get nutri2_create_sodium => 'SODIUM · OPTIONAL';

  @override
  String get nutri2_create_sugar => 'SUGARS · OPTIONAL';

  @override
  String get nutri2_create_note =>
      'Enter values per 100 g. For liquids, use 100 ml.';

  @override
  String get nutri2_create_save => 'SAVE AND ADD';

  @override
  String get nutri2_create_back => 'BACK';

  @override
  String get nutri2_create_need_name => 'Enter the food name';

  @override
  String get nutri2_create_need_value => 'Fill calories or at least one macro';

  @override
  String get nutri2_toast_food_created => 'Food saved to favorites';

  @override
  String get toast_achievement_title => 'New achievement!';

  @override
  String get toast_achievement_details => 'VIEW DETAILS';

  @override
  String get toast_challenge_joined => 'You joined the challenge!';

  @override
  String get toast_challenge_join_error => 'Could not join the challenge';

  @override
  String get nutri2_toast_kcal_goal => 'Calorie goal reached!';

  @override
  String get nutri2_toast_kcal_goal_desc =>
      'You reached your daily calorie goal.';

  @override
  String get nutri2_toast_kcal_goal_label => 'Daily calories';

  @override
  String get nutri2_meal_menu_title => 'Meal';

  @override
  String get nutri2_save_meal_menu => 'Save as meal';

  @override
  String get nutri2_save_meal_title => 'Save meal';

  @override
  String get nutri2_save_meal_name => 'MEAL NAME';

  @override
  String get nutri2_save_meal_hint => 'E.g. Full lunch';

  @override
  String get nutri2_save_meal_cta => 'SAVE MEAL';

  @override
  String nutri2_save_meal_desc(int count, String kcal) {
    return '$count foods · $kcal kcal';
  }

  @override
  String get nutri2_toast_meal_saved => 'Meal saved';

  @override
  String get nutri2_saved_eyebrow => 'MY NUTRITION';

  @override
  String get nutri2_saved_title => 'Saved Meals';

  @override
  String get nutri2_saved_search => 'Search saved meal';

  @override
  String get nutri2_saved_list => 'SAVED MEALS';

  @override
  String get nutri2_saved_empty =>
      'No saved meals yet. Use \"⋯\" on a meal and \"Save as meal\".';

  @override
  String nutri2_saved_macros(String p, String c, String f) {
    return 'P ${p}g  ·  C ${c}g  ·  F ${f}g';
  }

  @override
  String get nutri2_saved_detail_eyebrow => 'SAVED MEAL';

  @override
  String nutri2_saved_detail_sub(String desc, int count) {
    return '$desc  ·  $count foods';
  }

  @override
  String get nutri2_saved_items => 'MEAL FOODS';

  @override
  String get nutri2_saved_add => 'ADD TO DIARY';

  @override
  String get nutri2_saved_confirm_eyebrow => 'CONFIRM';

  @override
  String get nutri2_saved_confirm_title => 'Add meal';

  @override
  String nutri2_saved_confirm_note(int count) {
    return 'The $count foods will be added to the diary.';
  }

  @override
  String get nutri2_saved_confirm_cta => 'CONFIRM';

  @override
  String get nutri2_back => 'Back';

  @override
  String nutri2_toast_saved_added(int count, String meal) {
    return '$count foods added to $meal';
  }

  @override
  String get nutri2_create_unit_weight => 'WEIGHT OF 1 UNIT';

  @override
  String get nutri2_create_unit_measure => 'MEASURE';

  @override
  String get nutri2_create_unit_help =>
      'Enter the weight of 1 unit. BLDR uses it to calculate any amount eaten.';

  @override
  String get nutri2_create_unit_desc => 'UNIT DESCRIPTION · OPTIONAL';

  @override
  String get nutri2_create_unit_desc_hint => 'E.g. 1 egg, 1 bar, 1 cup';

  @override
  String get nutri2_create_need_unit => 'Enter the weight of 1 unit';

  @override
  String get nutri2_create_base_value_ml => '100 ml   ·   FIXED';

  @override
  String nutri2_create_info_sub_ml(String name) {
    return '$name · per 100 ml';
  }

  @override
  String nutri2_per_ml(String ml) {
    return 'per $ml ml';
  }

  @override
  String get nutri2_unit_weight_ml => 'VOLUME OF 1 UNIT (ml)';

  @override
  String nutri2_food_meta_ml(String ml, String p, String c, String f) {
    return '$ml ml  ·  P ${p}g  ·  C ${c}g  ·  F ${f}g';
  }

  @override
  String nutri2_qty_kcal(String qty, String kcal) {
    return '$qty · $kcal kcal';
  }

  @override
  String get nutri2_country_title => 'FOOD DATABASE';

  @override
  String get nutri2_country_br => 'Brazil';

  @override
  String get nutri2_country_us => 'United States';

  @override
  String get nutri2_country_ca => 'Canada';

  @override
  String get nutri2_country_it => 'Italy';

  @override
  String nutri2_country_a11y(String country) {
    return 'Food database: $country';
  }

  @override
  String get cat_int_baked => 'Baked products';

  @override
  String get cat_int_beef => 'Beef';

  @override
  String get cat_int_beverages => 'Beverages';

  @override
  String get cat_int_breakfast => 'Breakfast cereals';

  @override
  String get cat_int_grains => 'Grains and pasta';

  @override
  String get cat_int_dairy => 'Dairy and eggs';

  @override
  String get cat_int_fastfood => 'Fast food';

  @override
  String get cat_int_fats => 'Fats and oils';

  @override
  String get cat_int_fish => 'Fish and seafood';

  @override
  String get cat_int_fruits => 'Fruits and juices';

  @override
  String get cat_int_lamb => 'Lamb, veal and game';

  @override
  String get cat_int_legumes => 'Legumes';

  @override
  String get cat_int_meals => 'Meals and sides';

  @override
  String get cat_int_mixed => 'Mixed dishes';

  @override
  String get cat_int_nuts => 'Nuts and seeds';

  @override
  String get cat_int_pork => 'Pork';

  @override
  String get cat_int_poultry => 'Poultry';

  @override
  String get cat_int_sausages => 'Sausages and cold cuts';

  @override
  String get cat_int_snacks => 'Snacks';

  @override
  String get cat_int_soups => 'Soups and sauces';

  @override
  String get cat_int_spices => 'Spices and herbs';

  @override
  String get cat_int_sweets => 'Sweets';

  @override
  String get cat_int_vegetables => 'Vegetables';

  @override
  String get nutri2_saved_delete => 'DELETE MEAL';

  @override
  String get nutri2_saved_delete_title => 'Delete saved meal?';

  @override
  String nutri2_saved_delete_msg(String name) {
    return '\"$name\" will be removed from your saved meals. Your diary is not affected.';
  }

  @override
  String get nutri2_saved_delete_confirm => 'Delete';

  @override
  String get nutri2_toast_saved_deleted => 'Saved meal deleted';

  @override
  String get nutri2_toast_saved_delete_error => 'Could not delete the meal';

  @override
  String get nutri2_ml_note => '1 ml ≈ 1 g (approximate)';

  @override
  String get nutri2_unit_weight_g => 'WEIGHT OF 1 UNIT (g)';

  @override
  String nav_minimized_semantics(String tab) {
    return 'Navigation, current tab: $tab';
  }

  @override
  String get nav_expand_hint => 'Double tap to expand navigation';

  @override
  String get home_load_error => 'Couldn\'t load Home. Pull to refresh.';

  @override
  String get nutri2_refresh_error =>
      'Couldn\'t refresh. Showing the latest data.';

  @override
  String get common_load_error => 'Couldn\'t load the data. Please try again.';

  @override
  String get wlib_title => 'WORKOUT LIBRARY';

  @override
  String get wlib_subtitle => 'Find your next workout';

  @override
  String wlib_count_available(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans available',
      one: '1 plan available',
    );
    return '$_temp0';
  }

  @override
  String wlib_count_filtered(int visible, int total) {
    return '$visible of $total plans';
  }

  @override
  String get wlib_section_classic => 'Classics';

  @override
  String get wlib_section_goat => 'GOAT';

  @override
  String get wlib_section_home => 'At home';

  @override
  String get wlib_tap_hint => 'Tap a card for details';

  @override
  String get wlib_goal_hypertrophy => 'Hypertrophy';

  @override
  String get wlib_goal_strength => 'Strength';

  @override
  String get wlib_goal_conditioning => 'Conditioning';

  @override
  String get wlib_level_beginner => 'Beginner';

  @override
  String get wlib_level_intermediate => 'Intermediate';

  @override
  String get wlib_level_advanced => 'Advanced';

  @override
  String wlib_days_per_week(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days a week',
      one: '1 day a week',
    );
    return '$_temp0';
  }

  @override
  String wlib_cycle_days(int count) {
    return '$count-day cycle';
  }

  @override
  String wlib_split(String label) {
    return 'Split $label';
  }

  @override
  String wlib_minutes(int minutes) {
    return '~${minutes}min';
  }

  @override
  String get wlib_filter_button => 'Filter plans';

  @override
  String get wlib_filter_active => 'Filters active';

  @override
  String get wlib_back => 'Back';

  @override
  String get wlib_empty_title => 'Coming soon';

  @override
  String get wlib_empty_body => 'BLDR Library plans are being prepared.';

  @override
  String get wlib_error_title => 'Couldn\'t load the Library';

  @override
  String get wlib_error_body => 'Check your connection and try again.';

  @override
  String get wlib_retry => 'Try again';

  @override
  String get wlib_no_results_title => 'No plans match these filters';

  @override
  String get wlib_clear_filters => 'Clear filters';

  @override
  String get wlib_dev_badge => 'DEV';

  @override
  String get wlib_card_open_hint => 'Open details';

  @override
  String get wlib_filter_title => 'Filter plans';

  @override
  String get wlib_filter_subtitle => 'Refine your search';

  @override
  String get wlib_filter_days => 'Days per week';

  @override
  String get wlib_filter_goal => 'Goal';

  @override
  String get wlib_filter_level => 'Level';

  @override
  String get wlib_filter_equipment => 'Equipment';

  @override
  String get wlib_equipment_all => 'All equipment';

  @override
  String get wlib_equipment_gym => 'Full gym';

  @override
  String get wlib_equipment_home => 'At home / limited equipment';

  @override
  String get wlib_filter_clear => 'Clear';

  @override
  String get wlib_filter_apply => 'Apply filters';

  @override
  String get wlib_close => 'Close';

  @override
  String get wlib_no_results_body =>
      'Adjust or clear the filters to see more plans.';

  @override
  String get wlib_muscle_chest => 'Chest';

  @override
  String get wlib_muscle_back => 'Back';

  @override
  String get wlib_muscle_shoulders => 'Shoulders';

  @override
  String get wlib_muscle_rear_delts => 'Rear delts';

  @override
  String get wlib_muscle_biceps => 'Biceps';

  @override
  String get wlib_muscle_triceps => 'Triceps';

  @override
  String get wlib_muscle_forearms => 'Forearms';

  @override
  String get wlib_muscle_quads => 'Quads';

  @override
  String get wlib_muscle_hamstrings => 'Hamstrings';

  @override
  String get wlib_muscle_glutes => 'Glutes';

  @override
  String get wlib_muscle_calves => 'Calves';

  @override
  String get wlib_muscle_core => 'Core';

  @override
  String get wlib_muscle_adductors => 'Adductors';

  @override
  String wlib_exercise_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get wlib_how_to_use => 'How to use this plan';

  @override
  String get wlib_add_to_my_workouts => 'Add to My Workouts';

  @override
  String get wlib_gif => 'GIF';

  @override
  String get wlib_gif_unavailable => 'Demo unavailable';

  @override
  String get wlib_or => 'or';

  @override
  String get wlib_per_side => '/side';

  @override
  String wlib_rir(String value) {
    return 'RIR $value';
  }

  @override
  String wlib_warmup_sets(int count) {
    return '+$count warm-up';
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
  String get wlib_muscles_worked => 'Muscles worked';

  @override
  String get wlib_primary => 'Primary';

  @override
  String get wlib_secondary => 'Secondary';

  @override
  String get wlib_open_muscle_map => 'View muscles worked';

  @override
  String get wlib_equipment_label_gym => 'Gym';

  @override
  String get wlib_equipment_label_bodyweight => 'Bodyweight';

  @override
  String get wlib_equipment_label_dumbbells => 'Dumbbells';

  @override
  String get wlib_equipment_label_bands => 'Bands';

  @override
  String get wlib_edition_adapted => 'Adapted';

  @override
  String get wlib_edition_historical => 'Historical';

  @override
  String get wlib_editions_title => 'Editions';

  @override
  String get wlib_edition_unavailable => 'unavailable';

  @override
  String get wlib_edition_select_hint => 'Change edition';

  @override
  String get wlib_edition_adapted_desc =>
      'Adjusted by BLDR for today\'s training.';

  @override
  String get wlib_edition_historical_desc => 'As documented at the time.';

  @override
  String get wlib_references => 'References';

  @override
  String get wlib_source_documented => 'Documented';

  @override
  String get wlib_source_editorial => 'Editorial reconstruction';

  @override
  String get wlib_source_adaptation => 'BLDR adaptation';

  @override
  String get wlib_source_unavailable => 'Source unavailable';

  @override
  String get wlib_source_primary => 'Primary source';

  @override
  String get wlib_source_secondary => 'Secondary source';

  @override
  String get wlib_source_editorial_kind => 'Editorial';

  @override
  String get wlib_selected => 'Selected';

  @override
  String get wlib_import_added => 'Added';

  @override
  String get wlib_import_add_again => 'Add again';

  @override
  String get wlib_import_adding => 'Adding…';

  @override
  String get wlib_import_success => 'Plan added to My Workouts';

  @override
  String get wlib_import_error => 'Couldn\'t add the plan';

  @override
  String get wlib_import_dup_title => 'Plan already added';

  @override
  String get wlib_import_dup_message =>
      'You already added this plan. Add a new independent copy?';

  @override
  String get wlib_import_dup_confirm => 'Add copy';

  @override
  String get wlib_cancel => 'Cancel';

  @override
  String get wlib_import_unavailable => 'Edition unavailable';

  @override
  String get wlib_import_incompatible => 'Coming soon to My Workouts';

  @override
  String get wlib_import_incompatible_hint =>
      'This plan uses features My Workouts doesn\'t support yet.';

  @override
  String get wlib_import_unavailable_hint => 'Select an available edition.';

  @override
  String get wlib_added_badge => 'ADDED';

  @override
  String get pv2_title => 'My Profile';

  @override
  String get pv2_followers => 'Followers';

  @override
  String get pv2_following => 'Following';

  @override
  String get pv2_unit_workouts => 'workouts';

  @override
  String get pv2_unit_time => 'time';

  @override
  String get pv2_unit_days => 'days';

  @override
  String get pv2_unit_achievements => 'badges';

  @override
  String pv2_hours(int n) {
    return '${n}h';
  }

  @override
  String get pv2_progress => 'YOUR PROGRESS';

  @override
  String get pv2_see_all => 'See all →';

  @override
  String get pv2_weight_30d => 'WEIGHT · LAST 30 DAYS';

  @override
  String pv2_weight_value(String v) {
    return '$v kg';
  }

  @override
  String get pv2_weight_empty => 'Log your weight to see your trend.';

  @override
  String get pv2_bldr_progression => 'BLDR PROGRESSION';

  @override
  String pv2_level(int n) {
    return 'Level $n';
  }

  @override
  String pv2_rank(int n) {
    return '#$n in ranking';
  }

  @override
  String pv2_xp(String xp) {
    return '$xp XP';
  }

  @override
  String get pv2_achievements => 'ACHIEVEMENTS';

  @override
  String pv2_achievements_count(int a, int b) {
    return '$a/$b →';
  }

  @override
  String get pv2_achievements_empty => 'Your achievements show up here.';

  @override
  String get pv2_consistency => 'CONSISTENCY';

  @override
  String pv2_streak_days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
      zero: '0 days',
    );
    return '$_temp0';
  }

  @override
  String pv2_best(int n) {
    return 'Best $n';
  }

  @override
  String pv2_best_lower(int n) {
    return 'Best $n+';
  }

  @override
  String get pv2_wd_1 => 'M';

  @override
  String get pv2_wd_2 => 'T';

  @override
  String get pv2_wd_3 => 'W';

  @override
  String get pv2_wd_4 => 'T';

  @override
  String get pv2_wd_5 => 'F';

  @override
  String get pv2_wd_6 => 'S';

  @override
  String get pv2_wd_7 => 'S';

  @override
  String pv2_day_done(String day) {
    return '$day: trained';
  }

  @override
  String pv2_day_missed(String day) {
    return '$day: no workout';
  }

  @override
  String get pv2_edit_label => 'Edit profile';

  @override
  String get pv2_settings_label => 'Settings';

  @override
  String get pv2_share_label => 'Share profile';

  @override
  String get pv2_load_error => 'Couldn\'t load your profile.';

  @override
  String get pv2_section_error => 'Couldn\'t load this section.';

  @override
  String get pv2_followers_title => 'Followers';

  @override
  String get pv2_following_title => 'Following';

  @override
  String get pv2_follow_empty_followers => 'No one follows you yet.';

  @override
  String get pv2_follow_empty_following => 'You don\'t follow anyone yet.';

  @override
  String get pv2_follow_unavailable => 'List unavailable right now.';

  @override
  String get pv2_share_title => 'Share profile';

  @override
  String get pv2_share_card => 'Profile card';

  @override
  String get pv2_share_card_sub => 'Image with your numbers';

  @override
  String get pv2_share_text => 'Text invite';

  @override
  String get pv2_share_text_sub => 'Message to invite friends';

  @override
  String get pv2_share_message =>
      'Check out my BLDR profile!\n\nJoin the BLDR CLUB community!';

  @override
  String pv2_share_subject(String name) {
    return '$name\'s BLDR profile';
  }

  @override
  String get pv2_share_error => 'Couldn\'t create the card.';

  @override
  String get pv2_share_preview => 'Card preview';

  @override
  String get pv2_share_send => 'SHARE';

  @override
  String pv2_card_level(int n) {
    return 'LEVEL $n';
  }

  @override
  String get pv2_card_footer => 'bldrapp.com.br';

  @override
  String get pv2_edit_title => 'Edit profile';

  @override
  String get pv2_edit_subtitle => 'Update how your profile shows on BLDR';

  @override
  String get pv2_edit_change_photo => 'Change photo';

  @override
  String get pv2_edit_photo_camera => 'Take photo';

  @override
  String get pv2_edit_photo_gallery => 'Choose from gallery';

  @override
  String get pv2_edit_photo_remove => 'Remove photo';

  @override
  String get pv2_edit_photo_sub => 'Your photo shows on your profile';

  @override
  String get pv2_edit_name => 'Name';

  @override
  String get pv2_edit_username => 'Username';

  @override
  String get pv2_edit_bio => 'Bio';

  @override
  String get pv2_edit_bio_hint => 'Tell people who you are in a few words';

  @override
  String get pv2_edit_bio_unavailable =>
      'Bio becomes available after the next server update.';

  @override
  String pv2_edit_counter(int n, int max) {
    return '$n / $max';
  }

  @override
  String get pv2_edit_username_taken => 'Username already taken';

  @override
  String get pv2_edit_username_ok => 'Username available';

  @override
  String get pv2_edit_username_checking => 'Checking…';

  @override
  String get pv2_edit_username_invalid =>
      'Use 3–30 lowercase letters, numbers, dot or _';

  @override
  String get pv2_edit_name_invalid => 'Enter a name with at least 2 letters';

  @override
  String get pv2_edit_info_title => 'PROFILE';

  @override
  String get pv2_edit_info_1 =>
      'Name and username show on your public profile.';

  @override
  String get pv2_edit_info_2 => 'You can change these details again anytime.';

  @override
  String get pv2_edit_save => 'Save changes';

  @override
  String get pv2_edit_saved => 'Profile updated';

  @override
  String get pv2_edit_discard_title => 'Discard changes?';

  @override
  String get pv2_edit_discard_msg => 'Your changes haven\'t been saved.';

  @override
  String get pv2_edit_discard => 'Discard';

  @override
  String get pv2_edit_keep => 'Keep editing';

  @override
  String get pv2_edit_photo_updated => 'Photo updated';

  @override
  String get pv2_edit_photo_removed => 'Photo removed';

  @override
  String get pv2_edit_photo_error => 'Couldn\'t access the photo.';

  @override
  String get pv2_settings_title => 'Settings';

  @override
  String get pv2_settings_subtitle =>
      'Your account, preferences and connections';

  @override
  String get pv2_settings_account => 'Account';

  @override
  String get pv2_settings_preferences => 'Preferences';

  @override
  String get pv2_settings_training => 'Training';

  @override
  String get pv2_settings_connections => 'Connections';

  @override
  String get pv2_settings_support => 'Support';

  @override
  String get pv2_settings_legal => 'Legal';

  @override
  String get pv2_settings_danger => 'Danger zone';

  @override
  String get pv2_settings_plan => 'Plan & subscription';

  @override
  String get pv2_settings_notifications => 'Notifications';

  @override
  String get pv2_settings_language => 'Language';

  @override
  String get pv2_settings_privacy => 'Privacy';

  @override
  String get pv2_settings_privacy_sub => 'Name, photo and visibility';

  @override
  String get pv2_settings_onboarding => 'Onboarding';

  @override
  String get pv2_settings_onboarding_sub => 'Update your onboarding';

  @override
  String get pv2_settings_goals => 'Goals';

  @override
  String get pv2_settings_goals_sub => 'Weight, calories and macros';

  @override
  String get pv2_settings_integrations => 'Integrations';

  @override
  String get pv2_settings_report => 'Report a problem';

  @override
  String get pv2_settings_suggest => 'Suggest a feature';

  @override
  String get pv2_settings_feedback => 'Send feedback';

  @override
  String get pv2_settings_help => 'Help center';

  @override
  String get pv2_settings_policy => 'Privacy Policy';

  @override
  String get pv2_settings_terms => 'Terms of Use';

  @override
  String get pv2_settings_sign_out => 'Sign out';

  @override
  String get pv2_settings_delete => 'Delete account';

  @override
  String pv2_settings_version(String v) {
    return 'version $v';
  }

  @override
  String get pv2_settings_free => 'Free';

  @override
  String get pv2_settings_sign_out_title => 'Sign out?';

  @override
  String get pv2_settings_sign_out_msg => 'You can sign back in anytime.';

  @override
  String get pv2_settings_delete_title => 'Delete your account?';

  @override
  String get pv2_settings_delete_msg =>
      'Your data and history will be permanently deleted. App Store subscriptions must be cancelled in iPhone Settings.';

  @override
  String get pv2_settings_delete_confirm => 'Continue';

  @override
  String get pv2_settings_cancel => 'Cancel';

  @override
  String get pv2_settings_sign_out_error => 'Couldn\'t sign out. Try again.';

  @override
  String get pv2_settings_delete_error =>
      'Couldn\'t delete the account. Try again.';

  @override
  String get pv2_plan_sheet_title => 'Plan & subscription';

  @override
  String get pv2_plan_upgrade => 'Join BLDR CLUB';

  @override
  String get pv2_plan_upgrade_sub => 'Full training, HAVOK and community';

  @override
  String get pv2_plan_cancel => 'Cancel subscription';

  @override
  String get pv2_plan_cancel_sub => 'See how to cancel';

  @override
  String get pv2_plan_cancel_info =>
      'To cancel, email contato@bldrapp.com.br. App Store subscriptions are cancelled in Settings > Apple ID > Subscriptions.';

  @override
  String get pv2_notif_title => 'Notifications';

  @override
  String get pv2_notif_subtitle => 'Choose which alerts you want to get.';

  @override
  String get pv2_notif_all => 'All notifications';

  @override
  String get pv2_notif_all_sub =>
      'Turning off pauses optional alerts and keeps your choices';

  @override
  String get pv2_notif_workout => 'Workout reminders';

  @override
  String get pv2_notif_rest => 'Rest and timers';

  @override
  String get pv2_notif_progress => 'Progress and achievements';

  @override
  String get pv2_notif_community => 'Community';

  @override
  String get pv2_notif_hydration => 'Hydration reminders';

  @override
  String get pv2_notif_havok => 'Havok';

  @override
  String get pv2_notif_system => 'System settings';

  @override
  String get pv2_notif_system_sub => 'Manage notification permissions';

  @override
  String get pv2_notif_unavailable =>
      'Categories become available after the next server update.';

  @override
  String get pv2_notif_blocked =>
      'Notifications are blocked in device settings.';

  @override
  String get pv2_notif_open_settings => 'Open settings';

  @override
  String get pv2_notif_on => 'On';

  @override
  String get pv2_notif_off => 'Off';

  @override
  String get pv2_lang_title => 'Language';

  @override
  String get pv2_lang_subtitle => 'Select the language used in BLDR.';

  @override
  String get pv2_integrations_title => 'Integrations';

  @override
  String get pv2_integrations_subtitle => 'Connected wearables and apps';

  @override
  String get pv2_integrations_whoop_connected => 'Connected · data synced';

  @override
  String get pv2_integrations_whoop_connect =>
      'Connect to sync recovery and strain';

  @override
  String get pv2_integrations_disconnect => 'Disconnect';

  @override
  String get pv2_integrations_health_connected =>
      'Heart rate, calories and workouts synced';

  @override
  String get pv2_integrations_health_connect =>
      'Connect to sync heart rate and calories';

  @override
  String get pv2_integrations_soon => 'Coming soon';

  @override
  String get pv2_integrations_others => 'Other watches';

  @override
  String get pv2_privacy_title => 'Privacy';

  @override
  String get pv2_privacy_subtitle => 'Control what the community sees';

  @override
  String get pv2_help_title => 'Help center';

  @override
  String get pv2_help_subtitle => 'Talk to the BLDR team';

  @override
  String get pv2_help_email => 'Send email';

  @override
  String get pv2_help_email_sub => 'suporte@bldrapp.com.br';

  @override
  String get pv2_help_email_error =>
      'No email app available. Write to suporte@bldrapp.com.br.';

  @override
  String get pv2_saved => 'Preference saved';

  @override
  String get pv2_goals_subtitle => 'Weight, calories and macronutrients';

  @override
  String get pv2_goals_current_sub => 'Logged in Progress';

  @override
  String get pv2_goals_target_sub => 'Body goal';

  @override
  String get pv2_goals_pace_light => 'Light';

  @override
  String get pv2_goals_pace_moderate => 'Moderate';

  @override
  String get pv2_goals_pace_aggressive => 'Aggressive';

  @override
  String get pv2_goals_custom_sub => 'Set by you';

  @override
  String get pv2_goals_edit_target_title => 'Edit target weight';

  @override
  String get pv2_goals_edit_target_sub => 'Set the weight you want to reach.';

  @override
  String get pv2_goals_edit_target_label => 'TARGET WEIGHT';

  @override
  String get pv2_goals_edit_target_help =>
      'Use a realistic value to track your progress.';

  @override
  String get pv2_goals_edit_cal_title => 'Edit calorie goal';

  @override
  String get pv2_goals_edit_cal_sub =>
      'Your current goal was calculated by HAVOK.';

  @override
  String get pv2_goals_edit_cal_sub_custom =>
      'Your current goal was set by you.';

  @override
  String get pv2_goals_edit_cal_label => 'DAILY GOAL';

  @override
  String get pv2_goals_edit_cal_help =>
      'Setting a manual goal replaces the HAVOK recommendation.';

  @override
  String get pv2_goals_use_havok => 'Use HAVOK recommendation';

  @override
  String pv2_goals_edit_macro_title(String macro) {
    return 'Edit $macro';
  }

  @override
  String get pv2_goals_edit_macro_sub => 'Daily amount in grams.';

  @override
  String get pv2_goals_edit_macro_label => 'GRAMS PER DAY';

  @override
  String get pv2_goals_update => 'Update goal';

  @override
  String get pv2_goals_invalid => 'Enter a valid value.';

  @override
  String get pv2_goals_discard_title => 'Discard changes?';

  @override
  String get pv2_goals_discard_msg => 'Your goals weren\'t saved.';

  @override
  String get pv2_goals_discard => 'Discard';

  @override
  String get pv2_goals_keep => 'Keep editing';

  @override
  String get pv2_privacy_nickname_title => 'Use nickname';

  @override
  String get pv2_privacy_nickname_sub =>
      'Shows your nickname instead of your name';

  @override
  String get pv2_privacy_nickname_label => 'Nickname';

  @override
  String get pv2_privacy_photo_squad => 'Visible only to your squad';

  @override
  String get pv2_privacy_feed_on => 'Your activities are visible to others';

  @override
  String get pv2_privacy_feed_off => 'Your activities are hidden from others';

  @override
  String get pv2_privacy_ranking_off => 'Hidden from the overall ranking';

  @override
  String get pv2_privacy_policy_link => 'View privacy policy →';

  @override
  String get pv2_privacy_discard => 'Discard changes?';

  @override
  String get pv2_privacy_discard_body => 'Your privacy changes were not saved.';

  @override
  String get pv2_privacy_discard_cta => 'DISCARD';

  @override
  String get pv2_privacy_keep_cta => 'KEEP EDITING';

  @override
  String get pv2_privacy_nickname_invalid =>
      'Use 2 to 20 characters for the nickname.';

  @override
  String get pv2_privacy_section_data => 'Your data';

  @override
  String get pv2_privacy_header_sub => 'Control how you appear on BLDR';

  @override
  String get pv2_integrations_garmin_connect =>
      'Connect to receive your activities';

  @override
  String get pv2_integrations_garmin_connected =>
      'Connected · activities received';

  @override
  String get pv2_integrations_garmin_reauth =>
      'Reconnect to keep receiving data';

  @override
  String get pv2_integrations_garmin_disconnect_title => 'Disconnect Garmin?';

  @override
  String get pv2_integrations_garmin_disconnect_body =>
      'BLDR will stop receiving your activities and access is revoked at Garmin. Activities you already confirmed stay in your history.';

  @override
  String get pv2_integrations_garmin_connected_toast => 'Garmin connected';

  @override
  String get pv2_integrations_cancel => 'Cancel';

  @override
  String get pv2_settings_delete_msg_base =>
      'Your data and history will be permanently deleted.';

  @override
  String get pv2_settings_delete_notice_stripe =>
      'Your BLDR Club subscription paid on the website will be canceled with your account.';

  @override
  String get pv2_settings_delete_notice_ios =>
      'App Store subscriptions are not canceled automatically: cancel in Settings > your name > Subscriptions.';

  @override
  String get pv2_settings_delete_notice_android =>
      'Google Play subscriptions are not canceled automatically: cancel in Play Store > Payments & subscriptions.';

  @override
  String get pv2_settings_reauth_title => 'Confirm your identity';

  @override
  String get pv2_settings_reauth_body =>
      'For security, enter your password to delete your account.';

  @override
  String get pv2_settings_reauth_password => 'Password';

  @override
  String get pv2_settings_reauth_confirm => 'Confirm deletion';

  @override
  String get pv2_int_subtitle => 'Connect your health and performance data';

  @override
  String get pv2_int_connected_section => 'CONNECTED';

  @override
  String get pv2_int_available_section => 'AVAILABLE';

  @override
  String get pv2_int_sync_section => 'SYNC';

  @override
  String get pv2_int_wearables => 'Wearables';

  @override
  String get pv2_int_wearables_sub => 'Compatible devices and sources';

  @override
  String get pv2_int_configure => 'Set up';

  @override
  String get pv2_int_sync_title => 'Data sync';

  @override
  String get pv2_int_sync_now => 'Sync now';

  @override
  String get pv2_int_sync_never => 'No sync recorded yet';

  @override
  String pv2_int_sync_ago(String time) {
    return 'Last sync $time';
  }

  @override
  String get pv2_int_sync_done => 'Data synced';

  @override
  String get pv2_int_helper1 => 'BLDR only uses the data you authorize.';

  @override
  String get pv2_int_helper2 => 'Permissions can be changed at any time.';

  @override
  String get pv2_int_load_error => 'Couldn\'t load integrations.';

  @override
  String get pv2_int_retry => 'Try again';

  @override
  String get pv2_wear_subtitle =>
      'Connect compatible devices and sources to BLDR';

  @override
  String get pv2_wear_helper1 => 'Availability may vary by device and';

  @override
  String get pv2_wear_helper2 => 'the permissions granted to BLDR.';

  @override
  String get pv2_wear_desc_whoop => 'Recovery, strain, sleep and activities';

  @override
  String get pv2_wear_desc_health => 'Activity, health and workouts';

  @override
  String get pv2_wear_desc_garmin => 'Activity, workouts and health metrics';

  @override
  String get pv2_wear_desc_polar => 'Workouts, heart rate and recovery';

  @override
  String get pv2_wear_desc_coros => 'Workouts, running and performance data';

  @override
  String get pv2_wear_desc_fitbit => 'Daily activity, sleep and heart rate';

  @override
  String get pv2_wear_state_connected => 'Connected';

  @override
  String get pv2_wear_state_disconnected => 'Disconnected';

  @override
  String get pv2_wear_state_reauth => 'Authorization expired';

  @override
  String get pv2_wear_state_partial => 'Partial permissions';

  @override
  String get pv2_wear_state_setup => 'Setup pending';

  @override
  String get pv2_wear_state_unavailable => 'Unavailable on this device';

  @override
  String get pv2_wear_state_soon => 'Coming soon';

  @override
  String get pv2_wear_state_error => 'Couldn\'t check';

  @override
  String get pv2_wear_state_health_on => 'Access allowed';

  @override
  String get pv2_wear_connect => 'Connect';

  @override
  String get pv2_wear_manage_sub => 'Manage your connection and synced data';

  @override
  String get pv2_wear_data_section => 'SYNCED DATA';

  @override
  String get pv2_wear_connection_section => 'CONNECTION';

  @override
  String get pv2_wear_permissions_section => 'PERMISSIONS';

  @override
  String get pv2_wear_data_recovery => 'Recovery';

  @override
  String get pv2_wear_data_recovery_sub => 'Daily recovery';

  @override
  String get pv2_wear_data_strain => 'Strain';

  @override
  String get pv2_wear_data_strain_sub => 'Load and effort';

  @override
  String get pv2_wear_data_sleep => 'Sleep';

  @override
  String get pv2_wear_data_sleep_sub => 'Duration and quality';

  @override
  String get pv2_wear_data_hr => 'Heart rate';

  @override
  String get pv2_wear_data_hr_sub => 'HR and related metrics';

  @override
  String get pv2_wear_data_activities => 'Activities';

  @override
  String get pv2_wear_data_activities_sub => 'Recorded workouts and activities';

  @override
  String get pv2_wear_data_energy => 'Active calories';

  @override
  String get pv2_wear_data_energy_sub => 'Saved to the Health app';

  @override
  String pv2_wear_disconnect(String name) {
    return 'Disconnect $name';
  }

  @override
  String pv2_wear_reconnect(String name) {
    return 'Reconnect $name';
  }

  @override
  String pv2_wear_connect_name(String name) {
    return 'Connect $name';
  }

  @override
  String pv2_wear_disconnect_title(String name) {
    return 'Disconnect $name?';
  }

  @override
  String get pv2_wear_disconnect_whoop_body =>
      'BLDR will stop syncing your WHOOP data. Data already synced stays in your history.';

  @override
  String get pv2_wear_push_note =>
      'Garmin sends your activities automatically after each watch sync.';

  @override
  String get pv2_wear_setup_note =>
      'The integration is ready in BLDR and awaiting Garmin\'s approval. You\'ll be able to connect as soon as it\'s available.';

  @override
  String get pv2_wear_partial_note =>
      'Allow activity sharing in Garmin so BLDR can receive your workouts.';

  @override
  String get pv2_wear_soon_note => 'This integration isn\'t available yet.';

  @override
  String get pv2_wear_health_read_note =>
      'iOS doesn\'t tell BLDR whether reading was allowed. If some data is missing, check Settings > Health > Data Access.';

  @override
  String get pv2_wear_health_allow => 'Allow Apple Health access';

  @override
  String get pv2_wear_health_manage => 'Manage permissions';

  @override
  String get pv2_wear_health_manage_sub =>
      'To stop sharing, turn off BLDR\'s access in Settings > Health.';

  @override
  String get pv2_wear_unknown => 'Not reported by iOS';

  @override
  String get pv2_wear_action_error => 'Couldn\'t complete. Please try again.';

  @override
  String get pv2_planv2_title => 'Plan and subscription';

  @override
  String get pv2_planv2_subtitle => 'Manage your BLDR access';

  @override
  String get pv2_planv2_current => 'CURRENT PLAN';

  @override
  String get pv2_planv2_free_name => 'BLDR Free';

  @override
  String get pv2_planv2_club_name => 'BLDR CLUB';

  @override
  String get pv2_planv2_state_free => 'Free plan';

  @override
  String get pv2_planv2_state_active => 'Active plan';

  @override
  String get pv2_planv2_state_trial => 'Trial period';

  @override
  String get pv2_planv2_state_canceled => 'Canceled · access until period ends';

  @override
  String get pv2_planv2_state_expired => 'Subscription expired';

  @override
  String get pv2_planv2_state_billing => 'Billing issue';

  @override
  String get pv2_planv2_badge_active => 'ACTIVE';

  @override
  String get pv2_planv2_badge_trial => 'TRIAL';

  @override
  String get pv2_planv2_badge_canceled => 'CANCELED';

  @override
  String get pv2_planv2_badge_expired => 'EXPIRED';

  @override
  String get pv2_planv2_badge_billing => 'PENDING';

  @override
  String get pv2_planv2_badge_free => 'FREE';

  @override
  String get pv2_planv2_renewal => 'Renewal';

  @override
  String get pv2_planv2_monthly => 'Monthly';

  @override
  String get pv2_planv2_annual => 'Annual';

  @override
  String get pv2_planv2_next_charge => 'Next charge';

  @override
  String get pv2_planv2_access_until => 'Access until';

  @override
  String get pv2_planv2_trial_until => 'Trial ends on';

  @override
  String get pv2_planv2_benefits => 'YOUR PLAN';

  @override
  String get pv2_planv2_benefits_club => 'BLDR CLUB INCLUDES';

  @override
  String get pv2_planv2_b1 => 'Full BLDR CLUB access';

  @override
  String get pv2_planv2_b1_sub => 'Premium workouts and experiences';

  @override
  String get pv2_planv2_b2 => 'HAVOK with advanced context';

  @override
  String get pv2_planv2_b2_sub => 'Personalized analysis and recommendations';

  @override
  String get pv2_planv2_b3 => 'BLDR Community';

  @override
  String get pv2_planv2_b3_sub => 'Rankings, challenges and social features';

  @override
  String get pv2_planv2_subscription => 'SUBSCRIPTION';

  @override
  String get pv2_planv2_manage => 'Manage subscription';

  @override
  String get pv2_planv2_manage_sub => 'Billing, renewal and cancellation';

  @override
  String get pv2_planv2_upgrade => 'Subscribe to BLDR CLUB';

  @override
  String get pv2_planv2_upgrade_sub => 'Full workouts, HAVOK and community';

  @override
  String get pv2_planv2_restore => 'Restore purchases';

  @override
  String get pv2_planv2_restore_sub => 'Recover a store subscription';

  @override
  String get pv2_planv2_restore_ok => 'Subscription restored';

  @override
  String get pv2_planv2_restore_none => 'No active subscription found';

  @override
  String get pv2_planv2_info1 =>
      'The subscription is managed by the store where it was purchased.';

  @override
  String get pv2_planv2_info2 =>
      'You keep your data even if you cancel the plan.';

  @override
  String get pv2_planv2_billing_note =>
      'Update your payment method to keep access.';

  @override
  String get pv2_planv2_unavailable => 'Unavailable';

  @override
  String get pv2_planv2_error => 'Couldn\'t load your subscription.';

  @override
  String get pv2_planv2_manage_store => 'Open store subscriptions';

  @override
  String get pv2_planv2_manage_store_sub =>
      'Billing, renewal and cancellation in the store';

  @override
  String get paywall_already_subscribed =>
      'You already have an active BLDR CLUB subscription. See Settings › Plan & subscription.';

  @override
  String get paywall_already_subscribed_stripe =>
      'Your BLDR CLUB subscription from the website is still active. Manage or cancel it in Settings › Plan & subscription; after the period ends, you can subscribe through the store.';

  @override
  String get paywall_eligibility_check_failed =>
      'We couldn\'t confirm your subscription right now. Please try again shortly.';

  @override
  String get pv2_wear_health_expand => 'Expand access';

  @override
  String get pv2_wear_health_expand_sub =>
      'Choose more Health app data BLDR can read.';

  @override
  String get pv2_health_expand_title => 'Expand access';

  @override
  String get pv2_health_expand_sub =>
      'Pick a group. iOS shows the permission for each data type, and you turn on only what you want.';

  @override
  String get pv2_health_expand_sleep => 'Sleep and recovery';

  @override
  String get pv2_health_expand_sleep_sub =>
      'Sleep, HRV, resting HR, respiration and SpO₂, to track your recovery.';

  @override
  String get pv2_health_expand_body => 'Body composition';

  @override
  String get pv2_health_expand_body_sub =>
      'Weight, height, BMI, body fat and lean mass, to track your progress.';

  @override
  String get pv2_health_expand_activity => 'Activity';

  @override
  String get pv2_health_expand_activity_sub =>
      'Steps, distances, exercise minutes and flights climbed, to see your daily activity.';

  @override
  String get pv2_health_expand_done =>
      'Request sent. To review it, go to Settings > Health > Data Access & Devices > BLDR.';

  @override
  String get pv2_report_subtitle =>
      'Tell us what happened so we can investigate.';

  @override
  String get pv2_report_category => 'Category';

  @override
  String get pv2_report_category_hint => 'Select a category';

  @override
  String get pv2_report_cat_problem => 'Report a problem';

  @override
  String get pv2_report_cat_suggestion => 'Send a suggestion';

  @override
  String get pv2_report_cat_general => 'General feedback';

  @override
  String get pv2_report_description => 'Description';

  @override
  String get pv2_report_description_hint => 'Describe the problem…';

  @override
  String get pv2_report_description_required => 'Describe your request.';

  @override
  String get pv2_report_attach => 'Attach a screenshot (optional)';

  @override
  String get pv2_report_attach_remove => 'Remove attachment';

  @override
  String get pv2_report_attach_error => 'Couldn\'t load the image.';

  @override
  String get pv2_report_submit => 'Send report';

  @override
  String get pv2_report_sending => 'Sending…';

  @override
  String get pv2_report_error => 'Couldn\'t send right now. Try again.';

  @override
  String pv2_report_sent(String protocolo) {
    return 'We got your message. Ticket $protocolo.';
  }

  @override
  String get auth2_back => 'Back';

  @override
  String get auth2_login_title => 'Welcome back';

  @override
  String get auth2_login_subtitle => 'Sign in to continue your journey.';

  @override
  String get auth2_apple => 'Continue with Apple';

  @override
  String get auth2_google => 'Sign in with Google';

  @override
  String get auth2_or => 'or';

  @override
  String get auth2_email_label => 'Email';

  @override
  String get auth2_email_hint => 'you@email.com';

  @override
  String get auth2_password_label => 'Password';

  @override
  String get auth2_password_hint => '••••••••';

  @override
  String get auth2_show_password => 'Show password';

  @override
  String get auth2_hide_password => 'Hide password';

  @override
  String get auth2_forgot => 'Forgot my password';

  @override
  String get auth2_login_cta => 'Sign in';

  @override
  String get auth2_no_account => 'Don\'t have an account yet?';

  @override
  String get auth2_create_account => 'Create account';

  @override
  String get auth2_login_legal_prefix => 'By continuing, you agree to the';

  @override
  String get auth2_signup_legal_prefix => 'I have read and agree to the';

  @override
  String get auth2_terms => 'Terms of Use';

  @override
  String get auth2_and => 'and the';

  @override
  String get auth2_privacy => 'Privacy Policy';

  @override
  String get auth2_legal_suffix => '.';

  @override
  String get auth2_link_error => 'Couldn\'t open the link.';

  @override
  String get auth2_email_invalid => 'Enter a valid email.';

  @override
  String get auth2_password_required => 'Enter your password.';

  @override
  String get auth2_name_invalid => 'Enter a name with at least 2 letters.';

  @override
  String get auth2_username_invalid =>
      '3 to 30 characters: lowercase letters, numbers, dot or _.';

  @override
  String get auth2_password_weak =>
      'The password doesn\'t meet the requirements.';

  @override
  String get auth2_password_mismatch => 'Passwords don\'t match.';

  @override
  String get auth2_terms_required =>
      'Accept the Terms of Use and Privacy Policy to continue.';

  @override
  String get auth2_apple_canceled => 'Sign in with Apple canceled.';

  @override
  String get auth2_signup_title => 'Create your account';

  @override
  String get auth2_signup_subtitle => 'Set up your BLDR sign-in details.';

  @override
  String get auth2_name_label => 'Name';

  @override
  String get auth2_name_hint => 'Your name';

  @override
  String get auth2_username_label => 'Username';

  @override
  String get auth2_username_hint => 'yourusername';

  @override
  String get auth2_username_helper =>
      'This is how other users will find you on BLDR.';

  @override
  String get auth2_confirm_password_label => 'Confirm password';

  @override
  String get auth2_req_length => '8+ characters';

  @override
  String get auth2_req_upper => '1 uppercase letter';

  @override
  String get auth2_req_digit => '1 number';

  @override
  String get auth2_signup_cta => 'Create account';

  @override
  String get auth2_have_account => 'Already have an account?';

  @override
  String get auth2_login_link => 'Sign in';

  @override
  String get auth2_verify_eyebrow => 'Verify your email';

  @override
  String get auth2_verify_title => 'Confirm your email';

  @override
  String get auth2_verify_subtitle =>
      'We sent a 6-digit code to confirm this email is yours.';

  @override
  String get auth2_verify_cta => 'Confirm email';

  @override
  String get auth2_resend_prompt => 'Didn\'t get it?';

  @override
  String get auth2_resend_action => 'Resend code';

  @override
  String get auth2_wrong_email_prompt => 'Wrong email?';

  @override
  String get auth2_wrong_email_action => 'Change email';

  @override
  String get auth2_code_resent => 'Code resent.';

  @override
  String get auth2_code_invalid => 'Invalid or expired code.';

  @override
  String get auth2_code_incomplete => 'Enter the 6-digit code.';

  @override
  String get auth2_email_verified => 'Email confirmed.';

  @override
  String get auth2_username_taken =>
      'That username is taken. You can choose another one in your profile.';

  @override
  String get auth2_forgot_eyebrow => 'Recover password';

  @override
  String get auth2_forgot_title => 'Recover your password';

  @override
  String get auth2_forgot_subtitle =>
      'Enter your account email. We\'ll send you a verification code.';

  @override
  String get auth2_forgot_cta => 'Send code';

  @override
  String get auth2_remember_prompt => 'Remembered your password?';

  @override
  String get auth2_back_to_login => 'Back to sign in';

  @override
  String get auth2_code_eyebrow => 'Verification';

  @override
  String get auth2_code_title => 'Enter the code';

  @override
  String get auth2_code_subtitle => 'We sent a 6-digit code to your email.';

  @override
  String get auth2_code_cta => 'Verify code';

  @override
  String get auth2_newpass_eyebrow => 'New password';

  @override
  String get auth2_newpass_title => 'Create a new password';

  @override
  String get auth2_newpass_subtitle =>
      'Choose a password different from your previous one to protect your account.';

  @override
  String get auth2_newpass_label => 'New password';

  @override
  String get auth2_newpass_cta => 'Change password';

  @override
  String get auth2_newpass_success => 'Password changed.';

  @override
  String get auth2_recovery_expired =>
      'Your recovery session expired. Request a new code.';

  @override
  String auth2_resend_in(String time) {
    return 'Resend in $time';
  }

  @override
  String get auth2_username_not_applied =>
      'We couldn\'t use the username you chose. You can set one in your profile.';

  @override
  String get auth2_apple_manual_title => 'Disconnect BLDR from Apple';

  @override
  String get auth2_apple_manual_body =>
      'Your account was deleted. To also remove BLDR\'s access to your Apple ID, open Settings > [your name] > Sign in with Apple > BLDR and tap Stop Using Apple ID.';

  @override
  String get auth2_apple_manual_ok => 'GOT IT';

  @override
  String get auth2_apple_authorize_title => 'Disconnect your Apple ID';

  @override
  String get auth2_apple_authorize_body =>
      'Your account has an Apple ID linked. Confirm with Apple so BLDR can revoke that access along with the deletion.';

  @override
  String get auth2_apple_authorize_confirm => 'CONTINUE WITH APPLE';

  @override
  String get auth2_apple_authorize_skip => 'Skip';

  @override
  String get workout_unavailable_title => 'Workout unavailable';

  @override
  String get workout_unavailable_body =>
      'The planned workout is no longer available.';

  @override
  String get workout_unavailable_cta => 'ADJUST PLAN';

  @override
  String get workout_unavailable_tag => 'Unavailable';

  @override
  String get workout_delete_linked_title => 'Delete workout?';

  @override
  String workout_delete_linked_body(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'This workout is on $_temp0 of your weekly plan. If you delete it, those days will show “Workout unavailable” until you adjust your plan. Your history is not changed.';
  }

  @override
  String get workout_delete_linked_confirm => 'Delete workout';

  @override
  String get garmin_connect_name => 'Garmin Connect™';

  @override
  String garmin_status_updated_at(String time) {
    return 'Garmin data · updated at $time';
  }

  @override
  String garmin_status_updated_on(String date, String time) {
    return 'Garmin data · updated $date, $time';
  }

  @override
  String get garmin_status_awaiting => 'Waiting for the first Garmin sync';

  @override
  String garmin_status_stale(String date) {
    return 'Last Garmin sync: $date';
  }

  @override
  String get garmin_status_reauth => 'Reconnect your Garmin Connect™ account';

  @override
  String get garmin_status_permissions => 'Turn on sharing in Garmin Connect™';

  @override
  String get garmin_status_error => 'Garmin data unavailable right now';

  @override
  String get garmin_ai_section => 'HAVOK AND GARMIN DATA';

  @override
  String get garmin_ai_allow => 'Allow HAVOK to use Garmin data';

  @override
  String get garmin_ai_allow_sub =>
      'Off. The Garmin integration works normally without it.';

  @override
  String get garmin_ai_on => 'HAVOK allowed to use Garmin data';

  @override
  String get garmin_ai_on_sub => 'On. Tap to revoke at any time.';

  @override
  String get garmin_ai_unavailable_sub =>
      'Available after Garmin\'s approval. You\'ll be able to allow it here.';

  @override
  String get garmin_ai_sheet_title => 'HAVOK and your Garmin data';

  @override
  String get garmin_ai_sheet_data =>
      'Data used: sleep (Sleep Score and duration), Body Battery, stress level, resting HR, steps and activity summaries. No GPS.';

  @override
  String get garmin_ai_sheet_purpose =>
      'Purpose: HAVOK, BLDR\'s AI assistant, uses this data only to answer your questions with training and wellness guidance. Not a medical diagnosis.';

  @override
  String get garmin_ai_sheet_how =>
      'How it works: BLDR computes averages and trends and sends the model only the summary each question needs. Your Garmin data never trains or improves AI models and never becomes HAVOK memory.';

  @override
  String get garmin_ai_sheet_third =>
      'Third parties: the model is operated by Anthropic (USA), as BLDR\'s processor, with no training use.';

  @override
  String get garmin_ai_sheet_revoke =>
      'Revoking: turn it off here at any time. HAVOK stops accessing your Garmin data immediately; the Garmin integration keeps working.';

  @override
  String get garmin_ai_accept => 'ALLOW';

  @override
  String get garmin_ai_revoke_title => 'Revoke HAVOK\'s access?';

  @override
  String get garmin_ai_revoke_body =>
      'HAVOK will stop using your Garmin data immediately. Your Garmin connection and Home card stay.';

  @override
  String get garmin_ai_revoke => 'Revoke';

  @override
  String get garmin_ai_saved => 'Permission saved.';

  @override
  String get garmin_ai_revoked => 'Permission revoked.';

  @override
  String get havok_memory_load_error => 'Couldn\'t load memories.';

  @override
  String get havok_memory_retry => 'Try again';

  @override
  String get havok_memory_write_error =>
      'Couldn\'t save the change. Try again.';

  @override
  String get havok_mem_training_time => 'Training time';

  @override
  String get havok_mem_music => 'Music while training';

  @override
  String get havok_mem_equipment => 'Equipment';

  @override
  String get havok_mem_location => 'Training location';

  @override
  String get havok_mem_diet => 'Nutrition';

  @override
  String get havok_mem_communication => 'Communication';

  @override
  String get havok_mem_goal => 'Goal';

  @override
  String get havok_mem_routine => 'Routine';

  @override
  String get havok_mem_training_preference => 'Training';

  @override
  String get havok_mem_preference => 'Preference';

  @override
  String get havok_mem_constraint => 'Restriction';

  @override
  String get havok_mem_other => 'Other';

  @override
  String get havok_new_conversation => 'New conversation';

  @override
  String get havok_new_conversation_error =>
      'Couldn\'t start a new conversation.';

  @override
  String get garmin_internal_section => 'HAVOK analytics';

  @override
  String get garmin_internal_allow => 'Allow analytics in HAVOK';

  @override
  String get garmin_internal_allow_sub =>
      'BLDR computes your Garmin data internally, with no external AI.';

  @override
  String get garmin_internal_on => 'HAVOK analytics on';

  @override
  String get garmin_internal_sheet_title => 'Garmin analytics in HAVOK';

  @override
  String get garmin_internal_sheet_data =>
      'Data: sleep, Body Battery, resting HR, stress, steps and activities from the last 7 days.';

  @override
  String get garmin_internal_sheet_how =>
      'How: the BLDR Analytics Engine computes averages and trends on BLDR servers and HAVOK shows the result in a card.';

  @override
  String get garmin_internal_sheet_no_ai =>
      'Your Garmin data is not sent to any AI provider and is not used to train models.';

  @override
  String get garmin_internal_revoke_title =>
      'Turn off Garmin analytics in HAVOK?';

  @override
  String get garmin_internal_revoke_body =>
      'HAVOK stops showing summaries of your Garmin data. Your Garmin connection stays.';

  @override
  String get havok_garmin_sleep_score => 'Sleep Score';

  @override
  String get havok_garmin_sleep_duration => 'Sleep';

  @override
  String get havok_garmin_body_battery => 'Body Battery';

  @override
  String get havok_garmin_resting_hr => 'Resting HR';

  @override
  String get havok_garmin_stress => 'Average stress';

  @override
  String get havok_garmin_steps => 'Steps/day';

  @override
  String havok_garmin_period(int days) {
    return 'Average of the last $days days';
  }

  @override
  String havok_garmin_activities(int count, int minutes) {
    return '$count activities · $minutes min';
  }

  @override
  String get havok_garmin_corr_sleep_battery =>
      'Sleep and Body Battery moved together in this period (correlation, not cause).';

  @override
  String get havok_garmin_corr_stress_sleep =>
      'Stress and Sleep Score moved in opposite directions in this period (correlation, not cause).';

  @override
  String get havok_garmin_computed_by =>
      'Computed by BLDR Analytics · no external AI';

  @override
  String get sport2_tagline => 'YOUR SPORT. YOUR PACE.';

  @override
  String get sport2_hub_subtitle => 'Everything ready for your next activity.';

  @override
  String get sport2_outdoor_label => 'OUTDOOR ACTIVITY';

  @override
  String get sport2_run_caption => 'Running, walking and cycling';

  @override
  String get sport2_kind_run => 'Run';

  @override
  String get sport2_kind_walk => 'Walk';

  @override
  String get sport2_kind_ride => 'Ride';

  @override
  String get sport2_kind_rounds => 'Round Timer';

  @override
  String get sport2_kind_match => 'Match Tracker';

  @override
  String get sport2_start_run => 'Start run';

  @override
  String get sport2_start_walk => 'Start walk';

  @override
  String get sport2_start_ride => 'Start ride';

  @override
  String get sport2_modality_choose => 'Choose activity type';

  @override
  String get sport2_modality_sheet_title => 'Activity type';

  @override
  String get sport2_more_sports => 'More sports';

  @override
  String get sport2_explore => 'Explore';

  @override
  String get sport2_round_caption => 'Combat and intervals';

  @override
  String get sport2_match_caption => 'Scores and matches';

  @override
  String get sport2_your_activities => 'Your activities';

  @override
  String get sport2_your_activities_caption => 'Track your sports records.';

  @override
  String get sport2_explore_more => 'Explore more';

  @override
  String get sport2_agenda => 'Schedule';

  @override
  String get sport2_agenda_caption => 'Plan activities';

  @override
  String get sport2_routes => 'Routes';

  @override
  String get sport2_routes_caption => 'Your routes';

  @override
  String get sport2_stats => 'Statistics';

  @override
  String get sport2_stats_caption => 'See your progress';

  @override
  String get sport2_back => 'Back';

  @override
  String get sport2_activities_title => 'Your activities';

  @override
  String get sport2_activities_subtitle => 'Your performance history';

  @override
  String get sport2_last_30_days => 'Last 30 days';

  @override
  String get sport2_sessions => 'Sessions';

  @override
  String get sport2_distance => 'Distance';

  @override
  String get sport2_time => 'Time';

  @override
  String get sport2_filter_by => 'Filter by type';

  @override
  String get sport2_filter_all => 'All';

  @override
  String get sport2_filter_timer => 'Timer';

  @override
  String get sport2_filter_match => 'Match';

  @override
  String get sport2_recent => 'Recent';

  @override
  String get sport2_see_all => 'See all';

  @override
  String get sport2_show_less => 'Show less';

  @override
  String get sport2_load_more => 'Load more';

  @override
  String get sport2_today => 'Today';

  @override
  String get sport2_yesterday => 'Yesterday';

  @override
  String get sport2_status_done_f => 'Completed';

  @override
  String get sport2_status_done_m => 'Completed';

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
    return '$value of work';
  }

  @override
  String sport2_intensity(int value) {
    return 'Intensity $value/10';
  }

  @override
  String get sport2_result_win => 'Win';

  @override
  String get sport2_result_loss => 'Loss';

  @override
  String get sport2_result_draw => 'Draw';

  @override
  String get sport2_activities_empty =>
      'No activities yet. Start with BLDR RUN, Round Timer or Match Tracker.';

  @override
  String get sport2_activities_filter_empty => 'No activities of this type.';

  @override
  String get sport2_search_hint => 'Search activities';

  @override
  String get sport2_load_error => 'Could not load your activities.';

  @override
  String get sport2_retry => 'Try again';

  @override
  String get sport2_delete_activity => 'Delete activity';

  @override
  String get sport2_delete_activity_body =>
      'The activity will be removed from your history. This cannot be undone.';

  @override
  String get sport2_deleted => 'Activity deleted.';

  @override
  String get sport2_delete_error => 'Could not delete the activity.';

  @override
  String get sport2_cancel => 'Cancel';

  @override
  String get sport2_delete => 'Delete';

  @override
  String get sport2_evolution_title => 'Progress';

  @override
  String get sport2_evolution_subtitle => 'Your sports performance';

  @override
  String get sport2_period_7d => '7D';

  @override
  String get sport2_period_30d => '30D';

  @override
  String get sport2_period_90d => '90D';

  @override
  String get sport2_period_1y => '1Y';

  @override
  String get sport2_active_time => 'Active time';

  @override
  String get sport2_avg_pace => 'Avg pace';

  @override
  String get sport2_distance_chart => 'Distance covered';

  @override
  String sport2_chart_last_days(int count) {
    return 'Last $count days';
  }

  @override
  String sport2_chart_last_weeks(int count) {
    return 'Last $count weeks';
  }

  @override
  String sport2_chart_last_months(int count) {
    return 'Last $count months';
  }

  @override
  String sport2_week_short(int n) {
    return 'Wk $n';
  }

  @override
  String get sport2_by_sport => 'Activity by sport';

  @override
  String sport2_sessions_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
      zero: '0 sessions',
    );
    return '$_temp0';
  }

  @override
  String sport2_vs_previous(String delta) {
    return '$delta sessions vs. previous period';
  }

  @override
  String get sport2_evolution_empty =>
      'No activities in this period. Your metrics will show here once you log an activity.';

  @override
  String get sport2_no_data => '—';

  @override
  String get sport2_speed_avg => 'Avg speed';

  @override
  String get sport2_share_title_run => 'Share run';

  @override
  String get sport2_share_title_walk => 'Share walk';

  @override
  String get sport2_share_title_ride => 'Share ride';

  @override
  String get sport2_share_title_rounds => 'Share Round Timer';

  @override
  String get sport2_share_title_match => 'Share match';

  @override
  String get sport2_share_overlay => 'Overlay';

  @override
  String get sport2_share_card => 'Card';

  @override
  String get sport2_share_transparent => 'Transparent area';

  @override
  String get sport2_share_caption_overlay_gps =>
      'Transparent PNG · route + metrics';

  @override
  String get sport2_share_caption_card_gps =>
      'Full card · map + route + metrics';

  @override
  String get sport2_share_caption_overlay =>
      'Transparent PNG · session metrics';

  @override
  String get sport2_share_caption_card => 'BLDR card · session metrics';

  @override
  String get sport2_share_save => 'Save image';

  @override
  String get sport2_share_share => 'Share';

  @override
  String get sport2_share_saved => 'Image saved to your gallery.';

  @override
  String get sport2_share_error =>
      'Could not create the image. Please try again.';

  @override
  String get sport2_share_permission =>
      'Allow Photos access in Settings to save the image.';

  @override
  String get sport2_share_rounds_done => 'Rounds completed';

  @override
  String get sport2_share_total => 'Total session';

  @override
  String get sport2_work => 'Work';

  @override
  String get sport2_rest => 'Rest';

  @override
  String get sport2_pace => 'Pace';

  @override
  String get sport2_speed => 'Speed';

  @override
  String get sport2_intensity_label => 'Intensity';

  @override
  String get sport2_route_map => 'Route map';

  @override
  String get sport2_favorite => 'Favorite route';

  @override
  String get sport2_unfavorite => 'Remove favorite';

  @override
  String get sport2_favorite_added => 'Route added to favorites.';

  @override
  String get sport2_favorite_removed => 'Route removed from favorites.';

  @override
  String get sport2_favorite_error => 'Could not update the favorite.';

  @override
  String get sport2_routes_title => 'Routes';

  @override
  String get sport2_routes_subtitle => 'Your BLDR RUN routes';

  @override
  String get sport2_routes_recent => 'Recent';

  @override
  String get sport2_routes_favorites => 'Favorites';

  @override
  String get sport2_routes_empty =>
      'Your GPS routes show up here after your first BLDR RUN activity.';

  @override
  String get sport2_routes_fav_empty =>
      'No favorite routes yet. Open a route and tap Favorite route.';

  @override
  String get sport2_routes_start => 'Run this route';

  @override
  String get sport2_agenda_prev => 'Previous month';

  @override
  String get sport2_agenda_next => 'Next month';

  @override
  String get sport2_agenda_empty =>
      'Nothing on this day. Tap Schedule activity to plan one.';

  @override
  String get sport2_agenda_schedule => 'Schedule activity';

  @override
  String get sport2_agenda_sheet_subtitle => 'Pick a sport and set the time.';

  @override
  String get sport2_agenda_modality => 'Sport';

  @override
  String get sport2_agenda_date => 'Date';

  @override
  String get sport2_agenda_time => 'Time';

  @override
  String get sport2_agenda_goal => 'Goal';

  @override
  String get sport2_agenda_goal_optional => 'Distance goal (optional)';

  @override
  String get sport2_agenda_goal_hint => 'E.g. 5';

  @override
  String sport2_agenda_goal_value(String value) {
    return 'Goal: $value';
  }

  @override
  String get sport2_agenda_notes => 'Note (optional)';

  @override
  String get sport2_agenda_notes_hint => 'E.g. Tennis with Alex';

  @override
  String get sport2_agenda_save => 'Save schedule';

  @override
  String get sport2_agenda_saving => 'Saving…';

  @override
  String get sport2_agenda_saved => 'Activity scheduled.';

  @override
  String get sport2_agenda_save_error => 'Could not save. Please try again.';

  @override
  String get sport2_agenda_err_past => 'Choose a time from now on.';

  @override
  String get sport2_agenda_err_goal => 'Enter the goal in km (0.1 to 500).';

  @override
  String get sport2_agenda_err_notes => 'Note too long (max 280).';

  @override
  String get sport2_agenda_planned_eyebrow => 'Planned activity';

  @override
  String get sport2_agenda_start => 'Start activity';

  @override
  String get sport2_agenda_edit => 'Edit schedule';

  @override
  String get sport2_agenda_cancel => 'Cancel activity';

  @override
  String get sport2_agenda_cancel_title => 'Cancel activity?';

  @override
  String get sport2_agenda_cancel_body =>
      'The schedule will be removed from your agenda.';

  @override
  String get sport2_agenda_cancelled => 'Activity cancelled.';

  @override
  String get sport2_agenda_status_planned => 'Planned';

  @override
  String get sport2_agenda_status_done => 'Completed';

  @override
  String get sport2_agenda_status_overdue => 'Pending';

  @override
  String get sport2_run_gps_off =>
      'Turn on device location to track the activity.';

  @override
  String get sport2_run_perm_title => 'Location needed';

  @override
  String get sport2_run_perm_body =>
      'BLDR RUN uses your location only during the activity to measure route, distance and pace. Allow access in Settings.';

  @override
  String get sport2_run_perm_open => 'Open Settings';

  @override
  String get sport2_run_notif_title => 'BLDR RUN in progress';

  @override
  String get sport2_run_notif_body => 'Recording your route.';

  @override
  String get sport2_run_live => 'In progress';

  @override
  String get sport2_run_paused => 'Activity paused';

  @override
  String get sport2_run_weak_signal => 'Weak GPS signal';

  @override
  String get sport2_run_pause => 'Pause';

  @override
  String get sport2_run_resume => 'Resume';

  @override
  String get sport2_run_finish => 'Finish';

  @override
  String get sport2_run_recenter => 'Recenter map';

  @override
  String get sport2_run_done_run => 'Run complete';

  @override
  String get sport2_run_done_walk => 'Walk complete';

  @override
  String get sport2_run_done_ride => 'Ride complete';

  @override
  String get sport2_run_done_subtitle => 'Your route is ready to share';

  @override
  String get sport2_run_save => 'Save activity';

  @override
  String get sport2_run_saved_label => 'Saved';

  @override
  String get sport2_run_saved => 'Activity saved to your history.';

  @override
  String get sport2_run_discard_title => 'Discard activity?';

  @override
  String get sport2_run_discard_body =>
      'The route hasn\'t been saved yet and will be lost.';

  @override
  String get sport2_run_discard => 'Discard';

  @override
  String get sport2_close => 'Close';

  @override
  String get sport2_tracker_saved => 'Session saved to your history.';

  @override
  String get sport2_rt_ready => 'Ready to start';

  @override
  String get sport2_rt_prep => 'Get ready';

  @override
  String get sport2_rt_round_live => 'Round in progress';

  @override
  String get sport2_rt_rest_live => 'Rest';

  @override
  String get sport2_rt_paused => 'Paused';

  @override
  String get sport2_rt_done => 'Session finished';

  @override
  String sport2_rt_round_of(int current, int total) {
    return 'Round $current of $total';
  }

  @override
  String get sport2_rt_round => 'Round';

  @override
  String get sport2_rt_rounds => 'Rounds';

  @override
  String get sport2_rt_less => 'Decrease';

  @override
  String get sport2_rt_more => 'Increase';

  @override
  String get sport2_rt_history => 'Recent sessions';

  @override
  String sport2_rt_history_row(String rounds, String time) {
    return '$rounds rounds · $time';
  }

  @override
  String get sport2_rt_restart => 'Restart';

  @override
  String get sport2_rt_start => 'Start';

  @override
  String get sport2_rt_summary_title => 'Session complete';

  @override
  String get sport2_rt_save => 'Save session';

  @override
  String get sport2_tracker_leave_title => 'Leave the session?';

  @override
  String get sport2_tracker_leave_body =>
      'The session in progress will be lost.';

  @override
  String get sport2_mt_waiting => 'Waiting to start';

  @override
  String get sport2_mt_live => 'Match in progress';

  @override
  String get sport2_mt_done => 'Match finished';

  @override
  String get sport2_mt_score => 'Match score';

  @override
  String sport2_mt_set_live(int n) {
    return 'Set $n  ·  in progress';
  }

  @override
  String get sport2_mt_you => 'You';

  @override
  String get sport2_mt_opponent => 'Opponent';

  @override
  String get sport2_mt_add_set => 'Add set';

  @override
  String get sport2_mt_intensity => 'Perceived intensity';

  @override
  String get sport2_mt_summary_title => 'Match complete';

  @override
  String sport2_mt_summary_subtitle(
      String modality, String result, int won, int lost) {
    return '$modality  ·  $result  ·  $won–$lost';
  }

  @override
  String get sport2_mt_sets_played => 'Sets played';

  @override
  String get sport2_mt_result => 'Result';

  @override
  String get sport2_mt_duration => 'Duration';

  @override
  String sport2_mt_set_n(int n) {
    return 'Set $n';
  }

  @override
  String get sport2_mt_new => 'New match';

  @override
  String havok2_status_context(String screen) {
    return 'BLDR context active • $screen';
  }

  @override
  String get havok2_new_chat => 'New chat';

  @override
  String get havok2_memory => 'HAVOK memory';

  @override
  String get havok2_hero_title => 'What should we analyze today?';

  @override
  String get havok2_hero_sub =>
      'Your nutrition, macros and workouts cross-checked in real time.';

  @override
  String get havok2_ctx_remaining => 'Remaining';

  @override
  String havok2_ctx_kcal(String value) {
    return '$value kcal';
  }

  @override
  String get havok2_ctx_protein => 'Protein';

  @override
  String havok2_ctx_protein_left(String grams) {
    return '${grams}g to go';
  }

  @override
  String get havok2_ctx_protein_done => 'Goal hit';

  @override
  String get havok2_ctx_iqd => 'DQI today';

  @override
  String havok2_ctx_iqd_value(String score, String label) {
    return '$score · $label';
  }

  @override
  String get havok2_suggestions => 'Suggestions for today';

  @override
  String get havok2_prompt_nutri_1 => 'Build a meal for what\'s left today';

  @override
  String get havok2_prompt_nutri_2 => 'Quick snack with 30g of protein';

  @override
  String get havok2_prompt_nutri_3 => 'How can I improve my DQI today?';

  @override
  String havok2_free_counter(int remaining, int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'messages left',
      one: 'message left',
    );
    return 'Free plan · $remaining/$limit $_temp0 today';
  }

  @override
  String get havok2_club_cta => 'BLDR CLUB →';

  @override
  String get havok2_hint => 'Ask HAVOK...';

  @override
  String get havok2_hint_listening => 'Listening...';

  @override
  String get havok2_camera => 'Send photo';

  @override
  String get havok2_mic => 'Talk to HAVOK';

  @override
  String get havok2_send => 'Send';

  @override
  String get havok2_photo_title => 'Send a photo to HAVOK';

  @override
  String get havok2_photo_camera => 'Take photo';

  @override
  String get havok2_photo_gallery => 'Choose from gallery';

  @override
  String get havok2_photo_default => 'Analyze this photo.';

  @override
  String get havok2_photo_meal_default => 'Estimate the macros of this meal.';

  @override
  String get havok2_image_error => 'Couldn\'t use this image.';

  @override
  String get havok2_mic_unavailable =>
      'Microphone unavailable. Check the permission.';

  @override
  String get havok2_recipe_badge => 'Suggested recipe';

  @override
  String get havok2_recipe_photo_badge => 'Estimated meal';

  @override
  String get havok2_kcal => 'kcal';

  @override
  String get havok2_protein => 'Protein';

  @override
  String get havok2_carbs => 'Carbs';

  @override
  String get havok2_fat => 'Fat';

  @override
  String get havok2_register => 'Log to diary';

  @override
  String havok2_logged(String meal) {
    return 'Logged to $meal';
  }

  @override
  String get havok2_meal_title => 'Which meal should we log it to?';

  @override
  String havok2_meal_sub(String name, String kcal, String protein) {
    return '$name · $kcal kcal · ${protein}g P';
  }

  @override
  String havok2_meal_hours(String start, String end) {
    return '$start–${end}h';
  }

  @override
  String get havok2_meal_suggested => 'Suggested now';

  @override
  String havok2_meal_confirm(String meal) {
    return 'Confirm in $meal';
  }

  @override
  String get havok2_save_error => 'Couldn\'t log it. Try again.';

  @override
  String havok2_limit_title(int used, int limit) {
    return 'Daily limit reached ($used/$limit)';
  }

  @override
  String havok2_limit_body(int limit) {
    return 'You\'ve used today\'s $limit free messages. With BLDR CLUB, HAVOK is unlimited — or come back tomorrow.';
  }

  @override
  String get havok2_unlock => 'Unlock BLDR CLUB';

  @override
  String get havok2_error => 'HAVOK didn\'t respond. Try again.';

  @override
  String onb2_step_of(int step, int total) {
    return 'STEP $step OF $total';
  }

  @override
  String get onb2_skip => 'Skip';

  @override
  String get onb2_back => 'Back';

  @override
  String get onb2_continue => 'CONTINUE';

  @override
  String get onb2_start_now => 'START NOW';

  @override
  String get onb2_generate => 'GENERATE MY PLAN';

  @override
  String get onb2_welcome_pill => 'TAKES LESS THAN 1 MINUTE';

  @override
  String get onb2_welcome_title =>
      'Your training and diet plan ready in 1 minute';

  @override
  String get onb2_welcome_subtitle =>
      'HAVOK AI analyzes your body, routine and goal to build a week tailored to you.';

  @override
  String get onb2_benefit_workouts => 'Personalized workouts';

  @override
  String get onb2_benefit_workouts_sub =>
      'Split, volume and exercises adapted to your level.';

  @override
  String get onb2_benefit_macros => 'Exact macros and calories';

  @override
  String get onb2_benefit_macros_sub =>
      'Daily protein, carbs, fat and water targets.';

  @override
  String get onb2_benefit_havok => 'Continuous progress with HAVOK';

  @override
  String get onb2_benefit_havok_sub =>
      'Smart adjustments based on your real progress.';

  @override
  String get onb2_goal_title => 'What is your goal?';

  @override
  String get onb2_goal_subtitle =>
      'We set your calories and training volume from here.';

  @override
  String get onb2_goal_lose => 'Lose Fat';

  @override
  String get onb2_goal_lose_sub =>
      'Calorie deficit while preserving lean mass.';

  @override
  String get onb2_goal_maintain => 'Maintain Weight';

  @override
  String get onb2_goal_maintain_sub => 'Body recomposition and consistency.';

  @override
  String get onb2_goal_gain => 'Build Muscle';

  @override
  String get onb2_goal_gain_sub => 'Controlled surplus for hypertrophy.';

  @override
  String get onb2_pace_label => 'DESIRED PACE';

  @override
  String get onb2_pace_adjustable => 'Adjustable later';

  @override
  String get onb2_pace_light => 'Light';

  @override
  String get onb2_pace_moderate => 'Moderate';

  @override
  String get onb2_pace_aggressive => 'Aggressive';

  @override
  String get onb2_pace_light_sub => 'More flexible';

  @override
  String get onb2_pace_moderate_sub => 'Recommended';

  @override
  String get onb2_pace_aggressive_sub => 'More intense';

  @override
  String onb2_rate_per_week(String value) {
    return '$value/wk';
  }

  @override
  String get onb2_profile_title => 'Your profile';

  @override
  String get onb2_profile_subtitle =>
      'We use this data to accurately calculate your daily energy expenditure.';

  @override
  String get onb2_units_metric => 'kg · cm';

  @override
  String get onb2_units_imperial => 'lb · ft';

  @override
  String get onb2_gender_male => 'Male';

  @override
  String get onb2_gender_female => 'Female';

  @override
  String get onb2_age => 'AGE';

  @override
  String get onb2_age_unit => 'years';

  @override
  String get onb2_height => 'HEIGHT';

  @override
  String get onb2_weight => 'CURRENT WEIGHT';

  @override
  String get onb2_decrease => 'Decrease';

  @override
  String get onb2_increase => 'Increase';

  @override
  String get onb2_target_title => 'What is your target weight?';

  @override
  String get onb2_target_subtitle =>
      'We use your goal to track your progress on the Home card.';

  @override
  String onb2_target_current(String current, String delta) {
    return 'Current $current  →  $delta';
  }

  @override
  String onb2_target_weeks(int weeks) {
    return 'Goal estimated in ~$weeks weeks';
  }

  @override
  String onb2_target_forecast(String pace, String rate, String date) {
    return '$pace pace (~$rate) · Forecast: $date';
  }

  @override
  String get onb2_routine_title => 'Experience and routine';

  @override
  String get onb2_routine_subtitle =>
      'Calibrates workout intensity and energy spent outside the gym.';

  @override
  String get onb2_level_label => 'TRAINING LEVEL';

  @override
  String get onb2_level_beginner => 'Beginner';

  @override
  String get onb2_level_beginner_sub => '0 – 6 months';

  @override
  String get onb2_level_intermediate => 'Intermediate';

  @override
  String get onb2_level_intermediate_sub => '6m – 2 years';

  @override
  String get onb2_level_advanced => 'Advanced';

  @override
  String get onb2_level_advanced_sub => '2+ years';

  @override
  String get onb2_activity_label => 'DAILY ACTIVITY (OUTSIDE TRAINING)';

  @override
  String get onb2_activity_sedentary => 'Sedentary';

  @override
  String get onb2_activity_sedentary_sub =>
      'Desk job, little walking during the day.';

  @override
  String get onb2_activity_light => 'Lightly Active';

  @override
  String get onb2_activity_light_sub => 'Short walks and a moderate routine.';

  @override
  String get onb2_activity_active => 'Active';

  @override
  String get onb2_activity_active_sub => 'On the move for much of the day.';

  @override
  String get onb2_activity_very => 'Very Active';

  @override
  String get onb2_activity_very_sub => 'Intense physical work or daily sports.';

  @override
  String get onb2_week_title => 'What will your week look like?';

  @override
  String get onb2_week_subtitle =>
      'HAVOK spreads your workouts to fit your real schedule.';

  @override
  String get onb2_days_label => 'TRAINING DAYS PER WEEK';

  @override
  String get onb2_days_unit => 'days';

  @override
  String get onb2_days_hint_2 =>
      '2 days · ideal to start or for a busy routine';

  @override
  String get onb2_days_hint_3 => '3 days · solid base with good recovery';

  @override
  String get onb2_days_hint_4 =>
      '4 days · ideal balance between stimulus and recovery';

  @override
  String get onb2_days_hint_5 => '5 days · more volume to progress faster';

  @override
  String get onb2_days_hint_6 =>
      '6 days · high frequency for experienced lifters';

  @override
  String get onb2_duration_label => 'AVERAGE SESSION LENGTH';

  @override
  String get onb2_duration_30 => '30 – 45 min';

  @override
  String get onb2_duration_45 => '45 – 60 min';

  @override
  String get onb2_duration_60 => '60 – 90 min';

  @override
  String get onb2_duration_90 => '90+ min';

  @override
  String get onb2_duration_30_sub => 'Quick and direct';

  @override
  String get onb2_duration_45_sub => 'Most popular';

  @override
  String get onb2_duration_60_sub => 'Full volume';

  @override
  String get onb2_duration_90_sub => 'Long session';

  @override
  String get onb2_place_title => 'Where do you train?';

  @override
  String get onb2_place_subtitle =>
      'We only pick exercises with what you actually have available.';

  @override
  String get onb2_place_gym => 'Full Gym';

  @override
  String get onb2_place_gym_sub =>
      'Machines, cables, barbells and free weights.';

  @override
  String get onb2_place_home => 'Home with Equipment';

  @override
  String get onb2_place_home_sub =>
      'Workouts adapted to what you have at home.';

  @override
  String get onb2_place_bodyweight => 'Bodyweight Only';

  @override
  String get onb2_place_bodyweight_sub => 'No equipment, anywhere.';

  @override
  String get onb2_equipment_label => 'AVAILABLE EQUIPMENT';

  @override
  String get onb2_eq_dumbbells => 'Dumbbells';

  @override
  String get onb2_eq_kettlebell => 'Kettlebell';

  @override
  String get onb2_eq_bands => 'Resistance bands';

  @override
  String get onb2_eq_pullup => 'Pull-up bar';

  @override
  String get onb2_eq_bench => 'Bench';

  @override
  String get onb2_other => 'Other';

  @override
  String get onb2_sports_title => 'Sports and muscle focus';

  @override
  String get onb2_sports_subtitle =>
      'Optional — helps HAVOK balance volume and priorities.';

  @override
  String get onb2_sports_label => 'REGULAR ACTIVITIES';

  @override
  String get onb2_sport_weights => 'Weight training';

  @override
  String get onb2_sport_crossfit => 'Crossfit';

  @override
  String get onb2_sport_running => 'Running';

  @override
  String get onb2_sport_cycling => 'Cycling';

  @override
  String get onb2_sport_soccer => 'Soccer';

  @override
  String get onb2_sport_swimming => 'Swimming';

  @override
  String get onb2_muscle_label => 'MUSCLE FOCUS';

  @override
  String get onb2_muscle_all => 'All muscles (balanced)';

  @override
  String get onb2_muscle_or => 'Or pick specific groups to emphasize:';

  @override
  String get onb2_muscle_chest => 'Chest';

  @override
  String get onb2_muscle_back => 'Back';

  @override
  String get onb2_muscle_shoulders => 'Shoulders';

  @override
  String get onb2_muscle_biceps => 'Biceps';

  @override
  String get onb2_muscle_triceps => 'Triceps';

  @override
  String get onb2_muscle_abs => 'Abs';

  @override
  String get onb2_muscle_quads => 'Quads';

  @override
  String get onb2_muscle_hamstrings => 'Hamstrings';

  @override
  String get onb2_muscle_glutes => 'Glutes';

  @override
  String get onb2_muscle_lower_back => 'Lower back';

  @override
  String get onb2_muscle_calves => 'Calves';

  @override
  String get onb2_muscle_forearm => 'Forearms';

  @override
  String get onb2_injury_title => 'Any injury or restriction?';

  @override
  String get onb2_injury_subtitle =>
      'HAVOK adapts the exercises automatically so you can train safely.';

  @override
  String get onb2_injury_none => 'No current injury';

  @override
  String get onb2_injury_none_sub => 'I can perform movements normally.';

  @override
  String get onb2_injury_regions => 'OR SELECT SENSITIVE AREAS';

  @override
  String get onb2_injury_shoulder => 'Shoulder / Rotator cuff';

  @override
  String get onb2_injury_knee => 'Knee';

  @override
  String get onb2_injury_lower_back => 'Lower back / Spine';

  @override
  String get onb2_injury_hip => 'Hip';

  @override
  String get onb2_injury_elbow => 'Elbow / Wrist';

  @override
  String get onb2_injury_ankle => 'Ankle / Foot';

  @override
  String get onb2_injury_other_hint =>
      'Other: describe your restriction (optional)...';

  @override
  String get onb2_split_label => 'Training split:';

  @override
  String get onb2_split_havok => 'HAVOK decides (default)';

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
      'We couldn\'t save your answers. Please try again.';

  @override
  String get onb2_gen_title => 'HAVOK is building your plan';

  @override
  String onb2_gen_subtitle_target(String target, int days) {
    return 'Combining your profile, $target goal and $days workouts per week.';
  }

  @override
  String onb2_gen_subtitle(int days) {
    return 'Combining your profile, goal and $days workouts per week.';
  }

  @override
  String get onb2_gen_step1 => 'Calculating TDEE, calories and daily macros';

  @override
  String onb2_gen_step2(int days) {
    return 'Choosing the ideal split for $days days/week';
  }

  @override
  String get onb2_gen_step3 => 'Selecting safe and effective exercises';

  @override
  String get onb2_gen_step4 => 'Organizing your training week';

  @override
  String get onb2_gen_error_title => 'We couldn\'t generate your plan';

  @override
  String get onb2_gen_error_subtitle =>
      'Check your connection and try again. Your answers are already saved.';

  @override
  String get onb2_retry => 'TRY AGAIN';

  @override
  String get onb2_continue_without_plan => 'Continue without a plan';

  @override
  String get onb2_ready_badge => 'PERSONALIZED PLAN READY';

  @override
  String get onb2_ready_title => 'All set to start';

  @override
  String get onb2_ready_subtitle =>
      'Your training week and daily targets were calibrated by HAVOK.';

  @override
  String onb2_ready_weeks(int weeks) {
    return '~$weeks weeks';
  }

  @override
  String get onb2_ready_daily => 'DAILY TARGETS';

  @override
  String get onb2_ready_kcal => 'kcal / day';

  @override
  String get onb2_ready_protein => 'protein';

  @override
  String get onb2_ready_water => 'water';

  @override
  String onb2_ready_macros(String carbs, String fat, String tdee) {
    return 'Carbs: $carbs g  ·  Fat: $fat g  ·  TDEE: $tdee kcal';
  }

  @override
  String onb2_ready_today(String name) {
    return 'STARTS TODAY · $name';
  }

  @override
  String onb2_ready_next(String day) {
    return 'NEXT WORKOUT · $day';
  }

  @override
  String onb2_ready_today_meta(int exercises, int sets, int minutes) {
    return '$exercises exercises · $sets sets · ~$minutes min';
  }

  @override
  String get onb2_ready_week => 'YOUR WEEK (TAP TO SEE EXERCISES)';

  @override
  String get onb2_ready_off => 'Off';

  @override
  String onb2_ready_regenerate(int left) {
    return 'Regenerate plan ($left left)';
  }

  @override
  String get onb2_ready_fallback =>
      'We set up a starter workout from the BLDR library. HAVOK will tune your plan later.';

  @override
  String get onb2_continue_free => 'Continue on the free plan';

  @override
  String get onb2_wd_mon => 'Mon';

  @override
  String get onb2_wd_tue => 'Tue';

  @override
  String get onb2_wd_wed => 'Wed';

  @override
  String get onb2_wd_thu => 'Thu';

  @override
  String get onb2_wd_fri => 'Fri';

  @override
  String get onb2_wd_sat => 'Sat';

  @override
  String get onb2_wd_sun => 'Sun';

  @override
  String get havok3_sugg_nutrition_1 =>
      'How much protein do I still need today?';

  @override
  String get havok3_sugg_nutrition_2 => 'Suggest a meal within my goal';

  @override
  String get havok3_sugg_progress_1 => 'How is my progress going?';

  @override
  String get havok3_sugg_progress_2 => 'Is my weight trend on track?';

  @override
  String get havok3_sugg_plan_1 => 'Reorganize my week';

  @override
  String get havok3_sugg_plan_2 => 'Why is this workout today?';

  @override
  String get havok3_sugg_workouts_1 => 'Adjust my workout volume';

  @override
  String get havok3_sugg_workouts_2 => 'Which muscle group am I neglecting?';

  @override
  String get havok3_sugg_club_workouts_1 => 'How is my Club adherence?';

  @override
  String get havok3_sugg_club_workouts_2 =>
      'Suggest a tweak to today\'s workout';

  @override
  String get havok3_sugg_club_sports_1 => 'Build a workout for my sport';

  @override
  String get havok3_sugg_club_sports_2 => 'How do I adjust my active protocol?';

  @override
  String get havok3_sugg_club_community_1 =>
      'How am I doing in this week\'s ranking?';

  @override
  String get havok3_sugg_club_community_2 => 'Shall we hit a group goal?';

  @override
  String get havok3_sugg_dashboard_1 => 'How is my week going?';

  @override
  String get havok3_sugg_dashboard_2 =>
      'What should I adjust in my plan today?';

  @override
  String get havok3_sugg_dashboard_3 => 'Build a meal to hit my protein';

  @override
  String get havok3_status_thinking => 'Analyzing your BLDR context...';

  @override
  String get havok3_status_typing => 'Answering with your BLDR context';

  @override
  String get havok3_thinking => 'Thinking';

  @override
  String get havok3_typing => 'Typing';

  @override
  String get havok3_hint_thinking => 'HAVOK is analyzing...';

  @override
  String get havok3_hint_typing => 'Generating response...';

  @override
  String get havok3_stop => 'Stop';

  @override
  String get havok3_cross_title => 'CROSS-CHECKING YOUR BLDR CONTEXT';

  @override
  String get havok3_cross_reading => 'Reading your BLDR context...';

  @override
  String get havok3_cross_preparing => 'Preparing your answer...';

  @override
  String get havok3_sig_workouts => 'Workouts this week';

  @override
  String havok3_sig_workouts_value(int done, int planned) {
    return '$done of $planned';
  }

  @override
  String havok3_sig_workouts_count(int done) {
    return '$done completed';
  }

  @override
  String get havok3_sig_nutrition => 'Today\'s nutrition';

  @override
  String havok3_sig_nutrition_value(String protein, String goal) {
    return '$protein of $goal g protein';
  }

  @override
  String havok3_sig_sleep(String source) {
    return 'Recent sleep ($source)';
  }

  @override
  String get havok3_sig_streak => 'Workout streak';

  @override
  String havok3_sig_streak_value(int days) {
    return '$days days';
  }

  @override
  String get havok3_short_workouts => 'workouts';

  @override
  String get havok3_short_nutrition => 'nutrition';

  @override
  String get havok3_short_sleep => 'sleep';

  @override
  String get havok3_short_streak => 'streak';

  @override
  String get havok3_context_done => 'Context analyzed';

  @override
  String havok3_context_done_with(String list) {
    return 'Context analyzed · $list';
  }

  @override
  String get havok3_preparing_cards => 'PREPARING SUMMARY AND SUGGESTION';

  @override
  String get havok3_mem_title => 'HAVOK Memory';

  @override
  String get havok3_mem_subtitle =>
      'Context HAVOK uses to personalize its answers.';

  @override
  String get havok3_mem_section => 'WHAT HAVOK REMEMBERS';

  @override
  String havok3_mem_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active items',
      one: '1 active item',
      zero: '0 active items',
    );
    return '$_temp0';
  }

  @override
  String get havok3_mem_empty =>
      'HAVOK hasn\'t saved anything yet. As you chat, it learns your preferences — like training time, equipment and diet — when you share them.';

  @override
  String get havok3_mem_info =>
      'You control this memory. Tap any item to edit or clear it — it\'s only context and doesn\'t replace your workout or health records.';

  @override
  String get havok3_mem_manage => 'Manage memory';

  @override
  String get havok3_mem_manage_done => 'Done';

  @override
  String get havok3_mem_clear_all => 'Clear all memory';

  @override
  String get havok3_mem_footer =>
      'HAVOK may misinterpret context. You can review or correct it at any time.';

  @override
  String get havok3_mem_close => 'Close';

  @override
  String get havok3_mem_edit => 'Edit';

  @override
  String get havok3_mem_forget => 'Forget';

  @override
  String get havok3_mem_edit_title => 'Edit memory';

  @override
  String get havok3_mem_save => 'Save';

  @override
  String havok3_mem_delete_item(String label) {
    return 'Delete $label';
  }

  @override
  String get havok3_mem_clear_title => 'Clear all memory?';

  @override
  String get havok3_mem_clear_body =>
      'HAVOK will stop using all your saved preferences and context. This can\'t be undone.';

  @override
  String get havok3_mem_clear_confirm => 'Clear';

  @override
  String get havok3_cancel => 'Cancel';

  @override
  String get havok4_now => 'Now';

  @override
  String havok4_min_ago(int minutes) {
    return '$minutes min ago';
  }

  @override
  String get havok4_continue => 'CONTINUE CONVERSATION';

  @override
  String get havok4_zero_workouts => 'No workouts yet';

  @override
  String get havok4_zero_generic => 'Nothing logged yet';

  @override
  String get havok4_zero_sub => 'Start when ready';
}
