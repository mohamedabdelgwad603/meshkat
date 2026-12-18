import 'package:flutter/widgets.dart';

// The app's icon set: Phosphor Icons (MIT), declared here so every screen uses the same family and only arrows flip in right-to-left layouts.
class AppIcons {
  AppIcons._();

  // Back navigation arrow; flips in right-to-left layouts.
  static const IconData back = IconData(0xe058, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter', matchTextDirection: true);

  // Small back caret; flips in right-to-left layouts.
  static const IconData backCaret = IconData(0xe138, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter', matchTextDirection: true);

  // Forward arrow; flips in right-to-left layouts.
  static const IconData forward = IconData(0xe06c, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter', matchTextDirection: true);

  // Chevron at the end of a tappable row; flips in right-to-left layouts.
  static const IconData chevron = IconData(0xe13a, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter', matchTextDirection: true);

  // Caret that opens a list below.
  static const IconData expand = IconData(0xe136, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Language.
  static const IconData translate = IconData(0xe4a2, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Search.
  static const IconData search = IconData(0xe30c, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Start playback.
  static const IconData play = IconData(0xe3d0, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Pause playback.
  static const IconData pause = IconData(0xe39e, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Stop a live broadcast.
  static const IconData stop = IconData(0xe46c, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Live radio broadcast.
  static const IconData broadcast = IconData(0xe0f2, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Previous ayah.
  static const IconData skipPrevious = IconData(0xe5a4, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Next ayah.
  static const IconData skipNext = IconData(0xe5a6, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Plain check mark.
  static const IconData check = IconData(0xe182, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Filled check in a circle, for something done.
  static const IconData checkCircle = IconData(0xe184, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Bookmark outline.
  static const IconData bookmark = IconData(0xe0ea, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Saved bookmark.
  static const IconData bookmarkFilled = IconData(0xe0ea, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Share.
  static const IconData share = IconData(0xe408, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Share out as a file or image.
  static const IconData export = IconData(0xeaf0, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Achievement or certificate.
  static const IconData medal = IconData(0xe320, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Dawn, used for Fajr.
  static const IconData sunrise = IconData(0xe5b6, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Morning.
  static const IconData sun = IconData(0xe472, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Evening.
  static const IconData moon = IconData(0xe330, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Bed, used for the sleep adhkar.
  static const IconData bed = IconData(0xe0cc, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Adjust settings.
  static const IconData sliders = IconData(0xe434, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Settings tab.
  static const IconData settings = IconData(0xe272, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Selected settings tab.
  static const IconData settingsFilled = IconData(0xe272, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Notifications.
  static const IconData bell = IconData(0xe5e8, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Notifications turned off.
  static const IconData bellOff = IconData(0xe0d4, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Use the device location.
  static const IconData myLocation = IconData(0xedd6, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Pick a city.
  static const IconData city = IconData(0xe102, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // A place on the map.
  static const IconData pin = IconData(0xe316, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Mushaf tab and surah.
  static const IconData book = IconData(0xe0e6, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Selected mushaf tab.
  static const IconData bookFilled = IconData(0xe0e6, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Tafsir.
  static const IconData tafsir = IconData(0xe8f2, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Written reflection.
  static const IconData note = IconData(0xe34c, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Write or edit.
  static const IconData edit = IconData(0xe3b4, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Similar phrases.
  static const IconData compare = IconData(0xe0a0, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Close.
  static const IconData close = IconData(0xe4f6, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Text to read.
  static const IconData article = IconData(0xe0a8, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Increase or add.
  static const IconData plus = IconData(0xe3d4, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Decrease.
  static const IconData minus = IconData(0xe32a, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Start again.
  static const IconData restart = IconData(0xe038, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Needs another round.
  static const IconData refresh = IconData(0xe036, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Reciter or reciting.
  static const IconData reciter = IconData(0xeca8, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Prayer times.
  static const IconData mosque = IconData(0xecee, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Information.
  static const IconData info = IconData(0xe2ce, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Listening tab.
  static const IconData headphones = IconData(0xe2a6, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Selected listening tab.
  static const IconData headphonesFilled = IconData(0xe2a6, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Alarm switched off.
  static const IconData alarm = IconData(0xe006, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Alarm switched on.
  static const IconData alarmFilled = IconData(0xe006, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Invite a friend.
  static const IconData invite = IconData(0xe4d0, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Reveal.
  static const IconData eye = IconData(0xe220, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Hide.
  static const IconData eyeOff = IconData(0xe224, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Sources and rights.
  static const IconData verified = IconData(0xe606, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Download or update.
  static const IconData download = IconData(0xe20c, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Rate the app.
  static const IconData star = IconData(0xe46a, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Time of day.
  static const IconData clock = IconData(0xe19a, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Loop.
  static const IconData repeat = IconData(0xe3f6, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Self-test.
  static const IconData exam = IconData(0xe742, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Recite aloud.
  static const IconData microphone = IconData(0xe326, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Tip.
  static const IconData lightbulb = IconData(0xe2dc, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Go to an ayah by its number.
  static const IconData goToAyah = IconData(0xe2f6, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Image.
  static const IconData image = IconData(0xe2ca, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Home tab.
  static const IconData home = IconData(0xe2c2, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Selected home tab.
  static const IconData homeFilled = IconData(0xe2c2, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Juz grid.
  static const IconData grid = IconData(0xe464, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Filter a list.
  static const IconData filter = IconData(0xe268, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Challenge.
  static const IconData trophy = IconData(0xe67e, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Delete.
  static const IconData trash = IconData(0xe4a6, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Copy.
  static const IconData copy = IconData(0xe1ca, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Calculation method.
  static const IconData calculator = IconData(0xe538, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Progress.
  static const IconData progress = IconData(0xe156, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Highlight.
  static const IconData sparkle = IconData(0xe6a2, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Warning.
  static const IconData warning = IconData(0xe4e2, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Saved tab.
  static const IconData bookmarks = IconData(0xe0ec, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Selected saved tab.
  static const IconData bookmarksFilled = IconData(0xe0ec, fontFamily: 'PhosphorFill', fontPackage: 'phosphor_flutter');

  // Calendar page.
  static const IconData calendar = IconData(0xe10a, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // Hands raised in supplication, for ibtihalat.
  static const IconData handsPraying = IconData(0xecc8, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');

  // A person speaking, for contemporary reciters.
  static const IconData userSound = IconData(0xeca8, fontFamily: 'PhosphorRegular', fontPackage: 'phosphor_flutter');
}
