// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventModel _$EventModelFromJson(Map<String, dynamic> json) => EventModel(
  date: json['date'] as String,
  participants: Map<String, bool>.from(json['participants'] as Map),
  status: json['status'] as String,
);

Map<String, dynamic> _$EventModelToJson(EventModel instance) =>
    <String, dynamic>{
      'date': instance.date,
      'participants': instance.participants,
      'status': instance.status,
    };
