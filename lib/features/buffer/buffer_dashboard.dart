import 'package:flutter/material.dart';

import '../../theme/glass_styles.dart';
import 'jade_validator.dart';
import 'peace_streak_logic.dart';
import 'script_repository.dart';

class BufferDashboard extends StatefulWidget {
  const BufferDashboard({super.key});

  @override
  State<BufferDashboard> createState() => _BufferDashboardState();
}

class _BufferDashboardState extends State<BufferDashboard> {
  final _draftController = TextEditingController();
  final _streak = PeaceStreakLogic();
  String _selectedContext = ScriptRepository.scriptsByContext.keys.first;
  String _scriptPreview = 'Select a script to preview.';
  JadeResult? _result;

  @override
  void dispose() {
    _draftController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scripts = ScriptRepository.scriptsByContext[_selectedContext] ?? const [];
    final peaceDays = _streak.peaceDays();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassStyles.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Shield', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 6),
              const Text('Gray Rock tools for low-reactive, legally clean responses.'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedContext,
                items: ScriptRepository.scriptsByContext.keys
                    .map((key) => DropdownMenuItem(value: key, child: Text(key)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedContext = value ?? _selectedContext),
                decoration: const InputDecoration(labelText: 'Script category'),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: scripts
                    .map(
                      (script) => ActionChip(
                        label: Text(script),
                        onPressed: () => setState(() => _scriptPreview = script),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              SelectableText(_scriptPreview),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassStyles.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('AI Response Filter (JADE Validator)'),
              const SizedBox(height: 8),
              TextField(
                controller: _draftController,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Draft your response...',
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => setState(() => _result = JadeValidator.validate(_draftController.text)),
                child: const Text('Validate draft'),
              ),
              if (_result != null) ...[
                const SizedBox(height: 8),
                Text(_result!.message),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassStyles.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No-Contact Peace Streak: $peaceDays day(s)'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: () => setState(_streak.markConflictNow),
                    child: const Text('Mark conflict event'),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Grounding: slow inhale for 4, hold 4, exhale 4.')),
                      );
                    },
                    child: const Text('Relapse prevention grounding'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
