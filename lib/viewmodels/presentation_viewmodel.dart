import 'package:flutter/material.dart';
import '../services/magicslides_service.dart';
import '../services/file_service.dart';
import '../models/presentation_request.dart';
import '../models/api_response.dart';
import '../config/constants.dart';

class PresentationViewModel extends ChangeNotifier {
  final MagicSlidesService _magicSlidesService = MagicSlidesService();
  final FileService _fileService = FileService();

  bool _isLoading = false;
  String? _error;
  PresentationData? _generatedPresentation;
  double _generationProgress = 0.0;
  String? _localFilePath;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  PresentationData? get generatedPresentation => _generatedPresentation;
  double get generationProgress => _generationProgress;
  String? get localFilePath => _localFilePath;

  // Convenience getter for PDF URL
  String? get pdfUrl => _generatedPresentation?.url;

  List<String> get defaultTemplates => _magicSlidesService.getDefaultTemplates();
  List<String> get editableTemplates => _magicSlidesService.getEditableTemplates();

  /// Generate presentation
  Future<bool> generatePresentation(PresentationRequest request) async {
    if (!_magicSlidesService.isValidTopic(request.topic)) {
      _error = ErrorMessages.emptyTopic;
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    _generationProgress = 0.0;
    _generatedPresentation = null;
    notifyListeners();

    try {
      // Simulate progress
      _generationProgress = 0.2;
      notifyListeners();

      // Make API call
      final ApiResponse<PresentationData> response =
          await _magicSlidesService.generatePresentation(request);
      _generationProgress = 0.6;
      notifyListeners();

      if (response.success && response.data != null) {
        _generatedPresentation = response.data;
        _isLoading = false;
        _generationProgress = 1.0;
        notifyListeners();
        return true;
      } else {
        _error = response.error ?? ErrorMessages.apiError;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Download presentation
  Future<bool> downloadPresentation(String topic) async {
    if (_generatedPresentation == null) {
      _error = 'No presentation to download';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final filename = _fileService.generateFilename(topic);
      final filePath = await _fileService.downloadFile(
        url: _generatedPresentation!.url,
        filename: filename,
      );

      _localFilePath = filePath;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Download error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear current presentation
  void clearPresentation() {
    _generatedPresentation = null;
    _localFilePath = null;
    _error = null;
    _generationProgress = 0.0;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}