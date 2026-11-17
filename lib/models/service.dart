import 'package:flutter/material.dart';

class LaundryService {
  const LaundryService(
    this.name,
    this.description,
    this.price,
    this.icon,
    this.color,
  );
  final String name, description;
  final int price;
  final IconData icon;
  final Color color;
}

const services = [
  LaundryService(
    'Wash & Fold',
    'Machine wash, dry & fold',
    79,
    Icons.local_laundry_service_outlined,
    Color(0xFF103FBC),
  ),
  LaundryService(
    'Wash & Iron',
    'Wash, dry and steam iron',
    109,
    Icons.checkroom_outlined,
    Color(0xFF02A88E),
  ),
  LaundryService(
    'Dry Clean',
    'Premium dry cleaning',
    99,
    Icons.dry_cleaning_outlined,
    Color(0xFF02A88E),
  ),
  LaundryService(
    'Steam Iron',
    'Steam press, per piece',
    15,
    Icons.iron_outlined,
    Color(0xFF103FBC),
  ),
];
