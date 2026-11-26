import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/adhkar/presentation/cubit/adhkar_cubit.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/adhkar_body.dart';

// Morning and evening adhkar read from the bundled Hisn al-Muslim files.
class AdhkarScreen extends StatelessWidget {
  // Creates the screen.
  const AdhkarScreen({super.key});

  // Provides the cubit and builds the body.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AdhkarCubit>()..load(AdhkarBody.tabs),
      child: const AdhkarBody(),
    );
  }
}
