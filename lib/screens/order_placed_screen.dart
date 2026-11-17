import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../widgets/ui.dart';

class OrderPlacedScreen extends StatelessWidget {
  const OrderPlacedScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const Spacer(),
          const CircleAvatar(
            radius: 64,
            backgroundColor: AppColors.teal,
            child: Icon(Icons.check_rounded, size: 70, color: Colors.white),
          ),
          const SizedBox(height: 34),
          const Text(
            'Pickup booked!',
            style: TextStyle(fontSize: 31, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 36),
            child: Text(
              "Saket Store will confirm shortly and assign a rider. We'll notify you at every step.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                color: AppColors.muted,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 42),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AppCard(
              child: const Column(
                children: [
                  Text(
                    'ORD261103K7Q2MZ',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Pickup · Tue, 3 Nov, 12:00 - 14:00',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Estimated total · ₹634.84',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Home'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brand,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Track order'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
