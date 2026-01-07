import 'package:flutter/material.dart';
import '../../shared/models/scan_models.dart';
import '../../shared/services/native_bridge.dart';
import '../../shared/utils/format_bytes.dart';

class JunkPage extends StatefulWidget {
  const JunkPage({super.key});
  @override
  State<JunkPage> createState() => _JunkPageState();
}

class _JunkPageState extends State<JunkPage> {
  final api = NativeBridge();
  bool loading = false;
  List<ScanItem> items = [];

  Future<void> scan() async {
    setState(() => loading = true);
    try {
      final raw = await api.scanJunk();
      items = raw.map(ScanItem.fromJson).toList();
      items.sort((a, b) => b.bytes.compareTo(a.bytes));
    } finally {
      setState(() => loading = false);
    }
  }

  int get selectedBytes =>
      items.where((e) => e.selected).fold(0, (p, e) => p + e.bytes);

  Future<void> cleanSelected() async {
    final paths = items.where((e) => e.selected).map((e) => e.path).toList();
    final moved = await api.moveToTrash(paths);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Moved $moved items to Trash')));
    await scan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Junk Cleanup')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                FilledButton(
                  onPressed: loading ? null : scan,
                  child: const Text('Scan'),
                ),
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed: (loading || items.isEmpty) ? null : cleanSelected,
                  child: Text('Move to Trash (${formatBytes(selectedBytes)})'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child:
                  loading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final it = items[i];
                          return CheckboxListTile(
                            value: it.selected,
                            onChanged:
                                (v) => setState(() => it.selected = v ?? false),
                            title: Text(it.title),
                            subtitle: Text(
                              '${it.subtitle} • ${formatBytes(it.bytes)}\n${it.path}',
                            ),
                            secondary: IconButton(
                              icon: const Icon(Icons.folder),
                              onPressed: () => api.revealInFinder(it.path),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
