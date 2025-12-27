import 'package:eat_clean/app/service/firebase_service.dart';
import 'package:get/get.dart';

abstract class BaseController extends GetxController {
  final isLoading = false.obs;
  @override
  void onReady() {
    super.onReady();
    initView();
  }

  Future<void> initView() async {
    final screenName = runtimeType.toString().split('Controller').first;
    FirebaseService.logScreenView(screenName: screenName, screenClass: '${screenName}Page');
    await initData();
  }

  Future<void> initData();

  void onBackPressed() {
    Get.back();
  }
}