class PresentationRequest {
  final String topic;
  final String template;
  final int slideCount;
  final String language;
  final bool aiImages;
  final bool imageForEachSlide;
  final bool googleImage;
  final bool googleText;
  final String model;
  final String presentationFor;
  final Map<String, String>? watermark;
  final String? extraInfoSource;

  PresentationRequest({
    required this.topic,
    required this.template,
    required this.slideCount,
    required this.language,
    required this.aiImages,
    required this.imageForEachSlide,
    required this.googleImage,
    required this.googleText,
    required this.model,
    required this.presentationFor,
    this.watermark,
    this.extraInfoSource,
  });

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'template': template,
      'slideCount': slideCount,
      'language': language,
      'aiImages': aiImages,
      'imageForEachSlide': imageForEachSlide,
      'googleImage': googleImage,
      'googleText': googleText,
      'model': model,
      'presentationFor': presentationFor,
      if (watermark != null) 'watermark': watermark,
      if (extraInfoSource != null) 'extraInfoSource': extraInfoSource,
    };
  }
}