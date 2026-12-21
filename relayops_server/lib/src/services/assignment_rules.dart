import 'dart:math';

import '../generated/protocol.dart';

/// How well one responder fits one incident (PROMPT.md section 14).
typedef Fit = ({WorkspaceMember member, double score, double skillMatch});

const relaxedSkillFactor = 0.6;
const _busyCap = 5;

double skillMatchRatio(List<String> required, List<String> skills) {
  if (required.isEmpty) return 1;
  return required.where(skills.contains).length / required.length;
}

double assignmentScore({
  required double match,
  required bool sameZone,
  required int activeTasks,
}) =>
    50 * match * (match < 1 ? relaxedSkillFactor : 1) +
    (sameZone ? 20 : 0) +
    30 * (1 - min(activeTasks, _busyCap) / _busyCap);

/// Best first. Ties go to the fewest open tasks, then the longest idle.
/// [idleSince] says when each member last got work.
List<Fit> rankResponders(
  Incident incident,
  List<WorkspaceMember> responders, {
  Map<int, DateTime> idleSince = const {},
}) {
  final fits = <Fit>[];
  for (final member in responders) {
    final match = skillMatchRatio(incident.requiredSkills, member.skills);
    fits.add((
      member: member,
      skillMatch: match,
      score: assignmentScore(
        match: match,
        sameZone: member.zone == incident.zoneName,
        activeTasks: member.activeTaskCount,
      ),
    ));
  }
  DateTime since(WorkspaceMember m) => idleSince[m.id] ?? m.joinedAt;
  fits.sort((a, b) {
    var order = b.score.compareTo(a.score);
    if (order == 0) {
      order = a.member.activeTaskCount.compareTo(b.member.activeTaskCount);
    }
    if (order == 0) order = since(a.member).compareTo(since(b.member));
    return order == 0 ? a.member.id!.compareTo(b.member.id!) : order;
  });
  return fits;
}

/// Who may be assigned automatically: those with every skill, or if nobody has
/// them all, those with at least one.
List<Fit> eligible(List<Fit> ranked) {
  final exact = ranked.where((fit) => fit.skillMatch == 1).toList();
  if (exact.isNotEmpty) return exact;
  return ranked.where((fit) => fit.skillMatch > 0).toList();
}

String assignmentReason(Fit fit, Incident incident) {
  final count = fit.member.activeTaskCount;
  return [
    'skill match ${(fit.skillMatch * 100).round()}%',
    if (fit.skillMatch < 1) 'partial skill match',
    if (fit.member.zone == incident.zoneName) 'same zone',
    '$count active ${count == 1 ? 'task' : 'tasks'}',
  ].join(', ');
}
