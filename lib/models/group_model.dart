import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'group_model.g.dart';

@JsonSerializable()
class GroupModel extends Equatable {
  final String id;
  final String date;
  final List<String> members;
  final String restaurantId;
  final String status; // created, completed
  final Map<String, bool> checkins;

  const GroupModel({
    required this.id,
    required this.date,
    required this.members,
    required this.restaurantId,
    required this.status,
    this.checkins = const {},
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) =>
      _$GroupModelFromJson(json);

  Map<String, dynamic> toJson() => _$GroupModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    date,
    members,
    restaurantId,
    status,
    checkins,
  ];
}
