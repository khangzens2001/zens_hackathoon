import 'package:eat_clean/services/auth_service.dart';
import 'package:eat_clean/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  final String groupId;

  const ReviewScreen({super.key, required this.groupId});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  double _foodRating = 3.0;
  double _socialRating = 3.0;
  final _commentController = TextEditingController();
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rate Your Lunch')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('How was the food?'),
            Slider(
              value: _foodRating,
              min: 1,
              max: 5,
              divisions: 4,
              label: _foodRating.toString(),
              onChanged: (v) => setState(() => _foodRating = v),
            ),

            const SizedBox(height: 20),

            const Text('How was the social vibe?'),
            Slider(
              value: _socialRating,
              min: 1,
              max: 5,
              divisions: 4,
              label: _socialRating.toString(),
              onChanged: (v) => setState(() => _socialRating = v),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: 'Comments (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),

            const SizedBox(height: 30),

            _submitting
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Submit Review (+30 Points)'),
                  ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final user = ref.read(authStateProvider);
    if (user == null) return;

    final reviewData = {
      'foodRating': _foodRating.round(),
      'socialRating': _socialRating.round(),
      'comment': _commentController.text,
      'timestamp': DateTime.now().toIso8601String(),
    };

    await ref
        .read(databaseServiceProvider)
        .submitReview(widget.groupId, user.id, reviewData);

    if (mounted) {
      setState(() => _submitting = false);
      Navigator.pop(context); // Close review
      Navigator.pop(context); // Close details (optional, or go home)
    }
  }
}
