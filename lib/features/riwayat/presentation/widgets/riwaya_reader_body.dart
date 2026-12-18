import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_mushaf_model.dart';
import 'package:mishkat/features/riwayat/presentation/cubit/riwaya_reader_cubit.dart';
import 'package:mishkat/features/riwayat/presentation/cubit/riwaya_reader_state.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_page.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_page_view.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_top_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Layout of a reading's mushaf: the top bar above the pages, a skeleton while loading, or the error with a retry.
class RiwayaReaderBody extends StatelessWidget {
  final RiwayaReaderArgs args;

  // Creates the body.
  const RiwayaReaderBody({super.key, required this.args});

  // Builds the layout for the current reader state.
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: ColorsManager.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: ColorsManager.greyBackground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              RiwayaTopBar(riwaya: args.riwaya),
              Expanded(
                child: BlocBuilder<RiwayaReaderCubit, RiwayaReaderState>(
                  buildWhen: (a, b) => a.runtimeType != b.runtimeType,
                  builder: (context, state) {
                    if (state is RiwayaReaderError) {
                      return StateMessageView(
                        message: state.message,
                        onRetry: () => RiwayaReaderCubit.get(context).load(args.riwaya, args.pageIndex),
                      );
                    }
                    if (state is! RiwayaReaderSuccess) {
                      final dummy = RiwayaMushafModel.dummy(args.riwaya);
                      return Skeletonizer(child: RiwayaPage(page: dummy.pages.first, mushaf: dummy));
                    }
                    return const RiwayaPageView();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
