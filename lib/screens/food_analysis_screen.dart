import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../widgets/custom_button.dart';
import '../services/ai_service.dart';
import '../models/food_analysis_result.dart';

class FoodAnalysisScreen extends StatefulWidget {
  final String imagePath;
  const FoodAnalysisScreen({Key? key, required this.imagePath}) : super(key: key);

  @override
  State<FoodAnalysisScreen> createState() => _FoodAnalysisScreenState();
}

class _FoodAnalysisScreenState extends State<FoodAnalysisScreen> with SingleTickerProviderStateMixin {
  bool _isAnalyzing = true;
  String? _errorMessage;
  FoodAnalysisResult? _analysisResult;
  late AnimationController _controller;
  final AIService _aiService = AIService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    
    _analyzeImage();
  }

  Future<void> _analyzeImage() async {
    try {
      final result = await _aiService.analyzeFoodImage(widget.imagePath);
      
      if (mounted) {
        setState(() {
          _analysisResult = result;
          _isAnalyzing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  Future<void> _saveMealToDashboard() async {
    if (_analysisResult == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Get current totals
      int currentCalories = prefs.getInt('current_calories') ?? 0;
      int currentProtein = prefs.getInt('current_protein') ?? 0;
      int currentCarbs = prefs.getInt('current_carbs') ?? 0;
      int currentFat = prefs.getInt('current_fat') ?? 0;

      // Update with meal data
      currentCalories += _analysisResult!.totalCalories;
      currentProtein += _analysisResult!.macros.protein;
      currentCarbs += _analysisResult!.macros.carbs;
      currentFat += _analysisResult!.macros.fat;

      // Save new totals
      await prefs.setInt('current_calories', currentCalories);
      await prefs.setInt('current_protein', currentProtein);
      await prefs.setInt('current_carbs', currentCarbs);
      await prefs.setInt('current_fat', currentFat);

      // Save meal history (simple list of strings for now)
      List<String> history = prefs.getStringList('meal_history') ?? [];
      String mealDate = DateTime.now().toIso8601String();
      String mealJson = '{"name": "${_analysisResult!.foodName}", "calories": ${_analysisResult!.totalCalories}, "date": "$mealDate"}';
      history.add(mealJson);
      await prefs.setStringList('meal_history', history);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Öğün başarıyla eklendi! Dashboard güncellendi."),
            backgroundColor: AppColors.primary,
          ),
        );
        // Navigate back to Dashboard (pop until first route)
        Navigator.of(context).popUntil((route) => route.isFirst); 
      }
    } catch (e) {
      debugPrint("Error saving meal: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Hata: $e")),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isAnalyzing ? "Analiz Ediliyor..." : "Sonuç", style: AppTextStyles.subheading),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Image Preview
          Positioned.fill(
            child: Image.file(
              File(widget.imagePath),
              fit: BoxFit.cover,
            ),
          ),
          
          // Analysis Overlay
          if (_isAnalyzing)
            _buildAnalyzingOverlay(),

          // Result Sheet
          if (!_isAnalyzing && _analysisResult != null)
            _buildResultSheet(),
          
          // Error Display
          if (!_isAnalyzing && _errorMessage != null)
             _buildErrorOverlay(),
        ],
      ),
    );
  }

  Widget _buildAnalyzingOverlay() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Rotating AI Ring
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    strokeWidth: 8,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
                const Icon(Icons.auto_awesome, color: AppColors.primary, size: 40),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              "Yapay Zeka Yemeği İnceliyor...",
              style: AppTextStyles.heading.copyWith(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
            const SizedBox(height: 16),
            Text(
              "Hata Oluştu",
              style: AppTextStyles.heading,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? "Bilinmeyen hata.",
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: "Tekrar Dene",
              onTap: () {
                setState(() {
                  _isAnalyzing = true;
                  _errorMessage = null;
                });
                _analyzeImage();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.8,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text("Analiz Tamamlandı", style: AppTextStyles.body.copyWith(color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 12),
              Text(_analysisResult!.foodName, style: AppTextStyles.heading),
              const SizedBox(height: 24),

              // Result Items
              ..._analysisResult!.items.map((item) => Column(
                children: [
                  _buildFoodItem(
                    item.name, 
                    item.portion, 
                    item.calories
                  ),
                  const SizedBox(height: 16),
                ],
              )).toList(),
              
              const SizedBox(height: 32),
              
              // Total Macros
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.surfaceLight),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMacroStat("Protein", "${_analysisResult!.macros.protein}g"),
                    _buildMacroStat("Karb", "${_analysisResult!.macros.carbs}g"),
                    _buildMacroStat("Yağ", "${_analysisResult!.macros.fat}g"),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              CustomButton(
                label: "Öğünü Ekle (+ ${_analysisResult!.totalCalories} kcal)",
                onTap: _saveMealToDashboard,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFoodItem(String name, String portion, String cals) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.restaurant_rounded, color: AppColors.primary, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTextStyles.subheading),
              Text(portion, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
        Text("$cals kcal", style: AppTextStyles.subheading.copyWith(color: AppColors.primary)),
      ],
    );
  }

  Widget _buildMacroStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.subheading),
      ],
    );
  }
}
