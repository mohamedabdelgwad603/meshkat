import 'package:equatable/equatable.dart';
import 'package:mishkat/features/reader/data/models/ayah_model.dart';
import 'package:mishkat/features/reader/data/models/mushaf_model.dart';
import 'package:mishkat/features/reader/data/models/mushaf_page_model.dart';
import 'package:mishkat/features/reader/data/models/mushaf_surah_model.dart';

// Base state of the mushaf reader.
abstract class ReaderState extends Equatable {
  // Creates the base state.
  const ReaderState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// Reader has not started loading.
class ReaderInitial extends ReaderState {
  // Creates the initial state.
  const ReaderInitial();
}

// Mushaf is loading.
class ReaderLoading extends ReaderState {
  // Creates the loading state.
  const ReaderLoading();
}

// Mushaf loaded and opened on a page.
class ReaderSuccess extends ReaderState {
  final MushafModel mushaf;
  final int initialPageIndex;
  final int currentPageIndex;
  final int? selectedSurah;
  final int? selectedAyah;
  final int? highlightedSurah;
  final int? highlightedAyah;
  final int jumpRequest;

  // Creates the success state; jumpRequest grows each time the pager must move to currentPageIndex.
  const ReaderSuccess({
    required this.mushaf,
    required this.initialPageIndex,
    required this.currentPageIndex,
    this.selectedSurah,
    this.selectedAyah,
    this.highlightedSurah,
    this.highlightedAyah,
    this.jumpRequest = 0,
  });

  // Returns the page currently shown.
  MushafPageModel get currentPage => mushaf.pages[currentPageIndex];

  // Returns the surah the current page belongs to.
  MushafSurahModel get currentSurah => mushaf.surah(currentPage.firstWord.surah);

  // Tells whether an ayah is selected.
  bool get hasSelection => selectedSurah != null && selectedAyah != null;

  // Returns the surah of the ayah to shade on the page: the selected one, or else the one opened from a search.
  int? get shadedSurah => hasSelection ? selectedSurah : highlightedSurah;

  // Returns the number of the ayah to shade on the page: the selected one, or else the one opened from a search.
  int? get shadedAyah => hasSelection ? selectedAyah : highlightedAyah;

  // Returns the selected ayah, or null when nothing is selected.
  AyahModel? get selectedAyahModel => hasSelection ? mushaf.ayah(selectedSurah!, selectedAyah!) : null;

  // Returns a copy with the given fields replaced; pass clearSelection to deselect and clearHighlight to drop the shading.
  ReaderSuccess copyWith({
    int? currentPageIndex,
    int? selectedSurah,
    int? selectedAyah,
    bool clearSelection = false,
    bool clearHighlight = false,
  }) =>
      ReaderSuccess(
        mushaf: mushaf,
        initialPageIndex: initialPageIndex,
        currentPageIndex: currentPageIndex ?? this.currentPageIndex,
        selectedSurah: clearSelection ? null : (selectedSurah ?? this.selectedSurah),
        selectedAyah: clearSelection ? null : (selectedAyah ?? this.selectedAyah),
        highlightedSurah: clearHighlight ? null : highlightedSurah,
        highlightedAyah: clearHighlight ? null : highlightedAyah,
        jumpRequest: jumpRequest,
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props =>
      [mushaf, currentPageIndex, selectedSurah, selectedAyah, highlightedSurah, highlightedAyah, jumpRequest];
}

// Mushaf failed to load; message is a translation key.
class ReaderError extends ReaderState {
  final String message;

  // Creates the error state.
  const ReaderError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
