// Holds the base URLs and paths of the Al Quran Cloud API (free, key-less, Tanzil-sourced text).
class EndPoints {
  EndPoints._();

  static const String baseUrl = 'https://api.alquran.cloud/v1';

  // Text edition with full Uthmani script from Tanzil.
  static const String quranEdition = 'quran-uthmani';

  // Default tafsir and reciter editions.
  static const String defaultTafsir = 'ar.muyassar';
  static const String defaultReciter = 'ar.alafasy';

  // Reciters listed outside the verse-by-verse editions.
  static const String minshawiReciter = 'ar.minshawi';
  static const String minshawiMujawwadReciter = 'ar.minshawimujawwad';
  static const String bannaReciter = 'ar.mahmoudalialbanna';

  // Reciters whose ayah-by-ayah audio comes from these EveryAyah folders, because Al Quran Cloud lists them only surah by
  // surah or, for Al-Minshawi mujawwad, serves his murattal recording under that name;
  // each checked to hold the first and last ayah of all 114 surahs.
  static const Map<String, String> everyAyahReciters = {
    bannaReciter: 'mahmoud_ali_al_banna_32kbps',
    minshawiMujawwadReciter: 'Minshawy_Mujawwad_64kbps',
    'ar.faresabbad': 'Fares_Abbad_64kbps',
    'ar.nasseralqatami': 'Nasser_Alqatami_128kbps',
    'ar.mohamedtablawi': 'Mohammad_al_Tablaway_128kbps',
  };

  // Reciters shown at the top of the list, in this order.
  static const List<String> pinnedReciters = [bannaReciter, minshawiReciter, minshawiMujawwadReciter, 'ar.husary'];

  // Tafsir al-Tabari, served by the Quran.com API because Al Quran Cloud does not carry it.
  static const String tabariTafsir = 'qurancom.tabari';
  static const int quranComTabariId = 15;

  // Returns the Quran.com API URL of one ayah's tafsir in the given Quran.com tafsir.
  static String quranComTafsir(int tafsirId, String ayahKey) =>
      'https://api.quran.com/api/v4/tafsirs/$tafsirId/by_ayah/$ayahKey';

  // Live stream of the Holy Quran Radio from Cairo, as played by the station's official website.
  static const String quranRadioCairoStream =
      'https://service.webvideocore.net/CL1olYogIrDWvwqiIKK7eCxOS4PStqG9DuEjAr2ZjZQtvS3d4y9r0cvRhvS17SGN/a_7a4vuubc6mo8.m3u8';

  // Official website of the Holy Quran Radio from Cairo.
  static const String quranRadioCairoWebsite = 'https://misrquran.gov.eg';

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
  // WhatsApp chat with the team, opening with a ready message that says it comes from the app.
  static final String whatsappChat =
      'https://wa.me/201097419073?text=${Uri.encodeComponent('بتواصل معكم من خلال تطبيق مشكاة بخصوص: ')}';

  // Returns the EveryAyah audio URL of one ayah, named by zero-padded surah and ayah numbers.
  static String everyAyahAudio(String folder, int surah, int ayah) =>
      'https://everyayah.com/data/$folder/${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';
}
