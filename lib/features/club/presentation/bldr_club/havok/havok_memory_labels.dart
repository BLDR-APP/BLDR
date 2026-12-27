import 'package:bldr_fitness/features/club/domain/entities/havok_thread.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// F3 — apresentação das memórias do HAVOK. A chave interna (`memory_key`)
/// continua sendo usada para persistência, atualização e dedupe; a tela só
/// mostra rótulos localizados. Chave conhecida → rótulo canônico; chave nova
/// → rótulo da categoria (nunca o identificador técnico).
enum HavokMemoryTopic {
  trainingTime,
  music,
  equipment,
  location,
  diet,
  communication,
  goal,
  routine,
  trainingPreference,
  preference,
  constraint,
  other,
}

const _byToken = <String, HavokMemoryTopic>{
  'horario': HavokMemoryTopic.trainingTime,
  'time': HavokMemoryTopic.trainingTime,
  'schedule': HavokMemoryTopic.trainingTime,
  'manha': HavokMemoryTopic.trainingTime,
  'noite': HavokMemoryTopic.trainingTime,
  'music': HavokMemoryTopic.music,
  'musica': HavokMemoryTopic.music,
  'playlist': HavokMemoryTopic.music,
  'equipment': HavokMemoryTopic.equipment,
  'equipamento': HavokMemoryTopic.equipment,
  'equipamentos': HavokMemoryTopic.equipment,
  'halteres': HavokMemoryTopic.equipment,
  'location': HavokMemoryTopic.location,
  'local': HavokMemoryTopic.location,
  'gym': HavokMemoryTopic.location,
  'academia': HavokMemoryTopic.location,
  'diet': HavokMemoryTopic.diet,
  'dietary': HavokMemoryTopic.diet,
  'dieta': HavokMemoryTopic.diet,
  'alimentacao': HavokMemoryTopic.diet,
  'alimentar': HavokMemoryTopic.diet,
  'food': HavokMemoryTopic.diet,
  'vegan': HavokMemoryTopic.diet,
  'vegetariano': HavokMemoryTopic.diet,
  'communication': HavokMemoryTopic.communication,
  'comunicacao': HavokMemoryTopic.communication,
  'tone': HavokMemoryTopic.communication,
  'tom': HavokMemoryTopic.communication,
};

const _byCategory = <String, HavokMemoryTopic>{
  'goal': HavokMemoryTopic.goal,
  'routine': HavokMemoryTopic.routine,
  'training_preference': HavokMemoryTopic.trainingPreference,
  'nutrition_preference': HavokMemoryTopic.diet,
  'equipment': HavokMemoryTopic.equipment,
  'preference': HavokMemoryTopic.preference,
  'constraint': HavokMemoryTopic.constraint,
};

String _fold(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[áàâã]'), 'a')
    .replaceAll(RegExp('[éê]'), 'e')
    .replaceAll('í', 'i')
    .replaceAll(RegExp('[óôõ]'), 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ç', 'c');

HavokMemoryTopic havokMemoryTopic(String key, String category) {
  for (final token in _fold(key).split(RegExp('[^a-z0-9]+'))) {
    final t = _byToken[token];
    if (t != null) return t;
  }
  return _byCategory[category] ?? HavokMemoryTopic.other;
}

String havokMemoryTopicLabel(HavokMemoryTopic t, AppLocalizations l) =>
    switch (t) {
      HavokMemoryTopic.trainingTime => l.havok_mem_training_time,
      HavokMemoryTopic.music => l.havok_mem_music,
      HavokMemoryTopic.equipment => l.havok_mem_equipment,
      HavokMemoryTopic.location => l.havok_mem_location,
      HavokMemoryTopic.diet => l.havok_mem_diet,
      HavokMemoryTopic.communication => l.havok_mem_communication,
      HavokMemoryTopic.goal => l.havok_mem_goal,
      HavokMemoryTopic.routine => l.havok_mem_routine,
      HavokMemoryTopic.trainingPreference => l.havok_mem_training_preference,
      HavokMemoryTopic.preference => l.havok_mem_preference,
      HavokMemoryTopic.constraint => l.havok_mem_constraint,
      HavokMemoryTopic.other => l.havok_mem_other,
    };

String havokMemoryLabel(HavokMemory m, AppLocalizations l) =>
    havokMemoryTopicLabel(havokMemoryTopic(m.key, m.category), l);

/// Cabeçalho de seção por categoria (localizado).
String havokMemoryCategoryLabel(String category, AppLocalizations l) =>
    havokMemoryTopicLabel(_byCategory[category] ?? HavokMemoryTopic.other, l);
