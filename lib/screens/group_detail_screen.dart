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

  GroupDetailScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authStateProvider);

    final restaurantAsync = ref.watch(restaurantProvider(group.restaurantId));
    final membersAsync = ref.watch(membersProvider(group.members));

    final isCheckedIn = currentUser != null ? (group.checkins[currentUser.id] ?? false) : false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🍽️ Group Details'),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Restaurant Section
            Text(
              '📍 Venue',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            restaurantAsync.when(
              data: (restaurant) {
                if (restaurant == null) {
                  return const Text('Restaurant not found');
                }
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.store,
                                color: Colors.orange.shade600,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    restaurant.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    restaurant.address ?? 'No address',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Colors.grey,
                                        ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${restaurant.rating}/5.0',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.map),
                              onPressed: () {
                                final uri = Uri.parse(
                                  'https://www.google.com/maps/search/?api=1&query=${restaurant.lat},${restaurant.lng}',
                                );
                                launchUrl(uri);
                              },
                              tooltip: 'Open in Maps',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),

            const SizedBox(height: 24),

            // Members Section
            Text(
              '👥 Companions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            membersAsync.when(
              data: (users) {
                return Column(
                  children: List.generate(users.length, (index) {
                    final u = users[index];
                    final checkedIn = group.checkins[u.id] ?? false;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: checkedIn ? Colors.green.shade50 : Colors.grey.shade50,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green.shade100,
                          child: Text(
                            u.name.substring(0, 1).toUpperCase(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ),
                        title: Text(
                          u.name,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        subtitle: Text(u.role),
                        trailing: checkedIn
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: Colors.green.shade700,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Here',
                                      style: TextStyle(
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  Icons.schedule,
                                  color: Colors.grey,
                                  size: 18,
                                ),
                              ),
                      ),
                    );
                  }),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error loading members: $e'),
            ),

            const SizedBox(height: 30),

            // Actions
            if (!isCheckedIn)
              ElevatedButton.icon(
                onPressed: () async {
                  if (currentUser != null) {
                    try {
                      await ref
                          .read(databaseServiceProvider)
                          .checkIn(group.id, currentUser.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('✅ Checked in! +10 Points'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        Navigator.pop(context);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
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
              )
            else
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewScreen(groupId: group.id),
                    ),
                  );
                },
                icon: const Icon(Icons.rate_review),
                label: const Text('Write Review (+30 Points)'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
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
}
