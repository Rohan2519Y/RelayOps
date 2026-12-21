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
import 'package:relayops_client/src/protocol/protocol.dart' as _ihnpynzg;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'incident.dart' as _iy4wsyyx;
import 'task.dart' as _iwn6t6fs;

/// A task together with the incident it is for.
abstract class TaskItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TaskItem._({
    required this.task,
    required this.incident,
  });

  factory TaskItem({
    required _iwn6t6fs.Task task,
    required _iy4wsyyx.Incident incident,
  }) = _TaskItemImpl;

  factory TaskItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return TaskItem(
      task: _ihnpynzg.Protocol().deserialize<_iwn6t6fs.Task>(
        jsonSerialization['task'],
      ),
      incident: _ihnpynzg.Protocol().deserialize<_iy4wsyyx.Incident>(
        jsonSerialization['incident'],
      ),
    );
  }

  _iwn6t6fs.Task task;

  _iy4wsyyx.Incident incident;

  /// Returns a shallow copy of this [TaskItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TaskItem copyWith({
    _iwn6t6fs.Task? task,
    _iy4wsyyx.Incident? incident,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TaskItem',
      'task': task.toJson(),
      'incident': incident.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TaskItem',
      'task': task.toJsonForProtocol(),
      'incident': incident.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TaskItemImpl extends TaskItem {
  _TaskItemImpl({
    required _iwn6t6fs.Task task,
    required _iy4wsyyx.Incident incident,
  }) : super._(
         task: task,
         incident: incident,
       );

  /// Returns a shallow copy of this [TaskItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TaskItem copyWith({
    _iwn6t6fs.Task? task,
    _iy4wsyyx.Incident? incident,
  }) {
    return TaskItem(
      task: task ?? this.task.copyWith(),
      incident: incident ?? this.incident.copyWith(),
    );
  }
}
