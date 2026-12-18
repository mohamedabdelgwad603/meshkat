import 'package:equatable/equatable.dart';
import 'package:mishkat/features/reader/data/models/mushaf_surah_model.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_mushaf_model.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_page_model.dart';

// Base state of the reader for the readings other than Hafs.
abstract class RiwayaReaderState extends Equatable {
  // Creates the base state.
  const RiwayaReaderState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// Reader has not started loading.
class RiwayaReaderInitial extends RiwayaReaderState {
  // Creates the initial state.
  const RiwayaReaderInitial();
}

// The reading's mushaf is loading.
class RiwayaReaderLoading extends RiwayaReaderState {
  // Creates the loading state.
  const RiwayaReaderLoading();
}

// The reading's mushaf loaded and opened on a page.
class RiwayaReaderSuccess extends RiwayaReaderState {
  final RiwayaMushafModel mushaf;
  final int initialPageIndex;
  final int currentPageIndex;

  // Creates the success state.
  const RiwayaReaderSuccess({required this.mushaf, required this.initialPageIndex, required this.currentPageIndex});

  // Returns the page currently shown.
  RiwayaPageModel get currentPage => mushaf.pages[currentPageIndex];

  // Returns the surah the current page belongs to.
  MushafSurahModel get currentSurah => mushaf.surah(currentPage.firstWord.surah);

  // Returns a copy showing the given page.
  RiwayaReaderSuccess copyWith({int? currentPageIndex}) => RiwayaReaderSuccess(
        mushaf: mushaf,
        initialPageIndex: initialPageIndex,
        currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [mushaf, currentPageIndex];
}

// The reading's mushaf failed to load; message is a translation key.
class RiwayaReaderError extends RiwayaReaderState {
  final String message;

  // Creates the error state.
  const RiwayaReaderError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
