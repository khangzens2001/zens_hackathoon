import 'dart:math';

import 'package:eat_clean/models/group_model.dart';
import 'package:eat_clean/models/restaurant_model.dart';
import 'package:eat_clean/models/user_model.dart';
import 'package:eat_clean/services/database_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final matchingServiceProvider = Provider<MatchingService>((ref) {
  return MatchingService(ref.read(databaseServiceProvider));
});

class MatchingService {
  final DatabaseService _db;
  final Uuid _uuid = const Uuid();

  MatchingService(this._db);

  Future<void> runMatching(String date) async {
    try {
      print('🔄 Starting runMatching for date: $date');

      // 1. Get Participants
      print('📍 Step 1: Getting participants...');
      final participantMap = await _db.getEventParticipants(date);
      print('✅ Found ${participantMap.length} participants');
      if (participantMap.isEmpty) {
        print('⚠️ No participants found, exiting');
        return;
      }

      final participantIds = participantMap.keys.toList();
      print('👥 Participant IDs: $participantIds');

      // 2. Get User Details
      print('📍 Step 2: Fetching user details...');
      final users = <UserModel>[];
      for (var id in participantIds) {
        try {
          final user = await _db.getUser(id);
          if (user != null) {
            users.add(user);
            print('  ✅ Loaded user: $id - ${user.name}');
          } else {
            print('  ⚠️ User not found: $id');
          }
        } catch (e) {
          print('  ❌ Error fetching user $id: $e');
        }
      }

      if (users.isEmpty) {
        print('❌ No valid users found, exiting');
        return;
      }
      print('✅ Total users loaded: ${users.length}');

      // 3. Shuffle and Group
      print('📍 Step 3: Shuffling and grouping users...');
      users.shuffle(Random());
      print('✅ Users shuffled');

      // Chunk size 4
      final chunks = <List<UserModel>>[];
      for (var i = 0; i < users.length; i += 4) {
        chunks.add(users.sublist(i, min(i + 4, users.length)));
      }
      print('✅ Created ${chunks.length} initial groups');

      // Handle leftovers (size < 3).
      if (chunks.isNotEmpty && chunks.last.length < 3) {
        print('🔧 Handling leftover group (size: ${chunks.last.length})');
        if (chunks.length > 1) {
          final leftovers = chunks.removeLast();
          print('  📌 Redistributing ${leftovers.length} leftovers to previous groups');
          for (var i = 0; i < leftovers.length; i++) {
            chunks[i % chunks.length].add(leftovers[i]);
          }
          print('  ✅ Leftovers redistributed');
        } else {
          print('  ℹ️ Only one group, keeping as is');
        }
      }

      // 4. Select Restaurant & Save Groups
      print('📍 Step 4: Selecting restaurants and saving groups...');
      try {
        final allRestaurants = await _db.getAllRestaurants();
        print('✅ Found ${allRestaurants.length} total restaurants');

        final validRestaurants = allRestaurants
            .where((r) => r.rating >= 4.0 && r.openNow)
            .toList();
        print('✅ Found ${validRestaurants.length} restaurants with rating >= 4.0 and open');

        final candidateRestaurants = validRestaurants.isNotEmpty
            ? validRestaurants
            : allRestaurants.where((r) => r.rating >= 4.0).toList();
        print('✅ Using ${candidateRestaurants.length} candidate restaurants');

        for (var idx = 0; idx < chunks.length; idx++) {
          try {
            final chunk = chunks[idx];
            print('  📌 Processing group ${idx + 1}/${chunks.length} (${chunk.length} members)');

            if (candidateRestaurants.isEmpty) {
              print('  ❌ No candidate restaurants available');
              break;
            }

            final selectedRestaurant = _recommendRestaurant(
              chunk,
              candidateRestaurants,
            );
            print('  ✅ Selected restaurant: ${selectedRestaurant.name}');

            final group = GroupModel(
              id: 'group_${date.replaceAll('-', '')}_${_uuid.v4().substring(0, 6)}',
              date: date,
              members: chunk.map((u) => u.id).toList(),
              restaurantId: selectedRestaurant.id,
              status: 'created',
            );

            await _db.saveGroup(group);
            print('  ✅ Group saved: ${group.id}');
          } catch (e) {
            print('  ❌ Error processing group ${idx + 1}: $e');
            rethrow;
          }
        }
      } catch (e) {
        print('❌ Error in restaurant selection step: $e');
        rethrow;
      }

      // 5. Update Event Status
      print('📍 Step 5: Updating event status...');
      await _db.updateEventStatus(date, 'matched');
      print('✅ Event status updated to matched');

      print('🎉 runMatching completed successfully!');
    } catch (e) {
      print('❌ CRITICAL ERROR in runMatching: $e');
      rethrow;
    }
  }

  RestaurantModel _recommendRestaurant(
    List<UserModel> group,
    List<RestaurantModel> restaurants,
  ) {
    // Score based on keyword match
    // Keywords from user.favourite

    RestauratScore? bestRestaurant;

    for (var restaurant in restaurants) {
      int score = 0;
      for (var user in group) {
        final pref = user.favourite.toLowerCase();
        // Check matches in types
        for (var type in restaurant.types) {
          if (pref.contains(type.toLowerCase())) {
            score += 10;
          }
        }
        // Check keyword matches in restaurant name (optional)
      }

      if (bestRestaurant == null || score > bestRestaurant.score) {
        bestRestaurant = RestauratScore(restaurant, score);
      }
    }

    // Pick top or random if tie.
    // Returning best.
    return bestRestaurant != null
        ? bestRestaurant.restaurant
        : restaurants[Random().nextInt(restaurants.length)];
  }
}

class RestauratScore {
  final RestaurantModel restaurant;
  final int score;
  RestauratScore(this.restaurant, this.score);
}
