import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';

class OpenRouterService {
  static const String _apiKey = AppConfig.openRouterApiKey;
  static const String _baseUrl = AppConfig.openRouterUrl;

  Future<String> getChatResponse(String message) async {
    const models = [
      'liquid/lfm-2.5-1.2b-thinking:free', 
      'google/gemini-2.0-flash-lite-preview-02-05:free',
      'google/gemini-flash-1.5:free',
    ];

    Exception? lastError;

    for (final modelName in models) {
      try {
        final response = await http.post(
          Uri.parse(_baseUrl),
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
            'HTTP-Referer': 'https://fitbrain.app',
            'X-Title': 'FitBrain',
          },
          body: jsonEncode({
            'model': modelName,
            'messages': [
              {
                'role': 'system',
                'content': 'Sen profesyonel bir diyetisyen ve spor koçusun. Türkçe yanıt ver.'
              },
              {'role': 'user', 'content': message}
            ],
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          return data['choices'][0]['message']['content'];
        } else {
          lastError = Exception('OpenRouter ($modelName) Hatası: ${response.statusCode} - ${response.body}');
          continue;
        }
      } catch (e) {
        lastError = Exception('Bağlantı ($modelName) Hatası: $e');
        continue;
      }
    }
    throw lastError ?? Exception('Hiçbir AI modeli yanıt vermedi.');
  }

  Stream<String> getChatStream(String message) async* {
    const models = [
      'liquid/lfm-2.5-1.2b-thinking:free',
      'google/gemini-2.0-flash-lite-preview-02-05:free',
    ];

    Exception? lastError;

    for (final modelName in models) {
      try {
        final client = http.Client();
        final request = http.Request('POST', Uri.parse(_baseUrl));
        
        request.headers.addAll({
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://fitbrain.app',
          'X-Title': 'FitBrain',
        });

        request.body = jsonEncode({
          'model': modelName,
          'messages': [
            {'role': 'system', 'content': 'Sen profesyonel bir diyetisyen ve spor koçusun. Türkçe yanıt ver.'},
            {'role': 'user', 'content': message}
          ],
          'stream': true,
        });

        final response = await client.send(request);

        if (response.statusCode == 200) {
          final stream = response.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter());

          await for (final line in stream) {
            if (line.startsWith('data: ')) {
              final data = line.substring(6);
              if (data == '[DONE]') break;
              
              try {
                final json = jsonDecode(data);
                final content = json['choices'][0]['delta']['content'];
                if (content != null) {
                  yield content;
                }
              } catch (e) {
                // Ignore parsing errors for empty/keepalive chunks
              }
            }
          }
          return; // Success, stop trying other models
        } else {
          lastError = Exception('OpenRouter ($modelName) Hatası: ${response.statusCode}');
          continue;
        }
      } catch (e) {
        lastError = Exception('Bağlantı ($modelName) Hatası: $e');
        continue;
      }
    }
    throw lastError ?? Exception('Hiçbir AI modeli yanıt vermedi.');
  }
}
