import 'package:eat_clean/models/group_model.dart';
import 'package:eat_clean/models/restaurant_model.dart';
import 'package:eat_clean/models/user_model.dart';
import 'package:eat_clean/screens/review_screen.dart'; // Will create
import 'package:eat_clean/services/auth_service.dart';
import 'package:eat_clean/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class GroupDetailScreen extends ConsumerWidget {
  final GroupModel group;

  const GroupDetailScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authStateProvider);

    // Fetch Restaurant
    final restaurantAsync = ref.watch(restaurantProvider(group.restaurantId));
    // Fetch Members
    final membersAsync = ref.watch(membersProvider(group.members));

    // Check if I checked in
    final isCheckedIn = currentUser != null ? (group.checkins[currentUser.id] ?? false) : false;

    return Scaffold(
      appBar: AppBar(title: const Text('Lunch Group Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Restaurant Section
            const Text(
              'Venue',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            restaurantAsync.when(
              data: (restaurant) {
                if (restaurant == null) {
                  return const Text('Restaurant not found');
                }
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.store),
                    title: Text(restaurant.name),
                    subtitle: Text(
                      '${restaurant.address ?? "No address"}\nRating: ${restaurant.rating}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.map),
                      onPressed: () {
                        // Open map
                        final uri = Uri.parse(
                          'https://www.google.com/maps/search/?api=1&query=${restaurant.lat},${restaurant.lng}',
                        );
                        launchUrl(uri);
                      },
                    ),
                  ),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),

            const SizedBox(height: 20),

            // Members Section
            const Text(
              'Companions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            membersAsync.when(
              data: (users) {
                return Column(
                  children: users.map((u) {
                    final checkedIn = group.checkins[u.id] ?? false;
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(u.name.substring(0, 1)),
                      ),
                      title: Text(u.name),
                      subtitle: Text(u.role),
                      trailing: checkedIn
                          ? const Icon(Icons.check, color: Colors.green)
                          : const Icon(
                              Icons.circle_outlined,
                              color: Colors.grey,
                            ),
                    );
                  }).toList(),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error loading members: $e'),
            ),

            const SizedBox(height: 30),

            // Actions
            if (!isCheckedIn)
              Center(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (currentUser != null) {
                      try {
                        await ref
                            .read(databaseServiceProvider)
                            .checkIn(group.id, currentUser.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Checked in! +10 Points')),
                        );
                        Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.location_on),
                  label: const Text('I\'m Here! (Check In)'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                  ),
                ),
              )
            else
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReviewScreen(groupId: group.id),
                      ),
                    );
                  },
                  icon: const Icon(Icons.rate_review),
                  label: const Text('Write Review'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Helpers
final restaurantProvider = FutureProvider.family<RestaurantModel?, String>((
  ref,
  id,
) async {
  final restaurants = await ref
      .read(databaseServiceProvider)
      .getAllRestaurants();
  try {
    return restaurants.firstWhere((r) => r.id == id);
  } catch (e) {
    return null;
  }
});

final membersProvider = FutureProvider.family<List<UserModel>, List<String>>((
  ref,
  ids,
) async {
  final db = ref.read(databaseServiceProvider);
  final users = <UserModel>[];
  for (var id in ids) {
    final u = await db.getUser(id);
    if (u != null) users.add(u);
  }
  return users;
});
