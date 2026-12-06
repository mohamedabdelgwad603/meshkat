import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/widgets/classics_body.dart';

// Timeless recitations of great reciters who left no complete mushaf, with their ibtihalat, adhans and contemporaries.
class ClassicRecitationsScreen extends StatefulWidget {
  final ClassicTrackKind? initialKind;

  // Creates the screen, optionally opened on one section.
  const ClassicRecitationsScreen({super.key, this.initialKind});

  // Creates the screen state.
  @override
  State<ClassicRecitationsScreen> createState() => _ClassicRecitationsScreenState();
}

// Opens the shared cubit on the requested section once.
class _ClassicRecitationsScreenState extends State<ClassicRecitationsScreen> {
  final ClassicRecitationsCubit _cubit = getIt<ClassicRecitationsCubit>();

  // Loads the reciters the first time, or switches to the requested section.
  @override
  void initState() {
    super.initState();
    _cubit.open(kind: widget.initialKind);
  }

  // Provides the shared cubit and builds the body.
  @override
  Widget build(BuildContext context) => BlocProvider.value(value: _cubit, child: const ClassicsBody());
}
