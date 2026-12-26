import 'package:relayops_client/relayops_client.dart';

const _open = {
  IncidentStatus.reported,
  IncidentStatus.triaged,
  IncidentStatus.assigned,
  IncidentStatus.accepted,
  IncidentStatus.inProgress,
};

/// Whether a target time is running for [incident]. A merged report has none
/// of its own: the first report counts.
bool isTimed(Incident incident) =>
    incident.dueAt != null &&
    incident.duplicateOfId == null &&
    _open.contains(incident.status);

/// The same rule as `listIncidents(overdue: true)` on the server.
bool isOverdue(Incident incident) =>
    isTimed(incident) && incident.dueAt!.isBefore(DateTime.now());
