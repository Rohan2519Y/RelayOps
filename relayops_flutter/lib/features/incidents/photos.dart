import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../client.dart';
import '../../core/strings.dart';

/// Lets the user take or choose up to [limit] photos. They are shrunk on the
/// device first, so uploads stay small.
Future<List<XFile>> pickPhotos(
  BuildContext context, {
  required int limit,
}) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text(Strings.takePhoto),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text(Strings.fromGallery),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return [];

  final picker = ImagePicker();
  const side = 1600.0;
  const quality = 80;
  if (source == ImageSource.gallery && limit > 1) {
    final picked = await picker.pickMultiImage(
      maxWidth: side,
      maxHeight: side,
      imageQuality: quality,
      limit: limit,
    );
    return picked.take(limit).toList();
  }
  final picked = await picker.pickImage(
    source: source,
    maxWidth: side,
    maxHeight: side,
    imageQuality: quality,
  );
  return [?picked];
}

/// Uploads one photo and attaches it to the incident, either as part of the
/// report or as [proof] of the resolution.
Future<void> uploadPhoto(
  int workspaceId,
  int incidentId,
  XFile photo, {
  bool proof = false,
}) async {
  final bytes = await photo.readAsBytes();
  final upload = client.upload;
  final permission = await (proof
      ? upload.getProofUploadDescription
      : upload.getUploadDescription)(workspaceId, incidentId, bytes.length);
  final sent = await FileUploader(
    permission.description,
  ).uploadByteData(ByteData.sublistView(bytes));
  if (!sent) throw Exception('Upload failed');
  await (proof ? upload.verifyProofUpload : upload.verifyUpload)(
    workspaceId,
    incidentId,
    permission.path,
  );
}
