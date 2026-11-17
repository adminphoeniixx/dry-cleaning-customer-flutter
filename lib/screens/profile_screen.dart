import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/app_api.dart';
import '../api/constants/api_constants.dart';
import '../core/app_theme.dart';
import '../models/customer_user.dart';
import '../services/auth_service.dart';
import '../services/customer_api_service.dart';
import 'addresses_screen.dart';
import 'auth_screens.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService(appApiClient);
  late Future<CustomerUser> _user;

  @override
  void initState() {
    super.initState();
    _user = _auth.getMe();
  }

  void _reload() => setState(() => _user = _auth.getMe());

  Future<void> _showEditProfile(CustomerUser user) async {
    final name = TextEditingController(text: user.name ?? '');
    final email = TextEditingController(text: user.email ?? '');
    String? error;
    var saving = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email (optional)',
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (name.text.trim().isEmpty) {
                        setDialogState(() => error = 'Name is required.');
                        return;
                      }
                      setDialogState(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        await _auth.updateProfile(
                          name: name.text.trim(),
                          email: email.text.trim(),
                        );
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                        if (mounted) _reload();
                      } catch (_) {
                        setDialogState(() {
                          saving = false;
                          error = 'Profile update failed. Please try again.';
                        });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    email.dispose();
  }

  Future<void> _logoutUser() async {
    try {
      await _auth.unregisterDevice();
    } catch (_) {}
    try {
      await _auth.logout();
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiConstants.tokenKey);
    await prefs.remove(ApiConstants.userKey);
    appApiClient.setToken(null);
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 17, 16, 11),
        child: Text(
          'Profile',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      Expanded(
        child: FutureBuilder<CustomerUser>(
          future: _user,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Profile could not be loaded.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _reload,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final user = snapshot.data!;
            return RefreshIndicator(
              onRefresh: () async => _reload(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  _profileCard(user),
                  const SizedBox(height: 16),
                  _menuCard(context),
                  const SizedBox(height: 16),
                  _logout(),
                ],
              ),
            );
          },
        ),
      ),
    ],
  );

  Widget _profileCard(CustomerUser user) => Container(
    height: 112,
    padding: const EdgeInsets.all(18),
    decoration: _card(),
    child: Row(
      children: [
        CircleAvatar(
          radius: 38,
          backgroundColor: AppColors.brand,
          child: Text(
            _initial(user.name),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(width: 13),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name?.trim().isNotEmpty == true ? user.name! : 'Customer',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '+91 ${user.phone}${user.email?.isNotEmpty == true ? ' · ${user.email}' : ''}',
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => _showEditProfile(user),
          child: const Text(
            'Edit',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.brand,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  String _initial(String? name) {
    final value = name?.trim();
    return value?.isNotEmpty == true ? value![0].toUpperCase() : 'C';
  }

  Widget _menuCard(BuildContext context) => Container(
    decoration: _card(),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Column(
      children: [
        _menu(
          Icons.location_on_outlined,
          'Saved addresses',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddressesScreen()),
          ),
        ),
        _menu(
          Icons.receipt_long_outlined,
          'My orders',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('My orders')),
                body: const SafeArea(child: OrdersScreen()),
              ),
            ),
          ),
        ),
        _menu(
          Icons.help_outline,
          'Help & support',
          onTap: () => _showHelpSupport(context),
        ),
        _menu(
          Icons.phone_outlined,
          'Call Saket Store',
          last: true,
          onTap: () => _showStoreCall(context),
        ),
      ],
    ),
  );
  Widget _menu(
    IconData icon,
    String text, {
    bool last = false,
    VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    child: Container(
      height: 67,
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.brandSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.brand, size: 23),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.ink),
        ],
      ),
    ),
  );
  Widget _logout() => InkWell(
    onTap: _logoutUser,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      height: 66,
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.logout, color: Color(0xFFD92D20)),
          SizedBox(width: 8),
          Text(
            'Log out',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFFD92D20),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
  BoxDecoration _card() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [
      BoxShadow(color: Color(0x1010214D), blurRadius: 16, offset: Offset(0, 4)),
    ],
  );
}

void _showHelpSupport(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Colors.transparent,
  builder: (sheetContext) => _AppSheet(
    title: 'Help & support',
    subtitle: 'How can we help you today?',
    child: Column(
      children: [
        _SupportOption(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Chat with support',
          subtitle: 'Usually replies within a few minutes',
          onTap: () {
            Navigator.pop(sheetContext);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Support chat will be available shortly.'),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        _SupportOption(
          icon: Icons.receipt_long_outlined,
          title: 'Get help with an order',
          subtitle: 'Pickup, delivery, payment or invoice',
          onTap: () {
            Navigator.pop(sheetContext);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Select an order from My orders for help.'),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        _SupportOption(
          icon: Icons.mail_outline_rounded,
          title: 'Email us',
          subtitle: 'support@mamchandilaundry.com',
          onTap: () {},
        ),
      ],
    ),
  ),
);

void _showStoreCall(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Colors.transparent,
  builder: (sheetContext) => _AppSheet(
    title: 'Call Saket Store',
    subtitle: 'Talk to the store about pickup, delivery or your order.',
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.brandSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.brand,
                child: Icon(Icons.storefront_outlined, color: Colors.white),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saket Store',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Open today · 9:00 AM – 8:00 PM',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(sheetContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Calling Saket Store: 011 4900 0211'),
                ),
              );
            },
            icon: const Icon(Icons.phone_outlined),
            label: const Text('Call 011 4900 0211'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    ),
  ),
);

class _AppSheet extends StatelessWidget {
  const _AppSheet({
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    ),
  );
}

class _SupportOption extends StatelessWidget {
  const _SupportOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.background,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.brandSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.brand),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.ink),
          ],
        ),
      ),
    ),
  );
}

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(14),
                    child: const SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Change password',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Keep your account secure',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.brandSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_outline, color: AppColors.brand),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Use at least 8 characters with a mix of letters and numbers.',
                          style: TextStyle(color: AppColors.ink, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                _PasswordField(
                  label: 'Current password',
                  hidden: _hideCurrent,
                  onToggle: () => setState(() => _hideCurrent = !_hideCurrent),
                ),
                const SizedBox(height: 17),
                _PasswordField(
                  label: 'New password',
                  hidden: _hideNew,
                  onToggle: () => setState(() => _hideNew = !_hideNew),
                ),
                const SizedBox(height: 17),
                _PasswordField(
                  label: 'Confirm new password',
                  hidden: _hideConfirm,
                  onToggle: () => setState(() => _hideConfirm = !_hideConfirm),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Password updated successfully'),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brand,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Update password'),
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

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.label,
    required this.hidden,
    required this.onToggle,
  });
  final String label;
  final bool hidden;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 8),
      TextFormField(
        obscureText: hidden,
        decoration: InputDecoration(
          hintText: 'Enter $label'.toLowerCase(),
          suffixIcon: IconButton(
            onPressed: onToggle,
            icon: Icon(
              hidden
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
          ),
        ),
      ),
    ],
  );
}

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final _api = CustomerApiService();
  late Future<dynamic> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = _api.notifications();
  }

  void _reload() => setState(() => _notifications = _api.notifications());

  List<Map<String, dynamic>> _items(dynamic response) {
    final data = response is Map ? response['data'] ?? response : response;
    final list = data is Map ? data['data'] : data;
    return list is List
        ? list
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList()
        : const [];
  }

  Future<void> _markAllRead() async {
    await _api.markAllNotificationsRead();
    if (mounted) {
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(16, 17, 16, 0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notifications',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 1),
                  Text(
                    'Live notifications',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
          ],
        ),
      ),
      Expanded(
        child: FutureBuilder<dynamic>(
          future: _notifications,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: OutlinedButton(
                  onPressed: _reload,
                  child: const Text('Retry'),
                ),
              );
            }
            final items = _items(snapshot.data);
            if (items.isEmpty) {
              return const Center(child: Text('No notifications yet.'));
            }
            return RefreshIndicator(
              onRefresh: () async {
                _reload();
                await _notifications;
              },
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 21, 16, 20),
                itemCount: items.length,
                separatorBuilder: (_, index) => const SizedBox(height: 14),
                itemBuilder: (_, index) => _Notice.fromJson(
                  items[index],
                  onTap: () async {
                    final id = items[index]['id'];
                    if (id is num && items[index]['read_at'] == null) {
                      await _api.markNotificationRead(id.toInt());
                      if (mounted) {
                        _reload();
                      }
                    }
                  },
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}

class _Notice extends StatelessWidget {
  _Notice.fromJson(Map<String, dynamic> json, {this.onTap})
    : title = json['title']?.toString() ?? 'Notification',
      message = json['message']?.toString() ?? json['body']?.toString() ?? '',
      when = json['created_at']?.toString() ?? '',
      unread = json['read_at'] == null && json['is_read'] != true;
  final String title, message, when;
  final bool unread;
  final Future<void> Function()? onTap;
  @override
  Widget build(BuildContext c) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      height: unread ? 142 : 168,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unread ? Colors.white : AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: unread ? null : Border.all(color: AppColors.line),
        boxShadow: unread
            ? const [
                BoxShadow(
                  color: Color(0x1010214D),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: unread ? AppColors.brand : AppColors.brandSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              unread ? Icons.notifications_none : Icons.local_shipping_outlined,
              color: unread ? Colors.white : AppColors.brand,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (unread)
                      const CircleAvatar(
                        radius: 5,
                        backgroundColor: Color(0xFFD92D20),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.muted,
                    height: 1.38,
                  ),
                ),
                const Spacer(),
                Text(
                  when,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
