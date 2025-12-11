import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/presentation_viewmodel.dart';
import '../viewmodels/theme_viewmodel.dart';
import '../models/presentation_request.dart';
import '../config/constants.dart';
import 'pdf_preview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _topicController;
  late TextEditingController _extraInfoController;

  // Settings
  String _selectedTemplate = AppConstants.defaultTemplate;
  int _slideCount = AppConstants.defaultSlideCount;
  String _language = AppConstants.defaultLanguage;
  bool _aiImages = false;
  bool _imageForEachSlide = true;
  bool _googleImage = false;
  bool _googleText = false;
  String _model = AppConstants.defaultModel;
  String _presentationFor = 'student';
  final bool _showAdvanced = false;
  String _templateMode = 'default'; // 'default' or 'editable'

  @override
  void initState() {
    super.initState();
    _topicController = TextEditingController();
    _extraInfoController = TextEditingController();
  }

  @override
  void dispose() {
    _topicController.dispose();
    _extraInfoController.dispose();
    super.dispose();
  }

  void _generatePresentation() {
    if (_topicController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a topic')),
      );
      return;
    }

    final request = PresentationRequest(
      topic: _topicController.text.trim(),
      template: _selectedTemplate,
      slideCount: _slideCount,
      language: _language,
      aiImages: _aiImages,
      imageForEachSlide: _imageForEachSlide,
      googleImage: _googleImage,
      googleText: _googleText,
      model: _model,
      presentationFor: _presentationFor,
      extraInfoSource: _extraInfoController.text.trim().isEmpty
          ? null
          : _extraInfoController.text.trim(),
    );

    final viewModel = context.read<PresentationViewModel>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _GenerationDialog(
        viewModel: viewModel,
        request: request,
        topic: _topicController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<ThemeViewModel>().isDarkMode;
    final presentationViewModel = context.watch<PresentationViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('MagicSlides'),
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              context.read<ThemeViewModel>().toggleTheme();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Logout'),
                      content:
                          const Text('Are you sure you want to logout?'),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  ) ??
                  false;

              if (confirmed && mounted) {
                final authViewModel = context.read<AuthViewModel>();
                await authViewModel.logout();
                if (mounted) {
                  Navigator.of(context)
                      .pushReplacementNamed('/login');
                }
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1),
                      Theme.of(context)
                          .colorScheme
                          .secondary
                          .withOpacity(0.05),
                    ],
                  ),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.2),
                      ),
                      child: Icon(
                        Icons.waving_hand,
                        color:
                            Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Create Presentations',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge,
                          ),
                          Text(
                            'Transform topics into beautiful slides instantly',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Topic Input
              Text(
                'Topic',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _topicController,
                decoration: const InputDecoration(
                  hintText: 'Enter your topic...',
                  prefixIcon: Icon(Icons.topic),
                  counter: Offstage(child: SizedBox.shrink()),
                ),
                maxLines: 1,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _extraInfoController,
                decoration: const InputDecoration(
                  hintText: 'Extra information (optional)...',
                  prefixIcon: Icon(Icons.info),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Template Selection Tabs
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Theme.of(context).colorScheme.surface,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(
                            () => _templateMode = 'default'),
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              bottomLeft: Radius.circular(8),
                            ),
                            color: _templateMode == 'default'
                                ? Theme.of(context)
                                    .colorScheme
                                    .primary
                                : Colors.transparent,
                          ),
                          child: Center(
                            child: Text(
                              'Default',
                              style: TextStyle(
                                color: _templateMode == 'default'
                                    ? Colors.white
                                    : Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(
                            () => _templateMode = 'editable'),
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(8),
                              bottomRight: Radius.circular(8),
                            ),
                            color: _templateMode == 'editable'
                                ? Theme.of(context)
                                    .colorScheme
                                    .primary
                                : Colors.transparent,
                          ),
                          child: Center(
                            child: Text(
                              'Editable',
                              style: TextStyle(
                                color: _templateMode == 'editable'
                                    ? Colors.white
                                    : Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Template Dropdown
              Text(
                'Template',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedTemplate,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.design_services),
                ),
                items: (_templateMode == 'default'
                        ? presentationViewModel.defaultTemplates
                        : presentationViewModel.editableTemplates)
                    .map(
                      (template) => DropdownMenuItem(
                        value: template,
                        child: Text(template),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() =>
                      _selectedTemplate =
                          value ?? AppConstants.defaultTemplate);
                },
              ),
              const SizedBox(height: 24),

              // Basic Settings
              Text(
                'Settings',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // Slide Count
              Text('Slide Count: $_slideCount'),
              Slider(
                value: _slideCount.toDouble(),
                min: 1,
                max: 50,
                divisions: 49,
                label: _slideCount.toString(),
                onChanged: (value) =>
                    setState(() => _slideCount = value.toInt()),
              ),
              const SizedBox(height: 16),

              // Language
              DropdownButtonFormField<String>(
                initialValue: _language,
                decoration: const InputDecoration(
                  labelText: 'Language',
                  prefixIcon: Icon(Icons.language),
                ),
                items: AppConstants.languages
                    .map(
                      (lang) => DropdownMenuItem(
                        value: lang,
                        child: Text(lang),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(
                    () => _language =
                        value ?? AppConstants.defaultLanguage),
              ),
              const SizedBox(height: 16),

              // Model Selection
              DropdownButtonFormField<String>(
                initialValue: _model,
                decoration: const InputDecoration(
                  labelText: 'AI Model',
                  prefixIcon: Icon(Icons.smart_toy),
                ),
                items: AppConstants.aiModels
                    .map(
                      (model) => DropdownMenuItem(
                        value: model,
                        child: Text(model),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(
                    () => _model =
                        value ?? AppConstants.defaultModel),
              ),
              const SizedBox(height: 16),

              // Presentation For
              DropdownButtonFormField<String>(
                initialValue: _presentationFor,
                decoration: const InputDecoration(
                  labelText: 'Presentation For',
                  prefixIcon: Icon(Icons.people),
                ),
                items: AppConstants.presentationAudiences
                    .map(
                      (audience) => DropdownMenuItem(
                        value: audience,
                        child: Text(audience),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(
                    () => _presentationFor =
                        value ?? 'student'),
              ),
              const SizedBox(height: 24),

              // Toggles
              SwitchListTile(
                title: const Text('AI Images'),
                subtitle: const Text('Generate images using AI'),
                value: _aiImages,
                onChanged: (value) =>
                    setState(() => _aiImages = value),
              ),
              SwitchListTile(
                title: const Text('Image on Each Slide'),
                value: _imageForEachSlide,
                onChanged: (value) => setState(
                    () => _imageForEachSlide = value),
              ),
              SwitchListTile(
                title: const Text('Google Images'),
                value: _googleImage,
                onChanged: (value) =>
                    setState(() => _googleImage = value),
              ),
              SwitchListTile(
                title: const Text('Google Text'),
                value: _googleText,
                onChanged: (value) =>
                    setState(() => _googleText = value),
              ),
              const SizedBox(height: 32),

              // Generate Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _generatePresentation,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Generate Presentation'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenerationDialog extends StatefulWidget {
  final PresentationViewModel viewModel;
  final PresentationRequest request;
  final String topic;

  const _GenerationDialog({
    required this.viewModel,
    required this.request,
    required this.topic,
  });

  @override
  State<_GenerationDialog> createState() => _GenerationDialogState();
}

class _GenerationDialogState extends State<_GenerationDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startGeneration();
    });
  }

  Future<void> _startGeneration() async {
    final success =
        await widget.viewModel.generatePresentation(widget.request);

    debugPrint('Generation success: $success');
    debugPrint('PDF URL: ${widget.viewModel.pdfUrl}');
    debugPrint('Error: ${widget.viewModel.error}');

    if (!mounted) return;

    if (success) {
      final pdfUrl = widget.viewModel.pdfUrl;
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PdfPreviewScreen(
            viewModel: widget.viewModel,
            topic: widget.topic,
            pdfUrl: pdfUrl,
          ),
        ),
      );
    } else {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(widget.viewModel.error ?? 'Generation failed'),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withOpacity(0.1),
              ),
              child: Icon(
                Icons.auto_awesome,
                size: 40,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Generating Presentation',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Please wait while we create your slides...',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            LinearProgressIndicator(
              value: widget.viewModel.generationProgress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 16),
            Text(
              '${(widget.viewModel.generationProgress * 100).toInt()}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}