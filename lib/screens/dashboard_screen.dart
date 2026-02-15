import 'package:fitbrain/screens/ai_coach_screen.dart';
import 'package:fitbrain/screens/camera_screen.dart';
import 'package:fitbrain/screens/supplement_screen.dart';
import 'package:fitbrain/screens/history_screen.dart';
import 'package:fitbrain/screens/profile_screen.dart';
import 'package:fitbrain/screens/barcode_scanner_screen.dart';
import 'package:fitbrain/screens/restaurant_menu_screen.dart';
import 'package:fitbrain/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardContent(),
    const RestaurantMenuScreen(),
    const CameraScreen(),
    const AICoachScreen(),
    const SupplementScreen(),
    const HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(
              color: AppColors.primary.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Özet'),
            BottomNavigationBarItem(icon: Icon(Icons.restaurant_rounded), label: 'Yemek'),
            BottomNavigationBarItem(icon: Icon(Icons.camera_alt_rounded), label: 'Vision'),
             BottomNavigationBarItem(icon: Icon(Icons.psychology_rounded), label: 'AI Koç'),
            BottomNavigationBarItem(icon: Icon(Icons.medication_rounded), label: 'Takviye'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Analiz'),
          ],
        ),
      ),
    );
  }
}

class DashboardContent extends StatefulWidget {
  const DashboardContent({Key? key}) : super(key: key);

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // User Data State
  String _userName = "Şampiyon";
  String _userGoal = "Fit Olmak";
  int _targetCalories = 2000;
  int _currentCalories = 0; 
  int _targetProtein = 150;
  int _currentProtein = 0;
  int _targetCarbs = 200;
  int _currentCarbs = 0;
  int _targetFat = 70;
  int _currentFat = 0;
  
  // Water tracking state
  int _waterGlasses = 0; 

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _targetCalories = prefs.getInt('target_calories') ?? 2000;
      _targetProtein = prefs.getInt('target_protein') ?? 150;
      _targetCarbs = prefs.getInt('target_carbs') ?? 200;
      _targetFat = prefs.getInt('target_fat') ?? 70;
      _userGoal = prefs.getString('user_goal') ?? "Hedef Seçilmedi";
      
      // Load current values
      _currentCalories = prefs.getInt('current_calories') ?? 0;
      _currentProtein = prefs.getInt('current_protein') ?? 0;
      _currentCarbs = prefs.getInt('current_carbs') ?? 0;
      _currentFat = prefs.getInt('current_fat') ?? 0;
      
      // Load water & daily consumption
      _waterGlasses = prefs.getInt('daily_water') ?? 0;
    });
  }
  
  Future<void> _updateWater(int glasses) async {
    setState(() {
      _waterGlasses = glasses;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_water', glasses);
  }

  String _getDailyTip() {
    if (_userGoal == "Kilo Verme") {
      return "💡 İpucu: Akşam yemeğinde karbonhidratı azaltıp sebze ve proteine ağırlık ver. Bol su içmeyi unutma!";
    } else if (_userGoal == "Kas Yapma") {
      return "💡 İpucu: Antrenman sonrası 30 dk içinde protein al. Hacim kazanmak için öğün atlama!";
    } else if (_userGoal == "Koşu / Kadiyo") {
      return "💡 İpucu: Koşu öncesi enerji depolarını doldur. Muz veya yulaf harika bir tercih olabilir.";
    } else {
      return "💡 İpucu: Günde en az 8000 adım atmayı ve düzenli uyumayı hedefle.";
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadUserData,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // App Bar
                SliverToBoxAdapter(child: _buildAppBar(context)),
                // Content
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildDailyGreeting(),
                      const SizedBox(height: AppSpacing.md),
                      
                      // NEW: Dynamic Goal Tip
                      _buildTipCard(),
                      
                      const SizedBox(height: AppSpacing.lg),
                      _buildMacroSummary(),
                      const SizedBox(height: AppSpacing.lg),
                      _buildQuickActions(context),
                      const SizedBox(height: AppSpacing.lg),
                      _buildNextAction(),
                      const SizedBox(height: AppSpacing.lg),
                      _buildWaterTracker(),
                      const SizedBox(height: AppSpacing.xl),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withOpacity(0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: CircleAvatar(
              backgroundColor: AppColors.surface,
              backgroundImage: const AssetImage('assets/images/fitbring.png'),
              radius: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "FitBrain",
                  style: AppTextStyles.heading.copyWith(
                    fontSize: 20,
                    foreground: Paint()
                      ..shader = AppColors.heroGradient.createShader(
                        const Rect.fromLTWH(0, 0, 100, 30),
                      ),
                  ),
                ),
                Text(
                  "Merhaba, $_userName 💪",
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          _buildIconButton(Icons.qr_code_scanner_rounded, () {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()))
                .then((_) => _loadUserData());
          }),
          const SizedBox(width: 8),
          _buildIconButton(Icons.person_outline_rounded, () {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()))
                .then((_) => _loadUserData());
          }),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: AppColors.textPrimary, size: 22),
        ),
      ),
    );
  }

  Widget _buildDailyGreeting() {
    final hour = DateTime.now().hour;
    String greeting;
    IconData greetingIcon;
    if (hour < 12) {
      greeting = "Günaydın! Güne enerjik başla ☀️";
      greetingIcon = Icons.wb_sunny_rounded;
    } else if (hour < 18) {
      greeting = "İyi öğlenler! Hedefine yaklaşıyorsun 🔥";
      greetingIcon = Icons.local_fire_department_rounded;
    } else {
      greeting = "İyi akşamlar! Bugün harika gidiyorsun 🌙";
      greetingIcon = Icons.nightlight_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.08),
            AppColors.secondary.withOpacity(0.05),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          Icon(greetingIcon, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              greeting,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.accent.withOpacity(0.3)),
      ),
      child: Text(
        _getDailyTip(),
        style: AppTextStyles.body.copyWith(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
   }

  Widget _buildMacroSummary() {
    double caloriesProgress = _targetCalories > 0 ? _currentCalories / _targetCalories : 0;
    int remainingCalories = _targetCalories - _currentCalories;
    if (remainingCalories < 0) remainingCalories = 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.surfaceLight,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Calorie ring
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer ring — total calories
              SizedBox(
                width: 160,
                height: 160,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: caloriesProgress > 1 ? 1 : caloriesProgress),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return CircularProgressIndicator(
                      value: value, // Dynamically linked to progress
                      strokeWidth: 14,
                      strokeCap: StrokeCap.round,
                      backgroundColor: AppColors.surfaceLight,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    );
                  },
                ),
              ),
              // Inner ring — protein (example: protein progress)
              SizedBox(
                width: 120,
                height: 120,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _targetProtein > 0 ? (_currentProtein / _targetProtein) : 0),
                  duration: const Duration(milliseconds: 1400),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return CircularProgressIndicator(
                      value: value > 1 ? 1 : value,
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      backgroundColor: Colors.transparent,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                    );
                  },
                ),
              ),
              // Center text
              Column(
                children: [
                  Text("$remainingCalories",
                      style: AppTextStyles.number.copyWith(fontSize: 34)),
                  Text("Kcal Kaldı",
                      style: AppTextStyles.bodySmall),
                ],
              )
            ],
          ),
          const SizedBox(height: 24),
          // Macro row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMacroItem("Protein", "${_currentProtein}g", "${_targetProtein}g", AppColors.secondary),
              _buildMacroDivider(),
              _buildMacroItem("Karb", "${_currentCarbs}g", "${_targetCarbs}g", AppColors.primary),
              _buildMacroDivider(),
              _buildMacroItem("Yağ", "${_currentFat}g", "${_targetFat}g", AppColors.accent),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMacroDivider() {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.surfaceLight,
    );
  }

  Widget _buildMacroItem(
      String label, String current, String target, Color color) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 6),
        Text(current,
            style: AppTextStyles.subheading.copyWith(
                color: color, fontWeight: FontWeight.bold)),
        Text("/ $target",
            style: AppTextStyles.bodySmall.copyWith(fontSize: 10)),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            icon: Icons.camera_alt_rounded,
            label: "Yemek Tara",
            color: AppColors.primary,
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const CameraScreen()))
                  .then((_) => _loadUserData());
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            icon: Icons.restaurant_menu_rounded,
            label: "Menü Analizi",
            color: AppColors.secondary,
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const RestaurantMenuScreen()))
                  .then((_) => _loadUserData());
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            icon: Icons.qr_code_scanner_rounded,
            label: "Barkod Oku",
            color: AppColors.accent,
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()))
                  .then((_) => _loadUserData());
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: color.withOpacity(0.15),
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextAction() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.25),
                  AppColors.primary.withOpacity(0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.timer_rounded, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Sıradaki: 30 dk sonra",
                    style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text("5g Kreatin Monohidrat",
                    style: AppTextStyles.subheading
                        .copyWith(color: AppColors.textPrimary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterTracker() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop_rounded,
                  color: AppColors.secondary, size: 20),
              const SizedBox(width: 8),
              Text("Hidrasyon", style: AppTextStyles.subheading.copyWith(
                color: AppColors.textPrimary, fontSize: 16)),
              const Spacer(),
              Text("${(_waterGlasses * 0.4).toStringAsFixed(1)}L / 4.0L",
                  style: AppTextStyles.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          // Water glass dots
          Row(
            children: List.generate(10, (i) {
              final isFilled = i < _waterGlasses;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    _updateWater(i + 1);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 32,
                    decoration: BoxDecoration(
                      color: isFilled
                          ? AppColors.secondary.withOpacity(0.8)
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(6),
                      border: isFilled
                          ? Border.all(
                              color: AppColors.secondary.withOpacity(0.4),
                              width: 1)
                          : null,
                    ),
                    child: isFilled
                        ? const Icon(Icons.water_drop_rounded,
                            color: Colors.white, size: 14)
                        : null,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "$_waterGlasses / 10 bardak",
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              Row(
                children: [
                   Material(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      onTap: () {
                         // Schedule reminder
                         NotificationService().scheduleWaterReminder();
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("2 saat sonra su hatırlatması gelecek! 💧")));
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: Icon(Icons.notifications_active_rounded, color: AppColors.textSecondary, size: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      onTap: () {
                        if (_waterGlasses < 10) {
                          _updateWater(_waterGlasses + 1);
                        }
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text("Ekle",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
