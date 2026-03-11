import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'lib/features/analyzer/analyzer_screen.dart';
import 'lib/features/archive/archive_timeline.dart';
import 'lib/features/buffer/buffer_dashboard.dart';
import 'lib/features/horizon/horizon_hub.dart';
import 'lib/features/safety/auth_manager.dart';
import 'lib/features/safety/panic_redirect.dart';
import 'lib/features/safety/stealth_billing_info.dart';
import 'lib/theme/typography_engine.dart';
import 'lib/theme/zen_palette.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await _checkSecurityUpdates();
  await AuthManager.instance.initialize();
  runApp(const LensApp());
}

Future<void> _checkSecurityUpdates() async {
  // Placeholder: check remote security policy/version signatures.
  await Future<void>.delayed(const Duration(milliseconds: 300));
}

class LensApp extends StatelessWidget {
  const LensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lens',
      debugShowCheckedModeBanner: false,
      theme: TypographyEngine.buildTheme(base: ThemeData.light()).copyWith(
        scaffoldBackgroundColor: ZenPalette.cream,
        colorScheme: ColorScheme.fromSeed(seedColor: ZenPalette.sage),
      ),
      home: const _BiometricGate(),
    );
  }
}

class _BiometricGate extends StatefulWidget {
  const _BiometricGate();

  @override
  State<_BiometricGate> createState() => _BiometricGateState();
}

class _BiometricGateState extends State<_BiometricGate> with WidgetsBindingObserver {
  bool _authorized = false;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authenticate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    AuthManager.instance.onLifecycleChanged(state);
    if (state == AppLifecycleState.resumed && AuthManager.instance.requiresReauth) {
      _authorized = false;
      _authenticate();
    }
  }

  Future<void> _authenticate() async {
    setState(() => _busy = true);
    final allowed = await AuthManager.instance.authenticate();
    if (!mounted) return;
    setState(() {
      _authorized = allowed;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_busy) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_authorized) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Lens is locked for your safety.'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _authenticate,
                  child: const Text('Unlock with biometrics'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const LensHomeShell();
  }
}

class LensHomeShell extends StatefulWidget {
  const LensHomeShell({super.key});

  @override
  State<LensHomeShell> createState() => _LensHomeShellState();
}

class _LensHomeShellState extends State<LensHomeShell> {
  int _tab = 0;

  final List<Widget> _tabs = const [
    AnalyzerScreen(),
    ArchiveTimeline(),
    BufferDashboard(),
    HorizonHub(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lens: The Digital Sanctuary'),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => const StealthBillingInfo(),
              );
            },
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: Stack(
        children: [
          _tabs[_tab],
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: 8),
              child: IconButton.filledTonal(
                onPressed: () => PanicRedirect.launchDecoy(),
                icon: const Icon(Icons.eco_outlined),
                tooltip: 'Panic redirect',
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.psychology_outlined), label: 'Analyzer'),
          NavigationDestination(icon: Icon(Icons.lock_outline), label: 'Vault'),
          NavigationDestination(icon: Icon(Icons.shield_outlined), label: 'Shield'),
          NavigationDestination(icon: Icon(Icons.self_improvement_outlined), label: 'Rebuild'),
        ],
      ),
    );
  }
}
