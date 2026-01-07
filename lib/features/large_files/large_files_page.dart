import 'package:flutter/material.dart';
import 'package:mac_cleaner/shared/widgets/loading_overlay.dart';

import '../../shared/models/scan_models.dart';
import '../../shared/services/native_bridge.dart';
import '../../shared/utils/format_bytes.dart';
import '../../shared/widgets/empty_state.dart';

class LargeFilesPage extends StatefulWidget {
  const LargeFilesPage({super.key});

  @override
  State<LargeFilesPage> createState() => _LargeFilesPageState();
}

class _LargeFilesPageState extends State<LargeFilesPage> {
  final api = NativeBridge();

  bool loading = false;
  List<ScanItem> items = [];
  int topN = 100;

  String? selectedRoot; // ✅ new

  Future<void> scan() async {
    setState(() => loading = true);
    try {
      final raw = await api.scanLargeFiles(topN: topN, root: selectedRoot);
      items = raw.map(ScanItem.fromJson).toList();

      // large files default not selected
      for (final it in items) {
        it.selected = false;
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  int get selectedBytes =>
      items.where((e) => e.selected).fold(0, (p, e) => p + e.bytes);

  Future<void> moveSelectedToTrash() async {
    final paths = items.where((e) => e.selected).map((e) => e.path).toList();
    final moved = await api.moveToTrash(paths);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Moved $moved files to Trash')));
    await scan();
  }

  Future<void> chooseFolderAndScan() async {
    final p = await api.pickFolder();
    if (!mounted) return;
    if (p == null || p.isEmpty) return;

    setState(() => selectedRoot = p);
    await scan();
  }

  void resetFolder() {
    setState(() => selectedRoot = null);
  }

  String get folderLabel {
    if (selectedRoot == null || selectedRoot!.isEmpty) return 'Default folders';
    final parts = selectedRoot!.split('/');
    return parts.isEmpty ? selectedRoot! : parts.last;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Large Files'),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'Top N',
            initialValue: topN,
            onSelected: (v) => setState(() => topN = v),
            itemBuilder:
                (_) => const [
                  PopupMenuItem(value: 50, child: Text('Top 50')),
                  PopupMenuItem(value: 100, child: Text('Top 100')),
                  PopupMenuItem(value: 200, child: Text('Top 200')),
                ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Padding(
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

                    // ✅ Choose folder
                    FilledButton.tonal(
                      onPressed: loading ? null : chooseFolderAndScan,
                      child: Text(
                        selectedRoot == null
                            ? 'Choose Folder…'
                            : 'Folder: $folderLabel',
                      ),
                    ),
                    const SizedBox(width: 8),

                    // ✅ Reset folder
                    TextButton(
                      onPressed:
                          (loading || selectedRoot == null)
                              ? null
                              : resetFolder,
                      child: const Text('Reset'),
                    ),

                    const Spacer(),

                    FilledButton.tonal(
                      onPressed:
                          (loading || items.isEmpty || selectedBytes == 0)
                              ? null
                              : moveSelectedToTrash,
                      child: Text(
                        'Move to Trash (${formatBytes(selectedBytes)})',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (selectedRoot != null) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Scanning: $selectedRoot',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],

                Expanded(
                  child:
                      loading
                          ? const Center(child: CircularProgressIndicator())
                          : items.isEmpty
                          ? EmptyState(
                            title: 'No results yet',
                            subtitle:
                                selectedRoot == null
                                    ? 'Press Scan to find the largest files (includes Downloads/Desktop/Documents/Movies + dev folders).'
                                    : 'Press Scan to find the largest files in your selected folder.',
                            action: FilledButton(
                              onPressed: scan,
                              child: const Text('Scan now'),
                            ),
                          )
                          : ListView.separated(
                            itemCount: items.length,
                            separatorBuilder:
                                (_, __) => const Divider(height: 1),
                            itemBuilder: (context, i) {
                              final it = items[i];
                              return CheckboxListTile(
                                value: it.selected,
                                onChanged:
                                    (v) => setState(
                                      () => it.selected = v ?? false,
                                    ),
                                title: Text(it.title),
                                subtitle: Text(
                                  '${formatBytes(it.bytes)}\n${it.subtitle}',
                                ),
                                secondary: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Reveal in Finder',
                                      icon: const Icon(Icons.folder),
                                      onPressed:
                                          () => api.revealInFinder(it.path),
                                    ),
                                    IconButton(
                                      tooltip: 'Open',
                                      icon: const Icon(Icons.open_in_new),
                                      onPressed: () => api.openPath(it.path),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                ),
              ],
            ),
          ),
          LoadingOverlay(
            show: loading,
            title: 'Scanning large files…',
            subtitle:
                selectedRoot == null
                    ? 'Scanning common folders + dev folders'
                    : 'Scanning your selected folder',
          ),
        ],
      ),
    );
  }
}
