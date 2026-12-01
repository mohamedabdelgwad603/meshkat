// Holds the base URLs and paths of the Al Quran Cloud API (free, key-less, Tanzil-sourced text).
class EndPoints {
  EndPoints._();

  static const String baseUrl = 'https://api.alquran.cloud/v1';

  // Text edition with full Uthmani script from Tanzil.
  static const String quranEdition = 'quran-uthmani';

  // Default tafsir and reciter editions.
  static const String defaultTafsir = 'ar.muyassar';
  static const String defaultReciter = 'ar.alafasy';

  // Reciters listed outside the verse-by-verse editions; Al-Banna's ayah audio comes from EveryAyah.
  static const String minshawiReciter = 'ar.minshawi';
  static const String bannaReciter = 'ar.mahmoudalialbanna';
  static const String bannaEveryAyahFolder = 'mahmoud_ali_al_banna_32kbps';

  // Reciters shown at the top of the list, in this order.
  static const List<String> pinnedReciters = [bannaReciter, minshawiReciter, 'ar.husary'];

  // Tafsir al-Tabari, served by the Quran.com API because Al Quran Cloud does not carry it.
  static const String tabariTafsir = 'qurancom.tabari';
  static const int quranComTabariId = 15;

  // Returns the Quran.com API URL of one ayah's tafsir in the given Quran.com tafsir.
  static String quranComTafsir(int tafsirId, String ayahKey) =>
      'https://api.quran.com/api/v4/tafsirs/$tafsirId/by_ayah/$ayahKey';

  // QuranEnc.com list of Quran translations, with each one's source, version and last update.
  static const String quranEncTranslations = 'https://quranenc.com/api/v1/translations/list';

  // Returns the QuranEnc.com URL of one surah in the given translation.
  static String quranEncSurah(String translationKey, int surah) =>
      'https://quranenc.com/api/v1/translation/sura/$translationKey/$surah';

  // Returns the Quran.com API URL of one surah in the given Quran.com translation, for languages QuranEnc.com lacks.
  static String quranComTranslation(int translationId, int surah) =>
      'https://api.quran.com/api/v4/quran/translations/$translationId?chapter_number=$surah';

  // Lists the 114 surahs with their metadata.
  static const String surahs = '/surah';

  // Lists editions filtered by format, type and language.
  static const String editions = '/edition';

  // Returns a surah in the given edition.
  static String surah(int number, String edition) => '/surah/$number/$edition';

  // Returns one ayah (global number or "surah:ayah") in the given edition.
  static String ayah(String reference, String edition) => '/ayah/$reference/$edition';

  // Store pages shared in the Fajr campaign invitation.
  static const String appStoreUrl = 'https://apps.apple.com/app/id6829432292';
  static const String googlePlayUrl = 'https://play.google.com/store/apps/details?id=com.mishkat.mishkat';

  // Official social media pages of the app.
  static const String instagramPage = 'https://www.instagram.com/meshkat1244';
  static const String facebookPage = 'https://www.facebook.com/mshkat.874925';

  // Returns the EveryAyah audio URL of one ayah, named by zero-padded surah and ayah numbers.
  static String everyAyahAudio(String folder, int surah, int ayah) =>
      'https://everyayah.com/data/$folder/${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';
}
