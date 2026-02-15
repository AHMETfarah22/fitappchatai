import 'package:flutter/material.dart';
import '../constants.dart';
import '../widgets/custom_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkMode = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Ayarlar", style: AppTextStyles.heading),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("GENEL", style: AppTextStyles.label.copyWith(color: AppColors.primary)),
            const SizedBox(height: 12),
            _buildSwitchTile(
              "Bildirimler", 
              "Hatırlatıcıları ve güncellemeleri al", 
              _notificationsEnabled, 
              (val) => setState(() => _notificationsEnabled = val)
            ),
            _buildSwitchTile(
              "Karanlık Mod", 
              "Koyu tema kullan", 
              _darkMode, 
              (val) => setState(() => _darkMode = val)
            ),
            
            const SizedBox(height: 24),
            Text("HESAP & GÜVENLİK", style: AppTextStyles.label.copyWith(color: AppColors.primary)),
            const SizedBox(height: 12),
            _buildSettingsTile("Hesabımı Yönet", Icons.person_outline),
            _buildSettingsTile("Şifre Değiştir", Icons.lock_outline),
            _buildSettingsTile("Gizlilik Politikası", Icons.privacy_tip_outlined),

            const SizedBox(height: 24),
            Text("UYGULAMA", style: AppTextStyles.label.copyWith(color: AppColors.primary)),
            const SizedBox(height: 12),
            _buildSettingsTile("Dil Seçeneği (TR)", Icons.language),
            _buildSettingsTile("Sürüm", Icons.info_outline, trailing: "v1.0.1"),
            
            const SizedBox(height: 48),
            Center(
              child: Text(
                "FitBrain Design by Google Deepmind",
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.subheading.copyWith(fontSize: 16)),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Switch.adaptive(
            value: value, 
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(String title, IconData icon, {String? trailing}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Icon(icon, color: AppColors.textSecondary, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(title, style: AppTextStyles.subheading.copyWith(fontSize: 16)),
                ),
                if (trailing != null)
                   Text(trailing, style: AppTextStyles.bodySmall)
                else
                   const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
