// ignore_for_file: empty_catches

import 'dart:async';

import 'package:eat_clean/app/common/const/global_const.dart';
import 'package:eat_clean/app/common/utils/lang_utils.dart';
import 'package:eat_clean/app/modules/language/controllers/language_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => AppState();
}

class AppState extends State<App> with WidgetsBindingObserver {
  final ValueNotifier<bool> _isShowAd = ValueNotifier(false);
  StreamSubscription? _streamSubscription;
  AppLifecycleState? _state;
  final languageCtrl = Get.put(LanguageController());

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void dispose() {
    _isShowAd.dispose();
    _streamSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_state == AppLifecycleState.paused) {}
    } else if (state == AppLifecycleState.paused) {}
    _state = state;
    super.didChangeAppLifecycleState(state);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GetMaterialApp(
        navigatorKey: Get.key,
        locale: Locale(languageCtrl.currentLanguage.value),
        translations: LanguageUtil(),
        title: GlobalConstants.kAppName,
        supportedLocales: GlobalConstants.supportedLocales,
        // theme: Get.find<ThemeService>().themeMode.value,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        fallbackLocale: LanguageUtil.fallbackLocale,
      ),
    );
  }
}