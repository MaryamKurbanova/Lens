import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../theme/glass_styles.dart';
import 'ai_service.dart';
import 'ocr_engine.dart';
import 'response_architect.dart';
import 'tactic_logic.dart';

class AnalyzerScreen extends StatefulWidget {
  const AnalyzerScreen({super.key});

  @override
  State<AnalyzerScreen> createState() => _AnalyzerScreenState();
}

class _AnalyzerScreenState extends State<AnalyzerScreen> {
  final _inputController = TextEditingController();
  final _service = AiService();
  final _ocr = OcrEngine();
  bool _loading = false;
  String _relationship = 'Partner / Ex';
  VibeStyle _vibe = VibeStyle.grayRock;
  AnalyzerResult? _result;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final content = _inputController.text.trim();
    if (content.isEmpty) return;

    setState(() => _loading = true);
    final response = await _service.analyzeRawText(
      rawText: content,
      relationshipContext: _relationship,
      vibe: _vibe,
    );
    final tags = TacticLogic.extractTags(response);
    final suggested = ResponseArchitect.composeDraft(response, _vibe);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _result = AnalyzerResult(
        explanation: response,
        tags: tags,
        suggestedResponse: suggested,
      );
    });
  }

  Future<void> _fromScreenshot() async {
    final extracted = await _ocr.extractTextFromGallery();
    if (!mounted) return;
    _inputController.text = extracted;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassStyles.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Analyzer', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('Paste text or upload a screenshot.'),
              const SizedBox(height: 12),
              TextField(
                controller: _inputController,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: 'Paste a message to decode manipulation patterns...',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _relationship,
                      items: const [
                        DropdownMenuItem(value: 'Partner / Ex', child: Text('Partner / Ex')),
                        DropdownMenuItem(value: 'Parent', child: Text('Parent')),
                        DropdownMenuItem(value: 'Boss', child: Text('Boss')),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (value) => setState(() => _relationship = value ?? _relationship),
                      decoration: const InputDecoration(labelText: 'Relationship'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<VibeStyle>(
                      value: _vibe,
                      items: VibeStyle.values
                          .map((item) => DropdownMenuItem(
                                value: item,
                                child: Text(ResponseArchitect.label(item)),
                              ))
                          .toList(),
                      onChanged: (value) => setState(() => _vibe = value ?? _vibe),
                      decoration: const InputDecoration(labelText: 'Vibe'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _loading ? null : _run,
                    icon: const Icon(Icons.analytics_outlined),
                    label: const Text('Analyze'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _fromScreenshot,
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('OCR screenshot'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_loading)
          GlassStyles.card(
            child: Column(
              children: [
                SizedBox(
                  height: 90,
                  child: Lottie.asset('assets/lottie/focus_animation.json', repeat: true),
                ),
                const SizedBox(height: 8),
                const Text('Lens is decoding tactics...'),
              ],
            ),
          ),
        if (_result != null && !_loading)
          GlassStyles.card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Detected Behavior'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _result!.tags.map((tag) => Chip(label: Text(tag))).toList(),
                ),
                const SizedBox(height: 12),
                Text(_result!.explanation),
                const SizedBox(height: 12),
                const Text('Suggested Response'),
                const SizedBox(height: 4),
                SelectableText(_result!.suggestedResponse),
              ],
            ),
          ),
      ],
    );
  }
}

class AnalyzerResult {
  AnalyzerResult({
    required this.explanation,
    required this.tags,
    required this.suggestedResponse,
  });

  final String explanation;
  final List<String> tags;
  final String suggestedResponse;
}
