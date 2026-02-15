import 'package:flutter/material.dart';
import '../../widgets/custom_selection_card.dart';
import '../../constants.dart';

class Step2Goals extends StatelessWidget {
  final String? selectedGoal;
  final ValueChanged<String> onGoalSelected;

  const Step2Goals({
    Key? key,
    required this.selectedGoal,
    required this.onGoalSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    
    final goals = [
      {
        "name": "Kilo Verme", 
        "icon": Icons.local_fire_department_rounded, 
        "desc": "Yağ yak",
        "color": Colors.deepOrangeAccent
      },
      {
        "name": "Kas Yapma", 
        "icon": Icons.fitness_center_rounded, 
        "desc": "Hacim kazan",
        "color": Colors.blueAccent
      },
      {
        "name": "Fit Kalma", 
        "icon": Icons.accessibility_new_rounded, 
        "desc": "Formunu koru",
        "color": Colors.greenAccent
      },
      {
        "name": "Koşu / Kadiyo", 
        "icon": Icons.directions_run_rounded, 
        "desc": "Dayanıklılık",
        "color": Colors.purpleAccent
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Hedefin Ne?", style: AppTextStyles.headingLarge),
          const SizedBox(height: 8),
          Text("Sana en uygun planı hazırlayalım.", 
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
          
          const SizedBox(height: 24),
          
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.9, 
            ),
            itemCount: goals.length,
            itemBuilder: (context, index) {
              final g = goals[index];
              final name = g['name'] as String;
              final desc = g['desc'] as String;
              final icon = g['icon'] as IconData;
              final color = g['color'] as Color;
              final isSelected = selectedGoal == name;

              return CustomSelectionCard(
                title: name,
                subtitle: desc,
                icon: icon,
                color: color, // Özel renk
                isSelected: isSelected,
                compact: true,
                onTap: () => onGoalSelected(name),
              );
            },
          ),
        ],
      ),
    );
  }
}
