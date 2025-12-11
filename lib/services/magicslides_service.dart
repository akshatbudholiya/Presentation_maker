import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/constants.dart';
import '../models/presentation_request.dart';
import '../models/api_response.dart';

class MagicSlidesService {
  Future<ApiResponse<PresentationData>> generatePresentation(
  PresentationRequest request,
) async {
  try {
    final body = {
      'topic': request.topic,
      'email': AppConstants.magicSlidesEmail,
      'accessId': AppConstants.magicSlidesAccessId,
      'template': request.template,
      'language': request.language,
      'slideCount': request.slideCount,
      'aiImages': request.aiImages,
      'imageForEachSlide': request.imageForEachSlide,
      'googleImage': request.googleImage,
      'googleText': request.googleText,
      'model': request.model,
      'presentationFor': request.presentationFor,
      if (request.watermark != null) 'watermark': request.watermark,
      if (request.extraInfoSource != null)
        'extraInfoSource': request.extraInfoSource,
    };

    final uri = Uri.parse(
      '${AppConstants.magicSlidesBaseUrl}${AppConstants.magicSlidesPptEndpoint}',
    );

    final response = await http
        .post(
          uri,
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(
          const Duration(seconds: 120),
          onTimeout: () => throw Exception('Request timeout'),
        );

     print('=== MagicSlides RAW RESPONSE ===');
     print('Status: ${response.statusCode}');
     print('Body: ${response.body}');
     print('===============================');

    final responseData = jsonDecode(response.body) as Map<String, dynamic>;

    final dataJson = (responseData['data'] ?? {}) as Map<String, dynamic>;
    
    final innerMessage = dataJson['message']?.toString();
    final innerError = dataJson['error'];
    
    if (innerMessage != null && 
        (innerMessage.toLowerCase().contains('credit') || 
         innerMessage.toLowerCase().contains('upgrade'))) {
      return ApiResponse<PresentationData>.failure(
        'Insufficient credits. Please upgrade your MagicSlides account.',
      );
    }

    final url = dataJson['url'] ?? 
                dataJson['pptUrl'] ?? 
                dataJson['pdfUrl'] ?? 
                dataJson['downloadUrl'] ??
                responseData['url'];

    final message = responseData['message']?.toString();

    if (response.statusCode == 200 && url != null && url.isNotEmpty) {
      final data = PresentationData.fromJson({
        ...dataJson,
        'url': url,
      });
      print('SUCCESS - URL: $url');
      return ApiResponse<PresentationData>.success(
        data,
        message: message ?? 'Presentation generated successfully',
      );
    } else {
      print('FAILURE - No URL found. Data: $dataJson');
      return ApiResponse<PresentationData>.failure(
        innerMessage ?? message ?? 'No download URL in response',
      );
    }
  } on http.ClientException catch (e) {
    return ApiResponse<PresentationData>.failure('Network error: ${e.message}');
  } catch (e) {
    return ApiResponse<PresentationData>.failure('Error: $e');
  }
}

  List<String> getDefaultTemplates() => AppConstants.defaultTemplates;

  List<String> getEditableTemplates() => AppConstants.editableTemplates;

  bool isValidTopic(String topic) {
    final trimmed = topic.trim();
    return trimmed.isNotEmpty && trimmed.length > 2;
  }
}