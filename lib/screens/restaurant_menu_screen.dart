import 'package:flutter/material.dart';
import '../constants.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class RestaurantMenuScreen extends StatefulWidget {
  const RestaurantMenuScreen({Key? key}) : super(key: key);

  @override
  State<RestaurantMenuScreen> createState() => _RestaurantMenuScreenState();
}

class _RestaurantMenuScreenState extends State<RestaurantMenuScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  bool _scanning = false;

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      if (!mounted) return;
      setState(() {
        _image = image;
        _scanning = true;
      });

      // Simulate AI analysis
      await Future.delayed(const Duration(seconds: 3));
      
      if (!mounted) return;
      setState(() {
        _scanning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_image != null && !_scanning) {
      return _buildResults();
    }
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Restoran Modu", style: AppTextStyles.heading),
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 80, color: AppColors.primary),
             SizedBox(height: 24),
            Text(
              "Menüyü Tara, En İyi Yemeği Seç!",
              style: AppTextStyles.subheading,
            ),
             SizedBox(height: 32),
             if (_scanning) 
               CircularProgressIndicator(color: AppColors.primary)
             else 
               ElevatedButton.icon(
                 onPressed: _pickImage,
                 icon: Icon(Icons.camera_alt),
                 label: Text("Menü Fotoğrafı Çek"),
                 style: ElevatedButton.styleFrom(
                   backgroundColor: AppColors.primary,
                   foregroundColor: Colors.black,
                   padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                 ),
               ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("AI Önerileri", style: AppTextStyles.heading),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                border: Border.all(color: AppColors.primary),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Hedefinize (Kas Kütlesi) en uygun 3 seçenek bulundu.",
                      style: AppTextStyles.body.copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildMenuItem("Izgara Somon & Kuşkonmaz", "Yüksek Protein / Sağlıklı Yağ", "450 kcal", true),
            const SizedBox(height: 16),
            _buildMenuItem("Bonfile & Fırın Patates", "Yüksek Protein / Orta Karb", "600 kcal", false),
             const SizedBox(height: 16),
            _buildMenuItem("Tavuklu Kinoa Salatası", "Dengeli / Hafif", "380 kcal", false),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(String name, String tag, String calories, bool isBest) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: isBest ? Border.all(color: AppColors.primary, width: 2) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.fastfood_rounded, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isBest) 
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text("EN İYİ SEÇİM", style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                Text(name, style: AppTextStyles.subheading),
                Text(tag, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(calories, style: AppTextStyles.subheading.copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }
}
