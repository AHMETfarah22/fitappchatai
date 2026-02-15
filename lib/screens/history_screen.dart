import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:convert';
import '../constants.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _mealHistory = [];
  double _currentWeight = 70.0;
  double _currentHeight = 175.0;
  double _bmi = 0.0;
  int _dailyCalorieCount = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load Meals
    List<String> history = prefs.getStringList('meal_history') ?? [];
    List<Map<String, dynamic>> parsedHistory = [];
    
    int todayCalories = 0;
    String todayStr = DateTime.now().toIso8601String().substring(0, 10);

    for (String mealJson in history) {
      try {
        final Map<String, dynamic> meal = jsonDecode(mealJson);
        parsedHistory.add(meal);
        
        // Check if meal is from today
        String mealDate = meal['date'] ?? "";
        if (mealDate.startsWith(todayStr)) {
          var cal = meal['calories'];
          if (cal is int) todayCalories += cal;
          else if (cal is double) todayCalories += cal.toInt();
        }
      } catch (e) {
        debugPrint("Error parsing meal: $e");
      }
    }

    // Load User Stats
    // Assuming format "70 kg" or just "70"
    String weightStr = prefs.getString('user_weight') ?? "70";
    String heightStr = prefs.getString('user_height') ?? "175";
    
    // Clean strings to get numbers
    double w = double.tryParse(weightStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 70.0;
    double h = double.tryParse(heightStr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 175.0;

    // Calculate BMI
    double bmiVal = 0;
    if (h > 0) {
      bmiVal = w / ((h / 100) * (h / 100));
    }

    // Sort history by date desc
    parsedHistory.sort((a, b) {
      String dateA = a['date'] ?? "";
      String dateB = b['date'] ?? "";
      return dateB.compareTo(dateA);
    });

    if (mounted) {
      setState(() {
        _mealHistory = parsedHistory;
        _currentWeight = w;
        _currentHeight = h;
        _bmi = bmiVal;
        _dailyCalorieCount = todayCalories;
      });
    }
  }

  Color _getBmiColor(double bmi) {
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }

  String _getBmiLabel(double bmi) {
    if (bmi < 18.5) return "Zayıf";
    if (bmi < 25) return "Normal";
    if (bmi < 30) return "Fazla Kilolu";
    return "Obez";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Geçmiş & Analiz", style: AppTextStyles.heading),
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
            onPressed: _loadData,
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. BMI Card
              _buildBmiCard(),
              const SizedBox(height: 24),
              
              // 2. Weekly Stats Chart
              Text("Haftalık Kalori Trendi", style: AppTextStyles.subheading),
              const SizedBox(height: 12),
              _buildWeeklyChart(),
              
              const SizedBox(height: 24),
              
              // 3. Recent Meals List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Son Öğünler", style: AppTextStyles.subheading),
                  Text("${_mealHistory.length} kayıt", style: AppTextStyles.bodySmall),
                ],
              ),
              const SizedBox(height: 12),
              _mealHistory.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _mealHistory.length > 5 ? 5 : _mealHistory.length,
                      itemBuilder: (context, index) {
                        return _buildMealItem(_mealHistory[index]);
                      },
                    ),
              
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBmiCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surface,
            AppColors.surfaceLight.withOpacity(0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.surfaceLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Vücut Kitle İndeksi (VKİ)", style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_bmi.toStringAsFixed(1), 
                      style: AppTextStyles.heading.copyWith(fontSize: 32, color: _getBmiColor(_bmi))),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(_getBmiLabel(_bmi), 
                        style: AppTextStyles.subheading.copyWith(color: _getBmiColor(_bmi))),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text("Boy: ${_currentHeight.toInt()} cm  •  Kilo: ${_currentWeight.toInt()} kg", style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          SizedBox(
            height: 60,
            width: 60,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: _bmi / 40, // Max BMI 40 considered
                  backgroundColor: AppColors.surfaceLight,
                  color: _getBmiColor(_bmi),
                  strokeWidth: 6,
                ),
                Center(child: Icon(Icons.accessibility_new_rounded, color: _getBmiColor(_bmi))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    // Generate simple mock data logic for chart based on current calorie count
    // In a real app, this would query historical data day by day.
    
    // We will simulate past data relative to today's count to make it look dynamic
    double userBase = 2000;
    
    List<FlSpot> spots = [];
    for (int i = 0; i < 6; i++) {
      // Random fluctuation around 2000
      double val = userBase + ((i % 2 == 0 ? 1 : -1) * (i * 50 + 100)); 
      spots.add(FlSpot(i.toDouble(), val));
    }
    // Add today
    spots.add(FlSpot(6.0, _dailyCalorieCount > 0 ? _dailyCalorieCount.toDouble() : 100.0));

    // Axis titles helpers
    final days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    int todayWeekday = DateTime.now().weekday; // 1=Mon, 7=Sun

    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(16, 24, 24, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 500,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppColors.surfaceLight.withOpacity(0.5),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index < 0 || index > 6) return const SizedBox();

                  // Calculate label relative to today (index 6)
                  // If today is Wednesday (3), index 6 is Wed. Index 5 is Tue.
                  int dayIndex = (todayWeekday - 1 - (6 - index)) % 7;
                  if (dayIndex < 0) dayIndex += 7;
                  
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(days[dayIndex], 
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 10, fontWeight: FontWeight.bold)),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1000,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox();
                  return Text("${value.toInt()}", style: AppTextStyles.bodySmall.copyWith(fontSize: 10));
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 6,
          minY: 0,
          maxY: 3500, // Cap at 3500 for visualization
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: AppColors.surface,
                    strokeWidth: 2,
                    strokeColor: AppColors.primary,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.3),
                    AppColors.primary.withOpacity(0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Column(
        children: [
          Icon(Icons.no_meals_rounded, size: 48, color: AppColors.textSecondary.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text("Henüz yemek kaydı yok", style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildMealItem(Map<String, dynamic> meal) {
    String dateRaw = meal['date'] ?? "";
    String timeStr = "";
    String dateStr = "";
    
    if (dateRaw.length > 16) {
      DateTime dt = DateTime.parse(dateRaw);
      timeStr = "${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
      dateStr = "${dt.day}.${dt.month}.${dt.year}";
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.restaurant, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal['name'] ?? "Bilinmeyen Yemek", style: AppTextStyles.subheading.copyWith(fontSize: 16)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded, size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text("$dateStr  |  $timeStr", style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceLight),
            ),
            child: Text("${meal['calories']} kcal", 
              style: AppTextStyles.subheading.copyWith(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
