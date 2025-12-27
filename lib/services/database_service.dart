import 'package:eat_clean/models/event_model.dart';
import 'package:eat_clean/models/group_model.dart'; // Added
import 'package:eat_clean/models/restaurant_model.dart';
import 'package:eat_clean/models/user_model.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService(FirebaseDatabase.instance);
});

class DatabaseService {
  final FirebaseDatabase _db;

  DatabaseService(this._db);

  DatabaseReference get _usersRef => _db.ref('users');
  DatabaseReference get _restaurantsRef => _db.ref('restaurants');
  DatabaseReference get _eventsRef => _db.ref('events');
  DatabaseReference get _groupsRef => _db.ref('groups');

  // Users
  Future<UserModel?> getUser(String userId) async {
    final snapshot = await _usersRef.child(userId).get();
    if (snapshot.exists && snapshot.value != null) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      // Ensure ID is set
      data['id'] = userId;
      return UserModel.fromJson(data);
    }
    return null;
  }

  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _usersRef.get();
    if (snapshot.exists && snapshot.value != null) {
      final value = snapshot.value;
      
      // Handle both List and Map formats
      if (value is List) {
        return value
            .asMap()
            .entries
            .map((e) {
              if (e.value == null) return null;
              final data = Map<String, dynamic>.from(e.value as Map);
              data['id'] = e.key.toString();
              return UserModel.fromJson(data);
            })
            .whereType<UserModel>()
            .toList();
      } else if (value is Map) {
        final data = Map<String, dynamic>.from(value);
        return data.entries.map((e) {
          final userData = Map<String, dynamic>.from(e.value as Map);
          userData['id'] = e.key;
          return UserModel.fromJson(userData);
        }).toList();
      }
    }
    return [];
  }

  // Create or update user profile
  Future<void> createUserProfile(
    String userId,
    String name,
    String role,
    String favourite,
  ) async {
    final userData = UserModel(
      id: userId,
      name: name,
      role: role,
      favourite: favourite,
    );
    await _usersRef.child(userId).set(userData.toJson());
  }

  // Restaurants
  Future<List<RestaurantModel>> getAllRestaurants() async {
    final snapshot = await _restaurantsRef.get();
    if (snapshot.exists && snapshot.value != null) {
      final value = snapshot.value;
      print('🍽️ Raw restaurants data type: ${value.runtimeType}');
      
      if (value is List) {
        print('🍽️ Restaurants is List with ${value.length} items');
        return value
            .asMap()
            .entries
            .map((e) {
              if (e.value == null) return null;
              try {
                final data = _convertMapToStringDynamic(e.value as Map);
                data['id'] = e.key.toString();
                print('  📌 Converting restaurant ${e.key}: ${data.keys}');
                return RestaurantModel.fromJson(data);
              } catch (e) {
                print('  ❌ Error converting restaurant at index ${e.toString()}: $e');
                return null;
              }
            })
            .whereType<RestaurantModel>()
            .toList();
      } else if (value is Map) {
        print('🍽️ Restaurants is Map with ${value.length} items');
        final results = <RestaurantModel>[];
        for (var entry in value.entries) {
          try {
            final data = _convertMapToStringDynamic(entry.value as Map);
            data['id'] = entry.key.toString();
            print('  📌 Converting restaurant ${entry.key}: ${data.keys}');
            results.add(RestaurantModel.fromJson(data));
          } catch (e) {
            print('  ❌ Error converting restaurant ${entry.key}: $e');
            print('  📋 Data was: ${entry.value}');
          }
        }
        return results;
      }
    }
    print('🍽️ No restaurants found in database');
    return [];
  }

  // Events
  Future<void> joinEvent(String date, String userId) async {
    await _eventsRef.child(date).child('participants').child(userId).set(true);
    // Ensure status is pending if not exists
    final statusSnap = await _eventsRef.child(date).child('status').get();
    if (!statusSnap.exists) {
      await _eventsRef.child(date).child('status').set('pending');
    }
  }

  Future<Map<String, bool>> getEventParticipants(String date) async {
    final snapshot = await _eventsRef.child(date).child('participants').get();
    if (snapshot.exists && snapshot.value != null) {
      final dynamic value = snapshot.value;
      if (value is Map) {
        final result = <String, bool>{};
        value.forEach((key, val) {
          result[key.toString()] = val as bool;
        });
        return result;
      }
    }
    return {};
  }

  // Update event status
  Future<void> updateEventStatus(String date, String status) async {
    await _eventsRef.child(date).child('status').set(status);
  }

  Stream<EventModel?> getEventStream(String date) {
    return _eventsRef.child(date).onValue.map((event) {
      if (event.snapshot.exists && event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        data['date'] = date;
        // Fix participants format if necessary (Map<dynamic, dynamic> to Map<String, bool>)
        if (data['participants'] != null) {
          data['participants'] = Map<String, bool>.from(
            data['participants'] as Map,
          );
        } else {
          data['participants'] = <String, bool>{};
        }
        return EventModel.fromJson(data);
      }
      // Return empty event if not found
      return EventModel(
        date: date,
        participants: <String, bool>{},
        status: 'pending',
      );
    });
  }

  // Groups
  Future<void> saveGroup(GroupModel group) async {
    await _groupsRef.child(group.id).set(group.toJson());
  }

  Stream<List<GroupModel>> getUserGroupsStream(String userId) {
    // This is inefficient in Realtime DB without indexing.
    // For MVP, we can listen to all groups (if small) or just query by date if we know it.
    // Better: Groups contain list of members.
    // Query groups where members contains userId. Realtime DB can't query array contains easily.
    // Alternative: Denormalize /users/{userId}/groups/{groupId} = true.
    // Or just fetch all groups for 'today' and filter client side for MVP.
    return _groupsRef.onValue.map((event) {
      if (event.snapshot.exists && event.snapshot.value != null) {
        final Map<dynamic, dynamic> values = event.snapshot.value as Map;
        final List<GroupModel> groups = [];
        values.forEach((key, value) {
          final data = _convertMapToStringDynamic(value as Map);
          // Ensure ID is set from the key
          data['id'] = key;
          // Verify if user is in members. members is List.
          List<dynamic> members = data['members'] ?? [];
          if (members.contains(userId)) {
            groups.add(GroupModel.fromJson(data));
          }
        });
        return groups;
      }
      return [];
    });
  }

  // Check-in
  Future<void> checkIn(String groupId, String userId) async {
    await _groupsRef.child(groupId).child('checkins').child(userId).set(true);
    // Award points for check-in
    final pointsRef = _db.ref('points').child(userId);
    await pointsRef.runTransaction((currentData) {
      if (currentData == null) {
        return Transaction.success(10); // 10 points for check-in
      }
      return Transaction.success((currentData as int) + 10);
    });
  }

  // Review (Assuming reviews are stored under /reviews/{groupId}/{userId} as per prompt)
  Future<void> submitReview(
    String groupId,
    String userId,
    Map<String, dynamic> reviewData,
  ) async {
    await _db.ref('reviews').child(groupId).child(userId).set(reviewData);
    // Update points
    // Transaction to increment points
    final pointsRef = _db.ref('points').child(userId);
    await pointsRef.runTransaction((currentData) {
      if (currentData == null) {
        return Transaction.success(30); // 30 points for review
      }
      return Transaction.success((currentData as int) + 30);
    });
  }

  // Points / Leaderboard
  Future<Map<String, int>> getLeaderboard() async {
    final snapshot = await _db.ref('points').get();
    if (snapshot.exists && snapshot.value != null) {
      // Map<String, int>
      final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
      // Cast to string/int
      return data.map((key, value) => MapEntry(key.toString(), value as int));
    }
    return {};
  }

  // Helper: Convert Map<Object?, Object?> to Map<String, dynamic>
  Map<String, dynamic> _convertMapToStringDynamic(Map map) {
    final result = <String, dynamic>{};
    map.forEach((key, value) {
      final stringKey = key.toString();
      if (value is Map) {
        result[stringKey] = _convertMapToStringDynamic(value as Map);
      } else if (value is List) {
        result[stringKey] = value.map((item) {
          return item is Map ? _convertMapToStringDynamic(item as Map) : item;
        }).toList();
      } else {
        result[stringKey] = value;
      }
    });
    return result;
  }
}
