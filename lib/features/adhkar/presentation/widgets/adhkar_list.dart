import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/adhkar/data/models/dhikr_model.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/dhikr_card.dart';

// Scrollable list of one adhkar set, one card per dhikr.
class AdhkarList extends StatelessWidget {
  final List<DhikrModel> adhkar;
  final AdhkarKind kind;

  // Creates the list for the given set.
  const AdhkarList({super.key, required this.adhkar, required this.kind});

  // Builds the cards, or a message when the set is empty.
  @override
  Widget build(BuildContext context) {
    if (adhkar.isEmpty) return const StateMessageView(message: TextManager.adhkarEmpty);
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
      itemCount: adhkar.length,
      separatorBuilder: (_, __) => verticalSpace(12.h),
      itemBuilder: (_, i) => DhikrCard(dhikr: adhkar[i], kind: kind),
    );
  }
}
