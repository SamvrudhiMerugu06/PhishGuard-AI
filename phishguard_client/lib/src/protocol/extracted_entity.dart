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

abstract class ExtractedEntity
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ExtractedEntity._({
    this.id,
    required this.reportId,
    required this.type,
    required this.value,
    this.intel,
  });

  factory ExtractedEntity({
    int? id,
    required int reportId,
    required String type,
    required String value,
    String? intel,
  }) = _ExtractedEntityImpl;

  factory ExtractedEntity.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExtractedEntity(
      id: jsonSerialization['id'] as int?,
      reportId: jsonSerialization['reportId'] as int,
      type: jsonSerialization['type'] as String,
      value: jsonSerialization['value'] as String,
      intel: jsonSerialization['intel'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int reportId;

  String type;

  String value;

  String? intel;

  /// Returns a shallow copy of this [ExtractedEntity]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ExtractedEntity copyWith({
    int? id,
    int? reportId,
    String? type,
    String? value,
    String? intel,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExtractedEntity',
      if (id != null) 'id': id,
      'reportId': reportId,
      'type': type,
      'value': value,
      if (intel != null) 'intel': intel,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExtractedEntity',
      if (id != null) 'id': id,
      'reportId': reportId,
      'type': type,
      'value': value,
      if (intel != null) 'intel': intel,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExtractedEntityImpl extends ExtractedEntity {
  _ExtractedEntityImpl({
    int? id,
    required int reportId,
    required String type,
    required String value,
    String? intel,
  }) : super._(
         id: id,
         reportId: reportId,
         type: type,
         value: value,
         intel: intel,
       );

  /// Returns a shallow copy of this [ExtractedEntity]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ExtractedEntity copyWith({
    Object? id = _Undefined,
    int? reportId,
    String? type,
    String? value,
    Object? intel = _Undefined,
  }) {
    return ExtractedEntity(
      id: id is int? ? id : this.id,
      reportId: reportId ?? this.reportId,
      type: type ?? this.type,
      value: value ?? this.value,
      intel: intel is String? ? intel : this.intel,
    );
  }
}
