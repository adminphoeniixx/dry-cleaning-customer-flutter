import 'package:flutter/material.dart';

import 'booking_screen.dart';

/// Third booking stage: coupon, bill and payment preference.
class ReviewPayScreen extends StatelessWidget {
  const ReviewPayScreen({super.key});

  @override
  Widget build(BuildContext context) => const BookingScreen(startStep: 2);
}
