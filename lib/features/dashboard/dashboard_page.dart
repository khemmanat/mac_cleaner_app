import 'dart:async';
import 'package:flutter/material.dart';

import '../../shared/services/native_bridge.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../../shared/widgets/animated_count_text.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final api = NativeBridge();

  bool loading = false;

  // SmartScan summary (bytes)
  int junkBytes = 0;
  int largeBytes = 0;
  int duplicateBytes = 0;
  int appLeftoverBytes = 0;

  // staged subtitle like CleanMyMac
  Timer? _stageTimer;
  int _stageIndex = 0;

  final List<String> _stages = const [
    'Checking junk files…',
    'Measuring caches…',
    'Inspecting logs…',
    'Reviewing Xcode leftovers…',
    'Finalizing results…',
  ];

  String get _stageText => _stages[_stageIndex.clamp(0, _stages.length - 1)];

  int get totalBytes =>
      junkBytes + largeBytes + duplicateBytes + appLeftoverBytes;

  @override
  void dispose() {
    _stageTimer?.cancel();
    super.dispose();
  }

  void _startStages() {
    _stageTimer?.cancel();
    _stageIndex = 0;
    _stageTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (!mounted) return;
      setState(() {
        _stageIndex = (_stageIndex + 1) % _stages.length;
      });
    });
  }

  void _stopStages() {
    _stageTimer?.cancel();
    _stageTimer = null;
  }

  Future<void> runSmartScan() async {
    if (loading) return;

    setState(() => loading = true);
    _startStages();

    // ✅ allow one frame to render overlay + start animations
    await Future<void>.delayed(const Duration(milliseconds: 16));

    try {
      final res = await api.smartScan();
      final summary = (res['summary'] as Map?)?.cast<String, dynamic>() ?? {};

      setState(() {
        junkBytes = (summary['junkBytes'] as num?)?.toInt() ?? 0;
        largeBytes = (summary['largeBytes'] as num?)?.toInt() ?? 0;
        duplicateBytes = (summary['duplicateBytes'] as num?)?.toInt() ?? 0;
        appLeftoverBytes = (summary['appLeftoverBytes'] as num?)?.toInt() ?? 0;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Smart Scan failed: $e')));
    } finally {
      _stopStages();
      if (mounted) setState(() => loading = false);
    }
  }

  Widget _summaryCard({
    required String title,
    required int bytes,
    required IconData icon,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 6),
                    AnimatedCountText(
                      value: bytes,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          FilledButton(
            onPressed: loading ? null : runSmartScan,
            child: const Text('Smart Scan'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Space you can free',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              AnimatedCountText(
                                value: totalBytes,
                                style: Theme.of(context).textTheme.displaySmall,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Run Smart Scan to measure junk and other candidates.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.cleaning_services, size: 42),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    _summaryCard(
                      title: 'Junk',
                      bytes: junkBytes,
                      icon: Icons.delete_outline,
                    ),
                    const SizedBox(width: 12),
                    _summaryCard(
                      title: 'Large Files',
                      bytes: largeBytes,
                      icon: Icons.insert_drive_file_outlined,
                    ),
                  ],
                ),
                Row(
                  children: [
                    _summaryCard(
                      title: 'Duplicates',
                      bytes: duplicateBytes,
                      icon: Icons.copy_outlined,
                    ),
                    const SizedBox(width: 12),
                    _summaryCard(
                      title: 'App Leftovers',
                      bytes: appLeftoverBytes,
                      icon: Icons.apps_outlined,
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Tip: Smart Scan in v1.1 focuses on Junk. You can improve it to include Large/Duplicates later.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),

          // ✅ CleanMyMac-like overlay loading
          LoadingOverlay(
            show: loading,
            title: 'Smart Scan…',
            subtitle: _stageText,
          ),
        ],
      ),
    );
  }
}
