import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/features/ayah_search/presentation/widgets/ayah_search_results_view.dart';
import 'package:mishkat/features/ayah_search/presentation/widgets/ayah_search_top_bar.dart';

// Search page: the back button and search box on top, the results below.
class AyahSearchBody extends StatelessWidget {
  final String initialQuery;

  // Creates the body with the words to show in the box at first.
  const AyahSearchBody({super.key, required this.initialQuery});

  // Builds the page.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.greyBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AyahSearchTopBar(initialQuery: initialQuery),
            const Expanded(child: AyahSearchResultsView()),
          ],
        ),
      ),
    );
  }
}
