import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/language/presentation/cubit/language_cubit.dart';
import 'package:mishkat/features/language/presentation/widgets/language_body.dart';

// Lets the user choose the app language, on first launch and later from the settings.
class LanguageScreen extends StatelessWidget {
  final LanguageArgs args;

  // Creates the screen.
  const LanguageScreen({super.key, required this.args});

  // Provides the cubit and builds the body.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LanguageCubit>()..load(),
      child: LanguageBody(firstLaunch: args.firstLaunch),
    );
  }
}
