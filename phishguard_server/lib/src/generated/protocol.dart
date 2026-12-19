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
import 'package:phishguard_server/src/generated/extracted_entity.dart'
    as _i4079w4m;
import 'package:phishguard_server/src/generated/review_queue_item.dart'
    as _ig0h8qst;
import 'package:phishguard_server/src/generated/scam_report.dart' as _il8is521;
import 'package:phishguard_server/src/generated/trending_scam.dart'
    as _i5hlwopj;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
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
          _is.getType<_iomsugd8.ExtractedEntity>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_iayt1i3u.JobStatus>,
          _is.getType<_iuducg4t.ReviewQueueItem>,
          _is.getType<_i5wbwagu.ScamReport>,
          _is.getType<_i1ank1o8.TrendingScam>,
          _is.getType<_iau63l5f.Verdict>,
          _is.getType<_iomsugd8.ExtractedEntity?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_iayt1i3u.JobStatus?>,
          _is.getType<_iuducg4t.ReviewQueueItem?>,
          _is.getType<_i5wbwagu.ScamReport?>,
          _is.getType<_i1ank1o8.TrendingScam?>,
          _is.getType<_iau63l5f.Verdict?>,
          _is.getType<List<String>>,
          _is.getType<List<String>?>,
          _is.getType<List<_ig0h8qst.ReviewQueueItem>>,
          _is.getType<List<_i4079w4m.ExtractedEntity>>,
          _is.getType<List<_il8is521.ScamReport>>,
          _is.getType<List<_i5hlwopj.TrendingScam>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'extracted_entity',
      dartName: 'ExtractedEntity',
      schema: 'public',
      module: 'phishguard',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'reportId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'value',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'intel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'extracted_entity_fk_0',
          columns: ['reportId'],
          referenceTable: 'scam_report',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'review_queue_item',
      dartName: 'ReviewQueueItem',
      schema: 'public',
      module: 'phishguard',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'reportId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'resolved',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'finalVerdict',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:Verdict?',
        ),
        _isp.ColumnDefinition(
          name: 'reviewerNote',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'review_queue_item_fk_0',
          columns: ['reportId'],
          referenceTable: 'scam_report',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'scam_report',
      dartName: 'ScamReport',
      schema: 'public',
      module: 'phishguard',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'jobId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'rawMessage',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'senderInfo',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:JobStatus',
        ),
        _isp.ColumnDefinition(
          name: 'verdict',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:Verdict?',
        ),
        _isp.ColumnDefinition(
          name: 'confidence',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'scamType',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'redFlags',
          columnType: _isp.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _isp.ColumnDefinition(
          name: 'explanation',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'errorMessage',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'job_id_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'jobId',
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
      name: 'trending_scam',
      dartName: 'TrendingScam',
      schema: 'public',
      module: 'phishguard',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sampleText',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'reportCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'lastSeen',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'category_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'category',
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
    if (t == _is.getType<_iomsugd8.ExtractedEntity?>()) {
      return (data != null ? _iomsugd8.ExtractedEntity.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iayt1i3u.JobStatus?>()) {
      return (data != null ? _iayt1i3u.JobStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iuducg4t.ReviewQueueItem?>()) {
      return (data != null ? _iuducg4t.ReviewQueueItem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i5wbwagu.ScamReport?>()) {
      return (data != null ? _i5wbwagu.ScamReport.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1ank1o8.TrendingScam?>()) {
      return (data != null ? _i1ank1o8.TrendingScam.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iau63l5f.Verdict?>()) {
      return (data != null ? _iau63l5f.Verdict.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _is.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_ig0h8qst.ReviewQueueItem>) {
      return (data as List)
              .map((e) => deserialize<_ig0h8qst.ReviewQueueItem>(e))
              .toList()
          as T;
    }
    if (t == List<_i4079w4m.ExtractedEntity>) {
      return (data as List)
              .map((e) => deserialize<_i4079w4m.ExtractedEntity>(e))
              .toList()
          as T;
    }
    if (t == List<_il8is521.ScamReport>) {
      return (data as List)
              .map((e) => deserialize<_il8is521.ScamReport>(e))
              .toList()
          as T;
    }
    if (t == List<_i5hlwopj.TrendingScam>) {
      return (data as List)
              .map((e) => deserialize<_i5hlwopj.TrendingScam>(e))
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
    _iais.Protocol().registerHostProtocol('phishguard', this);
    _iacs.Protocol().registerHostProtocol('phishguard', this);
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
      case _iomsugd8.ExtractedEntity:
        return _iomsugd8.ExtractedEntity.t;
      case _iuducg4t.ReviewQueueItem:
        return _iuducg4t.ReviewQueueItem.t;
      case _i5wbwagu.ScamReport:
        return _i5wbwagu.ScamReport.t;
      case _i1ank1o8.TrendingScam:
        return _i1ank1o8.TrendingScam.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
