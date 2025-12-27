import 'package:eat_clean/models/group_model.dart';
import 'package:eat_clean/screens/group_detail_screen.dart'; // Will create
import 'package:eat_clean/services/auth_service.dart';
import 'package:eat_clean/services/database_service.dart';
import 'package:eat_clean/services/matching_service.dart'; // Admin/Demo use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:eat_clean/screens/leaderboard_screen.dart';
import 'package:eat_clean/screens/profile_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authStateProvider);

    // Date: YYYY-MM-DD
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (currentUser == null) return const Center(child: Text('Not logged in'));

    // Streams
    final eventAsync = ref.watch(eventStreamProvider(today));
    final groupsAsync = ref.watch(userGroupsStreamProvider(currentUser.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Random Lunch'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(currentUser.name),
              accountEmail: Text(currentUser.role),
            ),
            ListTile(
              leading: const Icon(Icons.leaderboard),
              title: const Text('Leaderboard'),
              onTap: () {
                Navigator.pop(context); // Close drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context); // Close drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Welcome, ${currentUser.name}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              _buildStatusCard(
                context,
                ref,
                today,
                currentUser.id,
                eventAsync,
                groupsAsync,
              ),
              const SizedBox(height: 20),
              // Demo/Admin Section for MVP to trigger matching
              const Divider(),
              const Text('Admin / Demo Zone'),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await ref.read(matchingServiceProvider).runMatching(today);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Matching ran!')),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                },
                child: const Text('Trigger Matching Algorithm'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    WidgetRef ref,
    String date,
    String userId,
    AsyncValue<dynamic> eventAsync, // Dynamic or EventModel?
    AsyncValue<List<GroupModel>> groupsAsync,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Lunch Event: $date',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            eventAsync.when(
              data: (event) => groupsAsync.when(
                data: (groups) => _buildStatusContent(
                  context,
                  ref,
                  date,
                  userId,
                  event,
                  groups,
                ),
                loading: () => const CircularProgressIndicator(),
                error: (err, st) => Text('Error loading groups: $err'),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, st) => Text('Error loading event: $err'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusContent(
    BuildContext context,
    WidgetRef ref,
    String date,
    String userId,
    dynamic event,
    List<GroupModel>? groups,
  ) {
    print('🔍 DEBUG: date=$date, groups=${groups?.length ?? 0}');
    if (groups != null) {
      for (var g in groups) {
        print('  📌 Group: id=${g.id}, date=${g.date}, members=${g.members.length}');
      }
    }

    // Check if matched (find group with same date and user in members)
    final myGroup = groups?.firstWhere(
      (g) => g.date == date && g.members.contains(userId),
      orElse: () => _emptyGroup,
    );

    print('🔍 DEBUG: myGroup found=${myGroup != null}, myGroup.id=${myGroup?.id}');

    if (myGroup != null && myGroup.id.isNotEmpty) {
      return Column(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 50),
          const Text('You have a match!'),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              print('✅ Navigating to GroupDetailScreen with group: ${myGroup.id}');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GroupDetailScreen(group: myGroup),
                ),
              );
            },
            child: const Text('View Group & Restaurant'),
          ),
        ],
      );
    }

    // Check if joined
    final isJoined = event?.participants.containsKey(userId) ?? false;

    if (isJoined) {
      return const Column(
        children: [
          Icon(Icons.hourglass_top, color: Colors.orange, size: 50),
          Text('Joined! Waiting for matching...'),
          SizedBox(height: 10),
          Text('Matching happens at 11:30 AM'),
        ],
      );
    } else {
      return Column(
        children: [
          const Icon(Icons.restaurant, color: Colors.blue, size: 50),
          const Text('Are you joining today?'),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              ref.read(databaseServiceProvider).joinEvent(date, userId);
            },
            child: const Text('Join Lunch!'),
          ),
        ],
      );
    }
  }
}

const _emptyGroup = GroupModel(
  id: '',
  date: '',
  members: <String>[],
  restaurantId: '',
  status: '',
);

final eventStreamProvider = StreamProvider.family((ref, String date) {
  return ref.read(databaseServiceProvider).getEventStream(date);
});

final userGroupsStreamProvider = StreamProvider.family((ref, String userId) {
  return ref.read(databaseServiceProvider).getUserGroupsStream(userId);
});
