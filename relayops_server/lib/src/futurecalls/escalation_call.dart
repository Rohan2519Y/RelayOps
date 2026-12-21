import 'package:serverpod/serverpod.dart';

import '../services/escalation_service.dart';

/// Runs when a task's time to accept is up.
class EscalationCall extends FutureCall {
  Future<void> check(Session session, int taskId) =>
      EscalationService.timeOut(session, taskId);
}
