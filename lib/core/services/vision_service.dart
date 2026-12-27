import 'dart:async';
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
        minWidth: 768,
        minHeight: 768,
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

  VerificationResult _fail(String category, String reason) =>
      VerificationResult(valid: false, category: category, reason: reason);

  Future<VerificationResult> verifyPrayerPhoto(List<int> jpegBytes) async {
    final key = AppConstants.visionApiKey.trim();
    if (key.isEmpty) return _fail('error', 'Photo verification is not set up yet.');
    const allowed = ['person_praying', 'prayer_mat', 'mosque', 'prayer_items'];
    final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=$key');
    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'text': 'You check proof of Islamic prayer. Accept only a real photo that clearly shows: '
                  'a person in a prayer posture, a prayer mat (janamaz), a mosque inside or outside, '
                  'or prayer items (tasbeeh, turbah) in a prayer setting. Reject ordinary rugs, carpets, '
                  'beds, selfies, memes, drawings, screenshots, photos of a screen and anything unclear. '
                  'When in doubt, reject. Reply as JSON: {"valid":bool,"blurry":bool,"confidence":0-1,'
                  '"category":"person_praying|prayer_mat|mosque|prayer_items|invalid","reason":"max 12 words"}'
            },
            {'inline_data': {'mime_type': 'image/jpeg', 'data': base64Encode(jpegBytes)}}
          ]
        }
      ],
      'generationConfig': {'response_mime_type': 'application/json'}
    });
    try {
      Future<http.Response> send() => http
          .post(uri, headers: {'Content-Type': 'application/json'}, body: body)
          .timeout(const Duration(seconds: 20));
      var res = await send();
      if (res.statusCode >= 500) res = await send();
      if (res.statusCode == 429) return _fail('error', 'Too many requests. Try again in a minute.');
      if (res.statusCode != 200) {
        return _fail('error', 'Verification service error (${res.statusCode}). Please try again.');
      }
      final parts = jsonDecode(utf8.decode(res.bodyBytes))['candidates'][0]['content']['parts'] as List;
      final r = jsonDecode(parts.map((x) => x['text'] ?? '').join()) as Map<String, dynamic>;
      if (r['blurry'] == true) return _fail('blurry', 'Photo is blurry. Hold still and try again.');
      final ok = r['valid'] == true &&
          allowed.contains(r['category']) &&
          ((r['confidence'] as num?) ?? 0) >= 0.7;
      if (!ok) {
        return _fail('invalid', '${r['reason'] ?? 'No clear prayer evidence'}. Show your prayer mat or mosque.');
      }
      return VerificationResult(
          valid: true, category: r['category'] as String, reason: 'May Allah accept your prayer.');
    } on TimeoutException {
      return _fail('timeout', 'The connection is slow. Please try again.');
    } on SocketException {
      return _fail('timeout', 'No internet connection.');
    } on http.ClientException {
      return _fail('timeout', 'No internet connection.');
    } catch (_) {
      return _fail('error', 'Could not check this photo. Please try again.');
    }
  }
}
