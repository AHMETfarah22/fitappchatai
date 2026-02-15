import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../widgets/custom_button.dart';
import 'dashboard_screen.dart';
import 'steps/step1.dart';
import 'steps/step2.dart';
import 'steps/step3.dart';
import 'steps/step4.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSaving = false; // Loading state variable

  // Step 1 Data
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _bodyFatController = TextEditingController();

  // Step 2 Data
  String? _selectedGoal;

  // Step 3 Data
  String? _selectedDiet;

  // Step 4 Data
  List<String> _selectedSupplements = [];

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    // 1. Validation
    if (_heightController.text.isEmpty || 
        _weightController.text.isEmpty || 
        _ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen boy, kilo ve yaş bilgilerinizi giriniz.")),
      );
      // Go back to step 1
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      return;
    }

    if (_selectedGoal == null) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen bir hedef seçiniz.")),
      );
      _pageController.animateToPage(1, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      // 2. Save Raw Data
      await prefs.setString('user_height', _heightController.text);
      await prefs.setString('user_weight', _weightController.text);
      await prefs.setString('user_age', _ageController.text);
      await prefs.setString('user_body_fat', _bodyFatController.text);
      await prefs.setString('user_goal', _selectedGoal!);
      await prefs.setString('user_diet', _selectedDiet ?? "Standart");
      await prefs.setStringList('user_supplements', _selectedSupplements);
      await prefs.setBool('is_onboarded', true);

      // 3. Calculate Calories & Macros (Auto-Calculation)
      _calculateAndSaveMacros(prefs);

      // 4. Navigate to Dashboard
      if (!mounted) return;
      
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const DashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              ),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );

    } catch (e) {
      debugPrint("Save Error: $e");
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Hata oluştu: $e")),
        );
      }
    }
  }

  void _calculateAndSaveMacros(SharedPreferences prefs) {
    try {
      final double weight = double.tryParse(_weightController.text) ?? 70;
      final double height = double.tryParse(_heightController.text) ?? 175;
      final int age = int.tryParse(_ageController.text) ?? 25;

      // Mifflin-St Jeor Formula (Approximate, using male baseline as default for now or slightly averaged)
      // BMR = 10*W + 6.25*H - 5*A + 5
      double bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;

      // Activity Multiplier (Assuming moderate activity for a fitness app user: 1.35)
      double tdee = bmr * 1.35;

      // Goal Adjustment
      double targetCalories = tdee;
      double proteinRatio = 0.25; // 25% default
      double fatRatio = 0.25;     // 25% default
      // Carbs = Remainder

      if (_selectedGoal == "Kilo Verme") {
        targetCalories = tdee - 500; // Deficit
        proteinRatio = 0.35; // Higher protein to spare muscle
        fatRatio = 0.30;
      } else if (_selectedGoal == "Kas Yapma") {
        targetCalories = tdee + 300; // Surplus
        proteinRatio = 0.30;
        fatRatio = 0.25;
      } else if (_selectedGoal == "Fit Kalma") {
        targetCalories = tdee; // Maintenance
      } else {
        // Cardio / Koşu
        targetCalories = tdee + 200; // Fuel for performance
        proteinRatio = 0.25;
        fatRatio = 0.20; // Lower fat, higher carb
      }

      // Ensure calories don't drop too low safely
      if (targetCalories < 1200) targetCalories = 1200;

      // Calculate Grams
      // 1g Protein = 4 kcal, 1g Carb = 4 kcal, 1g Fat = 9 kcal
      
      final int proteinGrams = ((targetCalories * proteinRatio) / 4).round();
      final int fatGrams = ((targetCalories * fatRatio) / 9).round();
      final int carbGrams = ((targetCalories * (1 - proteinRatio - fatRatio)) / 4).round();

      // Save Calculated Values
      prefs.setInt('target_calories', targetCalories.round());
      prefs.setInt('target_protein', proteinGrams);
      prefs.setInt('target_fat', fatGrams);
      prefs.setInt('target_carbs', carbGrams);
      
      debugPrint("Calculated: Cal: ${targetCalories.round()}, P: $proteinGrams, F: $fatGrams, C: $carbGrams");

    } catch (e) {
      debugPrint("Calculation Error: $e");
      // Fallback defaults
      prefs.setInt('target_calories', 2000);
      prefs.setInt('target_protein', 150);
      prefs.setInt('target_fat', 70);
      prefs.setInt('target_carbs', 200);
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      Step1Physical(
        heightController: _heightController,
        weightController: _weightController,
        ageController: _ageController,
        bodyFatController: _bodyFatController,
      ),
      Step2Goals(
        selectedGoal: _selectedGoal,
        onGoalSelected: (val) => setState(() => _selectedGoal = val),
      ),
      Step3Nutrition(
        selectedDiet: _selectedDiet,
        onDietSelected: (val) => setState(() => _selectedDiet = val),
      ),
      Step4Supplements(
        selectedSupplements: _selectedSupplements,
        onSupplementsChanged: (list) =>
            setState(() => _selectedSupplements = list),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with back button, step indicator, and logo
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  // Back button
                  AnimatedOpacity(
                    opacity: _currentPage > 0 ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded,
                          color: AppColors.textPrimary, size: 20),
                      onPressed: _currentPage > 0 ? _previousPage : null,
                    ),
                  ),
                  const Spacer(),
                  // Step indicator dots
                  Row(
                    children: List.generate(4, (i) {
                      final isActive = i == _currentPage;
                      final isPast = i < _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primary
                              : isPast
                                  ? AppColors.primary.withOpacity(0.4)
                                  : AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  // Step count
                  Text(
                    "${_currentPage + 1}/4",
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Progress bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                    begin: 0, end: (_currentPage + 1) / 4),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 4,
                      backgroundColor: AppColors.surfaceLight,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary),
                    ),
                  );
                },
              ),
            ),

            // Page Content
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                physics: const NeverScrollableScrollPhysics(),
                children: steps,
              ),
            ),

            // Continue Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: CustomButton(
                label: _isSaving 
                    ? "Hesaplanıyor..." 
                    : (_currentPage == 3 ? "Tamamla 🚀" : "Devam Et →"),
                onTap: _isSaving ? () {} : _nextPage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
