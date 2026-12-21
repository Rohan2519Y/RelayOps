import 'dart:async';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../generated/future_calls.dart';
import 'escalation_service.dart';
import 'incident_sweeper.dart';

/// Timed work. Serverpod future calls where the host runs them, and timers in
/// this process where it does not (Serverpod Cloud's Starter plan).
///
/// Timers are lost when the server restarts. The sweeper times out whatever was
/// due in the meantime.
class Scheduler {
  static const _sweeper = 'incident-sweeper';
  static const _sweepEvery = Duration(minutes: 1);

  static bool _hasFutureCalls(Serverpod pod) => pod.config.futureCall.enabled;

  /// Call once, after the server has started.
  static Future<void> start(Serverpod pod) async {
    if (!_hasFutureCalls(pod)) {
      Timer.periodic(
        _sweepEvery,
        (_) => _run(pod, IncidentSweeper.sweep),
      );
      return;
    }
    // Cancelling first keeps a restart from adding a second schedule.
    await pod.futureCalls.cancel(_sweeper);
    await pod.futureCalls
        .callRecurring(identifier: _sweeper)
        .every(_sweepEvery)
        .incidentSweeperCall
        .sweep();
  }

  /// Takes the task back if it is still not accepted at [deadline].
  static Future<void> timeOutAt(
    Session session,
    int taskId,
    DateTime deadline,
  ) async {
    final pod = session.serverpod;
    if (_hasFutureCalls(pod)) {
      await pod.futureCalls.callAtTime(deadline).escalationCall.check(taskId);
      return;
    }
    // A moment late, so the deadline has surely passed when it runs.
    Timer(
      deadline.difference(DateTime.now()) + const Duration(milliseconds: 500),
      () => _run(pod, (s) => EscalationService.timeOut(s, taskId)),
    );
  }

  /// Runs [work] in a session of its own, as a future call would.
  static Future<void> _run(
    Serverpod pod,
    Future<void> Function(Session session) work,
  ) async {
    try {
      final session = await pod.createSession();
      try {
        await work(session);
      } catch (error, stackTrace) {
        session.log(
          'Timed work failed',
          level: LogLevel.error,
          exception: error,
          stackTrace: stackTrace,
        );
      } finally {
        await session.close();
      }
    } catch (error) {
      // No session to log with. The next sweep tries again.
      stderr.writeln('Timed work failed: $error');
    }
  }
}
