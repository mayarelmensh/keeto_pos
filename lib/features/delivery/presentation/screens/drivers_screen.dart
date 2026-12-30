import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../widgets/drivers_view.dart';

/// Takes the cash back from drivers, and gives them many orders at once.
class DriversScreen extends StatelessWidget {
  const DriversScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('الطيارين', 'Drivers'))),
        body: const DriversView(),
      );
}
