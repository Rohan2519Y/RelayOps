import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'server_cache.dart';

/// Collects the events of one transaction. They are sent only after it commits.
typedef Events = List<WorkspaceEvent>;

/// Publishes changes to the people watching a workspace.
///
/// Delivered to every server instance when Redis is enabled, otherwise within
/// this one. A missed event corrupts nothing, because clients re-read the
/// database when they reconnect.
class EventBus {
  static String channel(int workspaceId) => 'ws:$workspaceId';

  static Future<void> publish(Session session, WorkspaceEvent event) async {
    try {
      await session.messages.postMessage(channel(event.workspaceId), event);
    } catch (error, stackTrace) {
      session.log(
        'Event ${event.eventType} was not sent',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Runs [work] in a transaction, then publishes the events it added.
  static Future<T> transaction<T>(
    Session session,
    Future<T> Function(Transaction transaction, Events events) work,
  ) async {
    final events = <WorkspaceEvent>[];
    final T result;
    try {
      result = await session.db.transaction((transaction) {
        events.clear();
        return work(transaction, events);
      });
    } finally {
      await ServerCache.afterCommit(session);
    }
    for (final event in events) {
      await publish(session, event);
    }
    return result;
  }

  /// Give [incident] as saved in this transaction, with a new `updatedAt`: the
  /// event carries it to the screens. If it was read without a lock, set
  /// [current] to false and only its id is sent.
  static WorkspaceEvent about(
    String eventType,
    Incident incident, {
    int? taskId,
    int? memberId,
    bool current = true,
  }) => WorkspaceEvent(
    eventType: eventType,
    workspaceId: incident.workspaceId,
    incidentId: incident.id,
    taskId: taskId,
    status: incident.status,
    incident: current ? incident : null,
    reporterMemberId: incident.reporterMemberId,
    memberId: memberId ?? incident.assignedMemberId,
  );
}
