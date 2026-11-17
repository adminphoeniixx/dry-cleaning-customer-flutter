import 'package:flutter/material.dart';

import 'booking_screen.dart';

/// Second booking stage: address, slot and rider instructions.
class PickupDeliveryScreen extends StatelessWidget {
  const PickupDeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) => const BookingScreen(startStep: 1);
}
