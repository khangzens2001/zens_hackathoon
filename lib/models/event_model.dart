import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'event_model.g.dart';

@JsonSerializable()
class EventModel extends Equatable {
  final String date;
  final Map<String, bool> participants;
  final String status; // pending, matched, completed

  const EventModel({
    required this.date,
    required this.participants,
    required this.status,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) =>
      _$EventModelFromJson(json);

  Map<String, dynamic> toJson() => _$EventModelToJson(this);

  @override
  List<Object?> get props => [date, participants, status];
}
