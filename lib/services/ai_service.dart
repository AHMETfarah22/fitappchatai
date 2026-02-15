import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/food_analysis_result.dart';

class AIService {
  static const String _apiKey = 'AIzaSyC-PcsOyopiJBI-UMEFHAc6gQ5fqbhySFs';

  /// Görüntüdeki yemeği analiz eder ve sonucu [FoodAnalysisResult] olarak döndürür.
  Future<FoodAnalysisResult> analyzeFoodImage(String imagePath) async {
    if (_apiKey.isEmpty || _apiKey == 'API_KEY_BURAYA_YAPISTIRIN') {
      throw Exception('API Anahtarı eksik. Lütfen geçerli bir Gemini API anahtarı girin.');
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: _apiKey,
      );

      final imageBytes = await File(imagePath).readAsBytes();
      
      final prompt = TextPart("""
        Bu resimdeki yemeği analiz et. Türkçe yanıt ver.
        Aşağıdaki JSON formatında kesin bir yanıt istiyorum:
        {
          "food_name": "Yemeğin genel adı",
          "total_calories": 0,
          "items": [
            {"name": "Yiyecek 1", "portion": "miktar (gr/adet)", "calories": "kalori değeri"}
          ],
          "macros": {
            "protein": 0,
            "carbs": 0,
            "fat": 0
          }
        }
        Sadece JSON döndür, markdown veya ek açıklama kullanma, kod blok içine alma.
      """);

      final imagePart = DataPart('image/jpeg', imageBytes);
      
      final content = [
        Content.multi([prompt, imagePart])
      ];

      final response = await model.generateContent(content);
      
      if (response.text != null) {
        debugPrint("Gemini Response: ${response.text}");
        // Clean markdown if present
        String cleanJson = response.text!.replaceAll('```json', '').replaceAll('```', '').trim();
        
        // Bazen JSON'un başında veya sonunda fazladan karakter olabilir, onları temizlemeye çalışalım
        final jsonStartIndex = cleanJson.indexOf('{');
        final jsonEndIndex = cleanJson.lastIndexOf('}');
        if (jsonStartIndex != -1 && jsonEndIndex != -1) {
          cleanJson = cleanJson.substring(jsonStartIndex, jsonEndIndex + 1);
        }

        final Map<String, dynamic> data = jsonDecode(cleanJson);
        return FoodAnalysisResult.fromJson(data);
      } else {
        throw Exception("Yapay zeka boş bir yanıt döndürdü.");
      }
    } catch (e) {
      debugPrint("AI Error: $e");
      throw Exception("Analiz sırasında hata oluştu: $e");
    }
  }
}
