// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restaurant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RestaurantModel _$RestaurantModelFromJson(Map<String, dynamic> json) =>
    RestaurantModel(
      id: json['id'] as String,
      name: json['name'] as String,
      rating: (json['rating'] as num).toDouble(),
      totalReviews: (json['totalReviews'] as num).toInt(),
      types: (json['types'] as List<dynamic>).map((e) => e as String).toList(),
      priceLevel: (json['priceLevel'] as num).toInt(),
      address: json['address'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      location: json['location'] == null
          ? null
          : LocationData.fromJson(json['location'] as Map<String, dynamic>),
      openingHours: json['openingHours'] == null
          ? null
          : OpeningHours.fromJson(json['openingHours'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RestaurantModelToJson(RestaurantModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'rating': instance.rating,
      'totalReviews': instance.totalReviews,
      'types': instance.types,
      'priceLevel': instance.priceLevel,
      'address': instance.address,
      'phoneNumber': instance.phoneNumber,
      'location': instance.location,
      'openingHours': instance.openingHours,
    };

LocationData _$LocationDataFromJson(Map<String, dynamic> json) => LocationData(
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
);

Map<String, dynamic> _$LocationDataToJson(LocationData instance) =>
    <String, dynamic>{'lat': instance.lat, 'lng': instance.lng};

OpeningHours _$OpeningHoursFromJson(Map<String, dynamic> json) => OpeningHours(
  openNow: json['openNow'] as bool,
  weekdayText: (json['weekdayText'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$OpeningHoursToJson(OpeningHours instance) =>
    <String, dynamic>{
      'openNow': instance.openNow,
      'weekdayText': instance.weekdayText,
    };
