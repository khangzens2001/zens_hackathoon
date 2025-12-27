// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GroupModel _$GroupModelFromJson(Map<String, dynamic> json) => GroupModel(
  id: json['id'] as String,
  date: json['date'] as String,
  members: (json['members'] as List<dynamic>).map((e) => e as String).toList(),
  restaurantId: json['restaurantId'] as String,
  status: json['status'] as String,
  checkins:
      (json['checkins'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as bool),
      ) ??
      const {},
);

Map<String, dynamic> _$GroupModelToJson(GroupModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date,
      'members': instance.members,
      'restaurantId': instance.restaurantId,
      'status': instance.status,
      'checkins': instance.checkins,
    };
