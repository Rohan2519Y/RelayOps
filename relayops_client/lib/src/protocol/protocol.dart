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
import 'package:relayops_client/src/protocol/candidate.dart' as _i4ygw5nf;
import 'package:relayops_client/src/protocol/incident.dart' as _iu7lm516;
import 'package:relayops_client/src/protocol/member_info.dart' as _i48s47e0;
import 'package:relayops_client/src/protocol/nearby_problem.dart' as _i1gkmhlh;
import 'package:relayops_client/src/protocol/notice.dart' as _id26j3wj;
import 'package:relayops_client/src/protocol/task_item.dart' as _ijwqd4yo;
import 'package:relayops_client/src/protocol/workspace_summary.dart'
    as _ivvs83jj;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'actor_type.dart' as _i2i02hh5;
import 'analytics_summary.dart' as _imwg2wcc;
import 'availability.dart' as _iuvxt8cg;
import 'candidate.dart' as _irnb9urg;
import 'category.dart' as _issw2w8j;
import 'dashboard_summary.dart' as _ijes90i9;
import 'day_count.dart' as _iq2cjjdw;
import 'incident.dart' as _iy4wsyyx;
import 'incident_detail.dart' as _i99u8ngz;
import 'incident_status.dart' as _ikduxsi0;
import 'member_info.dart' as _i2slp771;
import 'member_role.dart' as _insyygng;
import 'named_count.dart' as _inpqfg19;
import 'nearby_problem.dart' as _i8rz880f;
import 'notice.dart' as _i8bpb14y;
import 'notice_type.dart' as _inxiikba;
import 'option.dart' as _i2sxqylm;
import 'photo_upload.dart' as _ihl17tin;
import 'priority.dart' as _isecxwh3;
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
import 'workspace_event.dart' as _i5az5jdc;
import 'workspace_home.dart' as _if798o26;
import 'workspace_member.dart' as _iidcmvkk;
import 'workspace_metadata.dart' as _ijidmruf;
import 'workspace_summary.dart' as _igsz6by5;
import 'zone.dart' as _ixcxr4o1;
export 'actor_type.dart';
export 'analytics_summary.dart';
export 'availability.dart';
export 'candidate.dart';
export 'category.dart';
export 'dashboard_summary.dart';
export 'day_count.dart';
export 'incident.dart';
export 'incident_detail.dart';
export 'incident_status.dart';
export 'member_info.dart';
export 'member_role.dart';
export 'named_count.dart';
export 'nearby_problem.dart';
export 'notice.dart';
export 'notice_type.dart';
export 'option.dart';
export 'photo_upload.dart';
export 'priority.dart';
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
export 'workspace_event.dart';
export 'workspace_home.dart';
export 'workspace_member.dart';
export 'workspace_metadata.dart';
export 'workspace_summary.dart';
export 'zone.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_i2i02hh5.ActorType>,
          _isc.getType<_imwg2wcc.AnalyticsSummary>,
          _isc.getType<_iuvxt8cg.Availability>,
          _isc.getType<_irnb9urg.Candidate>,
          _isc.getType<_issw2w8j.Category>,
          _isc.getType<_ijes90i9.DashboardSummary>,
          _isc.getType<_iq2cjjdw.DayCount>,
          _isc.getType<_iy4wsyyx.Incident>,
          _isc.getType<_i99u8ngz.IncidentDetail>,
          _isc.getType<_ikduxsi0.IncidentStatus>,
          _isc.getType<_i2slp771.MemberInfo>,
          _isc.getType<_insyygng.MemberRole>,
          _isc.getType<_inpqfg19.NamedCount>,
          _isc.getType<_i8rz880f.NearbyProblem>,
          _isc.getType<_i8bpb14y.Notice>,
          _isc.getType<_inxiikba.NoticeType>,
          _isc.getType<_i2sxqylm.Option>,
          _isc.getType<_ihl17tin.PhotoUpload>,
          _isc.getType<_isecxwh3.Priority>,
          _isc.getType<_irtukar9.RelayErrorCode>,
          _isc.getType<_i52vhygr.RelayException>,
          _isc.getType<_iuppvzps.RepeatProblem>,
          _isc.getType<_ikqjz5j5.SkillDef>,
          _isc.getType<_iwn6t6fs.Task>,
          _isc.getType<_ipfn5bj7.TaskItem>,
          _isc.getType<_ic097rko.TaskStatus>,
          _isc.getType<_ix34kgp9.TimelineEntry>,
          _isc.getType<_iw7o5fvf.TimelineEvent>,
          _isc.getType<_i68t2ij0.TriageSource>,
          _isc.getType<_i5az5jdc.WorkspaceEvent>,
          _isc.getType<_if798o26.WorkspaceHome>,
          _isc.getType<_iidcmvkk.WorkspaceMember>,
          _isc.getType<_ijidmruf.WorkspaceMetadata>,
          _isc.getType<_igsz6by5.WorkspaceSummary>,
          _isc.getType<_ixcxr4o1.Zone>,
          _isc.getType<_i2i02hh5.ActorType?>,
          _isc.getType<_imwg2wcc.AnalyticsSummary?>,
          _isc.getType<_iuvxt8cg.Availability?>,
          _isc.getType<_irnb9urg.Candidate?>,
          _isc.getType<_issw2w8j.Category?>,
          _isc.getType<_ijes90i9.DashboardSummary?>,
          _isc.getType<_iq2cjjdw.DayCount?>,
          _isc.getType<_iy4wsyyx.Incident?>,
          _isc.getType<_i99u8ngz.IncidentDetail?>,
          _isc.getType<_ikduxsi0.IncidentStatus?>,
          _isc.getType<_i2slp771.MemberInfo?>,
          _isc.getType<_insyygng.MemberRole?>,
          _isc.getType<_inpqfg19.NamedCount?>,
          _isc.getType<_i8rz880f.NearbyProblem?>,
          _isc.getType<_i8bpb14y.Notice?>,
          _isc.getType<_inxiikba.NoticeType?>,
          _isc.getType<_i2sxqylm.Option?>,
          _isc.getType<_ihl17tin.PhotoUpload?>,
          _isc.getType<_isecxwh3.Priority?>,
          _isc.getType<_irtukar9.RelayErrorCode?>,
          _isc.getType<_i52vhygr.RelayException?>,
          _isc.getType<_iuppvzps.RepeatProblem?>,
          _isc.getType<_ikqjz5j5.SkillDef?>,
          _isc.getType<_iwn6t6fs.Task?>,
          _isc.getType<_ipfn5bj7.TaskItem?>,
          _isc.getType<_ic097rko.TaskStatus?>,
          _isc.getType<_ix34kgp9.TimelineEntry?>,
          _isc.getType<_iw7o5fvf.TimelineEvent?>,
          _isc.getType<_i68t2ij0.TriageSource?>,
          _isc.getType<_i5az5jdc.WorkspaceEvent?>,
          _isc.getType<_if798o26.WorkspaceHome?>,
          _isc.getType<_iidcmvkk.WorkspaceMember?>,
          _isc.getType<_ijidmruf.WorkspaceMetadata?>,
          _isc.getType<_igsz6by5.WorkspaceSummary?>,
          _isc.getType<_ixcxr4o1.Zone?>,
          _isc.getType<List<_iq2cjjdw.DayCount>>,
          _isc.getType<List<_inpqfg19.NamedCount>>,
          _isc.getType<List<_iuppvzps.RepeatProblem>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_ix34kgp9.TimelineEntry>>,
          _isc.getType<List<_i8bpb14y.Notice>>,
          _isc.getType<List<_i8bpb14y.Notice>?>,
          _isc.getType<List<_iy4wsyyx.Incident>>,
          _isc.getType<List<_iy4wsyyx.Incident>?>,
          _isc.getType<List<_ipfn5bj7.TaskItem>>,
          _isc.getType<List<_ipfn5bj7.TaskItem>?>,
          _isc.getType<List<String>?>,
          _isc.getType<List<_i2sxqylm.Option>>,
          _isc.getType<List<_i4ygw5nf.Candidate>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_iu7lm516.Incident>>,
          _isc.getType<List<_i1gkmhlh.NearbyProblem>>,
          _isc.getType<List<_i48s47e0.MemberInfo>>,
          _isc.getType<List<_id26j3wj.Notice>>,
          _isc.getType<List<_ijwqd4yo.TaskItem>>,
          _isc.getType<List<_ivvs83jj.WorkspaceSummary>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'ActorType',
          'AnalyticsSummary',
          'Availability',
          'Candidate',
          'Category',
          'DashboardSummary',
          'DayCount',
          'Incident',
          'IncidentDetail',
          'IncidentStatus',
          'MemberInfo',
          'MemberRole',
          'NamedCount',
          'NearbyProblem',
          'Notice',
          'NoticeType',
          'Option',
          'PhotoUpload',
          'Priority',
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
          'WorkspaceEvent',
          'WorkspaceHome',
          'WorkspaceMember',
          'WorkspaceMetadata',
          'WorkspaceSummary',
          'Zone',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _iy4wsyyx.Incident) {
      return _iy4wsyyx.Incident.fromJson(data) as T;
    }
    if (t == _i99u8ngz.IncidentDetail) {
      return _i99u8ngz.IncidentDetail.fromJson(data) as T;
    }
    if (t == _ikduxsi0.IncidentStatus) {
      return _ikduxsi0.IncidentStatus.fromJson(data) as T;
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
    if (t == _igsz6by5.WorkspaceSummary) {
      return _igsz6by5.WorkspaceSummary.fromJson(data) as T;
    }
    if (t == _ixcxr4o1.Zone) {
      return _ixcxr4o1.Zone.fromJson(data) as T;
    }
    if (t == _isc.getType<_i2i02hh5.ActorType?>()) {
      return (data != null ? _i2i02hh5.ActorType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imwg2wcc.AnalyticsSummary?>()) {
      return (data != null ? _imwg2wcc.AnalyticsSummary.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iuvxt8cg.Availability?>()) {
      return (data != null ? _iuvxt8cg.Availability.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_irnb9urg.Candidate?>()) {
      return (data != null ? _irnb9urg.Candidate.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_issw2w8j.Category?>()) {
      return (data != null ? _issw2w8j.Category.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijes90i9.DashboardSummary?>()) {
      return (data != null ? _ijes90i9.DashboardSummary.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iq2cjjdw.DayCount?>()) {
      return (data != null ? _iq2cjjdw.DayCount.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iy4wsyyx.Incident?>()) {
      return (data != null ? _iy4wsyyx.Incident.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i99u8ngz.IncidentDetail?>()) {
      return (data != null ? _i99u8ngz.IncidentDetail.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikduxsi0.IncidentStatus?>()) {
      return (data != null ? _ikduxsi0.IncidentStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2slp771.MemberInfo?>()) {
      return (data != null ? _i2slp771.MemberInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_insyygng.MemberRole?>()) {
      return (data != null ? _insyygng.MemberRole.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_inpqfg19.NamedCount?>()) {
      return (data != null ? _inpqfg19.NamedCount.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i8rz880f.NearbyProblem?>()) {
      return (data != null ? _i8rz880f.NearbyProblem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8bpb14y.Notice?>()) {
      return (data != null ? _i8bpb14y.Notice.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_inxiikba.NoticeType?>()) {
      return (data != null ? _inxiikba.NoticeType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i2sxqylm.Option?>()) {
      return (data != null ? _i2sxqylm.Option.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ihl17tin.PhotoUpload?>()) {
      return (data != null ? _ihl17tin.PhotoUpload.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_isecxwh3.Priority?>()) {
      return (data != null ? _isecxwh3.Priority.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_irtukar9.RelayErrorCode?>()) {
      return (data != null ? _irtukar9.RelayErrorCode.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i52vhygr.RelayException?>()) {
      return (data != null ? _i52vhygr.RelayException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iuppvzps.RepeatProblem?>()) {
      return (data != null ? _iuppvzps.RepeatProblem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikqjz5j5.SkillDef?>()) {
      return (data != null ? _ikqjz5j5.SkillDef.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwn6t6fs.Task?>()) {
      return (data != null ? _iwn6t6fs.Task.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ipfn5bj7.TaskItem?>()) {
      return (data != null ? _ipfn5bj7.TaskItem.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ic097rko.TaskStatus?>()) {
      return (data != null ? _ic097rko.TaskStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ix34kgp9.TimelineEntry?>()) {
      return (data != null ? _ix34kgp9.TimelineEntry.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iw7o5fvf.TimelineEvent?>()) {
      return (data != null ? _iw7o5fvf.TimelineEvent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i68t2ij0.TriageSource?>()) {
      return (data != null ? _i68t2ij0.TriageSource.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5az5jdc.WorkspaceEvent?>()) {
      return (data != null ? _i5az5jdc.WorkspaceEvent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_if798o26.WorkspaceHome?>()) {
      return (data != null ? _if798o26.WorkspaceHome.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iidcmvkk.WorkspaceMember?>()) {
      return (data != null ? _iidcmvkk.WorkspaceMember.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijidmruf.WorkspaceMetadata?>()) {
      return (data != null ? _ijidmruf.WorkspaceMetadata.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_igsz6by5.WorkspaceSummary?>()) {
      return (data != null ? _igsz6by5.WorkspaceSummary.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ixcxr4o1.Zone?>()) {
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
    if (t == _isc.getType<List<_i8bpb14y.Notice>?>()) {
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
    if (t == _isc.getType<List<_iy4wsyyx.Incident>?>()) {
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
    if (t == _isc.getType<List<_ipfn5bj7.TaskItem>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ipfn5bj7.TaskItem>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<List<String>?>()) {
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
    if (t == List<_i4ygw5nf.Candidate>) {
      return (data as List)
              .map((e) => deserialize<_i4ygw5nf.Candidate>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_iu7lm516.Incident>) {
      return (data as List)
              .map((e) => deserialize<_iu7lm516.Incident>(e))
              .toList()
          as T;
    }
    if (t == List<_i1gkmhlh.NearbyProblem>) {
      return (data as List)
              .map((e) => deserialize<_i1gkmhlh.NearbyProblem>(e))
              .toList()
          as T;
    }
    if (t == List<_i48s47e0.MemberInfo>) {
      return (data as List)
              .map((e) => deserialize<_i48s47e0.MemberInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_id26j3wj.Notice>) {
      return (data as List)
              .map((e) => deserialize<_id26j3wj.Notice>(e))
              .toList()
          as T;
    }
    if (t == List<_ijwqd4yo.TaskItem>) {
      return (data as List)
              .map((e) => deserialize<_ijwqd4yo.TaskItem>(e))
              .toList()
          as T;
    }
    if (t == List<_ivvs83jj.WorkspaceSummary>) {
      return (data as List)
              .map((e) => deserialize<_ivvs83jj.WorkspaceSummary>(e))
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
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2i02hh5.ActorType => 'ActorType',
      _imwg2wcc.AnalyticsSummary => 'AnalyticsSummary',
      _iuvxt8cg.Availability => 'Availability',
      _irnb9urg.Candidate => 'Candidate',
      _issw2w8j.Category => 'Category',
      _ijes90i9.DashboardSummary => 'DashboardSummary',
      _iq2cjjdw.DayCount => 'DayCount',
      _iy4wsyyx.Incident => 'Incident',
      _i99u8ngz.IncidentDetail => 'IncidentDetail',
      _ikduxsi0.IncidentStatus => 'IncidentStatus',
      _i2slp771.MemberInfo => 'MemberInfo',
      _insyygng.MemberRole => 'MemberRole',
      _inpqfg19.NamedCount => 'NamedCount',
      _i8rz880f.NearbyProblem => 'NearbyProblem',
      _i8bpb14y.Notice => 'Notice',
      _inxiikba.NoticeType => 'NoticeType',
      _i2sxqylm.Option => 'Option',
      _ihl17tin.PhotoUpload => 'PhotoUpload',
      _isecxwh3.Priority => 'Priority',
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
      _i5az5jdc.WorkspaceEvent => 'WorkspaceEvent',
      _if798o26.WorkspaceHome => 'WorkspaceHome',
      _iidcmvkk.WorkspaceMember => 'WorkspaceMember',
      _ijidmruf.WorkspaceMetadata => 'WorkspaceMetadata',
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
      case _irnb9urg.Candidate():
        return 'Candidate';
      case _issw2w8j.Category():
        return 'Category';
      case _ijes90i9.DashboardSummary():
        return 'DashboardSummary';
      case _iq2cjjdw.DayCount():
        return 'DayCount';
      case _iy4wsyyx.Incident():
        return 'Incident';
      case _i99u8ngz.IncidentDetail():
        return 'IncidentDetail';
      case _ikduxsi0.IncidentStatus():
        return 'IncidentStatus';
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
      case _i5az5jdc.WorkspaceEvent():
        return 'WorkspaceEvent';
      case _if798o26.WorkspaceHome():
        return 'WorkspaceHome';
      case _iidcmvkk.WorkspaceMember():
        return 'WorkspaceMember';
      case _ijidmruf.WorkspaceMetadata():
        return 'WorkspaceMetadata';
      case _igsz6by5.WorkspaceSummary():
        return 'WorkspaceSummary';
      case _ixcxr4o1.Zone():
        return 'Zone';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
    if (dataClassName == 'Incident') {
      return deserialize<_iy4wsyyx.Incident>(data['data']);
    }
    if (dataClassName == 'IncidentDetail') {
      return deserialize<_i99u8ngz.IncidentDetail>(data['data']);
    }
    if (dataClassName == 'IncidentStatus') {
      return deserialize<_ikduxsi0.IncidentStatus>(data['data']);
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
    if (dataClassName == 'WorkspaceSummary') {
      return deserialize<_igsz6by5.WorkspaceSummary>(data['data']);
    }
    if (dataClassName == 'Zone') {
      return deserialize<_ixcxr4o1.Zone>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('relayops', this);
    _iacc.Protocol().registerHostProtocol('relayops', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
