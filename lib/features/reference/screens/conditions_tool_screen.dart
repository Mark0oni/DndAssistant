import 'package:flutter/material.dart';

import '../../../core/constants/reference_constants.dart';
import 'reference_items_screen.dart';

class ConditionsToolScreen extends StatelessWidget {
  const ConditionsToolScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ReferenceItemsScreen(
      categoryId: ReferenceConstants.categoryConditions,
    );
  }
}

