import 'package:eat_clean/app/common/utils/lang_utils.dart';
import 'package:eat_clean/app/common/utils/preferences_util.dart';
import 'package:eat_clean/const/resource.dart';
import 'package:get/get.dart';

class LanguageController extends GetxController implements GetxService {
  var currentLanguage = PreferencesUtil.getLanguage().obs;
  var previousLanguage = PreferencesUtil.getLanguage().obs;
  final List<String> lstLang = [
    'en',
    'hi',
    'es',
    'fr',
    'de',
    'id',
    'vi',
    'ru',
    'zh',
    'jp',
    'ko',
    "th",
    "ar",
  ];

  var listLanguage = [
    const LanguageModel(
      name: "English",
      code: "en",
      icon: R.ASSETS_IMAGES_EN_PNG,
    ),
    const LanguageModel(
      name: "हिन्दू",
      code: "hi",
      icon: R.ASSETS_IMAGES_HI_PNG,
    ),
    const LanguageModel(
      name: "Español",
      code: "es",
      icon: R.ASSETS_IMAGES_ES_PNG,
    ),
    const LanguageModel(
      name: "Français",
      code: "fr",
      icon: R.ASSETS_IMAGES_FR_PNG,
    ),
    const LanguageModel(
      name: "Deutsch",
      code: "de",
      icon: R.ASSETS_IMAGES_DE_PNG,
    ),
    const LanguageModel(
      name: "Indonesia",
      code: "id",
      icon: R.ASSETS_IMAGES_ID_PNG,
    ),
    const LanguageModel(
      name: "แบบไทย",
      code: "th",
      icon: R.ASSETS_IMAGES_TH_PNG,
    ),
    const LanguageModel(
      name: "Tiếng Việt",
      code: "vi",
      icon: R.ASSETS_IMAGES_VI_PNG,
    ),
    const LanguageModel(name: "日本語", code: "jp", icon: R.ASSETS_IMAGES_JP_PNG),
    const LanguageModel(name: "한국인", code: "ko", icon: R.ASSETS_IMAGES_KR_PNG),
    const LanguageModel(
      name: "Русский",
      code: "ru",
      icon: R.ASSETS_IMAGES_RU_PNG,
    ),
    const LanguageModel(name: "عربي", code: "ar", icon: R.ASSETS_IMAGES_AR_PNG),
    const LanguageModel(name: "中国人", code: "zh", icon: R.ASSETS_IMAGES_ZH_PNG),
  ];

  @override
  void onInit() {
    if (lstLang.contains(currentLanguage.value)) {
    } else {
      currentLanguage.value = 'en';
    }
    pushCurrentLangOnTop();
    super.onInit();
  }

  pushCurrentLangOnTop() {
    for (var i in listLanguage) {
      if (i.code == currentLanguage.value) {
        listLanguage.remove(i);
        listLanguage.insert(0, i);
      }
    }
  }

  Future<void> confirmChangeLanguage(code) async {
    currentLanguage.value = code;
  }

  save() async {
    await PreferencesUtil.putLanguage(currentLanguage.value);
    previousLanguage = PreferencesUtil.getLanguage().obs;
    LanguageUtil.changeLocale(currentLanguage.value);
    pushCurrentLangOnTop();
    Get.back();
  }

  foSave() async {
    await PreferencesUtil.putLanguage(currentLanguage.value);
    previousLanguage = PreferencesUtil.getLanguage().obs;
    LanguageUtil.changeLocale(currentLanguage.value);
    pushCurrentLangOnTop();
    // Get.offAll(() => const OnboardScreen());
  }

  void back() {
    currentLanguage.value = previousLanguage.value;
    LanguageUtil.changeLocale(previousLanguage.value);
    Get.back();
  }
}

class LanguageModel {
  final String name;
  final String code;
  final String icon;

  const LanguageModel({
    required this.name,
    required this.code,
    required this.icon,
  });
}
