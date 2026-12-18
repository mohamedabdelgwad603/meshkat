import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/core/utills/text_manager.dart';

// The readings other than Hafs that the mushaf can be read in, each with its King Fahd Complex font and page layout.
enum Riwaya {
  warsh(TextManager.riwayaWarsh, FontManager.warsh, 'assets/quran/warsh_pages.json'),
  qalun(TextManager.riwayaQalun, FontManager.qalun, 'assets/quran/qalun_pages.json');

  final String label;
  final String fontFamily;
  final String asset;

  // Creates the reading with its name key, font family and layout asset.
  const Riwaya(this.label, this.fontFamily, this.asset);
}
