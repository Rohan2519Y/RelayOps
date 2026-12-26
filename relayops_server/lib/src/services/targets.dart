import '../generated/protocol.dart';

/// Reports nobody has finished yet.
const openIncidentStatuses = {
  IncidentStatus.reported,
  IncidentStatus.triaged,
  IncidentStatus.assigned,
  IncidentStatus.accepted,
  IncidentStatus.inProgress,
};

/// How soon a report should be resolved, by its priority.
class Targets {
  static const within = {
    Priority.critical: Duration(hours: 1),
    Priority.high: Duration(hours: 4),
    Priority.medium: Duration(hours: 24),
    Priority.low: Duration(hours: 72),
  };

  static DateTime dueAt(DateTime from, Priority priority) =>
      from.add(within[priority]!);

  /// [incident] with a new [priority]. A reopened report counts from when it
  /// was reopened, so the target moves by the difference between the two
  /// priorities. If that gives it time again, it is no longer overdue.
  static Incident apply(Incident incident, Priority priority) {
    if (priority == incident.priority && incident.dueAt != null) {
      return incident;
    }
    final due = incident.dueAt;
    final target = due == null
        ? dueAt(incident.createdAt, priority)
        : due.subtract(within[incident.priority]!).add(within[priority]!);
    return incident.copyWith(
      priority: priority,
      dueAt: target,
      overdueAt: target.isAfter(DateTime.now()) ? null : incident.overdueAt,
    );
  }
}
