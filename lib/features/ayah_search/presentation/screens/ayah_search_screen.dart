import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/ayah_search/presentation/cubit/ayah_search_cubit.dart';
import 'package:mishkat/features/ayah_search/presentation/widgets/ayah_search_body.dart';

// Search in the words of every ayah of the Quran.
class AyahSearchScreen extends StatelessWidget {
  final AyahSearchArgs args;

  // Creates the search screen.
  const AyahSearchScreen({super.key, required this.args});

  // Provides the search cubit, starting with any words passed in, and builds the body.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AyahSearchCubit>()..search(args.initialQuery),
      child: AyahSearchBody(initialQuery: args.initialQuery),
    );
  }
}
