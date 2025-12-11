class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final String? error;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.error,
  });

  /// Success factory - use when API call succeeds
  factory ApiResponse.success(T data, {String? message}) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message,
      error: null,
    );
  }

  /// Failure factory - use when API call fails
  factory ApiResponse.failure(String error) {
    return ApiResponse<T>(
      success: false,
      data: null,
      message: null,
      error: error,
    );
  }

  /// Generic factory (not used directly for MagicSlides, but reusable)
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? dataParser,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      data: dataParser != null && json['data'] != null
          ? dataParser(json['data'])
          : null,
      message: json['message'],
      error: json['error'],
    );
  }
}

/// Model for MagicSlides presentation data
/// Example response:
/// {
///   "success": true,
///   "data": { "url": "https://example.com/generated.pptx" },
///   "message": "Presentation generated successfully"
/// }
class PresentationData {
  final String url;
  final String? filename;
  final DateTime? generatedAt;

  PresentationData({
    required this.url,
    this.filename,
    this.generatedAt,
  });

  factory PresentationData.fromJson(Map<String, dynamic> json) {
    return PresentationData(
      url: json['url'] ?? '',
      filename: json['filename'],
      generatedAt: json['generatedAt'] != null
          ? DateTime.tryParse(json['generatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'filename': filename,
      'generatedAt': generatedAt?.toIso8601String(),
    };
  }
}
