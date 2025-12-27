import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'restaurant_model.g.dart';

@JsonSerializable()
class RestaurantModel extends Equatable {
  final String id;
  final String name;
  final double rating;
  final int totalReviews;
  final List<String> types;
  final int priceLevel;
  final String? address;
  final String? phoneNumber;
  
  @JsonKey(name: 'location')
  final LocationData? location;
  
  @JsonKey(name: 'openingHours')
  final OpeningHours? openingHours;

  const RestaurantModel({
    required this.id,
    required this.name,
    required this.rating,
    required this.totalReviews,
    required this.types,
    required this.priceLevel,
    this.address,
    this.phoneNumber,
    this.location,
    this.openingHours,
  });

  // Helper getter for openNow
  bool get openNow => openingHours?.openNow ?? false;
  
  double get lat => location?.lat ?? 0.0;
  double get lng => location?.lng ?? 0.0;

  factory RestaurantModel.fromJson(Map<String, dynamic> json) =>
      _$RestaurantModelFromJson(json);

  Map<String, dynamic> toJson() => _$RestaurantModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    name,
    rating,
    totalReviews,
    types,
    priceLevel,
    address,
    phoneNumber,
    location,
    openingHours,
  ];
}

@JsonSerializable()
class LocationData extends Equatable {
  final double lat;
  final double lng;

  const LocationData({
    required this.lat,
    required this.lng,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) =>
      _$LocationDataFromJson(json);

  Map<String, dynamic> toJson() => _$LocationDataToJson(this);

  @override
  List<Object?> get props => [lat, lng];
}

@JsonSerializable()
class OpeningHours extends Equatable {
  final bool openNow;
  final List<String> weekdayText;

  const OpeningHours({
    required this.openNow,
    required this.weekdayText,
  });

  factory OpeningHours.fromJson(Map<String, dynamic> json) =>
      _$OpeningHoursFromJson(json);

  Map<String, dynamic> toJson() => _$OpeningHoursToJson(this);

  @override
  List<Object?> get props => [openNow, weekdayText];
}
