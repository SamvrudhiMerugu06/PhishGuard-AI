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
import 'package:phishguard_client/src/protocol/extracted_entity.dart'
    as _iln1jmay;
import 'package:phishguard_client/src/protocol/review_queue_item.dart'
    as _i7tsjfmx;
import 'package:phishguard_client/src/protocol/scam_report.dart' as _igs8aw4b;
import 'package:phishguard_client/src/protocol/trending_scam.dart' as _ifw8zggt;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'extracted_entity.dart' as _iomsugd8;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'job_status.dart' as _iayt1i3u;
import 'review_queue_item.dart' as _iuducg4t;
import 'scam_report.dart' as _i5wbwagu;
import 'trending_scam.dart' as _i1ank1o8;
import 'verdict.dart' as _iau63l5f;
export 'extracted_entity.dart';
export 'greetings/greeting.dart';
export 'job_status.dart';
export 'review_queue_item.dart';
export 'scam_report.dart';
export 'trending_scam.dart';
export 'verdict.dart';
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
          _isc.getType<_iomsugd8.ExtractedEntity>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_iayt1i3u.JobStatus>,
          _isc.getType<_iuducg4t.ReviewQueueItem>,
          _isc.getType<_i5wbwagu.ScamReport>,
          _isc.getType<_i1ank1o8.TrendingScam>,
          _isc.getType<_iau63l5f.Verdict>,
          _isc.getType<_iomsugd8.ExtractedEntity?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_iayt1i3u.JobStatus?>,
          _isc.getType<_iuducg4t.ReviewQueueItem?>,
          _isc.getType<_i5wbwagu.ScamReport?>,
          _isc.getType<_i1ank1o8.TrendingScam?>,
          _isc.getType<_iau63l5f.Verdict?>,
          _isc.getType<List<String>>,
          _isc.getType<List<String>?>,
          _isc.getType<List<_i7tsjfmx.ReviewQueueItem>>,
          _isc.getType<List<_iln1jmay.ExtractedEntity>>,
          _isc.getType<List<_igs8aw4b.ScamReport>>,
          _isc.getType<List<_ifw8zggt.TrendingScam>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'ExtractedEntity',
          'Greeting',
          'JobStatus',
          'ReviewQueueItem',
          'ScamReport',
          'TrendingScam',
          'Verdict',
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

    if (t == _iomsugd8.ExtractedEntity) {
      return _iomsugd8.ExtractedEntity.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _iayt1i3u.JobStatus) {
      return _iayt1i3u.JobStatus.fromJson(data) as T;
    }
    if (t == _iuducg4t.ReviewQueueItem) {
      return _iuducg4t.ReviewQueueItem.fromJson(data) as T;
    }
    if (t == _i5wbwagu.ScamReport) {
      return _i5wbwagu.ScamReport.fromJson(data) as T;
    }
    if (t == _i1ank1o8.TrendingScam) {
      return _i1ank1o8.TrendingScam.fromJson(data) as T;
    }
    if (t == _iau63l5f.Verdict) {
      return _iau63l5f.Verdict.fromJson(data) as T;
    }
    if (t == _isc.getType<_iomsugd8.ExtractedEntity?>()) {
      return (data != null ? _iomsugd8.ExtractedEntity.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iayt1i3u.JobStatus?>()) {
      return (data != null ? _iayt1i3u.JobStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iuducg4t.ReviewQueueItem?>()) {
      return (data != null ? _iuducg4t.ReviewQueueItem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i5wbwagu.ScamReport?>()) {
      return (data != null ? _i5wbwagu.ScamReport.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1ank1o8.TrendingScam?>()) {
      return (data != null ? _i1ank1o8.TrendingScam.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iau63l5f.Verdict?>()) {
      return (data != null ? _iau63l5f.Verdict.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _isc.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i7tsjfmx.ReviewQueueItem>) {
      return (data as List)
              .map((e) => deserialize<_i7tsjfmx.ReviewQueueItem>(e))
              .toList()
          as T;
    }
    if (t == List<_iln1jmay.ExtractedEntity>) {
      return (data as List)
              .map((e) => deserialize<_iln1jmay.ExtractedEntity>(e))
              .toList()
          as T;
    }
    if (t == List<_igs8aw4b.ScamReport>) {
      return (data as List)
              .map((e) => deserialize<_igs8aw4b.ScamReport>(e))
              .toList()
          as T;
    }
    if (t == List<_ifw8zggt.TrendingScam>) {
      return (data as List)
              .map((e) => deserialize<_ifw8zggt.TrendingScam>(e))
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
      _iomsugd8.ExtractedEntity => 'ExtractedEntity',
      _izw8z7ou.Greeting => 'Greeting',
      _iayt1i3u.JobStatus => 'JobStatus',
      _iuducg4t.ReviewQueueItem => 'ReviewQueueItem',
      _i5wbwagu.ScamReport => 'ScamReport',
      _i1ank1o8.TrendingScam => 'TrendingScam',
      _iau63l5f.Verdict => 'Verdict',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('phishguard.', '');
    }

    switch (data) {
      case _iomsugd8.ExtractedEntity():
        return 'ExtractedEntity';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _iayt1i3u.JobStatus():
        return 'JobStatus';
      case _iuducg4t.ReviewQueueItem():
        return 'ReviewQueueItem';
      case _i5wbwagu.ScamReport():
        return 'ScamReport';
      case _i1ank1o8.TrendingScam():
        return 'TrendingScam';
      case _iau63l5f.Verdict():
        return 'Verdict';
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
    if (dataClassName == 'ExtractedEntity') {
      return deserialize<_iomsugd8.ExtractedEntity>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'JobStatus') {
      return deserialize<_iayt1i3u.JobStatus>(data['data']);
    }
    if (dataClassName == 'ReviewQueueItem') {
      return deserialize<_iuducg4t.ReviewQueueItem>(data['data']);
    }
    if (dataClassName == 'ScamReport') {
      return deserialize<_i5wbwagu.ScamReport>(data['data']);
    }
    if (dataClassName == 'TrendingScam') {
      return deserialize<_i1ank1o8.TrendingScam>(data['data']);
    }
    if (dataClassName == 'Verdict') {
      return deserialize<_iau63l5f.Verdict>(data['data']);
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
    _iaic.Protocol().registerHostProtocol('phishguard', this);
    _iacc.Protocol().registerHostProtocol('phishguard', this);
  }

  @override
  String getModuleName() => 'phishguard';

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
