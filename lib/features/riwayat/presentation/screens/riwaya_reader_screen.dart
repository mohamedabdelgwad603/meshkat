import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/riwayat/presentation/cubit/riwaya_reader_cubit.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_reader_body.dart';

// Mushaf reader for a reading other than Hafs, opened on a page.
class RiwayaReaderScreen extends StatelessWidget {
  final RiwayaReaderArgs args;

  // Creates the reader for the given reading and page.
  const RiwayaReaderScreen({super.key, required this.args});

  // Provides the reader cubit and builds the body.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RiwayaReaderCubit>()..load(args.riwaya, args.pageIndex),
      child: RiwayaReaderBody(args: args),
    );
  }
}
