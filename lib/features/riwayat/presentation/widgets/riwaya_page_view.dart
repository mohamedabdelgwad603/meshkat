import 'package:flutter/material.dart';
import 'package:mishkat/features/riwayat/presentation/cubit/riwaya_reader_cubit.dart';
import 'package:mishkat/features/riwayat/presentation/cubit/riwaya_reader_state.dart';
import 'package:mishkat/features/riwayat/presentation/widgets/riwaya_page.dart';

// Horizontal pager of a reading's mushaf pages that swipes in reading direction.
class RiwayaPageView extends StatefulWidget {
  // Creates the pager.
  const RiwayaPageView({super.key});

  // Creates the pager state.
  @override
  State<RiwayaPageView> createState() => _RiwayaPageViewState();
}

// Owns the page controller opened on the initial page.
class _RiwayaPageViewState extends State<RiwayaPageView> {
  late final PageController _controller;
  late final RiwayaReaderSuccess _loaded;

  // Opens the controller on the requested page.
  @override
  void initState() {
    super.initState();
    _loaded = RiwayaReaderCubit.get(context).state as RiwayaReaderSuccess;
    _controller = PageController(initialPage: _loaded.initialPageIndex);
  }

  // Releases the controller.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Builds one mushaf page per item; the pages never change once loaded.
  @override
  Widget build(BuildContext context) {
    final mushaf = _loaded.mushaf;
    return PageView.builder(
      controller: _controller,
      itemCount: mushaf.pages.length,
      onPageChanged: RiwayaReaderCubit.get(context).onPageChanged,
      itemBuilder: (_, index) => RiwayaPage(page: mushaf.pages[index], mushaf: mushaf),
    );
  }
}
