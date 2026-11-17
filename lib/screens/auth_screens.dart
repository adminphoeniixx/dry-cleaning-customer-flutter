import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../core/app_theme.dart';
import '../widgets/ui.dart';
import 'customer_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController();
  final auth = AuthController();
  @override
  void dispose() {
    phone.dispose();
    auth.dispose();
    super.dispose();
  }

  Future<void> send() async {
    if (await auth.sendOtp(phone.text) && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OtpScreen(auth: auth)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Welcome',
    subtitle: 'Enter your mobile number to get started.',
    fields: [
      const _Label('Mobile number'),
      TextField(
        controller: phone,
        keyboardType: TextInputType.phone,
        maxLength: 10,
        decoration: input('10-digit mobile number'),
      ),
    ],
    auth: auth,
    buttonText: 'Send OTP',
    onPressed: send,
    footer: 'We’ll send a 4-digit verification code by SMS.',
  );
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.auth});
  final AuthController auth;
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final otp = TextEditingController();
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (widget.auth.resendIn > 0) setState(() => widget.auth.resendIn--);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    otp.dispose();
    super.dispose();
  }

  Future<void> verify() async {
    if (await widget.auth.verifyOtp(otp.text) && mounted) {
      if (widget.auth.user!.needsProfile) {
        // Keep LoginScreen in the route stack: it owns the shared controller
        // used by this screen and CompleteProfileScreen.
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CompleteProfileScreen(auth: widget.auth),
          ),
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const CustomerShell()),
          (_) => false,
        );
      }
    }
  }

  Future<void> resend() async {
    if (await widget.auth.sendOtp(widget.auth.phone!)) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 25),
          const Text(
            'Verify your number',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'We sent a 4-digit code to +91 ${widget.auth.phone}.',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 32),
          const _Label('One-time password'),
          TextField(
            controller: otp,
            keyboardType: TextInputType.number,
            maxLength: 4,
            autofocus: true,
            decoration: input('0000'),
          ),
          const SizedBox(height: 18),
          AnimatedBuilder(
            animation: widget.auth,
            builder: (_, child) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.auth.error != null)
                  Text(
                    widget.auth.error!,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                PrimaryButton(
                  label: widget.auth.isLoading
                      ? 'Verifying...'
                      : 'Verify & continue',
                  onPressed: widget.auth.isLoading ? null : verify,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: widget.auth.resendIn == 0 && !widget.auth.isLoading
                ? resend
                : null,
            child: Text(
              widget.auth.resendIn > 0
                  ? 'Resend OTP in ${widget.auth.resendIn}s'
                  : 'Resend OTP',
            ),
          ),
        ],
      ),
    ),
  );
}

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key, required this.auth});
  final AuthController auth;
  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty) {
      return;
    }
    if (await widget.auth.updateProfile(name.text.trim(), email.text.trim()) &&
        mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const CustomerShell()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Complete your profile',
    subtitle: 'Your mobile number is verified.',
    auth: widget.auth,
    buttonText: 'Continue',
    onPressed: save,
    fields: [
      const _Label('Full name'),
      TextField(
        controller: name,
        textCapitalization: TextCapitalization.words,
        decoration: input('e.g. Asha Verma'),
      ),
      const SizedBox(height: 16),
      const _Label('Email (optional)'),
      TextField(
        controller: email,
        keyboardType: TextInputType.emailAddress,
        decoration: input('you@example.com'),
      ),
    ],
  );
}

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.auth,
    required this.buttonText,
    required this.onPressed,
    this.footer,
  });
  final String title, subtitle, buttonText;
  final List<Widget> fields;
  final AuthController auth;
  final Future<void> Function() onPressed;
  final String? footer;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            const _LaundryMark(),
            const SizedBox(height: 26),
            Text(
              title,
              style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              style: const TextStyle(color: AppColors.muted, fontSize: 16),
            ),
            const SizedBox(height: 34),
            ...fields,
            AnimatedBuilder(
              animation: auth,
              builder: (_, child) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (auth.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        auth.error!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: auth.isLoading ? 'Please wait...' : buttonText,
                    onPressed: auth.isLoading ? null : onPressed,
                  ),
                ],
              ),
            ),
            const Spacer(),
            if (footer != null)
              Center(
                child: Text(
                  footer!,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

InputDecoration input(String hint) => InputDecoration(
  hintText: hint,
  counterText: '',
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.line),
  ),
);

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF44506B),
      ),
    ),
  );
}

class _LaundryMark extends StatelessWidget {
  const _LaundryMark();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 72,
    height: 72,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.asset('assets/images/app_icon.png', fit: BoxFit.cover),
    ),
  );
}
