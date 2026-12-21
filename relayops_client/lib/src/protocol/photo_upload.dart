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

/// Where to upload one photo, and the name to confirm it with.
abstract class PhotoUpload
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PhotoUpload._({
    required this.path,
    required this.description,
  });

  factory PhotoUpload({
    required String path,
    required String description,
  }) = _PhotoUploadImpl;

  factory PhotoUpload.fromJson(Map<String, dynamic> jsonSerialization) {
    return PhotoUpload(
      path: jsonSerialization['path'] as String,
      description: jsonSerialization['description'] as String,
    );
  }

  String path;

  String description;

  /// Returns a shallow copy of this [PhotoUpload]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PhotoUpload copyWith({
    String? path,
    String? description,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PhotoUpload',
      'path': path,
      'description': description,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PhotoUpload',
      'path': path,
      'description': description,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PhotoUploadImpl extends PhotoUpload {
  _PhotoUploadImpl({
    required String path,
    required String description,
  }) : super._(
         path: path,
         description: description,
       );

  /// Returns a shallow copy of this [PhotoUpload]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PhotoUpload copyWith({
    String? path,
    String? description,
  }) {
    return PhotoUpload(
      path: path ?? this.path,
      description: description ?? this.description,
    );
  }
}
