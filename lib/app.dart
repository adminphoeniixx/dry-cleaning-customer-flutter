import 'package:flutter/material.dart';

import 'controllers/auth_controller.dart';
import 'core/app_theme.dart';
import 'screens/auth_screens.dart';
import 'screens/customer_shell.dart';

class LaundryApp extends StatelessWidget {
  const LaundryApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Mamchandi Laundry',
    theme: AppTheme.light,
    builder: (context, child) => MediaQuery.withNoTextScaling(child: child!),
    home: const _SessionGate(),
  );
}

class _SessionGate extends StatefulWidget {
  const _SessionGate();

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  final _auth = AuthController();
  late final Future<void> _restore = _auth.restoreSession();

  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _restore,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return _auth.isAuthenticated ? const CustomerShell() : const LoginScreen();
    },
  );
}
