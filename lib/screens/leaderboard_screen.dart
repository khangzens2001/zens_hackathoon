import 'package:eat_clean/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: leaderboardAsync.when(
        data: (entries) {
          if (entries.isEmpty) {
            return const Center(child: Text('No points yet!'));
          }
          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(entry.key), // User ID for MVP. Ideally fetch name.
                trailing: Text(
                  '${entry.value} pts',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

final leaderboardProvider = FutureProvider<List<MapEntry<String, int>>>((
  ref,
) async {
  final db = ref.read(databaseServiceProvider);
  final pointsMap = await db.getLeaderboard();

  // Sort descending
  final sorted = pointsMap.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  // Ideally replace User IDs with Names.
  // For MVP, if we want names, we have to fetch all users or look them up.
  // Implementing fetch for niceness.
  final users = await db.getAllUsers();
  final userMap = {for (var u in users) u.id: u.name};

  return sorted
      .map((e) => MapEntry(userMap[e.key] ?? 'Unknown (${e.key})', e.value))
      .toList();
});
