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
import 'package:phishguard_client/src/protocol/protocol.dart' as _iodhl89e;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'job_status.dart' as _iayt1i3u;
import 'verdict.dart' as _iau63l5f;

abstract class ScamReport
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScamReport._({
    this.id,
    required this.jobId,
    this.userId,
    required this.rawMessage,
    this.senderInfo,
    required this.status,
    this.verdict,
    this.confidence,
    this.scamType,
    this.redFlags,
    this.explanation,
    this.errorMessage,
    required this.createdAt,
  });

  factory ScamReport({
    int? id,
    required String jobId,
    int? userId,
    required String rawMessage,
    String? senderInfo,
    required _iayt1i3u.JobStatus status,
    _iau63l5f.Verdict? verdict,
    double? confidence,
    String? scamType,
    List<String>? redFlags,
    String? explanation,
    String? errorMessage,
    required DateTime createdAt,
  }) = _ScamReportImpl;

  factory ScamReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScamReport(
      id: jsonSerialization['id'] as int?,
      jobId: jsonSerialization['jobId'] as String,
      userId: jsonSerialization['userId'] as int?,
      rawMessage: jsonSerialization['rawMessage'] as String,
      senderInfo: jsonSerialization['senderInfo'] as String?,
      status: _iayt1i3u.JobStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      verdict: jsonSerialization['verdict'] == null
          ? null
          : _iau63l5f.Verdict.fromJson(
              (jsonSerialization['verdict'] as String),
            ),
      confidence: (jsonSerialization['confidence'] as num?)?.toDouble(),
      scamType: jsonSerialization['scamType'] as String?,
      redFlags: jsonSerialization['redFlags'] == null
          ? null
          : _iodhl89e.Protocol().deserialize<List<String>>(
              jsonSerialization['redFlags'],
            ),
      explanation: jsonSerialization['explanation'] as String?,
      errorMessage: jsonSerialization['errorMessage'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String jobId;

  int? userId;

  String rawMessage;

  String? senderInfo;

  _iayt1i3u.JobStatus status;

  _iau63l5f.Verdict? verdict;

  double? confidence;

  String? scamType;

  List<String>? redFlags;

  String? explanation;

  String? errorMessage;

  DateTime createdAt;

  /// Returns a shallow copy of this [ScamReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScamReport copyWith({
    int? id,
    String? jobId,
    int? userId,
    String? rawMessage,
    String? senderInfo,
    _iayt1i3u.JobStatus? status,
    _iau63l5f.Verdict? verdict,
    double? confidence,
    String? scamType,
    List<String>? redFlags = const _isc.$UndefinedList<String>(),
    String? explanation,
    String? errorMessage,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScamReport',
      if (id != null) 'id': id,
      'jobId': jobId,
      if (userId != null) 'userId': userId,
      'rawMessage': rawMessage,
      if (senderInfo != null) 'senderInfo': senderInfo,
      'status': status.toJson(),
      if (verdict != null) 'verdict': verdict?.toJson(),
      if (confidence != null) 'confidence': confidence,
      if (scamType != null) 'scamType': scamType,
      if (redFlags != null) 'redFlags': redFlags?.toJson(),
      if (explanation != null) 'explanation': explanation,
      if (errorMessage != null) 'errorMessage': errorMessage,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScamReport',
      if (id != null) 'id': id,
      'jobId': jobId,
      if (userId != null) 'userId': userId,
      'rawMessage': rawMessage,
      if (senderInfo != null) 'senderInfo': senderInfo,
      'status': status.toJson(),
      if (verdict != null) 'verdict': verdict?.toJson(),
      if (confidence != null) 'confidence': confidence,
      if (scamType != null) 'scamType': scamType,
      if (redFlags != null) 'redFlags': redFlags?.toJson(),
      if (explanation != null) 'explanation': explanation,
      if (errorMessage != null) 'errorMessage': errorMessage,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ScamReportImpl extends ScamReport {
  _ScamReportImpl({
    int? id,
    required String jobId,
    int? userId,
    required String rawMessage,
    String? senderInfo,
    required _iayt1i3u.JobStatus status,
    _iau63l5f.Verdict? verdict,
    double? confidence,
    String? scamType,
    List<String>? redFlags,
    String? explanation,
    String? errorMessage,
    required DateTime createdAt,
  }) : super._(
         id: id,
         jobId: jobId,
         userId: userId,
         rawMessage: rawMessage,
         senderInfo: senderInfo,
         status: status,
         verdict: verdict,
         confidence: confidence,
         scamType: scamType,
         redFlags: redFlags,
         explanation: explanation,
         errorMessage: errorMessage,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ScamReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScamReport copyWith({
    Object? id = _Undefined,
    String? jobId,
    Object? userId = _Undefined,
    String? rawMessage,
    Object? senderInfo = _Undefined,
    _iayt1i3u.JobStatus? status,
    Object? verdict = _Undefined,
    Object? confidence = _Undefined,
    Object? scamType = _Undefined,
    List<String>? redFlags = const _isc.$UndefinedList<String>(),
    Object? explanation = _Undefined,
    Object? errorMessage = _Undefined,
    DateTime? createdAt,
  }) {
    return ScamReport(
      id: id is int? ? id : this.id,
      jobId: jobId ?? this.jobId,
      userId: userId is int? ? userId : this.userId,
      rawMessage: rawMessage ?? this.rawMessage,
      senderInfo: senderInfo is String? ? senderInfo : this.senderInfo,
      status: status ?? this.status,
      verdict: verdict is _iau63l5f.Verdict? ? verdict : this.verdict,
      confidence: confidence is double? ? confidence : this.confidence,
      scamType: scamType is String? ? scamType : this.scamType,
      redFlags: redFlags is _isc.UndefinedSentinel
          ? this.redFlags?.map((e0) => e0).toList()
          : redFlags,
      explanation: explanation is String? ? explanation : this.explanation,
      errorMessage: errorMessage is String? ? errorMessage : this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
