import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';
import 'package:mishkat/features/adhkar/presentation/cubit/adhkar_cubit.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/sleep_adhkar_body.dart';

// Sleep adhkar read from the bundled Hisn al-Muslim file.
class SleepAdhkarScreen extends StatelessWidget {
  // Creates the screen.
  const SleepAdhkarScreen({super.key});

  // Provides the cubit loaded with the sleep adhkar and builds the body.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AdhkarCubit>()..load(const [AdhkarKind.sleep]),
      child: const SleepAdhkarBody(),
    );
  }
}
