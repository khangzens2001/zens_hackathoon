import 'package:eat_clean/firebase_options.dart';
import 'package:eat_clean/screens/home_screen.dart';
import 'package:eat_clean/screens/login_screen.dart';
import 'package:eat_clean/services/auth_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authStateProvider);

    return MaterialApp(
      title: 'Random Lunch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green, useMaterial3: true),
      home: currentUser != null ? const HomeScreen() : const LoginScreen(),
    );
  }
}
