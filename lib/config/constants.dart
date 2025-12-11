class AppConstants {
  // Supabase Configuration
  static const String supabaseUrl = 'https://ejycwalxeuelqvoyvriz.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_2ro0k2DL12Hr6h6y5-g4yA_TyVf7nmk';

  // MagicSlides API
  static const String magicSlidesBaseUrl = 'https://api.magicslides.app/public/api';
  static const String magicSlidesAccessId = '18462293-beaa-4f23-8164-a7c6760aa552';
  static const String magicSlidesEmail = 'akshatnarayanb@gmail.com';
  static const String magicSlidesPptEndpoint = '/ppt_from_topic';

  // Default Settings
  static const int defaultSlideCount = 10;
  static const String defaultLanguage = 'en';
  static const String defaultTemplate = 'bullet-point1';
  static const String defaultModel = 'gpt-4';

  // Storage Keys
  static const String userSessionKey = 'user_session';
  static const String themePreferenceKey = 'theme_preference';
  static const String userEmailKey = 'user_email';

  // Supported Templates - Default
  static const List<String> defaultTemplates = [
    'bullet-point1',
    'bullet-point2',
    'bullet-point4',
    'bullet-point5',
    'bullet-point6',
    'bullet-point7',
    'bullet-point8',
    'bullet-point9',
    'bullet-point10',
    'custom2',
    'custom3',
    'custom4',
    'custom5',
    'custom6',
    'custom7',
    'custom8',
    'custom9',
    'verticalBulletPoint1',
    'verticalCustom1',
  ];

  // Supported Templates - Editable
  static const List<String> editableTemplates = [
    'ed-bullet-point9',
    'ed-bullet-point7',
    'ed-bullet-point6',
    'ed-bullet-point5',
    'ed-bullet-point2',
    'ed-bullet-point4',
    'ed-bullet-point1',
    'pitchdeckorignal',
    'pitch-deck-2',
    'pitch-deck-3',
    'custom gold 1',
    'custom Dark 1',
  ];

  // Presentation Audiences
  static const List<String> presentationAudiences = [
    'student',
    'teacher',
    'business',
    'professional',
    'general',
    'corporate',
  ];

  // Languages
  static const List<String> languages = [
    'en',
    'es',
    'fr',
    'de',
    'it',
    'pt',
    'hi',
    'zh',
  ];

  // AI Models
  static const List<String> aiModels = [
    'gpt-4',
    'gpt-3.5',
  ];

  // Watermark Positions
  static const List<String> watermarkPositions = [
    'TopLeft',
    'TopRight',
    'BottomLeft',
    'BottomRight',
    'Center',
  ];
}

// Error Messages
class ErrorMessages {
  static const String emptyTopic = 'Please enter a topic';
  static const String networkError = 'Network error. Please check your connection';
  static const String apiError = 'Failed to generate presentation. Please try again';
  static const String authError = 'Authentication failed. Please login again';
  static const String downloadError = 'Failed to download file';
  static const String permissionError = 'Permission denied. Please enable storage access';
  static const String unknownError = 'An unknown error occurred';
}

// Success Messages
class SuccessMessages {
  static const String loginSuccess = 'Login successful!';
  static const String signupSuccess = 'Account created successfully!';
  static const String logoutSuccess = 'Logged out successfully';
  static const String downloadSuccess = 'File downloaded successfully';
}