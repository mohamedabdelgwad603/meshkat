import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_state.dart';

// Shows a short message when saving or removing a recording fails.
class ClassicDownloadErrorListener extends StatelessWidget {
  final Widget child;

  // Creates the listener around the page.
  const ClassicDownloadErrorListener({super.key, required this.child});

  // Listens for a new download failure, shows it once and forgets it.
  @override
  Widget build(BuildContext context) {
    return BlocListener<ClassicRecitationsCubit, ClassicRecitationsState>(
      listenWhen: (previous, current) =>
          current is ClassicRecitationsSuccess &&
          current.downloadError != null &&
          (previous is! ClassicRecitationsSuccess || previous.downloadError != current.downloadError),
      listener: (context, _) {
        context.showSnack(CustomText(
          text: TextManager.classicDownloadFailed,
          style: getMediumStyle(context: context, color: ColorsManager.white),
        ));
        ClassicRecitationsCubit.get(context).clearDownloadError();
      },
      child: child,
    );
  }
}
