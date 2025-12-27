import 'package:eat_clean/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🏆 Leaderboard'),
        elevation: 0,
        centerTitle: true,
      ),
      body: leaderboardAsync.when(
        data: (entries) {
          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emoji_events_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'No points yet!',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Join lunch events to earn points',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final isTopThree = index < 3;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: isTopThree
                      ? LinearGradient(
                          colors: _getMedalGradient(index),
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: isTopThree ? null : Colors.grey.shade50,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isTopThree ? Colors.white : Colors.grey.shade200,
                    ),
                    child: Center(
                      child: isTopThree
                          ? Text(
                              _getMedalEmoji(index),
                              style: const TextStyle(fontSize: 28),
                            )
                          : Text(
                              '${index + 1}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade600,
                                  ),
                            ),
                    ),
                  ),
                  title: Text(
                    entry.key,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isTopThree ? Colors.white : Colors.black,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isTopThree
                          ? Colors.white.withOpacity(0.3)
                          : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${entry.value} pts',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isTopThree ? Colors.white : Colors.green.shade700,
                      ),
                    ),
                  ),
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

  String _getMedalEmoji(int index) {
    switch (index) {
      case 0:
        return '🥇';
      case 1:
        return '🥈';
      case 2:
        return '🥉';
      default:
        return '';
    }
  }

  List<Color> _getMedalGradient(int index) {
    switch (index) {
      case 0:
        return [Colors.amber.shade600, Colors.amber.shade400];
      case 1:
        return [Colors.grey.shade500, Colors.grey.shade300];
      case 2:
        return [Colors.orange.shade600, Colors.orange.shade400];
      default:
        return [Colors.grey.shade400, Colors.grey.shade200];
    }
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
