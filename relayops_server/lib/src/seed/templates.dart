import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Seed data for a new workspace. Templates differ only in data.
class WorkspaceTemplate {
  const WorkspaceTemplate({
    required this.categories,
    required this.skills,
    required this.zones,
  });

  /// Category key to default priority and default skills.
  final Map<String, (Priority, List<String>)> categories;
  final List<String> skills;
  final List<String> zones;
}

const workspaceTemplates = <String, WorkspaceTemplate>{
  'facility': WorkspaceTemplate(
    categories: {
      'maintenance': (Priority.medium, ['general']),
      'electrical': (Priority.high, ['electrical']),
      'plumbing': (Priority.high, ['plumbing']),
      'hvac': (Priority.medium, ['hvac']),
      'cleaning': (Priority.low, ['cleaning']),
      'security': (Priority.high, ['security']),
      'medical': (Priority.critical, ['first_aid']),
      'general': (Priority.low, []),
    },
    skills: [
      'plumbing',
      'electrical',
      'hvac',
      'cleaning',
      'security',
      'first_aid',
      'general',
    ],
    zones: ['Block A', 'Block B', 'Lobby', 'Parking', 'Rooftop', 'Cafeteria'],
  ),
  'event': WorkspaceTemplate(
    categories: {
      'medical': (Priority.critical, ['first_aid']),
      'security': (Priority.high, ['security']),
      'crowd_control': (Priority.high, ['crowd_management']),
      'resource_shortage': (Priority.medium, ['logistics']),
      'logistics': (Priority.medium, ['logistics']),
      'tech_support': (Priority.medium, ['av_tech']),
      'general': (Priority.low, []),
    },
    skills: [
      'first_aid',
      'security',
      'crowd_management',
      'logistics',
      'av_tech',
      'general',
    ],
    zones: [
      'Main Gate',
      'Stage',
      'Food Court',
      'Parking',
      'Registration',
      'Backstage',
    ],
  ),
};

const _labelOverrides = {'hvac': 'HVAC', 'av_tech': 'AV tech'};

/// Turns a key such as `crowd_control` into `Crowd control`.
String labelForKey(String key) {
  final override = _labelOverrides[key];
  if (override != null) return override;
  final words = key.replaceAll('_', ' ');
  return words[0].toUpperCase() + words.substring(1);
}

Future<void> seedWorkspace(
  Session session, {
  required int workspaceId,
  required WorkspaceTemplate template,
  required Transaction transaction,
}) async {
  await Category.db.insert(session, [
    for (final MapEntry(key: key, value: (priority, skills))
        in template.categories.entries)
      Category(
        workspaceId: workspaceId,
        key: key,
        label: labelForKey(key),
        defaultPriority: priority,
        defaultSkills: skills,
      ),
  ], transaction: transaction);
  await SkillDef.db.insert(session, [
    for (final key in template.skills)
      SkillDef(workspaceId: workspaceId, key: key, label: labelForKey(key)),
  ], transaction: transaction);
  await Zone.db.insert(session, [
    for (final name in template.zones)
      Zone(workspaceId: workspaceId, name: name),
  ], transaction: transaction);
}
