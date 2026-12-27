import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/event_bus.dart';
import '../services/incident_access.dart';
import '../services/incident_state_machine.dart';
import '../services/workspace_guard.dart';
import '../util/rate_limiter.dart';

/// Incident photos. They live in private storage and are only handed out by
/// [getPhoto], after the same access check as the incident itself.
class UploadEndpoint extends Endpoint {
  static const _uploadLimiter = AttemptLimiter(
    'upload',
    limit: 30,
    window: Duration(minutes: 1),
  );

  static const maxBytes = 5 * 1024 * 1024;
  static const maxProofPhotos = 5;
  static const _storageId = 'private';

  @override
  bool get requireLogin => true;

  /// A one-time permission to upload one photo of [byteLength] bytes.
  Future<PhotoUpload> getUploadDescription(
    Session session,
    int workspaceId,
    int incidentId,
    int byteLength,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final incident = await IncidentAccess.requireVisible(
      session,
      member,
      incidentId,
    );
    _requireCanAdd(member, incident);
    return _describe(
      session,
      member,
      _folder(workspaceId, incidentId),
      byteLength,
    );
  }

  Future<PhotoUpload> _describe(
    Session session,
    WorkspaceMember member,
    String folder,
    int byteLength,
  ) async {
    if (byteLength <= 0 || byteLength > maxBytes) {
      throw _invalid('A photo can be at most 5 MB.');
    }
    await _uploadLimiter.acquire(session, member.authUserId.toString());

    final path = '$folder${const Uuid().v4()}.jpg';
    return PhotoUpload(
      path: path,
      description: await session.storage.createUploadDescription(
        storageId: _storageId,
        path: path,
        options: UploadOptions(
          maxFileSize: maxBytes,
          contentLength: byteLength,
        ),
      ),
    );
  }

  /// Checks an uploaded file and attaches it to the incident.
  Future<void> verifyUpload(
    Session session,
    int workspaceId,
    int incidentId,
    String path,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final incident = await IncidentAccess.requireVisible(
      session,
      member,
      incidentId,
    );
    // Sending the same request twice must not fail or duplicate.
    if (incident.reporterMemberId == member.id &&
        incident.photoUrls.contains(path)) {
      return;
    }
    _requireCanAdd(member, incident);

    await _checkUploaded(session, _folder(workspaceId, incidentId), path);

    await EventBus.transaction(session, (transaction, events) async {
      // Locked so that parallel uploads cannot pass the photo limit.
      await Incident.db.lockRows(
        session,
        where: (t) => t.id.equals(incidentId),
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      );
      final current = await IncidentAccess.requireVisible(
        session,
        member,
        incidentId,
        transaction: transaction,
      );
      if (current.photoUrls.contains(path)) return;
      _requireCanAdd(member, current);
      final updated = await Incident.db.updateRow(
        session,
        current.copyWith(
          photoUrls: [...current.photoUrls, path],
          updatedAt: DateTime.now(),
        ),
        transaction: transaction,
      );
      await TimelineEvent.db.insertRow(
        session,
        TimelineEvent(
          workspaceId: workspaceId,
          incidentId: incidentId,
          actorMemberId: member.id,
          actorType: ActorType.user,
          eventType: 'photo_added',
          message: 'Photo added',
        ),
        transaction: transaction,
      );
      events.add(EventBus.about('photo_added', updated));
    });
  }

  /// The bytes of one photo of the incident, counted from 0.
  Future<ByteData> getPhoto(
    Session session,
    int workspaceId,
    int incidentId,
    int index,
  ) async => session.storage.retrieveFile(
    storageId: _storageId,
    path: await _photoPath(session, workspaceId, incidentId, index),
  );

  /// A link straight to the photo in storage, so its bytes do not pass through
  /// this server. Given only after the usual access check, and valid for a few
  /// minutes. Null when the storage has no such links: use [getPhoto] or
  /// [getProofPhoto] then.
  Future<String?> getPhotoLink(
    Session session,
    int workspaceId,
    int incidentId,
    int index, {
    required bool proof,
  }) async {
    final path = await (proof ? _proofPath : _photoPath)(
      session,
      workspaceId,
      incidentId,
      index,
    );
    try {
      final link = await session.storage.temporaryDownloadUrl(
        storageId: _storageId,
        path: path,
        options: const TemporaryDownloadUrlOptions(
          expirationDuration: Duration(minutes: 5),
        ),
      );
      return link.toString();
    } on CloudStorageUnsupportedOperationException {
      return null;
    }
  }

  Future<String> _photoPath(
    Session session,
    int workspaceId,
    int incidentId,
    int index,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final incident = await IncidentAccess.requireVisible(
      session,
      member,
      incidentId,
    );
    if (index < 0 || index >= incident.photoUrls.length) {
      throw WorkspaceGuard.notFound('Photo');
    }
    return incident.photoUrls[index];
  }

  /// Like [getUploadDescription], for a photo showing the work is done.
  Future<PhotoUpload> getProofUploadDescription(
    Session session,
    int workspaceId,
    int incidentId,
    int byteLength,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    await _requireWorking(session, member, incidentId);
    return _describe(
      session,
      member,
      _proofFolder(workspaceId, incidentId),
      byteLength,
    );
  }

  /// Like [verifyUpload], for a photo showing the work is done.
  Future<void> verifyProofUpload(
    Session session,
    int workspaceId,
    int incidentId,
    String path,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    await _requireWorking(session, member, incidentId);
    await _checkUploaded(session, _proofFolder(workspaceId, incidentId), path);
    await EventBus.transaction(session, (transaction, events) async {
      final incident = await lockIncident(
        session,
        workspaceId,
        incidentId,
        transaction,
      );
      final task = await _requireWorking(
        session,
        member,
        incidentId,
        transaction: transaction,
      );
      if (task.proofPhotoUrls.contains(path)) return;
      if (task.proofPhotoUrls.length >= maxProofPhotos) {
        throw _invalid('At most $maxProofPhotos proof photos.');
      }
      await Task.db.updateRow(
        session,
        task.copyWith(proofPhotoUrls: [...task.proofPhotoUrls, path]),
        transaction: transaction,
      );
      await IncidentStateMachine.record(
        session,
        incident,
        eventType: 'proof_added',
        message: 'Proof photo added',
        actorMemberId: member.id,
        transaction: transaction,
      );
      events.add(
        EventBus.about('proof_uploaded', incident, taskId: task.id),
      );
    });
  }

  /// Like [getPhoto], for a photo showing the work is done.
  Future<ByteData> getProofPhoto(
    Session session,
    int workspaceId,
    int incidentId,
    int index,
  ) async => session.storage.retrieveFile(
    storageId: _storageId,
    path: await _proofPath(session, workspaceId, incidentId, index),
  );

  Future<String> _proofPath(
    Session session,
    int workspaceId,
    int incidentId,
    int index,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    await IncidentAccess.requireVisible(session, member, incidentId);
    final tasks = await Task.db.find(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) & t.incidentId.equals(incidentId),
      orderBy: (t) => t.id.desc(),
    );
    final photos =
        tasks
            .where((t) => t.proofPhotoUrls.isNotEmpty)
            .firstOrNull
            ?.proofPhotoUrls ??
        const [];
    if (index < 0 || index >= photos.length) {
      throw WorkspaceGuard.notFound('Photo');
    }
    return photos[index];
  }

  /// The caller's own task on this incident, if work on it has started.
  Future<Task> _requireWorking(
    Session session,
    WorkspaceMember member,
    int incidentId, {
    Transaction? transaction,
  }) async {
    final task = await Task.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(member.workspaceId) &
          t.incidentId.equals(incidentId) &
          t.assigneeMemberId.equals(member.id!) &
          t.status.equals(TaskStatus.inProgress),
      transaction: transaction,
    );
    if (task == null || member.role != MemberRole.responder) {
      throw WorkspaceGuard.notFound('Task');
    }
    return task;
  }

  static String _proofFolder(int workspaceId, int incidentId) =>
      '${_folder(workspaceId, incidentId)}proof/';

  /// Only a file this server named for [folder] that really is a small image
  /// can be attached.
  Future<void> _checkUploaded(
    Session session,
    String folder,
    String path,
  ) async {
    if (!path.startsWith(folder) ||
        !RegExp(
          r'^[0-9a-f-]{36}\.jpg$',
        ).hasMatch(path.substring(folder.length))) {
      throw _invalid('Unknown photo.');
    }
    // verifyUpload succeeds only once, so a retry after a failed attach is
    // recognised by the file already being there.
    final arrived =
        await session.storage.verifyUpload(
          storageId: _storageId,
          path: path,
        ) ||
        await session.storage.fileExists(storageId: _storageId, path: path);
    if (!arrived) throw _invalid('The photo did not arrive. Please try again.');
    // The size first, so an oversized file is never loaded into memory.
    final stat = await session.storage.statFile(
      storageId: _storageId,
      path: path,
    );
    if (stat.size > maxBytes) {
      await session.storage.deleteFile(storageId: _storageId, path: path);
      throw _invalid('Only JPEG or PNG photos up to 5 MB are accepted.');
    }
    final bytes = await session.storage.retrieveFile(
      storageId: _storageId,
      path: path,
    );
    if (bytes.lengthInBytes > maxBytes || !_isImage(bytes)) {
      await session.storage.deleteFile(storageId: _storageId, path: path);
      throw _invalid('Only JPEG or PNG photos up to 5 MB are accepted.');
    }
  }

  static String _folder(int workspaceId, int incidentId) =>
      'workspaces/$workspaceId/incidents/$incidentId/';

  static void _requireCanAdd(WorkspaceMember member, Incident incident) {
    if (!IncidentAccess.canAddPhoto(member, incident)) {
      throw RelayException(
        code: RelayErrorCode.forbidden,
        message: 'A photo cannot be added to this incident.',
      );
    }
  }

  static RelayException _invalid(String message) =>
      RelayException(code: RelayErrorCode.invalidInput, message: message);

  /// Whether the file starts like a JPEG or a PNG, whatever it is called.
  static bool _isImage(ByteData data) {
    bool startsWith(List<int> magic) =>
        data.lengthInBytes > magic.length &&
        [
          for (var i = 0; i < magic.length; i++) data.getUint8(i) == magic[i],
        ].every((matches) => matches);
    return startsWith(const [0xFF, 0xD8, 0xFF]) ||
        startsWith(const [0x89, 0x50, 0x4E, 0x47]);
  }
}
