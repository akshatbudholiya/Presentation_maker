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

  factory ApiResponse.success(T data, {String? message}) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message,
      error: null,
    );
  }

  factory ApiResponse.failure(String error) {
    return ApiResponse<T>(
      success: false,
      data: null,
      message: null,
      error: error,
    );
  }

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
