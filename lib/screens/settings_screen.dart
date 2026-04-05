import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../providers/settings_provider.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<SettingsProvider>(
          builder: (ctx, settings, _) => CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context)),
              SliverToBoxAdapter(child: _buildProfileCard(context, settings)),
              SliverToBoxAdapter(
                child: _buildSection('Notifications', [
                  _ToggleTile(
                    icon: Icons.notifications_rounded,
                    title: 'Enable Notifications',
                    subtitle: 'Receive alerts for transactions and reminders',
                    value: settings.notificationsEnabled,
                    onChanged: (v) {
                      settings.setNotifications(v);
                      if (v) NotificationService().requestPermissions();
                    },
                  ),
                  _ToggleTile(
                    icon: Icons.calendar_today_rounded,
                    title: 'Daily Summary',
                    subtitle: 'Get a daily spending summary at 8 PM',
                    value: settings.dailySummaryEnabled,
                    onChanged: settings.setDailySummary,
                    enabled: settings.notificationsEnabled,
                  ),
                  _ToggleTile(
                    icon: Icons.alarm_rounded,
                    title: 'Loan Reminders',
                    subtitle: 'Get reminded about upcoming loan due dates',
                    value: settings.loanRemindersEnabled,
                    onChanged: settings.setLoanReminders,
                    enabled: settings.notificationsEnabled,
                  ),
                ]),
              ),
              SliverToBoxAdapter(
                child: _buildSection('Security', [
                  _ToggleTile(
                    icon: Icons.fingerprint_rounded,
                    title: 'Biometric Lock',
                    subtitle: 'Require fingerprint or face ID on launch',
                    value: settings.biometricEnabled,
                    onChanged: settings.setBiometric,
                  ),
                ]),
              ),
              SliverToBoxAdapter(
                child: _buildSection('About', [
                  _InfoTile(
                    icon: Icons.info_rounded,
                    title: 'Version',
                    subtitle: '1.0.0',
                  ),
                  _InfoTile(
                    icon: Icons.flag_rounded,
                    title: 'Region',
                    subtitle: 'Kenya (KE)',
                  ),
                  _InfoTile(
                    icon: Icons.code_rounded,
                    title: 'Built with',
                    subtitle: 'Flutter + PesaSmart',
                  ),
                ]),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.go('/home'),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: AppColors.onSurface, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Text('Settings', style: AppTypography.headlineSm),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildProfileCard(BuildContext context, SettingsProvider settings) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A2E1D), Color(0xFF0F1F12)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  settings.userName.isNotEmpty
                      ? settings.userName[0].toUpperCase()
                      : 'U',
                  style: AppTypography.headlineSm.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(settings.userName, style: AppTypography.titleMd),
                  Text(settings.currency,
                      style: AppTypography.labelMd
                          .copyWith(color: AppColors.primary)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _editName(context, settings),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('Edit',
                    style: AppTypography.labelMd
                        .copyWith(color: AppColors.primary)),
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 100.ms).fadeIn(duration: 400.ms);
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.labelLg.copyWith(
            color: AppColors.primary,
            letterSpacing: 1.0,
            fontSize: 11,
          )),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  void _editName(BuildContext context, SettingsProvider settings) {
    final ctrl = TextEditingController(text: settings.userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainer,
        title: Text('Your Name', style: AppTypography.titleMd),
        content: TextField(
          controller: ctrl,
          style: AppTypography.bodyLg,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: AppTypography.labelLg
                    .copyWith(color: AppColors.onSurfaceVariant)),
          ),
          TextButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                settings.setUserName(ctrl.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: Text('Save',
                style:
                    AppTypography.labelLg.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleSm),
                  Text(subtitle,
                      style: AppTypography.labelSm,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: enabled ? onChanged : null,
              activeThumbColor: AppColors.primary,
              activeTrackColor: AppColors.primary.withValues(alpha: 0.3),
              inactiveThumbColor: AppColors.onSurfaceVariant,
              inactiveTrackColor: AppColors.surfaceContainerHighest,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoTile(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.onSurfaceVariant, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: AppTypography.titleSm)),
          Text(subtitle, style: AppTypography.labelMd),
        ],
      ),
    );
  }
}
