// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewModel _$ReviewModelFromJson(Map<String, dynamic> json) => ReviewModel(
  foodRating: (json['foodRating'] as num).toInt(),
  socialRating: (json['socialRating'] as num).toInt(),
  comment: json['comment'] as String?,
);

Map<String, dynamic> _$ReviewModelToJson(ReviewModel instance) =>
    <String, dynamic>{
      'foodRating': instance.foodRating,
      'socialRating': instance.socialRating,
      'comment': instance.comment,
    };
