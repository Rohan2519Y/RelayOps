/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:relayops_server/src/generated/protocol.dart' as _iw1xzc72;
import 'package:serverpod/serverpod.dart' as _is;
import 'dashboard_summary.dart' as _ijes90i9;
import 'incident.dart' as _iy4wsyyx;
import 'member_info.dart' as _i2slp771;
import 'task_item.dart' as _ipfn5bj7;
import 'workspace_metadata.dart' as _ijidmruf;
import 'workspace_summary.dart' as _igsz6by5;

/// A workspace and the first screen of the caller's role, in one response.
/// Fields for other roles stay null.
abstract class WorkspaceHome
    implements _is.SerializableModel, _is.ProtocolSerialization {
  WorkspaceHome._({
    required this.summary,
    required this.loadedAt,
    required this.unread,
    this.incidents,
    this.dashboard,
    this.metadata,
    this.tasks,
    this.profile,
    this.zones,
  });

  factory WorkspaceHome({
    required _igsz6by5.WorkspaceSummary summary,
    required DateTime loadedAt,
    required int unread,
    List<_iy4wsyyx.Incident>? incidents,
    _ijes90i9.DashboardSummary? dashboard,
    _ijidmruf.WorkspaceMetadata? metadata,
    List<_ipfn5bj7.TaskItem>? tasks,
    _i2slp771.MemberInfo? profile,
    List<String>? zones,
  }) = _WorkspaceHomeImpl;

  factory WorkspaceHome.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceHome(
      summary: _iw1xzc72.Protocol().deserialize<_igsz6by5.WorkspaceSummary>(
        jsonSerialization['summary'],
      ),
      loadedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['loadedAt'],
      ),
      unread: jsonSerialization['unread'] as int,
      incidents: jsonSerialization['incidents'] == null
          ? null
          : _iw1xzc72.Protocol().deserialize<List<_iy4wsyyx.Incident>>(
              jsonSerialization['incidents'],
            ),
      dashboard: jsonSerialization['dashboard'] == null
          ? null
          : _iw1xzc72.Protocol().deserialize<_ijes90i9.DashboardSummary>(
              jsonSerialization['dashboard'],
            ),
      metadata: jsonSerialization['metadata'] == null
          ? null
          : _iw1xzc72.Protocol().deserialize<_ijidmruf.WorkspaceMetadata>(
              jsonSerialization['metadata'],
            ),
      tasks: jsonSerialization['tasks'] == null
          ? null
          : _iw1xzc72.Protocol().deserialize<List<_ipfn5bj7.TaskItem>>(
              jsonSerialization['tasks'],
            ),
      profile: jsonSerialization['profile'] == null
          ? null
          : _iw1xzc72.Protocol().deserialize<_i2slp771.MemberInfo>(
              jsonSerialization['profile'],
            ),
      zones: jsonSerialization['zones'] == null
          ? null
          : _iw1xzc72.Protocol().deserialize<List<String>>(
              jsonSerialization['zones'],
            ),
    );
  }

  _igsz6by5.WorkspaceSummary summary;

  /// Server time just before the data was read. Pass it to watchWorkspace.
  DateTime loadedAt;

  /// The caller's unread notices.
  int unread;

  /// The newest incidents the caller may see (admins and reporters).
  List<_iy4wsyyx.Incident>? incidents;

  /// Admins only.
  _ijes90i9.DashboardSummary? dashboard;

  _ijidmruf.WorkspaceMetadata? metadata;

  /// Responders only: open tasks, own profile and the zone names.
  List<_ipfn5bj7.TaskItem>? tasks;

  _i2slp771.MemberInfo? profile;

  List<String>? zones;

  /// Returns a shallow copy of this [WorkspaceHome]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  WorkspaceHome copyWith({
    _igsz6by5.WorkspaceSummary? summary,
    DateTime? loadedAt,
    int? unread,
    List<_iy4wsyyx.Incident>? incidents =
        const _is.$UndefinedList<_iy4wsyyx.Incident>(),
    _ijes90i9.DashboardSummary? dashboard =
        const _UndefinedWorkspaceHome$dashboard(),
    _ijidmruf.WorkspaceMetadata? metadata =
        const _UndefinedWorkspaceHome$metadata(),
    List<_ipfn5bj7.TaskItem>? tasks =
        const _is.$UndefinedList<_ipfn5bj7.TaskItem>(),
    _i2slp771.MemberInfo? profile = const _UndefinedWorkspaceHome$profile(),
    List<String>? zones = const _is.$UndefinedList<String>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceHome',
      'summary': summary.toJson(),
      'loadedAt': loadedAt.toJson(),
      'unread': unread,
      if (incidents != null)
        'incidents': incidents?.toJson(valueToJson: (v) => v.toJson()),
      if (dashboard != null) 'dashboard': dashboard?.toJson(),
      if (metadata != null) 'metadata': metadata?.toJson(),
      if (tasks != null) 'tasks': tasks?.toJson(valueToJson: (v) => v.toJson()),
      if (profile != null) 'profile': profile?.toJson(),
      if (zones != null) 'zones': zones?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WorkspaceHome',
      'summary': summary.toJsonForProtocol(),
      'loadedAt': loadedAt.toJson(),
      'unread': unread,
      if (incidents != null)
        'incidents': incidents?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
      if (dashboard != null) 'dashboard': dashboard?.toJsonForProtocol(),
      if (metadata != null) 'metadata': metadata?.toJsonForProtocol(),
      if (tasks != null)
        'tasks': tasks?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (profile != null) 'profile': profile?.toJsonForProtocol(),
      if (zones != null) 'zones': zones?.toJson(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _UndefinedWorkspaceHome$dashboard extends _is.UndefinedSentinel
    implements _ijes90i9.DashboardSummary {
  const _UndefinedWorkspaceHome$dashboard();
}

class _UndefinedWorkspaceHome$metadata extends _is.UndefinedSentinel
    implements _ijidmruf.WorkspaceMetadata {
  const _UndefinedWorkspaceHome$metadata();
}

class _UndefinedWorkspaceHome$profile extends _is.UndefinedSentinel
    implements _i2slp771.MemberInfo {
  const _UndefinedWorkspaceHome$profile();
}

class _WorkspaceHomeImpl extends WorkspaceHome {
  _WorkspaceHomeImpl({
    required _igsz6by5.WorkspaceSummary summary,
    required DateTime loadedAt,
    required int unread,
    List<_iy4wsyyx.Incident>? incidents,
    _ijes90i9.DashboardSummary? dashboard,
    _ijidmruf.WorkspaceMetadata? metadata,
    List<_ipfn5bj7.TaskItem>? tasks,
    _i2slp771.MemberInfo? profile,
    List<String>? zones,
  }) : super._(
         summary: summary,
         loadedAt: loadedAt,
         unread: unread,
         incidents: incidents,
         dashboard: dashboard,
         metadata: metadata,
         tasks: tasks,
         profile: profile,
         zones: zones,
       );

  /// Returns a shallow copy of this [WorkspaceHome]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  WorkspaceHome copyWith({
    _igsz6by5.WorkspaceSummary? summary,
    DateTime? loadedAt,
    int? unread,
    List<_iy4wsyyx.Incident>? incidents =
        const _is.$UndefinedList<_iy4wsyyx.Incident>(),
    _ijes90i9.DashboardSummary? dashboard =
        const _UndefinedWorkspaceHome$dashboard(),
    _ijidmruf.WorkspaceMetadata? metadata =
        const _UndefinedWorkspaceHome$metadata(),
    List<_ipfn5bj7.TaskItem>? tasks =
        const _is.$UndefinedList<_ipfn5bj7.TaskItem>(),
    _i2slp771.MemberInfo? profile = const _UndefinedWorkspaceHome$profile(),
    List<String>? zones = const _is.$UndefinedList<String>(),
  }) {
    return WorkspaceHome(
      summary: summary ?? this.summary.copyWith(),
      loadedAt: loadedAt ?? this.loadedAt,
      unread: unread ?? this.unread,
      incidents: incidents is _is.UndefinedSentinel
          ? this.incidents?.map((e0) => e0.copyWith()).toList()
          : incidents,
      dashboard: dashboard is _is.UndefinedSentinel
          ? this.dashboard?.copyWith()
          : dashboard,
      metadata: metadata is _is.UndefinedSentinel
          ? this.metadata?.copyWith()
          : metadata,
      tasks: tasks is _is.UndefinedSentinel
          ? this.tasks?.map((e0) => e0.copyWith()).toList()
          : tasks,
      profile: profile is _is.UndefinedSentinel
          ? this.profile?.copyWith()
          : profile,
      zones: zones is _is.UndefinedSentinel
          ? this.zones?.map((e0) => e0).toList()
          : zones,
    );
  }
}
