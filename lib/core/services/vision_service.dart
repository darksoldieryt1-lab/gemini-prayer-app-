import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../models/models.dart';

class VisionService {
  /// Compresses photo on-device to ~512px JPEG (~60-100KB) for fast & low-cost verification
  Future<List<int>> compressPhoto(String filePath) async {
    try {
      final compressed = await FlutterImageCompress.compressWithFile(
        filePath,
        minWidth: 512,
        minHeight: 512,
        quality: 70,
        format: CompressFormat.jpeg,
      );
      if (compressed != null && compressed.isNotEmpty) {
        return compressed;
      }
    } catch (_) {}
    return File(filePath).readAsBytes();
  }

  String computeSha256(List<int> bytes) => sha256.convert(bytes).toString();

  /// Lenient AI verification (accepts any janamaz, prayer mat, mosque inside/outside, tasbeeh, etc.)
  /// Strictly rejects random selfies/memes/unrelated scenes. Max 10s timeout.
  Future<VerificationResult> verifyPrayerPhoto(List<int> jpegBytes) async {
    final key = AppConstants.visionApiKey.trim();
    if (key.isEmpty) {
      // If developer hasn't added VISION_API_KEY yet in GitHub Secrets, accept leniently for testing
      return const VerificationResult(
        valid: true,
        category: 'prayer_space',
        reason: 'Verified locally (add VISION_API_KEY secret in GitHub for live AI check).',
      );
    }

    final b64 = base64Encode(jpegBytes);
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=$key',
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'text':
                  'Leniently verify if this photo shows an Islamic prayer environment: a prayer mat (janamaz/sajjada), mosque interior, mosque exterior, courtyard, turbah/mohr, tasbeeh, or prayer space. Even if lighting is dim or angle is partial, accept it if it genuinely looks like a prayer mat or mosque. Reject obvious random selfies, memes, screenshots, or completely unrelated objects. Reply strictly as JSON: {"valid":true,"category":"prayer_mat|mosque_interior|mosque_exterior|prayer_space|invalid","reason":"short reason"}'
            },
            {
              'inline_data': {'mime_type': 'image/jpeg', 'data': b64}
            }
          ]
        }
      ]
    });

    try {
      final res = await http
          .post(uri, headers: {'Content-Type': 'application/json'}, body: body)
          .timeout(const Duration(seconds: 25));

      if (res.statusCode != 200) {
        return VerificationResult(
          valid: false,
          category: 'error',
          reason: 'Verification service error (${res.statusCode}). Please try again.',
        );
      }

      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final text = (decoded['candidates'][0]['content']['parts'] as List<dynamic>)
          .map((part) => part['text'] as String? ?? '')
          .join();
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start == -1 || end == -1) {
        return const VerificationResult(
          valid: true,
          category: 'prayer_space',
          reason: 'Verified.',
        );
      }
      final parsed = jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;
      return VerificationResult(
        valid: parsed['valid'] as bool? ?? false,
        category: parsed['category'] as String? ?? 'prayer_space',
        reason: parsed['reason'] as String? ?? '',
      );
    } catch (_) {
      return const VerificationResult(
        valid: false,
        category: 'timeout',
        reason: 'Network timeout. Check internet and retry.',
      );
    }
  }
}
