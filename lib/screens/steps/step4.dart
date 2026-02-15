import 'package:flutter/material.dart';
import '../../widgets/custom_selection_card.dart';
import '../../constants.dart';

class Step4Supplements extends StatefulWidget {
  final List<String> selectedSupplements;
  final ValueChanged<List<String>> onSupplementsChanged;

  const Step4Supplements({
    Key? key,
    required this.selectedSupplements,
    required this.onSupplementsChanged,
  }) : super(key: key);

  @override
  State<Step4Supplements> createState() => _Step4SupplementsState();
}

class _Step4SupplementsState extends State<Step4Supplements> {
  final List<Map<String, dynamic>> _supplements = [
    {"name": "Protein Tozu", "icon": Icons.fitness_center, "color": Colors.deepPurpleAccent},
    {"name": "Kreatin", "icon": Icons.flash_on, "color": Colors.amber},
    {"name": "BCAA", "icon": Icons.science, "color": Colors.indigoAccent},
    {"name": "Pre-Workout", "icon": Icons.timer, "color": Colors.redAccent},
    {"name": "Omega 3", "icon": Icons.water_drop, "color": Colors.blue},
    {"name": "Multivitamin", "icon": Icons.local_pharmacy, "color": Colors.green},
    {"name": "Glutamin", "icon": Icons.healing, "color": Colors.teal},
    {"name": "ZMA", "icon": Icons.bedtime, "color": Colors.deepPurple},
  ];

  void _toggleSelection(String supplement) {
    final newList = List<String>.from(widget.selectedSupplements);
    if (newList.contains(supplement)) {
      newList.remove(supplement);
    } else {
      newList.add(supplement);
    }
    widget.onSupplementsChanged(newList);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Takviyeler",
            style: AppTextStyles.headingLarge,
          ),
          const SizedBox(height: 8),
          Text(
            "Kullandığın veya kullanmayı düşündüğün takviyeleri seç.",
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),
            itemCount: _supplements.length,
            itemBuilder: (context, index) {
              final s = _supplements[index];
              final name = s['name'] as String;
              final icon = s['icon'] as IconData;
              final color = s['color'] as Color;
              final isSelected = widget.selectedSupplements.contains(name);

              return CustomSelectionCard(
                title: name,
                icon: icon,
                color: color,
                isSelected: isSelected,
                onTap: () => _toggleSelection(name),
                compact: true,
              );
            },
          ),
        ],
      ),
    );
  }
}
