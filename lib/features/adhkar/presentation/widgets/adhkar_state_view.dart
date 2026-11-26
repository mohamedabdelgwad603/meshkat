import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/adhkar/presentation/cubit/adhkar_cubit.dart';
import 'package:mishkat/features/adhkar/presentation/cubit/adhkar_state.dart';

// Shows a loader, an error with retry, or the loaded adhkar built by the given builder.
class AdhkarStateView extends StatelessWidget {
  final Widget Function(AdhkarSuccess state) builder;

  // Creates the view.
  const AdhkarStateView({super.key, required this.builder});

  // Builds the widget that matches the current state.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdhkarCubit, AdhkarState>(
      builder: (context, state) {
        if (state is AdhkarError) {
          return StateMessageView(message: state.message, onRetry: AdhkarCubit.get(context).reload);
        }
        if (state is! AdhkarSuccess) return const Center(child: CircularProgressIndicator());
        return builder(state);
      },
    );
  }
}
