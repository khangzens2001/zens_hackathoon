import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final testDataServiceProvider = Provider<TestDataService>((ref) {
  return TestDataService(
    FirebaseDatabase.instance,
  );
});

class TestDataService {
  final FirebaseDatabase _db;

  TestDataService(this._db);

  /// Create demo users if they don't exist
  Future<void> initializeDemoUsers() async {
    final usersRef = _db.ref('users');

    // Demo users matching the JSON data
    final demoUsers = [
      {
        'id': '1',
        'name': 'Nguyễn Văn An',
        'role': 'Mobile Developer',
        'favourite': 'Thích ăn phở bò buổi sáng và quán có không gian yên tĩnh',
      },
      {
        'id': '2',
        'name': 'Trần Thị Bình',
        'role': 'QA Engineer',
        'favourite': 'Ưu tiên quán sạch sẽ, món ăn ổn định và giá hợp lý',
      },
      {
        'id': '3',
        'name': 'Lê Minh Châu',
        'role': 'Project Manager',
        'favourite': 'Thường chọn quán phù hợp họp nhóm, không gian rộng',
      },
      {
        'id': '4',
        'name': 'Phạm Quốc Dũng',
        'role': 'Backend Developer',
        'favourite': 'Thích quán ăn nhanh, phục vụ lẹ vào giờ nghỉ trưa',
      },
      {
        'id': '5',
        'name': 'Hoàng Thị Em',
        'role': 'UI/UX Designer',
        'favourite': 'Thích quán có decor đẹp, đồ ăn trình bày bắt mắt',
      },
    ];

    for (var user in demoUsers) {
      final snapshot = await usersRef.child(user['id']!).get();
      if (!snapshot.exists) {
        await usersRef.child(user['id']!).set(user);
      }
    }
  }
}
