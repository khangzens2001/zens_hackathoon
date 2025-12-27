import 'package:eat_clean/services/auth_service.dart';
import 'package:eat_clean/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider);
    final userDetailsAsync = ref.watch(userDetailsProvider(user?.id ?? ''));

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Not logged in')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: userDetailsAsync.when(
        data: (userModel) {
          if (userModel == null) {
            return const Center(child: Text('User details not found'));
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      child: Text(
                        userModel.name[0],
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      userModel.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      userModel.role,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(color: Colors.grey),
                    ),
                    const Divider(height: 30),
                    ListTile(
                      leading: const Icon(Icons.favorite),
                      title: const Text('Preferences'),
                      subtitle: Text(userModel.favourite),
                    ),
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('User ID'),
                      subtitle: Text(user.id),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

final userDetailsProvider = FutureProvider.family((ref, String id) {
  return ref.read(databaseServiceProvider).getUser(id);
});
