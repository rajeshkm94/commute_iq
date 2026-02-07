import 'package:flutter/material.dart';

/// Supported locales for CommuteIQ (50+ languages)
class SupportedLocales {
  SupportedLocales._();

  // ============ Default Locale ============

  static const Locale english = Locale('en', 'US');

  // ============ Americas ============

  static const Locale englishUK = Locale('en', 'GB');
  static const Locale spanishLatam = Locale('es', 'MX');
  static const Locale spanishSpain = Locale('es', 'ES');
  static const Locale portugueseBrazil = Locale('pt', 'BR');
  static const Locale portuguesePortugal = Locale('pt', 'PT');
  static const Locale frenchCanada = Locale('fr', 'CA');

  // ============ Europe ============

  static const Locale french = Locale('fr', 'FR');
  static const Locale german = Locale('de', 'DE');
  static const Locale italian = Locale('it', 'IT');
  static const Locale russian = Locale('ru', 'RU');
  static const Locale dutch = Locale('nl', 'NL');
  static const Locale polish = Locale('pl', 'PL');
  static const Locale ukrainian = Locale('uk', 'UA');
  static const Locale swedish = Locale('sv', 'SE');
  static const Locale norwegian = Locale('nb', 'NO');
  static const Locale danish = Locale('da', 'DK');
  static const Locale finnish = Locale('fi', 'FI');
  static const Locale greek = Locale('el', 'GR');
  static const Locale czech = Locale('cs', 'CZ');
  static const Locale romanian = Locale('ro', 'RO');
  static const Locale hungarian = Locale('hu', 'HU');
  static const Locale serbian = Locale('sr', 'RS');
  static const Locale croatian = Locale('hr', 'HR');
  static const Locale bulgarian = Locale('bg', 'BG');
  static const Locale slovak = Locale('sk', 'SK');

  // ============ Asia ============

  static const Locale chineseSimplified = Locale('zh', 'CN');
  static const Locale chineseTraditional = Locale('zh', 'TW');
  static const Locale japanese = Locale('ja', 'JP');
  static const Locale korean = Locale('ko', 'KR');
  static const Locale vietnamese = Locale('vi', 'VN');
  static const Locale thai = Locale('th', 'TH');
  static const Locale indonesian = Locale('id', 'ID');
  static const Locale malay = Locale('ms', 'MY');
  static const Locale filipino = Locale('fil', 'PH');
  static const Locale lao = Locale('lo', 'LA');
  static const Locale khmer = Locale('km', 'KH');
  static const Locale burmese = Locale('my', 'MM');

  // ============ India (Indic Languages) ============

  static const Locale hindi = Locale('hi', 'IN');
  static const Locale bengali = Locale('bn', 'IN');
  static const Locale tamil = Locale('ta', 'IN');
  static const Locale telugu = Locale('te', 'IN');
  static const Locale marathi = Locale('mr', 'IN');
  static const Locale gujarati = Locale('gu', 'IN');
  static const Locale kannada = Locale('kn', 'IN');
  static const Locale malayalam = Locale('ml', 'IN');
  static const Locale punjabi = Locale('pa', 'IN');
  static const Locale urdu = Locale('ur', 'PK');
  static const Locale assamese = Locale('as', 'IN');
  static const Locale odia = Locale('or', 'IN');

  // ============ Middle East & Africa ============

  static const Locale arabic = Locale('ar', 'SA');
  static const Locale hebrew = Locale('he', 'IL');
  static const Locale turkish = Locale('tr', 'TR');
  static const Locale persian = Locale('fa', 'IR');
  static const Locale swahili = Locale('sw', 'KE');
  static const Locale amharic = Locale('am', 'ET');

  // ============ RTL Languages ============

  static const List<String> rtlLanguages = ['ar', 'he', 'fa', 'ur'];

  /// Check if a locale is RTL
  static bool isRtl(Locale locale) {
    return rtlLanguages.contains(locale.languageCode);
  }

  /// Check if a locale code is RTL (by language code string)
  static bool isRTL(String localeCode) {
    final languageCode = localeCode.split('_').first;
    return rtlLanguages.contains(languageCode);
  }

  /// Get display name from locale code string
  static String getName(String localeCode) {
    final parts = localeCode.split('_');
    final locale = Locale(parts[0], parts.length > 1 ? parts[1] : null);
    return getDisplayName(locale);
  }

  // ============ All Supported Locales ============

  static const List<Locale> all = [
    // Americas
    english,
    englishUK,
    spanishLatam,
    spanishSpain,
    portugueseBrazil,
    portuguesePortugal,
    frenchCanada,

    // Europe
    french,
    german,
    italian,
    russian,
    dutch,
    polish,
    ukrainian,
    swedish,
    norwegian,
    danish,
    finnish,
    greek,
    czech,
    romanian,
    hungarian,
    serbian,
    croatian,
    bulgarian,
    slovak,

    // Asia
    chineseSimplified,
    chineseTraditional,
    japanese,
    korean,
    vietnamese,
    thai,
    indonesian,
    malay,
    filipino,
    lao,
    khmer,
    burmese,

    // India
    hindi,
    bengali,
    tamil,
    telugu,
    marathi,
    gujarati,
    kannada,
    malayalam,
    punjabi,
    urdu,
    assamese,
    odia,

    // Middle East & Africa
    arabic,
    hebrew,
    turkish,
    persian,
    swahili,
    amharic,
  ];

  /// Get locale display name
  static String getDisplayName(Locale locale) {
    final names = {
      'en_US': 'English (US)',
      'en_GB': 'English (UK)',
      'es_MX': 'Español (Latinoamérica)',
      'es_ES': 'Español (España)',
      'pt_BR': 'Português (Brasil)',
      'pt_PT': 'Português (Portugal)',
      'fr_CA': 'Français (Canada)',
      'fr_FR': 'Français',
      'de_DE': 'Deutsch',
      'it_IT': 'Italiano',
      'ru_RU': 'Русский',
      'nl_NL': 'Nederlands',
      'pl_PL': 'Polski',
      'uk_UA': 'Українська',
      'sv_SE': 'Svenska',
      'nb_NO': 'Norsk',
      'da_DK': 'Dansk',
      'fi_FI': 'Suomi',
      'el_GR': 'Ελληνικά',
      'cs_CZ': 'Čeština',
      'ro_RO': 'Română',
      'hu_HU': 'Magyar',
      'sr_RS': 'Српски',
      'hr_HR': 'Hrvatski',
      'bg_BG': 'Български',
      'sk_SK': 'Slovenčina',
      'zh_CN': '简体中文',
      'zh_TW': '繁體中文',
      'ja_JP': '日本語',
      'ko_KR': '한국어',
      'vi_VN': 'Tiếng Việt',
      'th_TH': 'ไทย',
      'id_ID': 'Bahasa Indonesia',
      'ms_MY': 'Bahasa Melayu',
      'fil_PH': 'Filipino',
      'lo_LA': 'ລາວ',
      'km_KH': 'ភាសាខ្មែរ',
      'my_MM': 'မြန်မာ',
      'hi_IN': 'हिन्दी',
      'bn_IN': 'বাংলা',
      'ta_IN': 'தமிழ்',
      'te_IN': 'తెలుగు',
      'mr_IN': 'मराठी',
      'gu_IN': 'ગુજરાતી',
      'kn_IN': 'ಕನ್ನಡ',
      'ml_IN': 'മലയാളം',
      'pa_IN': 'ਪੰਜਾਬੀ',
      'ur_PK': 'اردو',
      'as_IN': 'অসমীয়া',
      'or_IN': 'ଓଡ଼ିଆ',
      'ar_SA': 'العربية',
      'he_IL': 'עברית',
      'tr_TR': 'Türkçe',
      'fa_IR': 'فارسی',
      'sw_KE': 'Kiswahili',
      'am_ET': 'አማርኛ',
    };

    final key = '${locale.languageCode}_${locale.countryCode}';
    return names[key] ?? locale.toString();
  }

  /// Get all locales as entries (locale code -> display name)
  static List<MapEntry<String, String>> get localeEntries {
    return all.map((locale) {
      final key = '${locale.languageCode}_${locale.countryCode}';
      return MapEntry(key, getDisplayName(locale));
    }).toList();
  }
}
