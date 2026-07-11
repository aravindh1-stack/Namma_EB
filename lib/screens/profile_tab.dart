import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _connectionNameController = TextEditingController();
  final _serviceNumberController = TextEditingController();

  @override
  void dispose() {
    _connectionNameController.dispose();
    _serviceNumberController.dispose();
    super.dispose();
  }

  void _showAddConnectionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add New Connection',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                ),
                const SizedBox(height: 20),
                const Text('Connection Name', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _connectionNameController,
                  decoration: const InputDecoration(hintText: 'e.g. Shop, Upstairs Room'),
                ),
                const SizedBox(height: 16),
                const Text('Service / Contact Number', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _serviceNumberController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(hintText: 'e.g. +91 - XXXX- 375'),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    final name = _connectionNameController.text.trim();
                    final num = _serviceNumberController.text.trim();
                    if (name.isNotEmpty && num.isNotEmpty) {
                      Provider.of<AuthProvider>(context, listen: false).addConnection(name, num);
                      _connectionNameController.clear();
                      _serviceNumberController.clear();
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Add Connection'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showProUpgradeModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final auth = Provider.of<AuthProvider>(context);
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A), // Premium dark theme modal
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Upgrade to PRO',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Unlock the full power of NammaEB',
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
              ),
              const SizedBox(height: 24),

              // Feature rows
              _buildProFeatureRow(Icons.camera_enhance_rounded, 'AI Camera Meter Scanner', 'Instantly read units from your meter screen'),
              _buildProFeatureRow(Icons.account_tree_rounded, 'Manage up to 07 Home Connections', 'Track multiple bills effortlessly'),
              _buildProFeatureRow(Icons.dark_mode_rounded, 'Exclusive Dark/Gold Premium UI', 'Stunning aesthetics for professional use'),

              const SizedBox(height: 28),

              // Plan Cards Row
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Text('MONTHLY PLAN', style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
                          SizedBox(height: 6),
                          Text('₹125/mo', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                      decoration: BoxDecoration(
                        gradient: AppTheme.premiumGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Text('YEAR PLAN', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          SizedBox(height: 6),
                          Text('₹1199/yr', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Pay button (UI Only / Sets local Pro flag)
              ElevatedButton(
                onPressed: () {
                  auth.upgradeToPro();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Successfully upgraded to PRO membership!'),
                      backgroundColor: AppTheme.greenCharge,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.orangePremium,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Pay & Unlock PRO'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProFeatureRow(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.orangePremium, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final settings = Provider.of<SettingsProvider>(context);

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please log in.')));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Dark Header Section
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppTheme.headerGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              padding: EdgeInsets.fromLTRB(24, statusBarHeight + 20, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.flash_on_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text(
                                'Namma ',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'EB',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'TN PowerCalc',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.6),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Rates Synced Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.greenCharge,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Rates Synced: Govt Tariff 2024',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Profile Preferences & Sections
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Avatar & Info Row
                  Row(
                    children: [
                      const Icon(
                        Icons.account_circle_rounded,
                        size: 58,
                        color: AppTheme.textDark,
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Badge "Free Member"
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_user_rounded,
                                  color: Color(0xFF10B981),
                                  size: 11,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user.isPro ? 'PRO Member' : 'Free Member',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // UPGRADE TO PRO Banner
                  if (!user.isPro) ...[
                    GestureDetector(
                      onTap: _showProUpgradeModal,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF090D16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.workspace_premium_rounded,
                                  color: Color(0xFFEAB308),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'UPGRADE TO PRO',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Unlock AI Camera, Multiple Meters, Dark Theme.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Gold Get Pro button
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFB59440),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Get Pro for ₹1199/yr',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // CONNECTIONS HUB Section
                  const Text(
                    'CONNECTIONS HUB',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.premiumShadow,
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                    ),
                    child: Column(
                      children: [
                        ...user.connections.map((conn) => ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.home_outlined,
                                  color: Colors.blueAccent,
                                  size: 22,
                                ),
                              ),
                              title: Text(
                                conn.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                'Contact No: ${conn.serviceNumber}',
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 11,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.edit_note_rounded,
                                color: Colors.grey,
                                size: 24,
                              ),
                            )),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        // Add New Connection Box
                        Container(
                          margin: const EdgeInsets.all(16),
                          width: double.infinity,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: InkWell(
                            onTap: _showAddConnectionModal,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.lock_outline, color: Colors.grey, size: 16),
                                SizedBox(width: 8),
                                Text(
                                  'Add New Connection',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // PREFERENCES Section
                  const Text(
                    'PREFERENCES',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.premiumShadow,
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.notifications_none_rounded,
                              color: Colors.amber,
                              size: 22,
                            ),
                          ),
                          title: const Text(
                            'Meter Check Reminder',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            'Get notified on ${settings.reminderDay}rd of every month',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 11,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: settings.notificationsEnabled,
                                activeColor: const Color(0xFF10B981),
                                onChanged: (val) => settings.toggleNotifications(val),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 16, color: Color(0xFFF1F5F9)),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1FAE5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.translate_rounded,
                              color: Color(0xFF10B981),
                              size: 22,
                            ),
                          ),
                          title: const Text(
                            'Language',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                              fontSize: 14,
                            ),
                          ),
                          trailing: DropdownButton<String>(
                            value: settings.language,
                            underline: const SizedBox(),
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                            items: ['English', 'Tamil'].map((String val) {
                              return DropdownMenuItem<String>(
                                value: val,
                                child: Text(
                                  val,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) settings.setLanguage(val);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // HELP & SUPPORT Section
                  const Text(
                    'HELP & SUPPORT',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.premiumShadow,
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              color: Colors.grey,
                              size: 20,
                            ),
                          ),
                          title: const Text(
                            'Tariff Rules & Logic',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                              fontSize: 14,
                            ),
                          ),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('TNEB Tariff Rules 2024'),
                                content: const SingleChildScrollView(
                                  child: Text(
                                    'Domestic (LT-IA) telescopic billing:\n\n'
                                    'Tier 1 (<=500 Units):\n'
                                    '• First 100 units: Free\n'
                                    '• 101-200 units: Rs. 2.35 / unit\n'
                                    '• 201-400 units: Rs. 4.70 / unit\n'
                                    '• 401-500 units: Rs. 6.30 / unit\n\n'
                                    'Tier 2 (>500 Units):\n'
                                    '• First 100 units: Free\n'
                                    '• 101-400 units: Rs. 4.70 / unit\n'
                                    '• 401-500 units: Rs. 6.30 / unit\n'
                                    '• 501-600 units: Rs. 8.40 / unit\n'
                                    '• 601-800 units: Rs. 9.45 / unit\n'
                                    '• 801-1000 units: Rs. 10.50 / unit\n'
                                    '• >1000 units: Rs. 11.55 / unit\n\n'
                                    'Commercial (LT-V): Flat Rs. 8.50/unit\n'
                                    'Industrial (LT-III B): Flat Rs. 7.50/unit',
                                  ),
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                                ],
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.headset_mic_rounded,
                              color: Colors.grey,
                              size: 20,
                            ),
                          ),
                          title: const Text(
                            'Contact NammaEB Support',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                              fontSize: 14,
                            ),
                          ),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Support details: support@nammaeb.com')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Dev Option to restore Free mode for demonstration
                  if (user.isPro) ...[
                    Center(
                      child: TextButton(
                        onPressed: () {
                          auth.downgradeToFree();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Demo: Reverted profile to Free Member')),
                          );
                        },
                        child: const Text('Demo: Reset to Free Member', style: TextStyle(color: Colors.red)),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Logout button
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        auth.signOut();
                      },
                      icon: const Icon(Icons.logout, color: AppTheme.redDanger),
                      label: const Text(
                        'Logout Account',
                        style: TextStyle(
                          color: AppTheme.redDanger,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      '100% SECURE BY NAMMA EB\nV1.0',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 10,
                        height: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
