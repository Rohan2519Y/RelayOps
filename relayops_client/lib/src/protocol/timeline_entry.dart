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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// A timeline event as shown to people.
abstract class TimelineEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TimelineEntry._({
    required this.eventType,
    required this.message,
    this.actorName,
    required this.createdAt,
  });

  factory TimelineEntry({
    required String eventType,
    required String message,
    String? actorName,
    required DateTime createdAt,
  }) = _TimelineEntryImpl;

  factory TimelineEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return TimelineEntry(
      eventType: jsonSerialization['eventType'] as String,
      message: jsonSerialization['message'] as String,
      actorName: jsonSerialization['actorName'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  String eventType;

  String message;

  /// Null means the system.
  String? actorName;

  DateTime createdAt;

  /// Returns a shallow copy of this [TimelineEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TimelineEntry copyWith({
    String? eventType,
    String? message,
    String? actorName,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TimelineEntry',
      'eventType': eventType,
      'message': message,
      if (actorName != null) 'actorName': actorName,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TimelineEntry',
      'eventType': eventType,
      'message': message,
      if (actorName != null) 'actorName': actorName,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TimelineEntryImpl extends TimelineEntry {
  _TimelineEntryImpl({
    required String eventType,
    required String message,
    String? actorName,
    required DateTime createdAt,
  }) : super._(
         eventType: eventType,
         message: message,
         actorName: actorName,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [TimelineEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TimelineEntry copyWith({
    String? eventType,
    String? message,
    Object? actorName = _Undefined,
    DateTime? createdAt,
  }) {
    return TimelineEntry(
      eventType: eventType ?? this.eventType,
      message: message ?? this.message,
      actorName: actorName is String? ? actorName : this.actorName,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
