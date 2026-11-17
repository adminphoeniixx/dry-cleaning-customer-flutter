import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/customer_api_service.dart';
import 'select_clothes_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});
  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int tab = 0;
  bool hasUnreadNotifications = false;

  @override
  void initState() {
    super.initState();
    _loadUnreadNotifications();
  }

  Future<void> _loadUnreadNotifications() async {
    try {
      final count = await CustomerApiService().unreadNotificationCount();
      if (mounted) {
        setState(() => hasUnreadNotifications = count > 0);
      }
    } catch (_) {}
  }

  void book() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SelectClothesScreen()),
  );
  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      const OrdersScreen(),
      const SizedBox(),
      const AlertsScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: _CustomerNav(
        active: tab,
        hasUnreadNotifications: hasUnreadNotifications,
        onTap: (i) => i == 2 ? book() : setState(() => tab = i),
      ),
    );
  }
}

class _CustomerNav extends StatelessWidget {
  const _CustomerNav({
    required this.active,
    required this.onTap,
    required this.hasUnreadNotifications,
  });
  final int active;
  final ValueChanged<int> onTap;
  final bool hasUnreadNotifications;
  @override
  Widget build(BuildContext context) => Container(
    height: 94,
    padding: const EdgeInsets.fromLTRB(6, 9, 6, 8),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.line)),
    ),
    child: Row(
      children: [
        _nav(0, Icons.home_outlined, Icons.home, 'Home'),
        _nav(1, Icons.receipt_long_outlined, Icons.receipt_long, 'Orders'),
        Expanded(
          child: InkWell(
            onTap: () => onTap(2),
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -22,
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.brand,
                      borderRadius: BorderRadius.circular(19),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x55103FBC),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 31,
                    ),
                  ),
                ),
                const Positioned(
                  top: 46,
                  child: Text(
                    'Book',
                    style: TextStyle(
                      color: AppColors.brand,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _nav(
          3,
          Icons.notifications_none,
          Icons.notifications,
          'Alerts',
          badge: hasUnreadNotifications,
        ),
        _nav(4, Icons.person_outline, Icons.person, 'Profile'),
      ],
    ),
  );
  Widget _nav(
    int index,
    IconData idle,
    IconData selected,
    String label, {
    bool badge = false,
  }) {
    final on = active == index;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  on ? selected : idle,
                  color: on ? AppColors.brand : AppColors.muted,
                  size: 25,
                ),
                if (badge)
                  const Positioned(
                    right: -8,
                    top: -8,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: Color(0xFFD92D20),
                      child: Text(
                        '2',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: on ? AppColors.brand : AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
