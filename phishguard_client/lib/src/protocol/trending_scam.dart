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

abstract class TrendingScam
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TrendingScam._({
    this.id,
    required this.category,
    required this.sampleText,
    required this.reportCount,
    required this.lastSeen,
  });

  factory TrendingScam({
    int? id,
    required String category,
    required String sampleText,
    required int reportCount,
    required DateTime lastSeen,
  }) = _TrendingScamImpl;

  factory TrendingScam.fromJson(Map<String, dynamic> jsonSerialization) {
    return TrendingScam(
      id: jsonSerialization['id'] as int?,
      category: jsonSerialization['category'] as String,
      sampleText: jsonSerialization['sampleText'] as String,
      reportCount: jsonSerialization['reportCount'] as int,
      lastSeen: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastSeen'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String category;

  String sampleText;

  int reportCount;

  DateTime lastSeen;

  /// Returns a shallow copy of this [TrendingScam]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TrendingScam copyWith({
    int? id,
    String? category,
    String? sampleText,
    int? reportCount,
    DateTime? lastSeen,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TrendingScam',
      if (id != null) 'id': id,
      'category': category,
      'sampleText': sampleText,
      'reportCount': reportCount,
      'lastSeen': lastSeen.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TrendingScam',
      if (id != null) 'id': id,
      'category': category,
      'sampleText': sampleText,
      'reportCount': reportCount,
      'lastSeen': lastSeen.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TrendingScamImpl extends TrendingScam {
  _TrendingScamImpl({
    int? id,
    required String category,
    required String sampleText,
    required int reportCount,
    required DateTime lastSeen,
  }) : super._(
         id: id,
         category: category,
         sampleText: sampleText,
         reportCount: reportCount,
         lastSeen: lastSeen,
       );

  /// Returns a shallow copy of this [TrendingScam]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TrendingScam copyWith({
    Object? id = _Undefined,
    String? category,
    String? sampleText,
    int? reportCount,
    DateTime? lastSeen,
  }) {
    return TrendingScam(
      id: id is int? ? id : this.id,
      category: category ?? this.category,
      sampleText: sampleText ?? this.sampleText,
      reportCount: reportCount ?? this.reportCount,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}
