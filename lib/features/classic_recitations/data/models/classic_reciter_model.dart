import 'package:equatable/equatable.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';

// A reciter or munshid of the timeless recitations with his recordings.
class ClassicReciterModel extends Equatable {
  final String id;
  final String nameAr;
  final String nameEn;
  final List<ClassicTrackModel> tracks;

  // Creates the reciter.
  const ClassicReciterModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.tracks,
  });

  // Returns the name for the current language.
  String name(bool isArabic) => isArabic ? nameAr : nameEn;

  // Returns the recordings of one kind, in their bundled order.
  List<ClassicTrackModel> tracksOf(ClassicTrackKind kind) => [
        for (final t in tracks)
          if (t.kind == kind) t,
      ];

  // Returns the sites the recordings of one kind stream from, in their first order of appearance.
  List<String> sourcesOf(ClassicTrackKind kind) => {
        for (final t in tracks)
          if (t.kind == kind && t.source.isNotEmpty) t.source,
      }.toList();

  // Returns the kinds this reciter has recordings of, in a fixed order.
  List<ClassicTrackKind> get kinds => [
        for (final k in ClassicTrackKind.values)
          if (tracks.any((t) => t.kind == k)) k,
      ];

  // Parses a reciter from the bundled section file.
  factory ClassicReciterModel.fromJson(Map<String, dynamic> json) => ClassicReciterModel(
        id: json['id'] as String,
        nameAr: json['nameAr'] as String,
        nameEn: json['nameEn'] as String,
        tracks: [
          for (final t in json['tracks'] as List<dynamic>) ClassicTrackModel.fromJson(t as Map<String, dynamic>),
        ],
      );

  // Builds a placeholder reciter for Skeletonizer loading states.
  factory ClassicReciterModel.dummy() => ClassicReciterModel(
        id: 'dummy',
        nameAr: 'محمد رفعت',
        nameEn: 'Mohamed Refaat',
        tracks: List.filled(8, ClassicTrackModel.dummy()),
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [id, tracks.length];
}
