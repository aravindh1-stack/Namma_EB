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
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Dark Header Section
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppTheme.headerGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
              padding: EdgeInsets.fromLTRB(24, statusBarHeight + 20, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.isPro ? 'PRO Member 🌟' : 'Free Member',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: user.isPro ? AppTheme.orangePremium : Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      if (!user.isPro)
                        TextButton(
                          onPressed: _showProUpgradeModal,
                          style: TextButton.styleFrom(
                            backgroundColor: AppTheme.orangePremium,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('UPGRADE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Profile preferences
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pro Promo Box
                  if (!user.isPro) ...[
                    GestureDetector(
                      onTap: _showProUpgradeModal,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.premiumGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('UPGRADE TO PRO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                  SizedBox(height: 4),
                                  Text('Unlock multiple connections, premium dark theme, & automated reports for ₹1199/yr.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Connections Hub Section
                  const Text('CONNECTIONS HUB', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textLight, fontSize: 12, letterSpacing: 1.0)),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.premiumShadow,
                    ),
                    child: Column(
                      children: [
                        ...user.connections.map((conn) => ListTile(
                              leading: const Icon(Icons.flash_on, color: AppTheme.primaryNavy),
                              title: Text(conn.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                              subtitle: Text('Contact No: ${conn.serviceNumber}'),
                              trailing: user.connections.length > 1
                                  ? IconButton(
                                      icon: const Icon(Icons.delete_outline, color: AppTheme.redDanger),
                                      onPressed: () => auth.deleteConnection(conn.id),
                                    )
                                  : null,
                            )),
                        const Divider(height: 1),
                        ListTile(
                          onTap: _showAddConnectionModal,
                          leading: const Icon(Icons.add_circle_outline, color: AppTheme.primaryAccent),
                          title: const Text('Add New Connection', style: TextStyle(color: AppTheme.primaryAccent, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Preferences Section
                  const Text('PREFERENCES', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textLight, fontSize: 12, letterSpacing: 1.0)),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.premiumShadow,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: settings.notificationsEnabled,
                          onChanged: (val) => settings.toggleNotifications(val),
                          title: const Text('Meter Check Reminder', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                          subtitle: Text('Get notified on ${settings.reminderDay}rd of every month'),
                          activeColor: AppTheme.primaryAccent,
                          contentPadding: EdgeInsets.zero,
                        ),
                        const Divider(height: 16),
                        ListTile(
                          title: const Text('Language', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                          trailing: DropdownButton<String>(
                            value: settings.language,
                            underline: const SizedBox(),
                            items: ['English', 'Tamil'].map((String val) {
                              return DropdownMenuItem<String>(
                                value: val,
                                child: Text(val, style: const TextStyle(fontWeight: FontWeight.bold)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) settings.setLanguage(val);
                            },
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Help & Support
                  const Text('HELP & SUPPORT', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textLight, fontSize: 12, letterSpacing: 1.0)),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.premiumShadow,
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.info_outline, color: AppTheme.textDark),
                          title: const Text('Tariff Rules & Logic', style: TextStyle(fontWeight: FontWeight.bold)),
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
                                    '• 101-200 units: ₹2.35 / unit\n'
                                    '• 201-400 units: ₹4.70 / unit\n'
                                    '• 401-500 units: ₹6.30 / unit\n\n'
                                    'Tier 2 (>500 Units):\n'
                                    '• First 100 units: Free\n'
                                    '• 101-400 units: ₹4.70 / unit\n'
                                    '• 401-500 units: ₹6.30 / unit\n'
                                    '• 501-600 units: ₹8.40 / unit\n'
                                    '• 601-800 units: ₹9.45 / unit\n'
                                    '• 801-1000 units: ₹10.50 / unit\n'
                                    '• >1000 units: ₹11.55 / unit\n\n'
                                    'Commercial (LT-V): Flat ₹8.50/unit\n'
                                    'Industrial (LT-III B): Flat ₹7.50/unit',
                                  ),
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                                ],
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.support_agent, color: AppTheme.textDark),
                          title: const Text('Contact NammaEB Support', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  ],

                  // Logout button
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        auth.signOut();
                      },
                      icon: const Icon(Icons.logout, color: AppTheme.redDanger),
                      label: const Text('Logout Account', style: TextStyle(color: AppTheme.redDanger, fontWeight: FontWeight.bold)),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      '100% SECURE BY NAMMA EB\nV1.0',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 10, height: 1.5, fontWeight: FontWeight.bold),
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
