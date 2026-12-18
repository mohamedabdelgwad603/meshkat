import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/features/riwayat/data/datasources/riwaya_local_data_source.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_line_model.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_mushaf_model.dart';

// Checks that the bundled Warsh and Qalun mushafs are complete and laid out like the printed copies.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final riwaya in Riwaya.values) {
    group(riwaya.name, () {
      // Loads the reading's mushaf from the bundled asset.
      Future<RiwayaMushafModel> load() => RiwayaLocalDataSourceImp().getMushaf(riwaya);

      test('has 604 pages of 15 lines after the two opening pages', () async {
        final mushaf = await load();
        expect(mushaf.pages.length, 604);
        for (final page in mushaf.pages.skip(2)) {
          expect(page.lines.length, 15, reason: 'page ${page.number}');
        }
      });

      test('has 114 surahs and 6214 ayahs numbered in order, each ending with its mark', () async {
        final mushaf = await load();
        expect(mushaf.surahs.length, 114);
        final ends = <int, int>{};
        for (final page in mushaf.pages) {
          for (final line in page.lines) {
            for (final word in line.words) {
              if (!word.isAyahEnd) continue;
              expect(word.ayah, (ends[word.surah] ?? 0) + 1, reason: 'ayah ${word.surah}:${word.ayah}');
              ends[word.surah] = word.ayah;
            }
          }
        }
        for (final surah in mushaf.surahs) {
          expect(ends[surah.number], surah.ayahCount, reason: 'surah ${surah.number}');
        }
        expect(ends.values.fold<int>(0, (a, b) => a + b), 6214);
      });

      test('opens every surah with a header, and every surah but At-Tawbah with a basmala', () async {
        final mushaf = await load();
        final lines = [for (final page in mushaf.pages) ...page.lines];
        final headers = [for (var i = 0; i < lines.length; i++) if (lines[i].type == RiwayaLineType.surahHeader) i];
        expect([for (final i in headers) lines[i].surahNumber], List.generate(114, (i) => i + 1));
        for (final i in headers) {
          final surah = lines[i].surahNumber!;
          expect(lines[i + 1].type, surah == 9 ? RiwayaLineType.text : RiwayaLineType.basmala, reason: 'surah $surah');
        }
      });
    });
  }
}
