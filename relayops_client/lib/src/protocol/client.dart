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
import 'dart:async' as _ida;
import 'dart:typed_data' as _idt;
import 'package:http/http.dart' as _i85jenna;
import 'package:relayops_client/src/protocol/analytics_summary.dart'
    as _ifb2i8xd;
import 'package:relayops_client/src/protocol/availability.dart' as _iy0ibx2l;
import 'package:relayops_client/src/protocol/candidate.dart' as _i4ygw5nf;
import 'package:relayops_client/src/protocol/dashboard_summary.dart'
    as _ii1gbxmc;
import 'package:relayops_client/src/protocol/incident.dart' as _iu7lm516;
import 'package:relayops_client/src/protocol/incident_detail.dart' as _i1hnrg82;
import 'package:relayops_client/src/protocol/incident_status.dart' as _iw9inrgz;
import 'package:relayops_client/src/protocol/member_info.dart' as _i48s47e0;
import 'package:relayops_client/src/protocol/member_role.dart' as _i819dkxw;
import 'package:relayops_client/src/protocol/nearby_problem.dart' as _i1gkmhlh;
import 'package:relayops_client/src/protocol/notice.dart' as _id26j3wj;
import 'package:relayops_client/src/protocol/photo_upload.dart' as _iv2slskn;
import 'package:relayops_client/src/protocol/priority.dart' as _i1g77z95;
import 'package:relayops_client/src/protocol/task_item.dart' as _ijwqd4yo;
import 'package:relayops_client/src/protocol/workspace_event.dart' as _ilihgf1k;
import 'package:relayops_client/src/protocol/workspace_home.dart' as _idv49xwb;
import 'package:relayops_client/src/protocol/workspace_metadata.dart'
    as _i7o1cf8q;
import 'package:relayops_client/src/protocol/workspace_summary.dart'
    as _ivvs83jj;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Email sign-up, sign-in and password reset.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// The dashboard and the decisions only an admin makes.
/// {@category Endpoint}
class EndpointAdmin extends _isc.EndpointRef {
  EndpointAdmin(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'admin';

  /// The counters at the top of the admin's screen.
  _ida.Future<_ii1gbxmc.DashboardSummary> dashboardSummary(int workspaceId) =>
      caller.callServerEndpoint<_ii1gbxmc.DashboardSummary>(
        'admin',
        'dashboardSummary',
        {'workspaceId': workspaceId},
      );

  /// Whether this is the shared demo workspace, which an admin may reset.
  _ida.Future<bool> isDemoWorkspace(int workspaceId) =>
      caller.callServerEndpoint<bool>(
        'admin',
        'isDemoWorkspace',
        {'workspaceId': workspaceId},
      );

  /// Puts the demo workspace back to its starting state, for the next visitor.
  /// Refused for every other workspace.
  _ida.Future<void> resetDemo(int workspaceId) =>
      caller.callServerEndpoint<void>(
        'admin',
        'resetDemo',
        {'workspaceId': workspaceId},
      );

  /// The categories, zones and skills to choose from.
  _ida.Future<_i7o1cf8q.WorkspaceMetadata> workspaceMetadata(int workspaceId) =>
      caller.callServerEndpoint<_i7o1cf8q.WorkspaceMetadata>(
        'admin',
        'workspaceMetadata',
        {'workspaceId': workspaceId},
      );

  /// Every responder ranked for this incident, available or not.
  _ida.Future<List<_i4ygw5nf.Candidate>> listCandidates(
    int workspaceId,
    int incidentId,
  ) => caller.callServerEndpoint<List<_i4ygw5nf.Candidate>>(
    'admin',
    'listCandidates',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
    },
  );

  /// Gives the incident to a chosen responder.
  ///
  /// Any responder, whatever their skills or availability. Replaces the
  /// current task.
  _ida.Future<void> assignManually(
    int workspaceId,
    int incidentId,
    int memberId,
  ) => caller.callServerEndpoint<void>(
    'admin',
    'assignManually',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'memberId': memberId,
    },
  );

  /// Accepts the finished work. The reporter can rate it afterwards.
  _ida.Future<void> verifyResolution(
    int workspaceId,
    int incidentId,
  ) => caller.callServerEndpoint<void>(
    'admin',
    'verifyResolution',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
    },
  );

  /// Puts a verified or cancelled incident back in the queue and assigns it
  /// again, as if the work was not done.
  _ida.Future<void> reopenIncident(
    int workspaceId,
    int incidentId,
    String reason,
  ) => caller.callServerEndpoint<void>(
    'admin',
    'reopenIncident',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'reason': reason,
    },
  );

  /// The last [days] days of activity, for the analytics screen.
  _ida.Future<_ifb2i8xd.AnalyticsSummary> analytics(
    int workspaceId,
    int days,
  ) => caller.callServerEndpoint<_ifb2i8xd.AnalyticsSummary>(
    'admin',
    'analytics',
    {
      'workspaceId': workspaceId,
      'days': days,
    },
  );

  /// Sends the work back to the same responder.
  _ida.Future<void> rejectResolution(
    int workspaceId,
    int incidentId,
    String reason,
  ) => caller.callServerEndpoint<void>(
    'admin',
    'rejectResolution',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'reason': reason,
    },
  );

  /// Corrects what the rules decided. An unassigned incident is assigned again.
  _ida.Future<void> updateTriage(
    int workspaceId,
    int incidentId,
    String categoryKey,
    _i1g77z95.Priority priority,
    String zoneName,
  ) => caller.callServerEndpoint<void>(
    'admin',
    'updateTriage',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'categoryKey': categoryKey,
      'priority': priority,
      'zoneName': zoneName,
    },
  );

  /// Treats a wrongly merged report as its own, and assigns it.
  _ida.Future<void> unmergeDuplicate(
    int workspaceId,
    int incidentId,
  ) => caller.callServerEndpoint<void>(
    'admin',
    'unmergeDuplicate',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
    },
  );
}

/// Lets the sign-up form say "already registered" instead of waiting for a
/// code that is never sent.
///
/// Trade-off: this tells anyone which emails have an account. Accepted for
/// the friendlier flow; the call is rate limited to slow down bulk probing.
/// {@category Endpoint}
class EndpointAuthCheck extends _isc.EndpointRef {
  EndpointAuthCheck(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'authCheck';

  /// Whether an account with this email exists.
  _ida.Future<bool> isEmailRegistered(String email) =>
      caller.callServerEndpoint<bool>(
        'authCheck',
        'isEmailRegistered',
        {'email': email},
      );
}

/// Reports: filing them, finding them and following them.
/// {@category Endpoint}
class EndpointIncident extends _isc.EndpointRef {
  EndpointIncident(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'incident';

  /// The zones a report can be filed under.
  _ida.Future<List<String>> listZones(int workspaceId) =>
      caller.callServerEndpoint<List<String>>(
        'incident',
        'listZones',
        {'workspaceId': workspaceId},
      );

  /// Files a report.
  ///
  /// It is saved already sorted by the triage rules, then assigned. The
  /// save and the assignment commit separately, so a failed assignment never
  /// loses the report: the sweeper tries it again. Photos are attached
  /// afterwards for the same reason.
  _ida.Future<_iu7lm516.Incident> createIncident(
    int workspaceId,
    String text,
    String zoneName,
  ) => caller.callServerEndpoint<_iu7lm516.Incident>(
    'incident',
    'createIncident',
    {
      'workspaceId': workspaceId,
      'text': text,
      'zoneName': zoneName,
    },
  );

  /// The incidents the caller may see.
  ///
  /// Newest first, or oldest first with [oldestFirst]. Pass the last id
  /// received as [beforeId] for the next page. [search] keeps incidents whose
  /// title or text contains it.
  /// Admins see the workspace; others see their own reports, and responders
  /// also the incidents assigned to them. [needsAttention] keeps only those
  /// waiting for an admin to assign or verify, [overdue] only open ones past
  /// their target time.
  _ida.Future<List<_iu7lm516.Incident>> listIncidents(
    int workspaceId, {
    int? beforeId,
    int? limit,
    _iw9inrgz.IncidentStatus? status,
    _i1g77z95.Priority? priority,
    String? zoneName,
    String? categoryKey,
    bool? needsAttention,
    bool? overdue,
    String? search,
    bool? oldestFirst,
  }) => caller.callServerEndpoint<List<_iu7lm516.Incident>>(
    'incident',
    'listIncidents',
    {
      'workspaceId': workspaceId,
      'beforeId': beforeId,
      'limit': limit,
      'status': status,
      'priority': priority,
      'zoneName': zoneName,
      'categoryKey': categoryKey,
      'needsAttention': needsAttention,
      'overdue': overdue,
      'search': search,
      'oldestFirst': oldestFirst,
    },
  );

  /// One incident with its history, and what the caller may do with it.
  _ida.Future<_i1hnrg82.IncidentDetail> getIncident(
    int workspaceId,
    int incidentId,
  ) => caller.callServerEndpoint<_i1hnrg82.IncidentDetail>(
    'incident',
    'getIncident',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
    },
  );

  /// Open problems in [zoneName] that others reported, so that someone with the
  /// same one can join it (see [supportIncident]). Any member may ask, and gets
  /// the title and progress but not the text, the photos or the people.
  _ida.Future<List<_i1gkmhlh.NearbyProblem>> listNearby(
    int workspaceId,
    String zoneName,
  ) => caller.callServerEndpoint<List<_i1gkmhlh.NearbyProblem>>(
    'incident',
    'listNearby',
    {
      'workspaceId': workspaceId,
      'zoneName': zoneName,
    },
  );

  /// Joins a problem someone else reported: "Me too". Returns how many people have the problem now.
  _ida.Future<int> supportIncident(
    int workspaceId,
    int incidentId,
  ) => caller.callServerEndpoint<int>(
    'incident',
    'supportIncident',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
    },
  );

  /// Rates the finished work: the reporter's stars, from 1 to 5. They can change them.
  _ida.Future<void> rateIncident(
    int workspaceId,
    int incidentId,
    int stars,
  ) => caller.callServerEndpoint<void>(
    'incident',
    'rateIncident',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'stars': stars,
    },
  );

  /// A short note on the incident, shown to everyone who can see it.
  _ida.Future<void> addComment(
    int workspaceId,
    int incidentId,
    String text,
  ) => caller.callServerEndpoint<void>(
    'incident',
    'addComment',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'text': text,
    },
  );

  /// Cancels a report.
  ///
  /// Cancelling ends any open task. Reports that were merged into this one
  /// stand on their own again.
  _ida.Future<void> cancelIncident(
    int workspaceId,
    int incidentId,
  ) => caller.callServerEndpoint<void>(
    'incident',
    'cancelIncident',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
    },
  );
}

/// A person's own settings, and the team for admins.
/// {@category Endpoint}
class EndpointMember extends _isc.EndpointRef {
  EndpointMember(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'member';

  /// The caller as a member of this workspace.
  _ida.Future<_i48s47e0.MemberInfo> myProfile(int workspaceId) =>
      caller.callServerEndpoint<_i48s47e0.MemberInfo>(
        'member',
        'myProfile',
        {'workspaceId': workspaceId},
      );

  /// Changes the name others see, in this workspace.
  _ida.Future<_i48s47e0.MemberInfo> setMyName(
    int workspaceId,
    String name,
  ) => caller.callServerEndpoint<_i48s47e0.MemberInfo>(
    'member',
    'setMyName',
    {
      'workspaceId': workspaceId,
      'name': name,
    },
  );

  /// Sets whether the caller can take work.
  ///
  /// Only available responders are given tasks automatically.
  _ida.Future<_i48s47e0.MemberInfo> setMyAvailability(
    int workspaceId,
    _iy0ibx2l.Availability availability,
  ) => caller.callServerEndpoint<_i48s47e0.MemberInfo>(
    'member',
    'setMyAvailability',
    {
      'workspaceId': workspaceId,
      'availability': availability,
    },
  );

  /// Changes where the caller usually is. Tasks nearby are preferred. Null for
  /// none.
  _ida.Future<_i48s47e0.MemberInfo> setMyZone(
    int workspaceId,
    String? zone,
  ) => caller.callServerEndpoint<_i48s47e0.MemberInfo>(
    'member',
    'setMyZone',
    {
      'workspaceId': workspaceId,
      'zone': zone,
    },
  );

  /// The team, for admins.
  _ida.Future<List<_i48s47e0.MemberInfo>> listMembers(int workspaceId) =>
      caller.callServerEndpoint<List<_i48s47e0.MemberInfo>>(
        'member',
        'listMembers',
        {'workspaceId': workspaceId},
      );

  /// Changes a member's role.
  ///
  /// A workspace keeps at least one admin. Someone who stops being a responder
  /// hands their open tasks back.
  _ida.Future<_i48s47e0.MemberInfo> updateMemberRole(
    int workspaceId,
    int memberId,
    _i819dkxw.MemberRole role,
  ) => caller.callServerEndpoint<_i48s47e0.MemberInfo>(
    'member',
    'updateMemberRole',
    {
      'workspaceId': workspaceId,
      'memberId': memberId,
      'role': role,
    },
  );

  /// Replaces a member's skills, which decide the tasks they get.
  _ida.Future<_i48s47e0.MemberInfo> updateMemberSkills(
    int workspaceId,
    int memberId,
    List<String> skills,
  ) => caller.callServerEndpoint<_i48s47e0.MemberInfo>(
    'member',
    'updateMemberSkills',
    {
      'workspaceId': workspaceId,
      'memberId': memberId,
      'skills': skills,
    },
  );

  /// Changes where a member usually is. Null for none.
  _ida.Future<_i48s47e0.MemberInfo> updateMemberZone(
    int workspaceId,
    int memberId,
    String? zone,
  ) => caller.callServerEndpoint<_i48s47e0.MemberInfo>(
    'member',
    'updateMemberZone',
    {
      'workspaceId': workspaceId,
      'memberId': memberId,
      'zone': zone,
    },
  );
}

/// The caller's own notification list. Nobody can read another member's.
/// {@category Endpoint}
class EndpointNotice extends _isc.EndpointRef {
  EndpointNotice(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'notice';

  /// The caller's notices, newest first. Pass the last id received as [beforeId] for the next page.
  _ida.Future<List<_id26j3wj.Notice>> listNotices(
    int workspaceId, {
    int? beforeId,
  }) => caller.callServerEndpoint<List<_id26j3wj.Notice>>(
    'notice',
    'listNotices',
    {
      'workspaceId': workspaceId,
      'beforeId': beforeId,
    },
  );

  /// How many notices the caller has not read.
  _ida.Future<int> unreadCount(int workspaceId) =>
      caller.callServerEndpoint<int>(
        'notice',
        'unreadCount',
        {'workspaceId': workspaceId},
      );

  /// Marks one notice, or all of them up to [upToId], so that one that arrives
  /// in the same moment stays unread. Returns how many are left.
  _ida.Future<int> markRead(
    int workspaceId, {
    int? noticeId,
    int? upToId,
  }) => caller.callServerEndpoint<int>(
    'notice',
    'markRead',
    {
      'workspaceId': workspaceId,
      'noticeId': noticeId,
      'upToId': upToId,
    },
  );
}

/// What a responder does with their own tasks.
/// {@category Endpoint}
class EndpointTask extends _isc.EndpointRef {
  EndpointTask(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'task';

  /// The caller's open tasks, or with [history] their latest closed ones.
  _ida.Future<List<_ijwqd4yo.TaskItem>> myTasks(
    int workspaceId, {
    bool? history,
  }) => caller.callServerEndpoint<List<_ijwqd4yo.TaskItem>>(
    'task',
    'myTasks',
    {
      'workspaceId': workspaceId,
      'history': history,
    },
  );

  /// Takes on a new task, before its deadline passes.
  _ida.Future<void> acceptTask(
    int workspaceId,
    int taskId,
  ) => caller.callServerEndpoint<void>(
    'task',
    'acceptTask',
    {
      'workspaceId': workspaceId,
      'taskId': taskId,
    },
  );

  /// Hands the incident to the next responder.
  _ida.Future<void> declineTask(
    int workspaceId,
    int taskId,
    String reason,
  ) => caller.callServerEndpoint<void>(
    'task',
    'declineTask',
    {
      'workspaceId': workspaceId,
      'taskId': taskId,
      'reason': reason,
    },
  );

  /// Says that work on an accepted task has begun.
  _ida.Future<void> startTask(
    int workspaceId,
    int taskId,
  ) => caller.callServerEndpoint<void>(
    'task',
    'startTask',
    {
      'workspaceId': workspaceId,
      'taskId': taskId,
    },
  );

  /// Finishes the work and hands it in for checking.
  ///
  /// Needs at least one proof photo, attached beforehand.
  _ida.Future<void> resolveTask(
    int workspaceId,
    int taskId,
    String note,
  ) => caller.callServerEndpoint<void>(
    'task',
    'resolveTask',
    {
      'workspaceId': workspaceId,
      'taskId': taskId,
      'note': note,
    },
  );
}

/// Incident photos. They live in private storage and are only handed out by
/// [getPhoto], after the same access check as the incident itself.
/// {@category Endpoint}
class EndpointUpload extends _isc.EndpointRef {
  EndpointUpload(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'upload';

  /// A one-time permission to upload one photo of [byteLength] bytes.
  _ida.Future<_iv2slskn.PhotoUpload> getUploadDescription(
    int workspaceId,
    int incidentId,
    int byteLength,
  ) => caller.callServerEndpoint<_iv2slskn.PhotoUpload>(
    'upload',
    'getUploadDescription',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'byteLength': byteLength,
    },
  );

  /// Checks an uploaded file and attaches it to the incident.
  _ida.Future<void> verifyUpload(
    int workspaceId,
    int incidentId,
    String path,
  ) => caller.callServerEndpoint<void>(
    'upload',
    'verifyUpload',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'path': path,
    },
  );

  /// The bytes of one photo of the incident, counted from 0.
  _ida.Future<_idt.ByteData> getPhoto(
    int workspaceId,
    int incidentId,
    int index,
  ) => caller.callServerEndpoint<_idt.ByteData>(
    'upload',
    'getPhoto',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'index': index,
    },
  );

  /// A link straight to the photo in storage, so its bytes do not pass through
  /// this server. Given only after the usual access check, and valid for a few
  /// minutes. Null when the storage has no such links: use [getPhoto] or
  /// [getProofPhoto] then.
  _ida.Future<String?> getPhotoLink(
    int workspaceId,
    int incidentId,
    int index, {
    required bool proof,
  }) => caller.callServerEndpoint<String?>(
    'upload',
    'getPhotoLink',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'index': index,
      'proof': proof,
    },
  );

  /// Like [getUploadDescription], for a photo showing the work is done.
  _ida.Future<_iv2slskn.PhotoUpload> getProofUploadDescription(
    int workspaceId,
    int incidentId,
    int byteLength,
  ) => caller.callServerEndpoint<_iv2slskn.PhotoUpload>(
    'upload',
    'getProofUploadDescription',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'byteLength': byteLength,
    },
  );

  /// Like [verifyUpload], for a photo showing the work is done.
  _ida.Future<void> verifyProofUpload(
    int workspaceId,
    int incidentId,
    String path,
  ) => caller.callServerEndpoint<void>(
    'upload',
    'verifyProofUpload',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'path': path,
    },
  );

  /// Like [getPhoto], for a photo showing the work is done.
  _ida.Future<_idt.ByteData> getProofPhoto(
    int workspaceId,
    int incidentId,
    int index,
  ) => caller.callServerEndpoint<_idt.ByteData>(
    'upload',
    'getProofPhoto',
    {
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'index': index,
    },
  );
}

/// Workspaces: creating one, joining one and opening it.
/// {@category Endpoint}
class EndpointWorkspace extends _isc.EndpointRef {
  EndpointWorkspace(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'workspace';

  /// Creates a workspace from a template. The caller becomes its admin.
  _ida.Future<_ivvs83jj.WorkspaceSummary> createWorkspace(
    String name,
    String templateKey,
  ) => caller.callServerEndpoint<_ivvs83jj.WorkspaceSummary>(
    'workspace',
    'createWorkspace',
    {
      'name': name,
      'templateKey': templateKey,
    },
  );

  /// Joins as a reporter. Joining again keeps the existing role.
  _ida.Future<_ivvs83jj.WorkspaceSummary> joinWorkspace(String inviteCode) =>
      caller.callServerEndpoint<_ivvs83jj.WorkspaceSummary>(
        'workspace',
        'joinWorkspace',
        {'inviteCode': inviteCode},
      );

  /// The workspaces the caller belongs to.
  _ida.Future<List<_ivvs83jj.WorkspaceSummary>> listMyWorkspaces() =>
      caller.callServerEndpoint<List<_ivvs83jj.WorkspaceSummary>>(
        'workspace',
        'listMyWorkspaces',
        {},
      );

  /// One workspace, as the caller sees it.
  _ida.Future<_ivvs83jj.WorkspaceSummary> getWorkspace(int workspaceId) =>
      caller.callServerEndpoint<_ivvs83jj.WorkspaceSummary>(
        'workspace',
        'getWorkspace',
        {'workspaceId': workspaceId},
      );

  /// The workspace and everything its first screen shows, in one round trip
  /// instead of two after another. Each part comes from the same endpoint
  /// method the app would call on its own, so the access rules are the same.
  _ida.Future<_idv49xwb.WorkspaceHome> openWorkspace(int workspaceId) =>
      caller.callServerEndpoint<_idv49xwb.WorkspaceHome>(
        'workspace',
        'openWorkspace',
        {'workspaceId': workspaceId},
      );

  /// Replaces the invite code. The old code stops working.
  _ida.Future<_ivvs83jj.WorkspaceSummary> regenerateInviteCode(
    int workspaceId,
  ) => caller.callServerEndpoint<_ivvs83jj.WorkspaceSummary>(
    'workspace',
    'regenerateInviteCode',
    {'workspaceId': workspaceId},
  );
}

/// The live connection that keeps open screens up to date.
/// {@category Endpoint}
class EndpointWorkspaceStream extends _isc.EndpointRef {
  EndpointWorkspaceStream(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'workspaceStream';

  /// Changes as they happen. Admins get all of them; others only those about
  /// their own reports and tasks. The first event, "connected", tells the
  /// client to read the current state. With [since], the `loadedAt` of what the
  /// client already has, it says whether that is needed at all.
  _ida.Stream<_ilihgf1k.WorkspaceEvent> watchWorkspace(
    int workspaceId, {
    DateTime? since,
  }) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_ilihgf1k.WorkspaceEvent>,
        _ilihgf1k.WorkspaceEvent
      >(
        'workspaceStream',
        'watchWorkspace',
        {
          'workspaceId': workspaceId,
          'since': since,
        },
        {},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointAdmin admin = EndpointAdmin(this);

  late final EndpointAuthCheck authCheck = EndpointAuthCheck(this);

  late final EndpointIncident incident = EndpointIncident(this);

  late final EndpointMember member = EndpointMember(this);

  late final EndpointNotice notice = EndpointNotice(this);

  late final EndpointTask task = EndpointTask(this);

  late final EndpointUpload upload = EndpointUpload(this);

  late final EndpointWorkspace workspace = EndpointWorkspace(this);

  late final EndpointWorkspaceStream workspaceStream = EndpointWorkspaceStream(
    this,
  );

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'admin': admin,
    'authCheck': authCheck,
    'incident': incident,
    'member': member,
    'notice': notice,
    'task': task,
    'upload': upload,
    'workspace': workspace,
    'workspaceStream': workspaceStream,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
