import 'package:fitbrain/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../widgets/custom_button.dart';
import 'social_challenge_screen.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // User Data
  String _name = "Kullanıcı"; // Default
  String _height = "-";
  String _weight = "-";
  String _age = "-";
  String _bodyFat = "-";
  String _goal = "-";
  String _diet = "-";
  String? _profileImagePath;
  int _water = 0;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('user_name') ?? "FitBrain Kullanıcısı";
      _height = prefs.getString('user_height') ?? "-";
      _weight = prefs.getString('user_weight') ?? "-";
      _age = prefs.getString('user_age') ?? "-";
      _bodyFat = prefs.getString('user_body_fat') ?? "-";
      _goal = prefs.getString('user_goal') ?? "Hedef Seçilmedi";
      _diet = prefs.getString('user_diet') ?? "Standart";
      _profileImagePath = prefs.getString('user_profile_image');
      _water = prefs.getInt('daily_water') ?? 0;
    });
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _profileImagePath = image.path;
        });
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_profile_image', image.path);

        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profil fotoğrafı güncellendi!")),
          );
        }
      }
    } catch (e) {
      debugPrint("Image Picker Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Fotoğraf seçilemedi: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Profilim", style: AppTextStyles.heading),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar & Info Section
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: AppColors.surfaceLight),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.5),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.2),
                                blurRadius: 20,
                                spreadRadius: 4,
                              ),
                            ],
                            image: _profileImagePath != null
                                ? DecorationImage(
                                    image: FileImage(File(_profileImagePath!)),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _profileImagePath == null
                              ? const CircleAvatar(
                                  radius: 50,
                                  backgroundColor: AppColors.surfaceLight,
                                  child: Icon(Icons.person_rounded,
                                      size: 50, color: AppColors.primary),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt,
                                color: Colors.white, size: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(_name, style: AppTextStyles.heading),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      _goal.toUpperCase(),
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.background,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Physical Stats Grid
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.surfaceLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Vücut Analizi", style: AppTextStyles.subheading),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoColumn("Boy", "$_height cm"),
                      _buildInfoColumn("Kilo", "$_weight kg"),
                      _buildInfoColumn("Yağ Oranı", "%$_bodyFat"),
                      _buildInfoColumn("Yaş", _age),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Daily Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard("💧", "${(_water * 0.4).toStringAsFixed(1)}L", "Su Tüketimi"),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard("🥗", _diet, "Diyet Türü"),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Menu Items
            _buildProfileItem(
              Icons.settings_rounded,
              "Ayarlar",
              "Uygulama tercihleri",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
            ),
            _buildProfileItem(
              Icons.notifications_rounded,
              "Bildirimler",
              "Hatırlatıcıları yönet",
            ),
            _buildProfileItem(
              Icons.group_rounded,
              "Topluluk & Yarışmalar",
              "Meydan okumalara katıl",
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            const SocialChallengeScreen()));
              },
            ),
            _buildProfileItem(
              Icons.history_rounded,
              "Geçmiş Aktiviteler",
              "Tüm kayıtların",
            ),
            _buildProfileItem(
              Icons.help_outline_rounded,
              "Yardım & Destek",
              "SSS ve iletişim",
            ),

            const SizedBox(height: 24),
            CustomButton(label: "Çıkış Yap / Sıfırla", onTap: () async {
               final prefs = await SharedPreferences.getInstance();
               await prefs.clear(); // Clear all data
               if(mounted) {
                 // Restart app flow (Basic pop to root)
                 Navigator.of(context).popUntil((route) => route.isFirst);
                 ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Veriler sıfırlandı. Uygulamayı yeniden başlatın.")),
                );
               }
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.heading.copyWith(fontSize: 18, color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }

  Widget _buildStatCard(String emoji, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(value,
              textAlign: TextAlign.center,
              style: AppTextStyles.subheading.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.label.copyWith(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String title, String subtitle,
      {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w500)),
                      Text(subtitle, style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textSecondary, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
