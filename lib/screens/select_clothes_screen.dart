import 'package:flutter/material.dart';

import '../models/service.dart';
import 'live_booking_screen.dart';

/// First booking stage: clothes and service selection.
class SelectClothesScreen extends StatelessWidget {
  const SelectClothesScreen({super.key, this.initialService});
  final LaundryService? initialService;

  @override
  Widget build(BuildContext context) => const LiveBookingScreen();
}
