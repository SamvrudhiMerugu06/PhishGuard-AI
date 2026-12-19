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
import 'verdict.dart' as _iau63l5f;

abstract class ReviewQueueItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReviewQueueItem._({
    this.id,
    required this.reportId,
    required this.reason,
    required this.resolved,
    this.finalVerdict,
    this.reviewerNote,
    required this.createdAt,
  });

  factory ReviewQueueItem({
    int? id,
    required int reportId,
    required String reason,
    required bool resolved,
    _iau63l5f.Verdict? finalVerdict,
    String? reviewerNote,
    required DateTime createdAt,
  }) = _ReviewQueueItemImpl;

  factory ReviewQueueItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReviewQueueItem(
      id: jsonSerialization['id'] as int?,
      reportId: jsonSerialization['reportId'] as int,
      reason: jsonSerialization['reason'] as String,
      resolved: _isc.BoolJsonExtension.fromJson(jsonSerialization['resolved']),
      finalVerdict: jsonSerialization['finalVerdict'] == null
          ? null
          : _iau63l5f.Verdict.fromJson(
              (jsonSerialization['finalVerdict'] as String),
            ),
      reviewerNote: jsonSerialization['reviewerNote'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int reportId;

  String reason;

  bool resolved;

  _iau63l5f.Verdict? finalVerdict;

  String? reviewerNote;

  DateTime createdAt;

  /// Returns a shallow copy of this [ReviewQueueItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReviewQueueItem copyWith({
    int? id,
    int? reportId,
    String? reason,
    bool? resolved,
    _iau63l5f.Verdict? finalVerdict,
    String? reviewerNote,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReviewQueueItem',
      if (id != null) 'id': id,
      'reportId': reportId,
      'reason': reason,
      'resolved': resolved,
      if (finalVerdict != null) 'finalVerdict': finalVerdict?.toJson(),
      if (reviewerNote != null) 'reviewerNote': reviewerNote,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReviewQueueItem',
      if (id != null) 'id': id,
      'reportId': reportId,
      'reason': reason,
      'resolved': resolved,
      if (finalVerdict != null) 'finalVerdict': finalVerdict?.toJson(),
      if (reviewerNote != null) 'reviewerNote': reviewerNote,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReviewQueueItemImpl extends ReviewQueueItem {
  _ReviewQueueItemImpl({
    int? id,
    required int reportId,
    required String reason,
    required bool resolved,
    _iau63l5f.Verdict? finalVerdict,
    String? reviewerNote,
    required DateTime createdAt,
  }) : super._(
         id: id,
         reportId: reportId,
         reason: reason,
         resolved: resolved,
         finalVerdict: finalVerdict,
         reviewerNote: reviewerNote,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ReviewQueueItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReviewQueueItem copyWith({
    Object? id = _Undefined,
    int? reportId,
    String? reason,
    bool? resolved,
    Object? finalVerdict = _Undefined,
    Object? reviewerNote = _Undefined,
    DateTime? createdAt,
  }) {
    return ReviewQueueItem(
      id: id is int? ? id : this.id,
      reportId: reportId ?? this.reportId,
      reason: reason ?? this.reason,
      resolved: resolved ?? this.resolved,
      finalVerdict: finalVerdict is _iau63l5f.Verdict?
          ? finalVerdict
          : this.finalVerdict,
      reviewerNote: reviewerNote is String? ? reviewerNote : this.reviewerNote,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
