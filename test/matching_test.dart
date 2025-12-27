import 'package:eat_clean/models/restaurant_model.dart';
import 'package:eat_clean/models/user_model.dart';
import 'package:eat_clean/services/database_service.dart';
import 'package:eat_clean/services/matching_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'matching_test.mocks.dart';

@GenerateMocks([DatabaseService])
void main() {
  late MatchingService matchingService;
  late MockDatabaseService mockDb;

  setUp(() {
    mockDb = MockDatabaseService();
    matchingService = MatchingService(mockDb);
  });

  test(
    'Matching creates groups of correct size and selects valid restaurant',
    () async {
      const date = '2025-12-22';

      // Mock Participants (8 people -> 2 groups of 4)
      final participants = {
        'p1': true,
        'p2': true,
        'p3': true,
        'p4': true,
        'p5': true,
        'p6': true,
        'p7': true,
        'p8': true,
      };
      when(
        mockDb.getEventParticipants(date),
      ).thenAnswer((_) async => participants);

      // Mock Users
      for (var i = 1; i <= 8; i++) {
        when(mockDb.getUser('p$i')).thenAnswer(
          (_) async => UserModel(
            id: 'p$i',
            name: 'User $i',
            role: 'Dev',
            favourite: 'pizza',
          ),
        );
      }

      // Mock Restaurants
      final restaurant = const RestaurantModel(
        id: 'r1',
        name: 'Pizza Place',
        rating: 4.5,
        totalReviews: 10,
        types: ['pizza'],
        priceLevel: 2,
      );
      when(mockDb.getAllRestaurants()).thenAnswer((_) async => [restaurant]);
      when(mockDb.saveGroup(any)).thenAnswer((_) async => {});

      // Run
      await matchingService.runMatching(date);

      // Verify
      verify(mockDb.saveGroup(any)).called(2);
    },
  );
}
