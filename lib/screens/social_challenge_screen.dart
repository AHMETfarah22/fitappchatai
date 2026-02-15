import 'package:flutter/material.dart';
import '../constants.dart';
import '../widgets/custom_button.dart';

class SocialChallengeScreen extends StatefulWidget {
  const SocialChallengeScreen({Key? key}) : super(key: key);

  @override
  State<SocialChallengeScreen> createState() => _SocialChallengeScreenState();
}

class _SocialChallengeScreenState extends State<SocialChallengeScreen> {
  // Mock Data
  final List<Map<String, dynamic>> _challenges = [
    {
      "id": 1,
      "title": "7 Gün Şekersiz!",
      "subtitle": "Katılımcılar: 1.2k",
      "action": "1. Gün",
      "icon": Icons.no_food,
      "color": Colors.orangeAccent,
      "isActive": true,
      "progress": 0.14,
    },
    {
      "id": 2,
      "title": "Haftada 150g Protein Ortalaması",
      "subtitle": "Katılımcılar: 850",
      "action": "Katıl",
      "icon": Icons.fitness_center,
      "color": AppColors.primary,
      "isActive": false,
      "progress": 0.0,
    },
    {
      "id": 3,
      "title": "Sabah 5K Koşu",
      "subtitle": "Katılımcılar: 250",
      "action": "Katıl",
      "icon": Icons.directions_run,
      "color": Colors.blueAccent,
      "isActive": false,
      "progress": 0.0,
    },
  ];

  void _joinChallenge(int index) {
    setState(() {
      _challenges[index]['isActive'] = true;
      _challenges[index]['action'] = "Başladı";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${_challenges[index]['title']} meydan okumasına katıldın! 🚀", 
          style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Meydan Okumalar", style: AppTextStyles.heading),
        backgroundColor: Colors.transparent,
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
            ..._challenges.asMap().entries.map((entry) {
              final index = entry.key;
              final challenge = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildChallengeCard(
                  challenge["title"],
                  challenge["subtitle"],
                  challenge["action"],
                  challenge["icon"],
                  challenge["color"],
                  challenge["isActive"],
                  challenge["progress"],
                  () => _joinChallenge(index),
                ),
              );
            }).toList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Yeni meydan okuma oluşturma yakında! ✨", 
                style: TextStyle(color: Colors.white)),
              backgroundColor: AppColors.secondary,
            ),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildChallengeCard(
    String title, 
    String subtitle, 
    String action, 
    IconData icon, 
    Color color, 
    bool isActive, 
    double progress,
    VoidCallback onJoin,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: isActive ? Border.all(color: color, width: 2) : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.subheading),
                    Text(subtitle, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isActive) 
            Column(
              children: [
                LinearProgressIndicator(
                  value: progress, 
                  backgroundColor: AppColors.surfaceLight,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("İlerleme", style: AppTextStyles.body.copyWith(fontSize: 12, color: color)),
                    Icon(Icons.check_circle, color: color, size: 16),
                  ],
                )
              ],
            )
          else 
            CustomButton(label: action, onTap: onJoin),
        ],
      )
    );
  }
}
