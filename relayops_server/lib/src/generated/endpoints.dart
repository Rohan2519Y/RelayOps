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
import 'package:relayops_server/src/generated/availability.dart' as _igd7xedz;
import 'package:relayops_server/src/generated/future_calls.dart' as _isdamxl3;
import 'package:relayops_server/src/generated/incident_status.dart'
    as _iaj0i7d2;
import 'package:relayops_server/src/generated/member_role.dart' as _ijmjrfon;
import 'package:relayops_server/src/generated/priority.dart' as _ij4sklu5;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../endpoints/admin_endpoint.dart' as _i5t1w2d2;
import '../endpoints/auth_check_endpoint.dart' as _in2djb1x;
import '../endpoints/incident_endpoint.dart' as _idvfe0v9;
import '../endpoints/member_endpoint.dart' as _iyz2rnhz;
import '../endpoints/notice_endpoint.dart' as _iaw8zfqb;
import '../endpoints/task_endpoint.dart' as _idmllfay;
import '../endpoints/upload_endpoint.dart' as _ik1hmt14;
import '../endpoints/workspace_endpoint.dart' as _i9dwb32i;
import '../endpoints/workspace_stream_endpoint.dart' as _i4q19g6k;
export 'future_calls.dart' show ServerpodFutureCallsGetter;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'admin': _i5t1w2d2.AdminEndpoint()
        ..initialize(
          server,
          'admin',
          null,
        ),
      'authCheck': _in2djb1x.AuthCheckEndpoint()
        ..initialize(
          server,
          'authCheck',
          null,
        ),
      'incident': _idvfe0v9.IncidentEndpoint()
        ..initialize(
          server,
          'incident',
          null,
        ),
      'member': _iyz2rnhz.MemberEndpoint()
        ..initialize(
          server,
          'member',
          null,
        ),
      'notice': _iaw8zfqb.NoticeEndpoint()
        ..initialize(
          server,
          'notice',
          null,
        ),
      'task': _idmllfay.TaskEndpoint()
        ..initialize(
          server,
          'task',
          null,
        ),
      'upload': _ik1hmt14.UploadEndpoint()
        ..initialize(
          server,
          'upload',
          null,
        ),
      'workspace': _i9dwb32i.WorkspaceEndpoint()
        ..initialize(
          server,
          'workspace',
          null,
        ),
      'workspaceStream': _i4q19g6k.WorkspaceStreamEndpoint()
        ..initialize(
          server,
          'workspaceStream',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['admin'] = _is.EndpointConnector(
      name: 'admin',
      endpoint: endpoints['admin']!,
      methodConnectors: {
        'dashboardSummary': _is.MethodConnector(
          name: 'dashboardSummary',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .dashboardSummary(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'isDemoWorkspace': _is.MethodConnector(
          name: 'isDemoWorkspace',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .isDemoWorkspace(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'resetDemo': _is.MethodConnector(
          name: 'resetDemo',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i5t1w2d2.AdminEndpoint).resetDemo(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'workspaceMetadata': _is.MethodConnector(
          name: 'workspaceMetadata',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .workspaceMetadata(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'listCandidates': _is.MethodConnector(
          name: 'listCandidates',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .listCandidates(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                  ),
        ),
        'assignManually': _is.MethodConnector(
          name: 'assignManually',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .assignManually(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['memberId'],
                  ),
        ),
        'verifyResolution': _is.MethodConnector(
          name: 'verifyResolution',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .verifyResolution(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                  ),
        ),
        'reopenIncident': _is.MethodConnector(
          name: 'reopenIncident',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .reopenIncident(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['reason'],
                  ),
        ),
        'analytics': _is.MethodConnector(
          name: 'analytics',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'days': _is.ParameterDescription(
              name: 'days',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i5t1w2d2.AdminEndpoint).analytics(
                    session,
                    params['workspaceId'],
                    params['days'],
                  ),
        ),
        'rejectResolution': _is.MethodConnector(
          name: 'rejectResolution',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .rejectResolution(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['reason'],
                  ),
        ),
        'updateTriage': _is.MethodConnector(
          name: 'updateTriage',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'categoryKey': _is.ParameterDescription(
              name: 'categoryKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'priority': _is.ParameterDescription(
              name: 'priority',
              type: _is.getType<_ij4sklu5.Priority>(),
              nullable: false,
            ),
            'zoneName': _is.ParameterDescription(
              name: 'zoneName',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i5t1w2d2.AdminEndpoint).updateTriage(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['categoryKey'],
                    params['priority'],
                    params['zoneName'],
                  ),
        ),
        'unmergeDuplicate': _is.MethodConnector(
          name: 'unmergeDuplicate',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i5t1w2d2.AdminEndpoint)
                  .unmergeDuplicate(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                  ),
        ),
      },
    );
    connectors['authCheck'] = _is.EndpointConnector(
      name: 'authCheck',
      endpoint: endpoints['authCheck']!,
      methodConnectors: {
        'isEmailRegistered': _is.MethodConnector(
          name: 'isEmailRegistered',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['authCheck'] as _in2djb1x.AuthCheckEndpoint)
                  .isEmailRegistered(
                    session,
                    params['email'],
                  ),
        ),
      },
    );
    connectors['incident'] = _is.EndpointConnector(
      name: 'incident',
      endpoint: endpoints['incident']!,
      methodConnectors: {
        'listZones': _is.MethodConnector(
          name: 'listZones',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['incident'] as _idvfe0v9.IncidentEndpoint)
                  .listZones(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'createIncident': _is.MethodConnector(
          name: 'createIncident',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'zoneName': _is.ParameterDescription(
              name: 'zoneName',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['incident'] as _idvfe0v9.IncidentEndpoint)
                  .createIncident(
                    session,
                    params['workspaceId'],
                    params['text'],
                    params['zoneName'],
                  ),
        ),
        'listIncidents': _is.MethodConnector(
          name: 'listIncidents',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'beforeId': _is.ParameterDescription(
              name: 'beforeId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<_iaj0i7d2.IncidentStatus?>(),
              nullable: true,
            ),
            'priority': _is.ParameterDescription(
              name: 'priority',
              type: _is.getType<_ij4sklu5.Priority?>(),
              nullable: true,
            ),
            'zoneName': _is.ParameterDescription(
              name: 'zoneName',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'categoryKey': _is.ParameterDescription(
              name: 'categoryKey',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'needsAttention': _is.ParameterDescription(
              name: 'needsAttention',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
            'overdue': _is.ParameterDescription(
              name: 'overdue',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
            'search': _is.ParameterDescription(
              name: 'search',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'oldestFirst': _is.ParameterDescription(
              name: 'oldestFirst',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['incident'] as _idvfe0v9.IncidentEndpoint)
                  .listIncidents(
                    session,
                    params['workspaceId'],
                    beforeId: params['beforeId'],
                    limit: params['limit'],
                    status: params['status'],
                    priority: params['priority'],
                    zoneName: params['zoneName'],
                    categoryKey: params['categoryKey'],
                    needsAttention: params['needsAttention'],
                    overdue: params['overdue'],
                    search: params['search'],
                    oldestFirst: params['oldestFirst'],
                  ),
        ),
        'getIncident': _is.MethodConnector(
          name: 'getIncident',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['incident'] as _idvfe0v9.IncidentEndpoint)
                  .getIncident(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                  ),
        ),
        'listNearby': _is.MethodConnector(
          name: 'listNearby',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'zoneName': _is.ParameterDescription(
              name: 'zoneName',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['incident'] as _idvfe0v9.IncidentEndpoint)
                  .listNearby(
                    session,
                    params['workspaceId'],
                    params['zoneName'],
                  ),
        ),
        'supportIncident': _is.MethodConnector(
          name: 'supportIncident',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['incident'] as _idvfe0v9.IncidentEndpoint)
                  .supportIncident(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                  ),
        ),
        'rateIncident': _is.MethodConnector(
          name: 'rateIncident',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'stars': _is.ParameterDescription(
              name: 'stars',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['incident'] as _idvfe0v9.IncidentEndpoint)
                  .rateIncident(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['stars'],
                  ),
        ),
        'addComment': _is.MethodConnector(
          name: 'addComment',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['incident'] as _idvfe0v9.IncidentEndpoint)
                  .addComment(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['text'],
                  ),
        ),
        'cancelIncident': _is.MethodConnector(
          name: 'cancelIncident',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['incident'] as _idvfe0v9.IncidentEndpoint)
                  .cancelIncident(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                  ),
        ),
      },
    );
    connectors['member'] = _is.EndpointConnector(
      name: 'member',
      endpoint: endpoints['member']!,
      methodConnectors: {
        'myProfile': _is.MethodConnector(
          name: 'myProfile',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['member'] as _iyz2rnhz.MemberEndpoint).myProfile(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'setMyName': _is.MethodConnector(
          name: 'setMyName',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['member'] as _iyz2rnhz.MemberEndpoint).setMyName(
                    session,
                    params['workspaceId'],
                    params['name'],
                  ),
        ),
        'setMyAvailability': _is.MethodConnector(
          name: 'setMyAvailability',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'availability': _is.ParameterDescription(
              name: 'availability',
              type: _is.getType<_igd7xedz.Availability>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['member'] as _iyz2rnhz.MemberEndpoint)
                  .setMyAvailability(
                    session,
                    params['workspaceId'],
                    params['availability'],
                  ),
        ),
        'setMyZone': _is.MethodConnector(
          name: 'setMyZone',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'zone': _is.ParameterDescription(
              name: 'zone',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['member'] as _iyz2rnhz.MemberEndpoint).setMyZone(
                    session,
                    params['workspaceId'],
                    params['zone'],
                  ),
        ),
        'listMembers': _is.MethodConnector(
          name: 'listMembers',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['member'] as _iyz2rnhz.MemberEndpoint).listMembers(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'updateMemberRole': _is.MethodConnector(
          name: 'updateMemberRole',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'role': _is.ParameterDescription(
              name: 'role',
              type: _is.getType<_ijmjrfon.MemberRole>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['member'] as _iyz2rnhz.MemberEndpoint)
                  .updateMemberRole(
                    session,
                    params['workspaceId'],
                    params['memberId'],
                    params['role'],
                  ),
        ),
        'updateMemberSkills': _is.MethodConnector(
          name: 'updateMemberSkills',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'skills': _is.ParameterDescription(
              name: 'skills',
              type: _is.getType<List<String>>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['member'] as _iyz2rnhz.MemberEndpoint)
                  .updateMemberSkills(
                    session,
                    params['workspaceId'],
                    params['memberId'],
                    params['skills'],
                  ),
        ),
        'updateMemberZone': _is.MethodConnector(
          name: 'updateMemberZone',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'memberId': _is.ParameterDescription(
              name: 'memberId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'zone': _is.ParameterDescription(
              name: 'zone',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['member'] as _iyz2rnhz.MemberEndpoint)
                  .updateMemberZone(
                    session,
                    params['workspaceId'],
                    params['memberId'],
                    params['zone'],
                  ),
        ),
      },
    );
    connectors['notice'] = _is.EndpointConnector(
      name: 'notice',
      endpoint: endpoints['notice']!,
      methodConnectors: {
        'listNotices': _is.MethodConnector(
          name: 'listNotices',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'beforeId': _is.ParameterDescription(
              name: 'beforeId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint).listNotices(
                    session,
                    params['workspaceId'],
                    beforeId: params['beforeId'],
                  ),
        ),
        'unreadCount': _is.MethodConnector(
          name: 'unreadCount',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint).unreadCount(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'markRead': _is.MethodConnector(
          name: 'markRead',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'noticeId': _is.ParameterDescription(
              name: 'noticeId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'upToId': _is.ParameterDescription(
              name: 'upToId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint).markRead(
                    session,
                    params['workspaceId'],
                    noticeId: params['noticeId'],
                    upToId: params['upToId'],
                  ),
        ),
      },
    );
    connectors['task'] = _is.EndpointConnector(
      name: 'task',
      endpoint: endpoints['task']!,
      methodConnectors: {
        'myTasks': _is.MethodConnector(
          name: 'myTasks',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'history': _is.ParameterDescription(
              name: 'history',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['task'] as _idmllfay.TaskEndpoint).myTasks(
                session,
                params['workspaceId'],
                history: params['history'],
              ),
        ),
        'acceptTask': _is.MethodConnector(
          name: 'acceptTask',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'taskId': _is.ParameterDescription(
              name: 'taskId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['task'] as _idmllfay.TaskEndpoint).acceptTask(
                    session,
                    params['workspaceId'],
                    params['taskId'],
                  ),
        ),
        'declineTask': _is.MethodConnector(
          name: 'declineTask',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'taskId': _is.ParameterDescription(
              name: 'taskId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['task'] as _idmllfay.TaskEndpoint).declineTask(
                    session,
                    params['workspaceId'],
                    params['taskId'],
                    params['reason'],
                  ),
        ),
        'startTask': _is.MethodConnector(
          name: 'startTask',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'taskId': _is.ParameterDescription(
              name: 'taskId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['task'] as _idmllfay.TaskEndpoint).startTask(
                    session,
                    params['workspaceId'],
                    params['taskId'],
                  ),
        ),
        'resolveTask': _is.MethodConnector(
          name: 'resolveTask',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'taskId': _is.ParameterDescription(
              name: 'taskId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['task'] as _idmllfay.TaskEndpoint).resolveTask(
                    session,
                    params['workspaceId'],
                    params['taskId'],
                    params['note'],
                  ),
        ),
      },
    );
    connectors['upload'] = _is.EndpointConnector(
      name: 'upload',
      endpoint: endpoints['upload']!,
      methodConnectors: {
        'getUploadDescription': _is.MethodConnector(
          name: 'getUploadDescription',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'byteLength': _is.ParameterDescription(
              name: 'byteLength',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['upload'] as _ik1hmt14.UploadEndpoint)
                  .getUploadDescription(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['byteLength'],
                  ),
        ),
        'verifyUpload': _is.MethodConnector(
          name: 'verifyUpload',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'path': _is.ParameterDescription(
              name: 'path',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['upload'] as _ik1hmt14.UploadEndpoint)
                  .verifyUpload(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['path'],
                  ),
        ),
        'getPhoto': _is.MethodConnector(
          name: 'getPhoto',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'index': _is.ParameterDescription(
              name: 'index',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['upload'] as _ik1hmt14.UploadEndpoint).getPhoto(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['index'],
                  ),
        ),
        'getPhotoLink': _is.MethodConnector(
          name: 'getPhotoLink',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'index': _is.ParameterDescription(
              name: 'index',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'proof': _is.ParameterDescription(
              name: 'proof',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['upload'] as _ik1hmt14.UploadEndpoint)
                  .getPhotoLink(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['index'],
                    proof: params['proof'],
                  ),
        ),
        'getProofUploadDescription': _is.MethodConnector(
          name: 'getProofUploadDescription',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'byteLength': _is.ParameterDescription(
              name: 'byteLength',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['upload'] as _ik1hmt14.UploadEndpoint)
                  .getProofUploadDescription(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['byteLength'],
                  ),
        ),
        'verifyProofUpload': _is.MethodConnector(
          name: 'verifyProofUpload',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'path': _is.ParameterDescription(
              name: 'path',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['upload'] as _ik1hmt14.UploadEndpoint)
                  .verifyProofUpload(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['path'],
                  ),
        ),
        'getProofPhoto': _is.MethodConnector(
          name: 'getProofPhoto',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'incidentId': _is.ParameterDescription(
              name: 'incidentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'index': _is.ParameterDescription(
              name: 'index',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['upload'] as _ik1hmt14.UploadEndpoint)
                  .getProofPhoto(
                    session,
                    params['workspaceId'],
                    params['incidentId'],
                    params['index'],
                  ),
        ),
      },
    );
    connectors['workspace'] = _is.EndpointConnector(
      name: 'workspace',
      endpoint: endpoints['workspace']!,
      methodConnectors: {
        'createWorkspace': _is.MethodConnector(
          name: 'createWorkspace',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'templateKey': _is.ParameterDescription(
              name: 'templateKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['workspace'] as _i9dwb32i.WorkspaceEndpoint)
                  .createWorkspace(
                    session,
                    params['name'],
                    params['templateKey'],
                  ),
        ),
        'joinWorkspace': _is.MethodConnector(
          name: 'joinWorkspace',
          params: {
            'inviteCode': _is.ParameterDescription(
              name: 'inviteCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['workspace'] as _i9dwb32i.WorkspaceEndpoint)
                  .joinWorkspace(
                    session,
                    params['inviteCode'],
                  ),
        ),
        'listMyWorkspaces': _is.MethodConnector(
          name: 'listMyWorkspaces',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['workspace'] as _i9dwb32i.WorkspaceEndpoint)
                  .listMyWorkspaces(session),
        ),
        'getWorkspace': _is.MethodConnector(
          name: 'getWorkspace',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['workspace'] as _i9dwb32i.WorkspaceEndpoint)
                  .getWorkspace(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'openWorkspace': _is.MethodConnector(
          name: 'openWorkspace',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['workspace'] as _i9dwb32i.WorkspaceEndpoint)
                  .openWorkspace(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'regenerateInviteCode': _is.MethodConnector(
          name: 'regenerateInviteCode',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['workspace'] as _i9dwb32i.WorkspaceEndpoint)
                  .regenerateInviteCode(
                    session,
                    params['workspaceId'],
                  ),
        ),
      },
    );
    connectors['workspaceStream'] = _is.EndpointConnector(
      name: 'workspaceStream',
      endpoint: endpoints['workspaceStream']!,
      methodConnectors: {
        'watchWorkspace': _is.MethodStreamConnector(
          name: 'watchWorkspace',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'since': _is.ParameterDescription(
              name: 'since',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) =>
                  (endpoints['workspaceStream']
                          as _i4q19g6k.WorkspaceStreamEndpoint)
                      .watchWorkspace(
                        session,
                        params['workspaceId'],
                        since: params['since'],
                      ),
        ),
      },
    );
  }

  @override
  _is.FutureCallDispatch? get futureCalls {
    return _isdamxl3.FutureCalls();
  }
}
