import 'package:serverpod/serverpod.dart';

import '../services/incident_sweeper.dart';

/// Runs the sweeper on a schedule set in server.dart.
class IncidentSweeperCall extends FutureCall {
  Future<void> sweep(Session session) => IncidentSweeper.sweep(session);
}
