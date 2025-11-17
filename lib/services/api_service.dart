// api_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiService {
  static const String baseUrl = 'https://app-plants-1.onrender.com';

  // ⚠️ OpenAI es OPCIONAL, por eso lo dejamos vacío.
  static const String openaiKey = '';

  /// ---------------------------------------------
  /// SUBIR IMAGEN Y DETECTAR ESPECIE (TU API REAL)
  /// ---------------------------------------------
  static Future<Map<String, dynamic>> uploadImage({
    String? imagePath,
    Uint8List? imageBytes,
    String? filename,
    bool useAI = false, // <-- IA OPCIONAL
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/predict'));

    final fileName = filename ?? 'image.jpg';
    final ext = fileName.split('.').last.toLowerCase();
    final mime = (ext == 'png')
        ? MediaType('image', 'png')
        : MediaType('image', 'jpeg');

    // Web y móvil
    if (kIsWeb) {
      request.files.add(
        http.MultipartFile.fromBytes('file', imageBytes!,
            filename: fileName, contentType: mime),
      );
    } else {
      request.files.add(
        await http.MultipartFile.fromPath('file', imagePath!,
            contentType: mime),
      );
    }

    var response = await request.send();
    var body = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final data = json.decode(body);
      final species = data["species"];

      // Obtener detalles de la planta
      final detailResponse = await http.get(
        Uri.parse('$baseUrl/especie_detalle?nombre=$species'),
      );

      Map<String, dynamic>? detalles;
      if (detailResponse.statusCode == 200) {
        final decoded = json.decode(detailResponse.body);
        detalles = decoded.isNotEmpty ? decoded[0] : null;
      }

      // Resumen opcional con IA
      String? aiSummary;
      if (useAI && openaiKey.isNotEmpty && detalles != null) {
        aiSummary = await generateCareSummary(detalles, species);
      }

      return {
        "species": species,
        "confidence": data["confidence"],
        "detalles": detalles,
        "ai_summary": aiSummary, // <-- opcional
      };
    } else {
      print("Error HTTP ${response.statusCode}: $body");
      return {"error": "Error ${response.statusCode}", "detalle": body};
    }
  }

  /// ---------------------------------------------
  /// IA OPCIONAL (solo funciona si hay API KEY)
  /// ---------------------------------------------
  static Future<String> generateCareSummary(
      Map<String, dynamic> detalles, String species) async {
    if (openaiKey.isEmpty) {
      return "IA desactivada (sin API Key).";
    }

    final prompt = """
Genera un resumen amigable con emojis para el cuidado de la planta "$species".
Detalles: ${json.encode(detalles)}
El resumen debe ser breve, claro y fácil de entender por principiantes.
""";

    try {
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openaiKey',
        },
        body: json.encode({
          "model": "gpt-4o-mini",
          "messages": [
            {"role": "user", "content": prompt}
          ],
          "temperature": 0.7,
          "max_tokens": 200,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['choices'][0]['message']['content'] ??
            "No se pudo generar resumen.";
      } else {
        print("Error IA ${response.statusCode}: ${response.body}");
        return "No se pudo generar un resumen.";
      }
    } catch (e) {
      print("Excepción IA: $e");
      return "IA desactivada por error.";
    }
  }
}
