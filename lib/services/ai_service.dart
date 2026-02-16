import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/food_analysis_result.dart';

class AIService {
  static const String _apiKey = AppConfig.openRouterApiKey;
  static const String _baseUrl = AppConfig.openRouterUrl;

  /// Görüntüdeki yemeği analiz eder ve sonucu [FoodAnalysisResult] olarak döndürür.
  Future<FoodAnalysisResult> analyzeFoodImage(String imagePath) async {
    if (_apiKey.isEmpty || _apiKey == 'API_KEY_BURAYA_YAPISTIRIN') {
      throw Exception('API Anahtarı eksik. Lütfen geçerli bir Gemini API anahtarı girin.');
    }

    // Denenecek modellerin listesi (sırasıyla)
    const models = ['gemini-1.5-flash', 'gemini-1.5-pro'];
    
    Exception? lastError;

    for (final modelName in models) {
      try {
        debugPrint("AI Service: Denenen model: $modelName");
        return await _analyzeWithModel(imagePath, modelName);
      } catch (e) {
        debugPrint("AI Service: $modelName ile hata oluştu: $e");
        lastError = e is Exception ? e : Exception(e.toString());
        // Eğer hata API Key veya yetki ile ilgiliyse diğer modelleri denemeye gerek yok
        if (e.toString().contains('API_KEY') || e.toString().contains('PERMISSION_DENIED')) {
          rethrow;
        }
        // "Not found" hatası ise bir sonraki modele geç
        // Diğer tür hatalarda da şansımızı deneyebiliriz
      }
    }

    throw lastError ?? Exception("Hiçbir model ile analiz yapılamadı. Lütfen API anahtarınızı ve internet bağlantınızı kontrol edin.");
  }

  Future<FoodAnalysisResult> _analyzeWithModel(String imagePath, String dummyModelName) async {
    final imageBytes = await File(imagePath).readAsBytes();
    final base64Image = base64Encode(imageBytes);
    
    final prompt = """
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
      Sadece JSON döndür, markdown veya ek açıklama kullanma.
    """;

    const models = [
      'liquid/lfm-2.5-1.2b-thinking:free',
      'google/gemini-2.0-flash-lite-preview-02-05:free',
    ];

    Exception? lastError;

    for (final modelName in models) {
      try {
        final response = await http.post(
          Uri.parse(_baseUrl),
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': modelName,
            'messages': [
              {
                'role': 'user',
                'content': [
                  {'type': 'text', 'text': prompt},
                  {
                    'type': 'image_url',
                    'image_url': {'url': 'data:image/jpeg;base64,$base64Image'}
                  }
                ]
              }
            ],
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          String responseText = data['choices'][0]['message']['content'];
          
          debugPrint("OpenRouter Response ($modelName): $responseText");
          
          String cleanJson = responseText.replaceAll('```json', '').replaceAll('```', '').trim();
          final jsonStartIndex = cleanJson.indexOf('{');
          final jsonEndIndex = cleanJson.lastIndexOf('}');
          if (jsonStartIndex != -1 && jsonEndIndex != -1) {
            cleanJson = cleanJson.substring(jsonStartIndex, jsonEndIndex + 1);
          }

          final Map<String, dynamic> jsonData = jsonDecode(cleanJson);
          return FoodAnalysisResult.fromJson(jsonData);
        } else {
          lastError = Exception("OpenRouter ($modelName) Hatası: ${response.statusCode} - ${response.body}");
          continue;
        }
      } catch (e) {
        lastError = Exception("Hata ($modelName): $e");
        continue;
      }
    }
    throw lastError ?? Exception("Hiçbir görsel analiz modeli yanıt vermedi.");
  }
}
