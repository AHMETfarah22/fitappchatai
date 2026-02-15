import 'package:flutter/material.dart';
import '../../widgets/custom_selection_card.dart';
import '../../constants.dart';

class Step3Nutrition extends StatelessWidget {
  final String? selectedDiet;
  final ValueChanged<String> onDietSelected;

  const Step3Nutrition({
    Key? key,
    required this.selectedDiet,
    required this.onDietSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    
    final diets = [
      {
        "name": "Standart", 
        "icon": Icons.restaurant_rounded, 
        "desc": "Dengeli",
        "color": Colors.orangeAccent
      },
      {
        "name": "Vegan", 
        "icon": Icons.eco_rounded, 
        "desc": "Bitkisel",
        "color": Colors.greenAccent
      },
      {
        "name": "Ketojenik", 
        "icon": Icons.egg_alt_rounded, 
        "desc": "Yüksek Yağ",
        "color": Colors.amberAccent
      },
      {
        "name": "Aralıklı Oruç", 
        "icon": Icons.timer_rounded, 
        "desc": "Saatli",
        "color": Colors.cyanAccent
      },
      {
        "name": "Paleo", 
        "icon": Icons.terrain_rounded, 
        "desc": "Doğal",
        "color": Colors.brown
      },
      {
        "name": "Glutensiz", 
        "icon": Icons.no_meals_rounded, 
        "desc": "Hassas",
        "color": Colors.pinkAccent
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Beslenme Tarzın", style: AppTextStyles.headingLarge),
          const SizedBox(height: 8),
          Text("Sana özel metabolizma analizi için.", 
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          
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
            itemCount: diets.length,
            itemBuilder: (context, index) {
              final d = diets[index];
              final name = d['name'] as String;
              final desc = d['desc'] as String;
              final icon = d['icon'] as IconData;
              final color = d['color'] as Color;
              final isSelected = selectedDiet == name;

              return CustomSelectionCard(
                title: name,
                subtitle: desc,
                icon: icon,
                color: color,
                isSelected: isSelected,
                compact: true,
                onTap: () => onDietSelected(name),
              );
            },
          ),
        ],
      ),
    );
  }
}
