import 'package:flutter/material.dart';

import '../../theme/glass_styles.dart';
import 'boundary_tracker.dart';
import 'intuition_trainer.dart';
import 'somatic_engine.dart';

class HorizonHub extends StatefulWidget {
  const HorizonHub({super.key});

  @override
  State<HorizonHub> createState() => _HorizonHubState();
}

class _HorizonHubState extends State<HorizonHub> {
  final _somatic = SomaticEngine();
  final _trainer = IntuitionTrainer();
  final _boundaries = BoundaryTracker();

  final _options = const [
    'No yelling or verbal abuse.',
    'No pressure for immediate replies.',
    'No location-sharing demands.',
    'No financial coercion.',
  ];

  final _selected = <String>{};
  String _trainerFeedback = 'Swipe to classify the scenario.';

  @override
  Widget build(BuildContext context) {
    final scenario = _trainer.current();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassStyles.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rebuild', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('Train intuition and regulate your nervous system.'),
              const SizedBox(height: 12),
              Text(scenario.prompt),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      final correct = _trainer.answer(redFlag: true);
                      setState(() {
                        _trainerFeedback = correct ? 'Correct: red flag.' : 'Try again: this is a green flag.';
                      });
                    },
                    child: const Text('Swipe Left: Red Flag'),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      final correct = _trainer.answer(redFlag: false);
                      setState(() {
                        _trainerFeedback = correct ? 'Correct: green flag.' : 'Try again: this is a red flag.';
                      });
                    },
                    child: const Text('Swipe Right: Green Flag'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Score: ${_trainer.score}  •  $_trainerFeedback'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassStyles.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Vagus Nerve Reset'),
              const SizedBox(height: 8),
              const Text('Run a guided 60-second box-breathing haptic sequence.'),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () async {
                  await _somatic.runBoxBreathingPulse();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Breathing reset completed.')),
                  );
                },
                icon: const Icon(Icons.self_improvement_outlined),
                label: const Text('Start reset'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassStyles.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Boundary Builder'),
              const SizedBox(height: 8),
              ..._options.map(
                (item) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _selected.contains(item),
                  title: Text(item),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selected.add(item);
                      } else {
                        _selected.remove(item);
                      }
                    });
                  },
                ),
              ),
              const SizedBox(height: 6),
              ElevatedButton(
                onPressed: () {
                  _boundaries.setAll(_selected.toList());
                  setState(() {});
                },
                child: const Text('Save boundaries'),
              ),
              const SizedBox(height: 6),
              Text('Adherence score: ${_boundaries.adherenceScore()}%'),
            ],
          ),
        ),
      ],
    );
  }
}
