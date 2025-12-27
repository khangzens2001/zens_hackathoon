import 'package:eat_clean/services/auth_service.dart';
import 'package:eat_clean/services/database_service.dart';
import 'package:eat_clean/services/test_data_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _usernameController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Initialize demo users and data
    final testDataService = ref.read(testDataServiceProvider);
    try {
      await testDataService.initializeDemoUsers();
    } catch (e) {
      print('Failed to initialize demo users: $e');
    }
  }

  Future<void> _login() async {
    if (_usernameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a username')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref
          .read(authStateProvider.notifier)
          .login(_usernameController.text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Random Lunch')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Text(
              'Login',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
                hintText: 'Enter your name',
              ),
              enabled: !_isLoading,
              onSubmitted: (_) => _isLoading ? null : _login(),
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text('Login'),
                    ),
                  ),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 20),
            Text(
              'Available Users:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 15),
            FutureBuilder<List<String>>(
              future: _getAvailableUsernames(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }
                final usernames = snapshot.data ?? [];
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: usernames.map((username) {
                    return ActionChip(
                      label: Text(username),
                      onPressed: _isLoading
                          ? null
                          : () {
                              _usernameController.text = username;
                            },
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<List<String>> _getAvailableUsernames() async {
    try {
      final users = await ref.read(databaseServiceProvider).getAllUsers();
      return users.map((u) => u.name).toList();
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }
}
