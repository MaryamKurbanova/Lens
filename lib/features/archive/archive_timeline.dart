import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme/glass_styles.dart';
import 'encryption_helper.dart';
import 'heat_map_painter.dart';
import 'pdf_bundle_generator.dart';

class ArchiveTimeline extends StatefulWidget {
  const ArchiveTimeline({super.key});

  @override
  State<ArchiveTimeline> createState() => _ArchiveTimelineState();
}

class _ArchiveTimelineState extends State<ArchiveTimeline> {
  final _controller = TextEditingController();
  final _encryptedLogs = <String>[];
  final _visibleLogs = <ArchiveLog>[];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addLog() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();

    final cipher = await EncryptionHelper.instance.encryptString(text);
    setState(() {
      _encryptedLogs.insert(0, cipher);
      _visibleLogs.insert(0, ArchiveLog(timestamp: DateTime.now(), message: text));
    });
  }

  Future<void> _exportPdf() async {
    if (_visibleLogs.isEmpty) return;
    final bytes = await PdfBundleGenerator.generate(
      logs: _visibleLogs,
      exportedFor: 'User',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('PDF bundle prepared (${bytes.length} bytes).')),
    );
  }

  List<double> _buildHeatData() {
    final now = DateTime.now();
    final out = List<double>.filled(28, 0);
    for (final log in _visibleLogs) {
      final delta = now.difference(log.timestamp).inDays;
      if (delta >= 0 && delta < 28) {
        out[27 - delta] = (out[27 - delta] + 0.25).clamp(0.0, 1.0);
      }
    }
    return out;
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
              Text('The Vault', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('Encrypted, time-stamped logging for pattern clarity.'),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Log a red-flag incident...',
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: _addLog,
                    icon: const Icon(Icons.add),
                    label: const Text('Secure log'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _exportPdf,
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Generate PDF bundle'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassStyles.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Conflict Frequency Heat Map'),
              const SizedBox(height: 10),
              SizedBox(
                height: 96,
                child: CustomPaint(painter: HeatMapPainter(intensityByDay: _buildHeatData())),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassStyles.card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Timeline'),
              const SizedBox(height: 10),
              if (_visibleLogs.isEmpty)
                const Text('No incidents logged yet.')
              else
                ..._visibleLogs.map(
                  (log) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(log.message),
                    subtitle: Text(DateFormat.yMMMd().add_jm().format(log.timestamp)),
                  ),
                ),
              const SizedBox(height: 6),
              Text(
                'Encrypted entries stored: ${_encryptedLogs.length}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
