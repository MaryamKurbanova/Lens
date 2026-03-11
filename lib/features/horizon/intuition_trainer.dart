class IntuitionScenario {
  IntuitionScenario({
    required this.prompt,
    required this.isRedFlag,
  });

  final String prompt;
  final bool isRedFlag;
}

class IntuitionTrainer {
  final _scenarios = <IntuitionScenario>[
    IntuitionScenario(
      prompt: 'Someone new asks for your location to prove trust.',
      isRedFlag: true,
    ),
    IntuitionScenario(
      prompt: 'A date accepts your boundary without debate.',
      isRedFlag: false,
    ),
    IntuitionScenario(
      prompt: 'They pressure rapid commitment and isolate your support system.',
      isRedFlag: true,
    ),
  ];

  int _index = 0;
  int score = 0;

  IntuitionScenario current() => _scenarios[_index];

  bool answer({required bool redFlag}) {
    final correct = current().isRedFlag == redFlag;
    if (correct) score += 1;
    _index = (_index + 1) % _scenarios.length;
    return correct;
  }
}
