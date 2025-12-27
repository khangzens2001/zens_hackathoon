import 'package:eat_clean/app/common/const/global_const.dart';
import 'package:eat_clean/app/common/language/ar.dart';
import 'package:eat_clean/app/common/language/de.dart';
import 'package:eat_clean/app/common/language/en.dart';
import 'package:eat_clean/app/common/language/es.dart';
import 'package:eat_clean/app/common/language/fr.dart';
import 'package:eat_clean/app/common/language/hi.dart';
import 'package:eat_clean/app/common/language/id.dart';
import 'package:eat_clean/app/common/language/jp.dart';
import 'package:eat_clean/app/common/language/ko.dart';
import 'package:eat_clean/app/common/language/ru.dart';
import 'package:eat_clean/app/common/language/th.dart';
import 'package:eat_clean/app/common/language/vi.dart';
import 'package:eat_clean/app/common/language/zh.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LanguageUtil extends Translations {
  static const fallbackLocale = Locale('en', 'US');
  static const supportLocale = GlobalConstants.supportedLocales;

  static void changeLocale(String languageCode) {
    final locale = _getLocaleFromLanguageCurrent(languageCode: languageCode);
    Get.updateLocale(locale);
  }

  static Locale _getLocaleFromLanguageCurrent({String? languageCode}) {
    final lang = languageCode ?? Get.deviceLocale!.languageCode;
    for (var i in supportLocale) {
      if (lang == i.languageCode) {
        return i;
      }
    }
    return Get.locale!;
  }

  @override
  Map<String, Map<String, String>> get keys => {
    "en": enLanguagePackage,
    "vi": viLanguagePackage,
    "es": esLanguagePackage,
    "ar": arLanguagePackage,
    "fr": frLanguagePackage,
    "ru": ruLanguagePackage,
    "hi": hiLanguagePackage,
    "id": idLanguagePackage,
    "jp": jpLanguagePackage,
    "th": thLanguagePackage,
    "zh": zhLanguagePackage,
    "ko": koLanguagePackage,
    "de": deLanguagePackage,
  };
}
