import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/app_theme/presentation/cubit/app_theme_cubit.dart';
import 'package:mishkat/features/app_theme/presentation/cubit/app_theme_state.dart';

// Redraws every screen, including those under the current one, when the colour scheme changes.
class AppThemeRedraw extends StatelessWidget {
  final Widget child;

  // Creates the redraw wrapper around the app.
  const AppThemeRedraw({super.key, required this.child});

  // Listens for scheme changes and rebuilds and repaints the whole tree.
  @override
  Widget build(BuildContext context) {
    return BlocListener<AppThemeCubit, AppThemeState>(
      listenWhen: (previous, current) => current is AppThemeSuccess,
      listener: (context, _) => _redrawAll(),
      child: child,
    );
  }

  // Marks every element for rebuild and every render object for repaint so cached colours and painters refresh.
  void _redrawAll() {
    final root = WidgetsBinding.instance.rootElement;
    if (root == null) return;
    void visit(Element element) {
      element.markNeedsBuild();
      element.renderObject?.markNeedsPaint();
      element.visitChildren(visit);
    }

    root.visitChildren(visit);
  }
}
