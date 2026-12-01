// Holds every translation key used by the UI.
class TextManager {
  TextManager._();

  // App
  static const String appName = 'appName';
  static const String appTagline = 'appTagline';
  static const String lightUponLight = 'lightUponLight';

  // App update
  static const String updateBadge = 'updateBadge';
  static const String updateTitle = 'updateTitle';
  static const String updateBody = 'updateBody';
  static const String updateRequiredBody = 'updateRequiredBody';
  static const String updateCurrentVersion = 'updateCurrentVersion';
  static const String updateNewVersion = 'updateNewVersion';
  static const String updateNow = 'updateNow';
  static const String updateLater = 'updateLater';

  // Daily reminders
  static const String reminderQuran = 'reminderQuran';
  static const String reminderSalawat = 'reminderSalawat';
  static const String reminderSayAllah = 'reminderSayAllah';
  static const String reminderTahlil = 'reminderTahlil';
  static const String reminderTawbah = 'reminderTawbah';

  // Errors & generic
  static const String errorTimeout = 'errorTimeout';
  static const String errorNoInternet = 'errorNoInternet';
  static const String errorServer = 'errorServer';
  static const String errorUnknown = 'errorUnknown';
  static const String errorCache = 'errorCache';
  static const String retry = 'retry';
  static const String close = 'close';

  // Bottom navigation
  static const String navHome = 'navHome';
  static const String navMushaf = 'navMushaf';
  static const String navListen = 'navListen';
  static const String navSaved = 'navSaved';
  static const String navSettings = 'navSettings';

  // Home
  static const String greeting = 'greeting';
  static const String searchQuran = 'searchQuran';
  static const String continueReading = 'continueReading';
  static const String continueAction = 'continueAction';
  static const String startReading = 'startReading';
  static const String startReadingHint = 'startReadingHint';
  static const String startAction = 'startAction';
  static const String lastReadMeta = 'lastReadMeta';
  static const String ayahProgress = 'ayahProgress';
  static const String quickSurahs = 'quickSurahs';
  static const String quickJuz = 'quickJuz';
  static const String quickTafsir = 'quickTafsir';
  static const String quickRecitations = 'quickRecitations';
  static const String dailyAyah = 'dailyAyah';
  static const String homeSectionToday = 'homeSectionToday';
  static const String surahAyahRef = 'surahAyahRef';

  // Surah index
  static const String mushafIndex = 'mushafIndex';
  static const String searchSurahHint = 'searchSurahHint';
  static const String tabSurahs = 'tabSurahs';
  static const String tabJuz = 'tabJuz';
  static const String tabBookmarks = 'tabBookmarks';
  static const String meccan = 'meccan';
  static const String medinan = 'medinan';
  static const String ayahsCount = 'ayahsCount';
  static const String juzNumber = 'juzNumber';
  static const String juzStart = 'juzStart';
  static const String noResults = 'noResults';
  static const String noBookmarks = 'noBookmarks';
  static const String noBookmarksHint = 'noBookmarksHint';

  // Reader
  static const String juzPage = 'juzPage';
  static const String ayahsLabel = 'ayahsLabel';
  static const String ayahN = 'ayahN';
  static const String surahName = 'surahName';
  static const String tafsirAction = 'tafsirAction';
  static const String listenAction = 'listenAction';
  static const String copyAction = 'copyAction';
  static const String shareAction = 'shareAction';
  static const String saveAction = 'saveAction';
  static const String savedAction = 'savedAction';
  static const String copied = 'copied';
  static const String bookmarkAdded = 'bookmarkAdded';
  static const String bookmarkRemoved = 'bookmarkRemoved';
  static const String showOtherTafsirs = 'showOtherTafsirs';
  static const String bookmarkPage = 'bookmarkPage';
  static const String readingSettings = 'readingSettings';
  static const String backAction = 'backAction';

  // Tafsir
  static const String tafsirTitle = 'tafsirTitle';
  static const String prevAyah = 'prevAyah';
  static const String nextAyah = 'nextAyah';
  static const String surahAyah = 'surahAyah';
  static const String tafsirSources = 'tafsirSources';

  // Player
  static const String nowPlaying = 'nowPlaying';
  static const String changeReciter = 'changeReciter';
  static const String chooseReciter = 'chooseReciter';
  static const String ayahOf = 'ayahOf';
  static const String surahOrdinal = 'surahOrdinal';
  static const String riwaya = 'riwaya';
  static const String repeatTimes = 'repeatTimes';
  static const String repeatOff = 'repeatOff';
  static const String sleepTimer = 'sleepTimer';
  static const String sleepIn = 'sleepIn';
  static const String downloadSurah = 'downloadSurah';
  static const String downloading = 'downloading';
  static const String downloaded = 'downloaded';
  static const String minimizePlayer = 'minimizePlayer';
  static const String playAction = 'playAction';
  static const String pauseAction = 'pauseAction';
  static const String loopSurah = 'loopSurah';
  static const String speed = 'speed';

  // Memorization
  static const String quickHifz = 'quickHifz';
  static const String hifzTitle = 'hifzTitle';
  static const String hifzSubtitle = 'hifzSubtitle';
  static const String hifzSurah = 'hifzSurah';
  static const String hifzChooseSurah = 'hifzChooseSurah';
  static const String hifzAyahCount = 'hifzAyahCount';
  static const String hifzRange = 'hifzRange';
  static const String hifzFrom = 'hifzFrom';
  static const String hifzTo = 'hifzTo';
  static const String hifzRangeLength = 'hifzRangeLength';
  static const String hifzAyahRepeat = 'hifzAyahRepeat';
  static const String hifzRangeRepeat = 'hifzRangeRepeat';
  static const String hifzRangeRepeatHint = 'hifzRangeRepeatHint';
  static const String hifzOff = 'hifzOff';
  static const String hifzRecitePause = 'hifzRecitePause';
  static const String hifzRecitePauseHint = 'hifzRecitePauseHint';
  static const String hifzSpeed = 'hifzSpeed';
  static const String hifzProgress = 'hifzProgress';
  static const String hifzStart = 'hifzStart';
  static const String hifzTest = 'hifzTest';
  static const String hifzAyahOf = 'hifzAyahOf';
  static const String hifzRepetitionOf = 'hifzRepetitionOf';
  static const String hifzReviewOf = 'hifzReviewOf';
  static const String hifzListen = 'hifzListen';
  static const String hifzReciteNow = 'hifzReciteNow';
  static const String hifzPaused = 'hifzPaused';
  static const String hifzPrevious = 'hifzPrevious';
  static const String hifzNext = 'hifzNext';
  static const String hifzRestart = 'hifzRestart';
  static const String hifzFinishedTitle = 'hifzFinishedTitle';
  static const String hifzFinishedBody = 'hifzFinishedBody';
  static const String hifzTestHint = 'hifzTestHint';
  static const String hifzFirstWordHint = 'hifzFirstWordHint';
  static const String hifzRevealWord = 'hifzRevealWord';
  static const String hifzRevealAyah = 'hifzRevealAyah';
  static const String hifzHide = 'hifzHide';
  static const String hifzMemorized = 'hifzMemorized';
  static const String hifzNeedsReview = 'hifzNeedsReview';
  static const String hifzScore = 'hifzScore';
  static const String hifzTestAgain = 'hifzTestAgain';

  // Fajr campaign
  static const String fajrSetupTitle = 'fajrSetupTitle';
  static const String fajrSetupLocation = 'fajrSetupLocation';
  static const String fajrSetupLocationHint = 'fajrSetupLocationHint';
  static const String fajrSetupNotifications = 'fajrSetupNotifications';
  static const String fajrSetupNotificationsHint = 'fajrSetupNotificationsHint';
  static const String fajrSetupExact = 'fajrSetupExact';
  static const String fajrSetupExactHint = 'fajrSetupExactHint';
  static const String fajrSetupAlarmKit = 'fajrSetupAlarmKit';
  static const String fajrSetupAlarmKitHint = 'fajrSetupAlarmKitHint';
  static const String fajrSetupAllow = 'fajrSetupAllow';
  static const String fajrSetupOpenSettings = 'fajrSetupOpenSettings';
  static const String fajrSetupAllDone = 'fajrSetupAllDone';
  static const String fajrAlarmNeedsLocation = 'fajrAlarmNeedsLocation';
  static const String fajrShareProgressText = 'fajrShareProgressText';
  static const String fajrShareCertificateText = 'fajrShareCertificateText';
  static const String creditsAdhkarTitle = 'creditsAdhkarTitle';
  static const String creditsAdhkarBody = 'creditsAdhkarBody';
  static const String fajrCampaignTitle = 'fajrCampaignTitle';
  static const String fajrCampaignSubtitle = 'fajrCampaignSubtitle';
  static const String fajrNotificationsTitle = 'fajrNotificationsTitle';
  static const String fajrNotificationsLink = 'fajrNotificationsLink';
  static const String fajrMasterSwitch = 'fajrMasterSwitch';
  static const String fajrMasterHint = 'fajrMasterHint';
  static const String fajrAlarmTitle = 'fajrAlarmTitle';
  static const String fajrAlarmHint = 'fajrAlarmHint';
  static const String fajrAlarmWhen = 'fajrAlarmWhen';
  static const String fajrAtTime = 'fajrAtTime';
  static const String fajrMinutesBefore = 'fajrMinutesBefore';
  static const String fajrAlarmSound = 'fajrAlarmSound';
  static const String fajrSoundGentle = 'fajrSoundGentle';
  static const String fajrSoundClassic = 'fajrSoundClassic';
  static const String fajrVibrate = 'fajrVibrate';
  static const String fajrSnooze = 'fajrSnooze';
  static const String fajrAutoStop = 'fajrAutoStop';
  static const String fajrMinutesShort = 'fajrMinutesShort';
  static const String fajrExactAlarmWarning = 'fajrExactAlarmWarning';
  static const String fajrAllowExact = 'fajrAllowExact';
  static const String fajrIosOldNote = 'fajrIosOldNote';
  static const String fajrAlarmKitNote = 'fajrAlarmKitNote';
  static const String fajrAlarmKitDenied = 'fajrAlarmKitDenied';
  static const String fajrBedtimeTitle = 'fajrBedtimeTitle';
  static const String fajrBedtimeHint = 'fajrBedtimeHint';
  static const String fajrBedtimeAfterIsha = 'fajrBedtimeAfterIsha';
  static const String fajrBedtimeFixed = 'fajrBedtimeFixed';
  static const String fajrBedtimeOffset = 'fajrBedtimeOffset';
  static const String fajrBedtimeAt = 'fajrBedtimeAt';
  static const String fajrPrayerNotificationsTitle = 'fajrPrayerNotificationsTitle';
  static const String fajrPrayerFajrSkipped = 'fajrPrayerFajrSkipped';
  static const String fajrPrayerNotificationsHint = 'fajrPrayerNotificationsHint';
  static const String fajrPrayerLeadLabel = 'fajrPrayerLeadLabel';
  static const String fajrPrayerAtTime = 'fajrPrayerAtTime';
  static const String fajrPrayerLeadBefore = 'fajrPrayerLeadBefore';
  static const String fajrSunriseHint = 'fajrSunriseHint';
  static const String fajrNotifSunriseTitle = 'fajrNotifSunriseTitle';
  static const String fajrNotifSunriseBody = 'fajrNotifSunriseBody';
  static const String fajrNotifPreTitle = 'fajrNotifPreTitle';
  static const String fajrNotifPreSunrise = 'fajrNotifPreSunrise';
  static const String fajrNotifPreBodyFew = 'fajrNotifPreBodyFew';
  static const String fajrNotifPreBodyMany = 'fajrNotifPreBodyMany';
  static const String fajrNotificationsBlocked = 'fajrNotificationsBlocked';
  static const String fajrNeedsLocation = 'fajrNeedsLocation';
  static const String fajrSetLocation = 'fajrSetLocation';
  static const String fajrNotifAlarmTitle = 'fajrNotifAlarmTitle';
  static const String fajrNotifAlarmBody = 'fajrNotifAlarmBody';
  static const String fajrNotifSnooze = 'fajrNotifSnooze';
  static const String fajrNotifStop = 'fajrNotifStop';
  static const String fajrNotifBedtimeBody = 'fajrNotifBedtimeBody';
  static const String fajrNotifEnableAlarm = 'fajrNotifEnableAlarm';
  static const String fajrNotifPrayer = 'fajrNotifPrayer';
  static const String fajrNotifRefresh = 'fajrNotifRefresh';
  static const String fajrHoldToWake = 'fajrHoldToWake';
  static const String fajrHoldHint = 'fajrHoldHint';
  static const String fajrPrayedToday = 'fajrPrayedToday';
  static const String fajrPrayedTodayDone = 'fajrPrayedTodayDone';
  static const String fajrMarkYesterday = 'fajrMarkYesterday';
  static const String fajrYesterdayMarked = 'fajrYesterdayMarked';
  static const String fajrStreak = 'fajrStreak';
  static const String fajrStreakZero = 'fajrStreakZero';
  static const String fajrLongestStreak = 'fajrLongestStreak';
  static const String fajrNextFajr = 'fajrNextFajr';
  static const String fajrAlarmOn = 'fajrAlarmOn';
  static const String fajrAlarmOff = 'fajrAlarmOff';
  static const String fajrChallengeTitle = 'fajrChallengeTitle';
  static const String fajrChallengeIntro = 'fajrChallengeIntro';
  static const String fajrChallengeStart = 'fajrChallengeStart';
  static const String fajrChallengeRestart = 'fajrChallengeRestart';
  static const String fajrChallengeProgress = 'fajrChallengeProgress';
  static const String fajrChallengeMissed = 'fajrChallengeMissed';
  static const String fajrChallengeEnded = 'fajrChallengeEnded';
  static const String fajrChallengeDone = 'fajrChallengeDone';
  static const String fajrShareCertificate = 'fajrShareCertificate';
  static const String fajrCertificateTitle = 'fajrCertificateTitle';
  static const String fajrCertificateBody = 'fajrCertificateBody';
  static const String fajrMonthStats = 'fajrMonthStats';
  static const String fajrMonthEncourage = 'fajrMonthEncourage';
  static const String fajrShareProgress = 'fajrShareProgress';
  static const String fajrInviteFriend = 'fajrInviteFriend';
  static const String fajrShareImageTitle = 'fajrShareImageTitle';
  static const String fajrShareDays = 'fajrShareDays';
  static const String fajrAvailableOn = 'fajrAvailableOn';
  static const String fajrQrHint = 'fajrQrHint';
  static const String fajrQrAppStore = 'fajrQrAppStore';
  static const String fajrQrGooglePlay = 'fajrQrGooglePlay';
  static const String fajrInviteText = 'fajrInviteText';
  static const String fajrShare = 'fajrShare';
  static const String fajrMorningTitle = 'fajrMorningTitle';
  static const String fajrOpenAdhkar = 'fajrOpenAdhkar';
  static const String adhkarTitle = 'adhkarTitle';
  static const String adhkarMorningTab = 'adhkarMorningTab';
  static const String adhkarEveningTab = 'adhkarEveningTab';
  static const String adhkarEmpty = 'adhkarEmpty';
  static const String adhkarCount = 'adhkarCount';
  static const String adhkarSleepTitle = 'adhkarSleepTitle';
  static const String adhkarHomeDayHint = 'adhkarHomeDayHint';
  static const String adhkarHomeSleepHint = 'adhkarHomeSleepHint';

  // Prayer times
  static const String prayerTimesTitle = 'prayerTimesTitle';
  static const String prayerFajr = 'prayerFajr';
  static const String prayerSunrise = 'prayerSunrise';
  static const String prayerDhuhr = 'prayerDhuhr';
  static const String prayerAsr = 'prayerAsr';
  static const String prayerMaghrib = 'prayerMaghrib';
  static const String prayerIsha = 'prayerIsha';
  static const String nextPrayer = 'nextPrayer';
  static const String prayerRemaining = 'prayerRemaining';
  static const String useMyLocation = 'useMyLocation';
  static const String chooseCity = 'chooseCity';
  static const String changeLocation = 'changeLocation';
  static const String locationNeededTitle = 'locationNeededTitle';
  static const String locationPrivacyNote = 'locationPrivacyNote';
  static const String locationDenied = 'locationDenied';
  static const String locationServiceOff = 'locationServiceOff';
  static const String locationUnavailable = 'locationUnavailable';
  static const String openDeviceSettings = 'openDeviceSettings';
  static const String searchCityHint = 'searchCityHint';
  static const String noCityResults = 'noCityResults';
  static const String prayerTimezoneNote = 'prayerTimezoneNote';
  static const String prayerSettingsTitle = 'prayerSettingsTitle';
  static const String asrMadhab = 'asrMadhab';
  static const String madhabShafii = 'madhabShafii';
  static const String madhabHanafi = 'madhabHanafi';
  static const String prayerAdjustments = 'prayerAdjustments';

  // Mutashabihat
  static const String mutashabihatTitle = 'mutashabihatTitle';
  static const String mutashabihatBanner = 'mutashabihatBanner';
  static const String mutashabihatView = 'mutashabihatView';
  static const String mutashabihatBadge = 'mutashabihatBadge';
  static const String mutashabihatIntro = 'mutashabihatIntro';
  static const String mutashabihatStats = 'mutashabihatStats';
  static const String mutashabihatShowAll = 'mutashabihatShowAll';
  static const String mutashabihatShowLess = 'mutashabihatShowLess';
  static const String noMutashabihat = 'noMutashabihat';
  static const String mutashabihatBrowseTitle = 'mutashabihatBrowseTitle';
  static const String mutashabihatHomeTitle = 'mutashabihatHomeTitle';
  static const String mutashabihatHomeBody = 'mutashabihatHomeBody';
  static const String mutashabihatSearchHint = 'mutashabihatSearchHint';
  static const String mutashabihatAllSurahs = 'mutashabihatAllSurahs';
  static const String mutashabihatSortMushaf = 'mutashabihatSortMushaf';
  static const String mutashabihatSortRepeated = 'mutashabihatSortRepeated';
  static const String mutashabihatResults = 'mutashabihatResults';
  static const String mutashabihatFirstAt = 'mutashabihatFirstAt';
  static const String noMutashabihatResults = 'noMutashabihatResults';

  // Reflections
  static const String reflectAction = 'reflectAction';
  static const String reflectedAction = 'reflectedAction';
  static const String bookmarksTab = 'bookmarksTab';
  static const String reflectionsTab = 'reflectionsTab';
  static const String newReflection = 'newReflection';
  static const String editReflection = 'editReflection';
  static const String reflectionHint = 'reflectionHint';
  static const String saveReflection = 'saveReflection';
  static const String deleteReflection = 'deleteReflection';
  static const String deleteReflectionTitle = 'deleteReflectionTitle';
  static const String deleteReflectionBody = 'deleteReflectionBody';
  static const String cancel = 'cancel';
  static const String reflectionSaved = 'reflectionSaved';
  static const String reflectionDeleted = 'reflectionDeleted';
  static const String noReflections = 'noReflections';
  static const String noReflectionsHint = 'noReflectionsHint';
  static const String openInMushaf = 'openInMushaf';
  static const String editedOn = 'editedOn';

  // Saved
  static const String savedTitle = 'savedTitle';
  static const String removeBookmark = 'removeBookmark';

  // Settings
  static const String settingsTitle = 'settingsTitle';
  static const String language = 'language';
  static const String arabic = 'arabic';
  static const String english = 'english';
  static const String quranFontSize = 'quranFontSize';
  static const String defaultReciter = 'defaultReciter';
  static const String sourcesTitle = 'sourcesTitle';
  static const String basmala = 'basmala';
  static const String version = 'version';
  static const String shareApp = 'shareApp';
  static const String rateApp = 'rateApp';
  static const String contactUs = 'contactUs';
  static const String contactUsSubtitle = 'contactUsSubtitle';
  static const String instagram = 'instagram';
  static const String facebook = 'facebook';
  static const String shareAppMessage = 'shareAppMessage';
  static const String shareAndroidLink = 'shareAndroidLink';
  static const String shareIosLink = 'shareIosLink';
  static const String storeLinkUnavailable = 'storeLinkUnavailable';
  static const String linkOpenFailed = 'linkOpenFailed';

  // Credits
  static const String creditsQuranTitle = 'creditsQuranTitle';
  static const String creditsQuranBody = 'creditsQuranBody';
  static const String creditsTafsirTitle = 'creditsTafsirTitle';
  static const String creditsTafsirBody = 'creditsTafsirBody';
  static const String creditsAudioTitle = 'creditsAudioTitle';
  static const String creditsAudioBody = 'creditsAudioBody';
  static const String creditsFontsTitle = 'creditsFontsTitle';
  static const String creditsFontsBody = 'creditsFontsBody';
  static const String creditsMutashabihatTitle = 'creditsMutashabihatTitle';
  static const String creditsMutashabihatBody = 'creditsMutashabihatBody';
  static const String creditsPrayerTimesTitle = 'creditsPrayerTimesTitle';
  static const String creditsPrayerTimesBody = 'creditsPrayerTimesBody';

  // Calendar
  static const String calendarTitle = 'calendarTitle';
  static const String calendarTodayLabel = 'calendarTodayLabel';
  static const String calendarHijriTab = 'calendarHijriTab';
  static const String calendarGregorianTab = 'calendarGregorianTab';
  static const String calendarHijriSuffix = 'calendarHijriSuffix';
  static const String calendarGregorianSuffix = 'calendarGregorianSuffix';
  static const String calendarGoToday = 'calendarGoToday';
  static const String calendarPreviousMonth = 'calendarPreviousMonth';
  static const String calendarNextMonth = 'calendarNextMonth';
  static const String calendarOffsetTitle = 'calendarOffsetTitle';
  static const String calendarOffsetHint = 'calendarOffsetHint';
  static const String calendarOffsetNone = 'calendarOffsetNone';
  static const String calendarOffsetPlus = 'calendarOffsetPlus';
  static const String calendarOffsetMinus = 'calendarOffsetMinus';
  static const String calendarOccasionsTitle = 'calendarOccasionsTitle';
  static const String calendarOutOfRange = 'calendarOutOfRange';
  static const String calendarHomeHint = 'calendarHomeHint';
  static const String weekdaySat = 'weekdaySat';
  static const String weekdaySun = 'weekdaySun';
  static const String weekdayMon = 'weekdayMon';
  static const String weekdayTue = 'weekdayTue';
  static const String weekdayWed = 'weekdayWed';
  static const String weekdayThu = 'weekdayThu';
  static const String weekdayFri = 'weekdayFri';
  static const String hijriMonth1 = 'hijriMonth1';
  static const String hijriMonth2 = 'hijriMonth2';
  static const String hijriMonth3 = 'hijriMonth3';
  static const String hijriMonth4 = 'hijriMonth4';
  static const String hijriMonth5 = 'hijriMonth5';
  static const String hijriMonth6 = 'hijriMonth6';
  static const String hijriMonth7 = 'hijriMonth7';
  static const String hijriMonth8 = 'hijriMonth8';
  static const String hijriMonth9 = 'hijriMonth9';
  static const String hijriMonth10 = 'hijriMonth10';
  static const String hijriMonth11 = 'hijriMonth11';
  static const String hijriMonth12 = 'hijriMonth12';
  static const String occasionHijriNewYear = 'occasionHijriNewYear';
  static const String occasionAshura = 'occasionAshura';
  static const String occasionRamadanStart = 'occasionRamadanStart';
  static const String occasionEidAlFitr = 'occasionEidAlFitr';
  static const String occasionArafah = 'occasionArafah';
  static const String occasionEidAlAdha = 'occasionEidAlAdha';
  static const String creditsCalendarTitle = 'creditsCalendarTitle';
  static const String creditsCalendarBody = 'creditsCalendarBody';

  // Languages and translations of the meanings
  static const String languageTitle = 'languageTitle';
  static const String languageHint = 'languageHint';
  static const String languageSearch = 'languageSearch';
  static const String languageEnglishInterface = 'languageEnglishInterface';
  static const String translationTitle = 'translationTitle';
  static const String translationFootnotes = 'translationFootnotes';
  static const String translationSource = 'translationSource';
  static const String translationVersion = 'translationVersion';
  static const String translationLoadError = 'translationLoadError';
  static const String translationChoose = 'translationChoose';
  static const String creditsTranslationsTitle = 'creditsTranslationsTitle';
  static const String creditsTranslationsBody = 'creditsTranslationsBody';
  static const String translationSourceQuranCom = 'translationSourceQuranCom';

  // App notifications switch
  static const String appNotificationsTitle = 'appNotificationsTitle';
  static const String appNotificationsHint = 'appNotificationsHint';
  static const String appNotificationsBlocked = 'appNotificationsBlocked';
}
