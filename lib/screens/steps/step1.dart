import 'package:flutter/material.dart';
import '../../constants.dart';

class Step1Physical extends StatefulWidget {
  final TextEditingController heightController;
  final TextEditingController weightController;
  final TextEditingController ageController;
  final TextEditingController bodyFatController;

  const Step1Physical({
    Key? key,
    required this.heightController,
    required this.weightController,
    required this.ageController,
    required this.bodyFatController,
  }) : super(key: key);

  @override
  State<Step1Physical> createState() => _Step1PhysicalState();
}

class _Step1PhysicalState extends State<Step1Physical> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Fiziksel Özellikler",
            style: AppTextStyles.headingLarge.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 8),
          Text(
            "Doğru analiz için vücut ölçülerini gir.",
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 32),

          // Grid Layout for inputs
          Row(
            children: [
              Expanded(
                child: _buildInputCard(
                  label: "Boy",
                  controller: widget.heightController,
                  suffix: "cm",
                  icon: Icons.height_rounded,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInputCard(
                  label: "Kilo",
                  controller: widget.weightController,
                  suffix: "kg",
                  icon: Icons.monitor_weight_rounded,
                  color: Colors.orangeAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInputCard(
                  label: "Yaş",
                  controller: widget.ageController,
                  suffix: "yil",
                  icon: Icons.cake_rounded,
                  color: Colors.pinkAccent,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInputCard(
                  label: "Yağ Oranı",
                  controller: widget.bodyFatController,
                  suffix: "%",
                  icon: Icons.opacity_rounded,
                  color: Colors.tealAccent,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Info Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Bu bilgiler günlük kalori ve makro ihtiyacını hesaplamak için kullanılacaktır.",
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard({
    required String label,
    required TextEditingController controller,
    required String suffix,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: AppTextStyles.heading.copyWith(fontSize: 24),
            decoration: InputDecoration(
              hintText: "0",
              hintStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.3)),
              suffixText: suffix,
              suffixStyle: AppTextStyles.bodySmall.copyWith(fontSize: 14),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
