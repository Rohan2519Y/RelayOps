/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:relayops_server/src/generated/candidate.dart' as _i4qhdm4t;
import 'package:relayops_server/src/generated/incident.dart' as _ipuyf074;
import 'package:relayops_server/src/generated/member_info.dart' as _ikyce5jp;
import 'package:relayops_server/src/generated/nearby_problem.dart' as _i29e9f3p;
import 'package:relayops_server/src/generated/notice.dart' as _i0o6bu8l;
import 'package:relayops_server/src/generated/task_item.dart' as _iw162oxf;
import 'package:relayops_server/src/generated/workspace_summary.dart'
    as _ipsybhvq;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'actor_type.dart' as _i2i02hh5;
import 'analytics_summary.dart' as _imwg2wcc;
import 'availability.dart' as _iuvxt8cg;
import 'cache_clear.dart' as _ie7f62i0;
import 'candidate.dart' as _irnb9urg;
import 'category.dart' as _issw2w8j;
import 'dashboard_summary.dart' as _ijes90i9;
import 'day_count.dart' as _iq2cjjdw;
import 'future_calls_generated_models/escalation_call_check_model.dart'
    as _ih4dlh30;
import 'incident.dart' as _iy4wsyyx;
import 'incident_detail.dart' as _i99u8ngz;
import 'incident_status.dart' as _ikduxsi0;
import 'incident_support.dart' as _iqykwj6u;
import 'member_info.dart' as _i2slp771;
import 'member_role.dart' as _insyygng;
import 'named_count.dart' as _inpqfg19;
import 'nearby_problem.dart' as _i8rz880f;
import 'notice.dart' as _i8bpb14y;
import 'notice_type.dart' as _inxiikba;
import 'option.dart' as _i2sxqylm;
import 'photo_upload.dart' as _ihl17tin;
import 'priority.dart' as _isecxwh3;
import 'rate_limit.dart' as _i0oz13fr;
import 'relay_error_code.dart' as _irtukar9;
import 'relay_exception.dart' as _i52vhygr;
import 'repeat_problem.dart' as _iuppvzps;
import 'skill_def.dart' as _ikqjz5j5;
import 'task.dart' as _iwn6t6fs;
import 'task_item.dart' as _ipfn5bj7;
import 'task_status.dart' as _ic097rko;
import 'timeline_entry.dart' as _ix34kgp9;
import 'timeline_event.dart' as _iw7o5fvf;
import 'triage_source.dart' as _i68t2ij0;
import 'workspace.dart' as _io6eoug6;
import 'workspace_event.dart' as _i5az5jdc;
import 'workspace_home.dart' as _if798o26;
import 'workspace_member.dart' as _iidcmvkk;
import 'workspace_metadata.dart' as _ijidmruf;
import 'workspace_rules.dart' as _ip7wxkwm;
import 'workspace_summary.dart' as _igsz6by5;
import 'zone.dart' as _ixcxr4o1;
export 'actor_type.dart';
export 'analytics_summary.dart';
export 'availability.dart';
export 'cache_clear.dart';
export 'candidate.dart';
export 'category.dart';
export 'dashboard_summary.dart';
export 'day_count.dart';
export 'incident.dart';
export 'incident_detail.dart';
export 'incident_status.dart';
export 'incident_support.dart';
export 'member_info.dart';
export 'member_role.dart';
export 'named_count.dart';
export 'nearby_problem.dart';
export 'notice.dart';
export 'notice_type.dart';
export 'option.dart';
export 'photo_upload.dart';
export 'priority.dart';
export 'rate_limit.dart';
export 'relay_error_code.dart';
export 'relay_exception.dart';
export 'repeat_problem.dart';
export 'skill_def.dart';
export 'task.dart';
export 'task_item.dart';
export 'task_status.dart';
export 'timeline_entry.dart';
export 'timeline_event.dart';
export 'triage_source.dart';
export 'workspace.dart';
export 'workspace_event.dart';
export 'workspace_home.dart';
export 'workspace_member.dart';
export 'workspace_metadata.dart';
export 'workspace_rules.dart';
export 'workspace_summary.dart';
export 'zone.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_i2i02hh5.ActorType>,
          _is.getType<_imwg2wcc.AnalyticsSummary>,
          _is.getType<_iuvxt8cg.Availability>,
          _is.getType<_ie7f62i0.CacheClear>,
          _is.getType<_irnb9urg.Candidate>,
          _is.getType<_issw2w8j.Category>,
          _is.getType<_ijes90i9.DashboardSummary>,
          _is.getType<_iq2cjjdw.DayCount>,
          _is.getType<_ih4dlh30.EscalationCallCheckModel>,
          _is.getType<_iy4wsyyx.Incident>,
          _is.getType<_i99u8ngz.IncidentDetail>,
          _is.getType<_ikduxsi0.IncidentStatus>,
          _is.getType<_iqykwj6u.IncidentSupport>,
          _is.getType<_i2slp771.MemberInfo>,
          _is.getType<_insyygng.MemberRole>,
          _is.getType<_inpqfg19.NamedCount>,
          _is.getType<_i8rz880f.NearbyProblem>,
          _is.getType<_i8bpb14y.Notice>,
          _is.getType<_inxiikba.NoticeType>,
          _is.getType<_i2sxqylm.Option>,
          _is.getType<_ihl17tin.PhotoUpload>,
          _is.getType<_isecxwh3.Priority>,
          _is.getType<_i0oz13fr.RateLimit>,
          _is.getType<_irtukar9.RelayErrorCode>,
          _is.getType<_i52vhygr.RelayException>,
          _is.getType<_iuppvzps.RepeatProblem>,
          _is.getType<_ikqjz5j5.SkillDef>,
          _is.getType<_iwn6t6fs.Task>,
          _is.getType<_ipfn5bj7.TaskItem>,
          _is.getType<_ic097rko.TaskStatus>,
          _is.getType<_ix34kgp9.TimelineEntry>,
          _is.getType<_iw7o5fvf.TimelineEvent>,
          _is.getType<_i68t2ij0.TriageSource>,
          _is.getType<_io6eoug6.Workspace>,
          _is.getType<_i5az5jdc.WorkspaceEvent>,
          _is.getType<_if798o26.WorkspaceHome>,
          _is.getType<_iidcmvkk.WorkspaceMember>,
          _is.getType<_ijidmruf.WorkspaceMetadata>,
          _is.getType<_ip7wxkwm.WorkspaceRules>,
          _is.getType<_igsz6by5.WorkspaceSummary>,
          _is.getType<_ixcxr4o1.Zone>,
          _is.getType<_i2i02hh5.ActorType?>,
          _is.getType<_imwg2wcc.AnalyticsSummary?>,
          _is.getType<_iuvxt8cg.Availability?>,
          _is.getType<_ie7f62i0.CacheClear?>,
          _is.getType<_irnb9urg.Candidate?>,
          _is.getType<_issw2w8j.Category?>,
          _is.getType<_ijes90i9.DashboardSummary?>,
          _is.getType<_iq2cjjdw.DayCount?>,
          _is.getType<_ih4dlh30.EscalationCallCheckModel?>,
          _is.getType<_iy4wsyyx.Incident?>,
          _is.getType<_i99u8ngz.IncidentDetail?>,
          _is.getType<_ikduxsi0.IncidentStatus?>,
          _is.getType<_iqykwj6u.IncidentSupport?>,
          _is.getType<_i2slp771.MemberInfo?>,
          _is.getType<_insyygng.MemberRole?>,
          _is.getType<_inpqfg19.NamedCount?>,
          _is.getType<_i8rz880f.NearbyProblem?>,
          _is.getType<_i8bpb14y.Notice?>,
          _is.getType<_inxiikba.NoticeType?>,
          _is.getType<_i2sxqylm.Option?>,
          _is.getType<_ihl17tin.PhotoUpload?>,
          _is.getType<_isecxwh3.Priority?>,
          _is.getType<_i0oz13fr.RateLimit?>,
          _is.getType<_irtukar9.RelayErrorCode?>,
          _is.getType<_i52vhygr.RelayException?>,
          _is.getType<_iuppvzps.RepeatProblem?>,
          _is.getType<_ikqjz5j5.SkillDef?>,
          _is.getType<_iwn6t6fs.Task?>,
          _is.getType<_ipfn5bj7.TaskItem?>,
          _is.getType<_ic097rko.TaskStatus?>,
          _is.getType<_ix34kgp9.TimelineEntry?>,
          _is.getType<_iw7o5fvf.TimelineEvent?>,
          _is.getType<_i68t2ij0.TriageSource?>,
          _is.getType<_io6eoug6.Workspace?>,
          _is.getType<_i5az5jdc.WorkspaceEvent?>,
          _is.getType<_if798o26.WorkspaceHome?>,
          _is.getType<_iidcmvkk.WorkspaceMember?>,
          _is.getType<_ijidmruf.WorkspaceMetadata?>,
          _is.getType<_ip7wxkwm.WorkspaceRules?>,
          _is.getType<_igsz6by5.WorkspaceSummary?>,
          _is.getType<_ixcxr4o1.Zone?>,
          _is.getType<List<_iq2cjjdw.DayCount>>,
          _is.getType<List<_inpqfg19.NamedCount>>,
          _is.getType<List<_iuppvzps.RepeatProblem>>,
          _is.getType<List<String>>,
          _is.getType<List<_ix34kgp9.TimelineEntry>>,
          _is.getType<List<_i8bpb14y.Notice>>,
          _is.getType<List<_i8bpb14y.Notice>?>,
          _is.getType<List<_iy4wsyyx.Incident>>,
          _is.getType<List<_iy4wsyyx.Incident>?>,
          _is.getType<List<_ipfn5bj7.TaskItem>>,
          _is.getType<List<_ipfn5bj7.TaskItem>?>,
          _is.getType<List<String>?>,
          _is.getType<List<_i2sxqylm.Option>>,
          _is.getType<List<_issw2w8j.Category>>,
          _is.getType<List<_ixcxr4o1.Zone>>,
          _is.getType<List<_ikqjz5j5.SkillDef>>,
          _is.getType<List<_i4qhdm4t.Candidate>>,
          _is.getType<List<String>>,
          _is.getType<List<_ipuyf074.Incident>>,
          _is.getType<List<_i29e9f3p.NearbyProblem>>,
          _is.getType<List<_ikyce5jp.MemberInfo>>,
          _is.getType<List<_i0o6bu8l.Notice>>,
          _is.getType<List<_iw162oxf.TaskItem>>,
          _is.getType<List<_ipsybhvq.WorkspaceSummary>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'ActorType',
          'AnalyticsSummary',
          'Availability',
          'CacheClear',
          'Candidate',
          'Category',
          'DashboardSummary',
          'DayCount',
          'EscalationCallCheckModel',
          'Incident',
          'IncidentDetail',
          'IncidentStatus',
          'IncidentSupport',
          'MemberInfo',
          'MemberRole',
          'NamedCount',
          'NearbyProblem',
          'Notice',
          'NoticeType',
          'Option',
          'PhotoUpload',
          'Priority',
          'RateLimit',
          'RelayErrorCode',
          'RelayException',
          'RepeatProblem',
          'SkillDef',
          'Task',
          'TaskItem',
          'TaskStatus',
          'TimelineEntry',
          'TimelineEvent',
          'TriageSource',
          'Workspace',
          'WorkspaceEvent',
          'WorkspaceHome',
          'WorkspaceMember',
          'WorkspaceMetadata',
          'WorkspaceRules',
          'WorkspaceSummary',
          'Zone',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'category',
      dartName: 'Category',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'key',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'label',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'defaultPriority',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:Priority',
        ),
        _isp.ColumnDefinition(
          name: 'defaultSkills',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'isActive',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'category_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'category_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'key',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'incident',
      dartName: 'Incident',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reporterMemberId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'rawText',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'categoryKey',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'priority',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:Priority',
          columnDefault: '\'medium\'',
        ),
        _isp.ColumnDefinition(
          name: 'summary',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'requiredSkills',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'zoneName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:IncidentStatus',
          columnDefault: '\'reported\'',
        ),
        _isp.ColumnDefinition(
          name: 'duplicateOfId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'duplicateCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'supportCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'rating',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'triageSource',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:TriageSource?',
        ),
        _isp.ColumnDefinition(
          name: 'photoUrls',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'assignedMemberId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'needsManualAssignment',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'sweeperRetryCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'resolvedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'verifiedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'dueAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'overdueAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'incident_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'incident_fk_1',
          columns: ['reporterMemberId'],
          referenceTable: 'workspace_member',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'incident_fk_2',
          columns: ['assignedMemberId'],
          referenceTable: 'workspace_member',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'incident_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'incident_duplicate_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'zoneName',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'categoryKey',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'incident_ws_id_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'incident_reporter_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'reporterMemberId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'incident_updated_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'updatedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'incident_sweep_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'incident_due_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'dueAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'incident_support',
      dartName: 'IncidentSupport',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'incidentId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'memberId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'incident_support_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'incident_support_fk_1',
          columns: ['incidentId'],
          referenceTable: 'incident',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'incident_support_once_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'incidentId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'memberId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'notice',
      dartName: 'Notice',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'memberId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'incidentId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:NoticeType',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'actorName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'detail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isRead',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'canOpen',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'notice_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'notice_fk_1',
          columns: ['incidentId'],
          referenceTable: 'incident',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'notice_member_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'memberId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'notice_unread_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'memberId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'isRead',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'notice_incident_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'incidentId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'notice_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'rate_limit',
      dartName: 'RateLimit',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'key',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'hits',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'resetsAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'rate_limit_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'key',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'rate_limit_resets_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'resetsAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'skill_def',
      dartName: 'SkillDef',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'key',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'label',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'skill_def_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'skill_def_key_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'key',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'task',
      dartName: 'Task',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'incidentId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'assigneeMemberId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'assignedByMemberId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'assignmentScore',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:TaskStatus',
          columnDefault: '\'pending\'',
        ),
        _isp.ColumnDefinition(
          name: 'assignedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'acceptedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'startedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'completedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'acceptDeadline',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'proofPhotoUrls',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'resolutionNote',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'attempt',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'task_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'task_fk_1',
          columns: ['incidentId'],
          referenceTable: 'incident',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'task_fk_2',
          columns: ['assigneeMemberId'],
          referenceTable: 'workspace_member',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'task_fk_3',
          columns: ['assignedByMemberId'],
          referenceTable: 'workspace_member',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'task_assignee_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'assigneeMemberId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'task_incident_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'incidentId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'task_ws_id_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'timeline_event',
      dartName: 'TimelineEvent',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'incidentId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'actorMemberId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'actorType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ActorType',
        ),
        _isp.ColumnDefinition(
          name: 'fromStatus',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:IncidentStatus?',
        ),
        _isp.ColumnDefinition(
          name: 'toStatus',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:IncidentStatus?',
        ),
        _isp.ColumnDefinition(
          name: 'eventType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'message',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'metadata',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'timeline_event_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'timeline_event_fk_1',
          columns: ['incidentId'],
          referenceTable: 'incident',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'timeline_event_fk_2',
          columns: ['actorMemberId'],
          referenceTable: 'workspace_member',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'timeline_incident_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'incidentId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'workspace',
      dartName: 'Workspace',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'inviteCode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'templateKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdByUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'demoResetAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'workspace_invite_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'inviteCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'workspace_member',
      dartName: 'WorkspaceMember',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'displayName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MemberRole',
        ),
        _isp.ColumnDefinition(
          name: 'availability',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:Availability',
          columnDefault: '\'offline\'',
        ),
        _isp.ColumnDefinition(
          name: 'skills',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'zone',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'activeTaskCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'joinedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'workspace_member_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'workspace_member_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'workspace_member_auth_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'workspace_member_ws_id_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'zone',
      dartName: 'Zone',
      schema: 'public',
      module: 'relayops',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isActive',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'zone_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'zone_name_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2i02hh5.ActorType) {
      return _i2i02hh5.ActorType.fromJson(data) as T;
    }
    if (t == _imwg2wcc.AnalyticsSummary) {
      return _imwg2wcc.AnalyticsSummary.fromJson(data) as T;
    }
    if (t == _iuvxt8cg.Availability) {
      return _iuvxt8cg.Availability.fromJson(data) as T;
    }
    if (t == _ie7f62i0.CacheClear) {
      return _ie7f62i0.CacheClear.fromJson(data) as T;
    }
    if (t == _irnb9urg.Candidate) {
      return _irnb9urg.Candidate.fromJson(data) as T;
    }
    if (t == _issw2w8j.Category) {
      return _issw2w8j.Category.fromJson(data) as T;
    }
    if (t == _ijes90i9.DashboardSummary) {
      return _ijes90i9.DashboardSummary.fromJson(data) as T;
    }
    if (t == _iq2cjjdw.DayCount) {
      return _iq2cjjdw.DayCount.fromJson(data) as T;
    }
    if (t == _ih4dlh30.EscalationCallCheckModel) {
      return _ih4dlh30.EscalationCallCheckModel.fromJson(data) as T;
    }
    if (t == _iy4wsyyx.Incident) {
      return _iy4wsyyx.Incident.fromJson(data) as T;
    }
    if (t == _i99u8ngz.IncidentDetail) {
      return _i99u8ngz.IncidentDetail.fromJson(data) as T;
    }
    if (t == _ikduxsi0.IncidentStatus) {
      return _ikduxsi0.IncidentStatus.fromJson(data) as T;
    }
    if (t == _iqykwj6u.IncidentSupport) {
      return _iqykwj6u.IncidentSupport.fromJson(data) as T;
    }
    if (t == _i2slp771.MemberInfo) {
      return _i2slp771.MemberInfo.fromJson(data) as T;
    }
    if (t == _insyygng.MemberRole) {
      return _insyygng.MemberRole.fromJson(data) as T;
    }
    if (t == _inpqfg19.NamedCount) {
      return _inpqfg19.NamedCount.fromJson(data) as T;
    }
    if (t == _i8rz880f.NearbyProblem) {
      return _i8rz880f.NearbyProblem.fromJson(data) as T;
    }
    if (t == _i8bpb14y.Notice) {
      return _i8bpb14y.Notice.fromJson(data) as T;
    }
    if (t == _inxiikba.NoticeType) {
      return _inxiikba.NoticeType.fromJson(data) as T;
    }
    if (t == _i2sxqylm.Option) {
      return _i2sxqylm.Option.fromJson(data) as T;
    }
    if (t == _ihl17tin.PhotoUpload) {
      return _ihl17tin.PhotoUpload.fromJson(data) as T;
    }
    if (t == _isecxwh3.Priority) {
      return _isecxwh3.Priority.fromJson(data) as T;
    }
    if (t == _i0oz13fr.RateLimit) {
      return _i0oz13fr.RateLimit.fromJson(data) as T;
    }
    if (t == _irtukar9.RelayErrorCode) {
      return _irtukar9.RelayErrorCode.fromJson(data) as T;
    }
    if (t == _i52vhygr.RelayException) {
      return _i52vhygr.RelayException.fromJson(data) as T;
    }
    if (t == _iuppvzps.RepeatProblem) {
      return _iuppvzps.RepeatProblem.fromJson(data) as T;
    }
    if (t == _ikqjz5j5.SkillDef) {
      return _ikqjz5j5.SkillDef.fromJson(data) as T;
    }
    if (t == _iwn6t6fs.Task) {
      return _iwn6t6fs.Task.fromJson(data) as T;
    }
    if (t == _ipfn5bj7.TaskItem) {
      return _ipfn5bj7.TaskItem.fromJson(data) as T;
    }
    if (t == _ic097rko.TaskStatus) {
      return _ic097rko.TaskStatus.fromJson(data) as T;
    }
    if (t == _ix34kgp9.TimelineEntry) {
      return _ix34kgp9.TimelineEntry.fromJson(data) as T;
    }
    if (t == _iw7o5fvf.TimelineEvent) {
      return _iw7o5fvf.TimelineEvent.fromJson(data) as T;
    }
    if (t == _i68t2ij0.TriageSource) {
      return _i68t2ij0.TriageSource.fromJson(data) as T;
    }
    if (t == _io6eoug6.Workspace) {
      return _io6eoug6.Workspace.fromJson(data) as T;
    }
    if (t == _i5az5jdc.WorkspaceEvent) {
      return _i5az5jdc.WorkspaceEvent.fromJson(data) as T;
    }
    if (t == _if798o26.WorkspaceHome) {
      return _if798o26.WorkspaceHome.fromJson(data) as T;
    }
    if (t == _iidcmvkk.WorkspaceMember) {
      return _iidcmvkk.WorkspaceMember.fromJson(data) as T;
    }
    if (t == _ijidmruf.WorkspaceMetadata) {
      return _ijidmruf.WorkspaceMetadata.fromJson(data) as T;
    }
    if (t == _ip7wxkwm.WorkspaceRules) {
      return _ip7wxkwm.WorkspaceRules.fromJson(data) as T;
    }
    if (t == _igsz6by5.WorkspaceSummary) {
      return _igsz6by5.WorkspaceSummary.fromJson(data) as T;
    }
    if (t == _ixcxr4o1.Zone) {
      return _ixcxr4o1.Zone.fromJson(data) as T;
    }
    if (t == _is.getType<_i2i02hh5.ActorType?>()) {
      return (data != null ? _i2i02hh5.ActorType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imwg2wcc.AnalyticsSummary?>()) {
      return (data != null ? _imwg2wcc.AnalyticsSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iuvxt8cg.Availability?>()) {
      return (data != null ? _iuvxt8cg.Availability.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ie7f62i0.CacheClear?>()) {
      return (data != null ? _ie7f62i0.CacheClear.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_irnb9urg.Candidate?>()) {
      return (data != null ? _irnb9urg.Candidate.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_issw2w8j.Category?>()) {
      return (data != null ? _issw2w8j.Category.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ijes90i9.DashboardSummary?>()) {
      return (data != null ? _ijes90i9.DashboardSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iq2cjjdw.DayCount?>()) {
      return (data != null ? _iq2cjjdw.DayCount.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ih4dlh30.EscalationCallCheckModel?>()) {
      return (data != null
              ? _ih4dlh30.EscalationCallCheckModel.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iy4wsyyx.Incident?>()) {
      return (data != null ? _iy4wsyyx.Incident.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i99u8ngz.IncidentDetail?>()) {
      return (data != null ? _i99u8ngz.IncidentDetail.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ikduxsi0.IncidentStatus?>()) {
      return (data != null ? _ikduxsi0.IncidentStatus.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iqykwj6u.IncidentSupport?>()) {
      return (data != null ? _iqykwj6u.IncidentSupport.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i2slp771.MemberInfo?>()) {
      return (data != null ? _i2slp771.MemberInfo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_insyygng.MemberRole?>()) {
      return (data != null ? _insyygng.MemberRole.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_inpqfg19.NamedCount?>()) {
      return (data != null ? _inpqfg19.NamedCount.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i8rz880f.NearbyProblem?>()) {
      return (data != null ? _i8rz880f.NearbyProblem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8bpb14y.Notice?>()) {
      return (data != null ? _i8bpb14y.Notice.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_inxiikba.NoticeType?>()) {
      return (data != null ? _inxiikba.NoticeType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2sxqylm.Option?>()) {
      return (data != null ? _i2sxqylm.Option.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihl17tin.PhotoUpload?>()) {
      return (data != null ? _ihl17tin.PhotoUpload.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_isecxwh3.Priority?>()) {
      return (data != null ? _isecxwh3.Priority.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0oz13fr.RateLimit?>()) {
      return (data != null ? _i0oz13fr.RateLimit.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_irtukar9.RelayErrorCode?>()) {
      return (data != null ? _irtukar9.RelayErrorCode.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i52vhygr.RelayException?>()) {
      return (data != null ? _i52vhygr.RelayException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iuppvzps.RepeatProblem?>()) {
      return (data != null ? _iuppvzps.RepeatProblem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ikqjz5j5.SkillDef?>()) {
      return (data != null ? _ikqjz5j5.SkillDef.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iwn6t6fs.Task?>()) {
      return (data != null ? _iwn6t6fs.Task.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ipfn5bj7.TaskItem?>()) {
      return (data != null ? _ipfn5bj7.TaskItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ic097rko.TaskStatus?>()) {
      return (data != null ? _ic097rko.TaskStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ix34kgp9.TimelineEntry?>()) {
      return (data != null ? _ix34kgp9.TimelineEntry.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iw7o5fvf.TimelineEvent?>()) {
      return (data != null ? _iw7o5fvf.TimelineEvent.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i68t2ij0.TriageSource?>()) {
      return (data != null ? _i68t2ij0.TriageSource.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_io6eoug6.Workspace?>()) {
      return (data != null ? _io6eoug6.Workspace.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5az5jdc.WorkspaceEvent?>()) {
      return (data != null ? _i5az5jdc.WorkspaceEvent.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_if798o26.WorkspaceHome?>()) {
      return (data != null ? _if798o26.WorkspaceHome.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iidcmvkk.WorkspaceMember?>()) {
      return (data != null ? _iidcmvkk.WorkspaceMember.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ijidmruf.WorkspaceMetadata?>()) {
      return (data != null ? _ijidmruf.WorkspaceMetadata.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ip7wxkwm.WorkspaceRules?>()) {
      return (data != null ? _ip7wxkwm.WorkspaceRules.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_igsz6by5.WorkspaceSummary?>()) {
      return (data != null ? _igsz6by5.WorkspaceSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ixcxr4o1.Zone?>()) {
      return (data != null ? _ixcxr4o1.Zone.fromJson(data) : null) as T;
    }
    if (t == List<_iq2cjjdw.DayCount>) {
      return (data as List)
              .map((e) => deserialize<_iq2cjjdw.DayCount>(e))
              .toList()
          as T;
    }
    if (t == List<_inpqfg19.NamedCount>) {
      return (data as List)
              .map((e) => deserialize<_inpqfg19.NamedCount>(e))
              .toList()
          as T;
    }
    if (t == List<_iuppvzps.RepeatProblem>) {
      return (data as List)
              .map((e) => deserialize<_iuppvzps.RepeatProblem>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ix34kgp9.TimelineEntry>) {
      return (data as List)
              .map((e) => deserialize<_ix34kgp9.TimelineEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i8bpb14y.Notice>) {
      return (data as List)
              .map((e) => deserialize<_i8bpb14y.Notice>(e))
              .toList()
          as T;
    }
    if (t == _is.getType<List<_i8bpb14y.Notice>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i8bpb14y.Notice>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iy4wsyyx.Incident>) {
      return (data as List)
              .map((e) => deserialize<_iy4wsyyx.Incident>(e))
              .toList()
          as T;
    }
    if (t == _is.getType<List<_iy4wsyyx.Incident>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iy4wsyyx.Incident>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ipfn5bj7.TaskItem>) {
      return (data as List)
              .map((e) => deserialize<_ipfn5bj7.TaskItem>(e))
              .toList()
          as T;
    }
    if (t == _is.getType<List<_ipfn5bj7.TaskItem>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ipfn5bj7.TaskItem>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _is.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i2sxqylm.Option>) {
      return (data as List)
              .map((e) => deserialize<_i2sxqylm.Option>(e))
              .toList()
          as T;
    }
    if (t == List<_issw2w8j.Category>) {
      return (data as List)
              .map((e) => deserialize<_issw2w8j.Category>(e))
              .toList()
          as T;
    }
    if (t == List<_ixcxr4o1.Zone>) {
      return (data as List).map((e) => deserialize<_ixcxr4o1.Zone>(e)).toList()
          as T;
    }
    if (t == List<_ikqjz5j5.SkillDef>) {
      return (data as List)
              .map((e) => deserialize<_ikqjz5j5.SkillDef>(e))
              .toList()
          as T;
    }
    if (t == List<_i4qhdm4t.Candidate>) {
      return (data as List)
              .map((e) => deserialize<_i4qhdm4t.Candidate>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ipuyf074.Incident>) {
      return (data as List)
              .map((e) => deserialize<_ipuyf074.Incident>(e))
              .toList()
          as T;
    }
    if (t == List<_i29e9f3p.NearbyProblem>) {
      return (data as List)
              .map((e) => deserialize<_i29e9f3p.NearbyProblem>(e))
              .toList()
          as T;
    }
    if (t == List<_ikyce5jp.MemberInfo>) {
      return (data as List)
              .map((e) => deserialize<_ikyce5jp.MemberInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i0o6bu8l.Notice>) {
      return (data as List)
              .map((e) => deserialize<_i0o6bu8l.Notice>(e))
              .toList()
          as T;
    }
    if (t == List<_iw162oxf.TaskItem>) {
      return (data as List)
              .map((e) => deserialize<_iw162oxf.TaskItem>(e))
              .toList()
          as T;
    }
    if (t == List<_ipsybhvq.WorkspaceSummary>) {
      return (data as List)
              .map((e) => deserialize<_ipsybhvq.WorkspaceSummary>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2i02hh5.ActorType => 'ActorType',
      _imwg2wcc.AnalyticsSummary => 'AnalyticsSummary',
      _iuvxt8cg.Availability => 'Availability',
      _ie7f62i0.CacheClear => 'CacheClear',
      _irnb9urg.Candidate => 'Candidate',
      _issw2w8j.Category => 'Category',
      _ijes90i9.DashboardSummary => 'DashboardSummary',
      _iq2cjjdw.DayCount => 'DayCount',
      _ih4dlh30.EscalationCallCheckModel => 'EscalationCallCheckModel',
      _iy4wsyyx.Incident => 'Incident',
      _i99u8ngz.IncidentDetail => 'IncidentDetail',
      _ikduxsi0.IncidentStatus => 'IncidentStatus',
      _iqykwj6u.IncidentSupport => 'IncidentSupport',
      _i2slp771.MemberInfo => 'MemberInfo',
      _insyygng.MemberRole => 'MemberRole',
      _inpqfg19.NamedCount => 'NamedCount',
      _i8rz880f.NearbyProblem => 'NearbyProblem',
      _i8bpb14y.Notice => 'Notice',
      _inxiikba.NoticeType => 'NoticeType',
      _i2sxqylm.Option => 'Option',
      _ihl17tin.PhotoUpload => 'PhotoUpload',
      _isecxwh3.Priority => 'Priority',
      _i0oz13fr.RateLimit => 'RateLimit',
      _irtukar9.RelayErrorCode => 'RelayErrorCode',
      _i52vhygr.RelayException => 'RelayException',
      _iuppvzps.RepeatProblem => 'RepeatProblem',
      _ikqjz5j5.SkillDef => 'SkillDef',
      _iwn6t6fs.Task => 'Task',
      _ipfn5bj7.TaskItem => 'TaskItem',
      _ic097rko.TaskStatus => 'TaskStatus',
      _ix34kgp9.TimelineEntry => 'TimelineEntry',
      _iw7o5fvf.TimelineEvent => 'TimelineEvent',
      _i68t2ij0.TriageSource => 'TriageSource',
      _io6eoug6.Workspace => 'Workspace',
      _i5az5jdc.WorkspaceEvent => 'WorkspaceEvent',
      _if798o26.WorkspaceHome => 'WorkspaceHome',
      _iidcmvkk.WorkspaceMember => 'WorkspaceMember',
      _ijidmruf.WorkspaceMetadata => 'WorkspaceMetadata',
      _ip7wxkwm.WorkspaceRules => 'WorkspaceRules',
      _igsz6by5.WorkspaceSummary => 'WorkspaceSummary',
      _ixcxr4o1.Zone => 'Zone',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('relayops.', '');
    }

    switch (data) {
      case _i2i02hh5.ActorType():
        return 'ActorType';
      case _imwg2wcc.AnalyticsSummary():
        return 'AnalyticsSummary';
      case _iuvxt8cg.Availability():
        return 'Availability';
      case _ie7f62i0.CacheClear():
        return 'CacheClear';
      case _irnb9urg.Candidate():
        return 'Candidate';
      case _issw2w8j.Category():
        return 'Category';
      case _ijes90i9.DashboardSummary():
        return 'DashboardSummary';
      case _iq2cjjdw.DayCount():
        return 'DayCount';
      case _ih4dlh30.EscalationCallCheckModel():
        return 'EscalationCallCheckModel';
      case _iy4wsyyx.Incident():
        return 'Incident';
      case _i99u8ngz.IncidentDetail():
        return 'IncidentDetail';
      case _ikduxsi0.IncidentStatus():
        return 'IncidentStatus';
      case _iqykwj6u.IncidentSupport():
        return 'IncidentSupport';
      case _i2slp771.MemberInfo():
        return 'MemberInfo';
      case _insyygng.MemberRole():
        return 'MemberRole';
      case _inpqfg19.NamedCount():
        return 'NamedCount';
      case _i8rz880f.NearbyProblem():
        return 'NearbyProblem';
      case _i8bpb14y.Notice():
        return 'Notice';
      case _inxiikba.NoticeType():
        return 'NoticeType';
      case _i2sxqylm.Option():
        return 'Option';
      case _ihl17tin.PhotoUpload():
        return 'PhotoUpload';
      case _isecxwh3.Priority():
        return 'Priority';
      case _i0oz13fr.RateLimit():
        return 'RateLimit';
      case _irtukar9.RelayErrorCode():
        return 'RelayErrorCode';
      case _i52vhygr.RelayException():
        return 'RelayException';
      case _iuppvzps.RepeatProblem():
        return 'RepeatProblem';
      case _ikqjz5j5.SkillDef():
        return 'SkillDef';
      case _iwn6t6fs.Task():
        return 'Task';
      case _ipfn5bj7.TaskItem():
        return 'TaskItem';
      case _ic097rko.TaskStatus():
        return 'TaskStatus';
      case _ix34kgp9.TimelineEntry():
        return 'TimelineEntry';
      case _iw7o5fvf.TimelineEvent():
        return 'TimelineEvent';
      case _i68t2ij0.TriageSource():
        return 'TriageSource';
      case _io6eoug6.Workspace():
        return 'Workspace';
      case _i5az5jdc.WorkspaceEvent():
        return 'WorkspaceEvent';
      case _if798o26.WorkspaceHome():
        return 'WorkspaceHome';
      case _iidcmvkk.WorkspaceMember():
        return 'WorkspaceMember';
      case _ijidmruf.WorkspaceMetadata():
        return 'WorkspaceMetadata';
      case _ip7wxkwm.WorkspaceRules():
        return 'WorkspaceRules';
      case _igsz6by5.WorkspaceSummary():
        return 'WorkspaceSummary';
      case _ixcxr4o1.Zone():
        return 'Zone';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ActorType') {
      return deserialize<_i2i02hh5.ActorType>(data['data']);
    }
    if (dataClassName == 'AnalyticsSummary') {
      return deserialize<_imwg2wcc.AnalyticsSummary>(data['data']);
    }
    if (dataClassName == 'Availability') {
      return deserialize<_iuvxt8cg.Availability>(data['data']);
    }
    if (dataClassName == 'CacheClear') {
      return deserialize<_ie7f62i0.CacheClear>(data['data']);
    }
    if (dataClassName == 'Candidate') {
      return deserialize<_irnb9urg.Candidate>(data['data']);
    }
    if (dataClassName == 'Category') {
      return deserialize<_issw2w8j.Category>(data['data']);
    }
    if (dataClassName == 'DashboardSummary') {
      return deserialize<_ijes90i9.DashboardSummary>(data['data']);
    }
    if (dataClassName == 'DayCount') {
      return deserialize<_iq2cjjdw.DayCount>(data['data']);
    }
    if (dataClassName == 'EscalationCallCheckModel') {
      return deserialize<_ih4dlh30.EscalationCallCheckModel>(data['data']);
    }
    if (dataClassName == 'Incident') {
      return deserialize<_iy4wsyyx.Incident>(data['data']);
    }
    if (dataClassName == 'IncidentDetail') {
      return deserialize<_i99u8ngz.IncidentDetail>(data['data']);
    }
    if (dataClassName == 'IncidentStatus') {
      return deserialize<_ikduxsi0.IncidentStatus>(data['data']);
    }
    if (dataClassName == 'IncidentSupport') {
      return deserialize<_iqykwj6u.IncidentSupport>(data['data']);
    }
    if (dataClassName == 'MemberInfo') {
      return deserialize<_i2slp771.MemberInfo>(data['data']);
    }
    if (dataClassName == 'MemberRole') {
      return deserialize<_insyygng.MemberRole>(data['data']);
    }
    if (dataClassName == 'NamedCount') {
      return deserialize<_inpqfg19.NamedCount>(data['data']);
    }
    if (dataClassName == 'NearbyProblem') {
      return deserialize<_i8rz880f.NearbyProblem>(data['data']);
    }
    if (dataClassName == 'Notice') {
      return deserialize<_i8bpb14y.Notice>(data['data']);
    }
    if (dataClassName == 'NoticeType') {
      return deserialize<_inxiikba.NoticeType>(data['data']);
    }
    if (dataClassName == 'Option') {
      return deserialize<_i2sxqylm.Option>(data['data']);
    }
    if (dataClassName == 'PhotoUpload') {
      return deserialize<_ihl17tin.PhotoUpload>(data['data']);
    }
    if (dataClassName == 'Priority') {
      return deserialize<_isecxwh3.Priority>(data['data']);
    }
    if (dataClassName == 'RateLimit') {
      return deserialize<_i0oz13fr.RateLimit>(data['data']);
    }
    if (dataClassName == 'RelayErrorCode') {
      return deserialize<_irtukar9.RelayErrorCode>(data['data']);
    }
    if (dataClassName == 'RelayException') {
      return deserialize<_i52vhygr.RelayException>(data['data']);
    }
    if (dataClassName == 'RepeatProblem') {
      return deserialize<_iuppvzps.RepeatProblem>(data['data']);
    }
    if (dataClassName == 'SkillDef') {
      return deserialize<_ikqjz5j5.SkillDef>(data['data']);
    }
    if (dataClassName == 'Task') {
      return deserialize<_iwn6t6fs.Task>(data['data']);
    }
    if (dataClassName == 'TaskItem') {
      return deserialize<_ipfn5bj7.TaskItem>(data['data']);
    }
    if (dataClassName == 'TaskStatus') {
      return deserialize<_ic097rko.TaskStatus>(data['data']);
    }
    if (dataClassName == 'TimelineEntry') {
      return deserialize<_ix34kgp9.TimelineEntry>(data['data']);
    }
    if (dataClassName == 'TimelineEvent') {
      return deserialize<_iw7o5fvf.TimelineEvent>(data['data']);
    }
    if (dataClassName == 'TriageSource') {
      return deserialize<_i68t2ij0.TriageSource>(data['data']);
    }
    if (dataClassName == 'Workspace') {
      return deserialize<_io6eoug6.Workspace>(data['data']);
    }
    if (dataClassName == 'WorkspaceEvent') {
      return deserialize<_i5az5jdc.WorkspaceEvent>(data['data']);
    }
    if (dataClassName == 'WorkspaceHome') {
      return deserialize<_if798o26.WorkspaceHome>(data['data']);
    }
    if (dataClassName == 'WorkspaceMember') {
      return deserialize<_iidcmvkk.WorkspaceMember>(data['data']);
    }
    if (dataClassName == 'WorkspaceMetadata') {
      return deserialize<_ijidmruf.WorkspaceMetadata>(data['data']);
    }
    if (dataClassName == 'WorkspaceRules') {
      return deserialize<_ip7wxkwm.WorkspaceRules>(data['data']);
    }
    if (dataClassName == 'WorkspaceSummary') {
      return deserialize<_igsz6by5.WorkspaceSummary>(data['data']);
    }
    if (dataClassName == 'Zone') {
      return deserialize<_ixcxr4o1.Zone>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('relayops', this);
    _iacs.Protocol().registerHostProtocol('relayops', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _issw2w8j.Category:
        return _issw2w8j.Category.t;
      case _iy4wsyyx.Incident:
        return _iy4wsyyx.Incident.t;
      case _iqykwj6u.IncidentSupport:
        return _iqykwj6u.IncidentSupport.t;
      case _i8bpb14y.Notice:
        return _i8bpb14y.Notice.t;
      case _i0oz13fr.RateLimit:
        return _i0oz13fr.RateLimit.t;
      case _ikqjz5j5.SkillDef:
        return _ikqjz5j5.SkillDef.t;
      case _iwn6t6fs.Task:
        return _iwn6t6fs.Task.t;
      case _iw7o5fvf.TimelineEvent:
        return _iw7o5fvf.TimelineEvent.t;
      case _io6eoug6.Workspace:
        return _io6eoug6.Workspace.t;
      case _iidcmvkk.WorkspaceMember:
        return _iidcmvkk.WorkspaceMember.t;
      case _ixcxr4o1.Zone:
        return _ixcxr4o1.Zone.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'relayops';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
