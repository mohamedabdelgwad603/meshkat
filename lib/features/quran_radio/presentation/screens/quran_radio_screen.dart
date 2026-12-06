import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_cubit.dart';
import 'package:mishkat/features/quran_radio/presentation/widgets/quran_radio_body.dart';

// Live broadcast of the Holy Quran Radio from Cairo.
class QuranRadioScreen extends StatelessWidget {
  // Creates the screen.
  const QuranRadioScreen({super.key});

  // Provides the shared radio cubit and builds the body.
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(value: getIt<QuranRadioCubit>(), child: const QuranRadioBody());
  }
}
