import 'package:flutter/material.dart';

import '../../core/app_export.dart';
import '../../routes/app_routes.dart';
import '../../services/supabase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import './widgets/profile_section_widget.dart';
import './widgets/settings_tile_widget.dart';
import './widgets/stat_card_widget.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({Key? key}) : super(key: key);

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _userProfile;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic>? stored;
    try {
      stored = await SupabaseService().getUserProfile();
      if (stored != null) {
        await prefs.setString('user_profile', jsonEncode(stored));
      }
    } catch (_) {
      // Fall back to cached profile data when Supabase is unavailable.
    }
    if (stored == null) {
      final storedText = prefs.getString('user_profile');
      if (storedText != null && storedText.isNotEmpty) {
        try {
          stored = jsonDecode(storedText) as Map<String, dynamic>;
        } catch (_) {}
      }
    }
    await Future.delayed(const Duration(milliseconds: 200));
    final profile = stored ?? _deriveProfileFallback();
    final demoPortfolios = [
      {'average_buy_price': 250.0, 'quantity': 20, 'current_value': 5800.0},
      {'average_buy_price': 120.0, 'quantity': 40, 'current_value': 5200.0},
    ];

    double totalInvested = 0;
    double totalCurrentValue = 0;
    for (var p in demoPortfolios) {
      final avg = (p['average_buy_price'] as num).toDouble();
      final qty = (p['quantity'] as num).toDouble();
      final curr = (p['current_value'] as num).toDouble();
      totalInvested += (avg * qty);
      totalCurrentValue += curr;
    }

    if (!mounted) return;
    setState(() {
      _userProfile = profile;
      _stats = {
        'totalInvested': totalInvested,
        'totalReturns': totalCurrentValue - totalInvested,
        'goalsAchieved': 0,
      };
      _isLoading = false;
    });
  }

  Map<String, dynamic> _deriveProfileFallback() {
    return {
      'full_name': 'Demo User',
      'email': 'demo@example.com',
      'phone': 'Not provided',
      'risk_profile': 'moderate',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editProfile,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildProfileHeader(),
                  _buildStatsSection(),
                  _buildPersonalInfoSection(),
                  _buildInvestmentPreferencesSection(),
                  _buildSecuritySection(),
                  _buildAppSettingsSection(),
                  _buildSupportSection(),
                  _buildLogoutButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Theme.of(context).primaryColor.withAlpha(26),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Theme.of(context).primaryColor,
                child: Text(
                  _userProfile?['full_name']?.substring(0, 1).toUpperCase() ??
                      'U',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _userProfile?['full_name'] ?? 'User',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            _userProfile?['email'] ?? '',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge('KYC Complete', Colors.green),
              const SizedBox(width: 8),
              _buildBadge('Bank Linked', Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: StatCardWidget(
              title: 'Total Invested',
              value: '₹${_stats['totalInvested']?.toStringAsFixed(0) ?? '0'}',
              icon: Icons.account_balance_wallet,
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatCardWidget(
              title: 'Returns',
              value: '₹${_stats['totalReturns']?.toStringAsFixed(0) ?? '0'}',
              icon: Icons.trending_up,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatCardWidget(
              title: 'Goals',
              value: '${_stats['goalsAchieved'] ?? 0}',
              icon: Icons.flag,
              color: Colors.purple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
    return ProfileSectionWidget(
      title: 'Personal Information',
      children: [
        SettingsTileWidget(
          icon: Icons.person,
          title: 'Full Name',
          subtitle: _userProfile?['full_name'] ?? '',
          onTap: () {},
        ),
        SettingsTileWidget(
          icon: Icons.email,
          title: 'Email',
          subtitle: _userProfile?['email'] ?? '',
          onTap: () {},
        ),
        SettingsTileWidget(
          icon: Icons.phone,
          title: 'Phone',
          subtitle: _userProfile?['phone'] ?? 'Not provided',
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildInvestmentPreferencesSection() {
    return ProfileSectionWidget(
      title: 'Investment Preferences',
      children: [
        SettingsTileWidget(
          icon: Icons.speed,
          title: 'Risk Profile',
          subtitle: _userProfile?['risk_profile']?.toString().toUpperCase() ??
              'MODERATE',
          trailing: TextButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.riskProfiling);
            },
            child: const Text('Retake'),
          ),
        ),
        SettingsTileWidget(
          icon: Icons.notifications,
          title: 'Market Alerts',
          trailing: Switch(
            value: true,
            onChanged: (value) {},
          ),
        ),
        SettingsTileWidget(
          icon: Icons.insights,
          title: 'Portfolio Updates',
          trailing: Switch(
            value: true,
            onChanged: (value) {},
          ),
        ),
      ],
    );
  }

  Widget _buildSecuritySection() {
    return ProfileSectionWidget(
      title: 'Security',
      children: [
        SettingsTileWidget(
          icon: Icons.fingerprint,
          title: 'Biometric Authentication',
          trailing: Switch(
            value: false,
            onChanged: (value) {},
          ),
        ),
        SettingsTileWidget(
          icon: Icons.lock,
          title: 'Change Password',
          onTap: () {},
        ),
        SettingsTileWidget(
          icon: Icons.security,
          title: 'Two-Factor Authentication',
          trailing: Switch(
            value: false,
            onChanged: (value) {},
          ),
        ),
      ],
    );
  }

  Widget _buildAppSettingsSection() {
    return ProfileSectionWidget(
      title: 'App Settings',
      children: [
        SettingsTileWidget(
          icon: Icons.language,
          title: 'Language',
          subtitle: 'English',
          onTap: () {},
        ),
        SettingsTileWidget(
          icon: Icons.palette,
          title: 'Theme',
          subtitle: 'Light',
          onTap: () {},
        ),
        SettingsTileWidget(
          icon: Icons.data_usage,
          title: 'Data Usage',
          subtitle: 'Optimized for Mobile',
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildSupportSection() {
    return ProfileSectionWidget(
      title: 'Support',
      children: [
        SettingsTileWidget(
          icon: Icons.help,
          title: 'Help & FAQ',
          onTap: () {},
        ),
        SettingsTileWidget(
          icon: Icons.headset_mic,
          title: 'Customer Service',
          onTap: () {},
        ),
        SettingsTileWidget(
          icon: Icons.feedback,
          title: 'Send Feedback',
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: _logout,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text('Logout'),
      ),
    );
  }

  void _editProfile() {
    final nameController =
        TextEditingController(text: _userProfile?['full_name'] ?? '');
    final phoneController =
        TextEditingController(text: _userProfile?['phone'] ?? '');

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                ),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final updatedProfile = {
                  ...?_userProfile,
                  'full_name': nameController.text.trim(),
                  'phone': phoneController.text.trim(),
                };
                try {
                  await SupabaseService().updateUserProfile(
                    fullName: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                  );
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Update failed: $e')),
                    );
                  }
                  return;
                }
                if (!mounted) return;
                setState(() {
                  _userProfile = updatedProfile;
                });
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('user_profile', jsonEncode(_userProfile));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated')),
                );
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await SupabaseService().signOut();
      await prefs.remove('auth_current_user_email');
      await prefs.remove('user_profile');
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.authentication);
      }
    }
  }
}
