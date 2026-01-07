import 'package:flutter/material.dart';
import 'package:mac_cleaner/shared/widgets/loading_overlay.dart';

import '../../shared/models/scan_models.dart';
import '../../shared/services/native_bridge.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/empty_state.dart';

class DuplicatesPage extends StatefulWidget {
  const DuplicatesPage({super.key});

  @override
  State<DuplicatesPage> createState() => _DuplicatesPageState();
}

class _DuplicatesPageState extends State<DuplicatesPage> {
  final api = NativeBridge();

  bool loading = false;
  List<ScanItem> items = [];

  // ✅ new defaults
  int minMb = 1;
  String? selectedRoot;

  String? _groupIdOf(ScanItem it) {
    // from native: subtitle = "Group: <groupId>"
    final s = it.subtitle;
    if (s.startsWith('Group: ')) return s.substring('Group: '.length);
    return null;
  }

  Future<void> scan() async {
    setState(() => loading = true);
    try {
      final raw = await api.scanDuplicates(
        root: selectedRoot,
        minBytes: minMb * 1024 * 1024,
      );
      items = raw.map(ScanItem.fromJson).toList();

      // Keep groups together in list
      items.sort((a, b) => a.subtitle.compareTo(b.subtitle));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  int get selectedCount => items.where((e) => e.selected).length;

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

  Future<void> moveSelectedToTrash() async {
    final ok = await showConfirmDialog(
      context: context,
      title: 'Move duplicates to Trash?',
      message:
          'This will move $selectedCount files to Trash.\n\nTip: Use “Keep first per group” to avoid removing all copies.',
      confirmText: 'Move to Trash',
    );
    if (!ok) return;

    final paths = items.where((e) => e.selected).map((e) => e.path).toList();
    final moved = await api.moveToTrash(paths);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Moved $moved files to Trash')));
    await scan();
  }

  void selectKeepFirstPerGroup() {
    final firstSeen = <String, bool>{};

    for (final it in items) {
      final gid = _groupIdOf(it) ?? it.subtitle;
      if (firstSeen[gid] == true) {
        it.selected = true; // select duplicates
      } else {
        firstSeen[gid] = true;
        it.selected = false; // keep first
      }
    }
    setState(() {});
  }

  void selectAll(bool value) {
    for (final it in items) {
      it.selected = value;
    }
    setState(() {});
  }

  String get folderLabel {
    if (selectedRoot == null || selectedRoot!.isEmpty) return 'Default scope';
    final parts = selectedRoot!.split('/');
    return parts.isEmpty ? selectedRoot! : parts.last;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Duplicates'),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'Min size',
            initialValue: minMb,
            onSelected: (v) => setState(() => minMb = v),
            itemBuilder:
                (_) => const [
                  PopupMenuItem(value: 1, child: Text('Min 1 MB')),
                  PopupMenuItem(value: 5, child: Text('Min 5 MB')),
                  PopupMenuItem(value: 20, child: Text('Min 20 MB')),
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
                          (loading || items.isEmpty || selectedCount == 0)
                              ? null
                              : moveSelectedToTrash,
                      child: Text('Move to Trash ($selectedCount)'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    TextButton(
                      onPressed: items.isEmpty ? null : () => selectAll(true),
                      child: const Text('Select all'),
                    ),
                    TextButton(
                      onPressed: items.isEmpty ? null : () => selectAll(false),
                      child: const Text('Select none'),
                    ),
                    TextButton(
                      onPressed: items.isEmpty ? null : selectKeepFirstPerGroup,
                      child: const Text('Keep first per group'),
                    ),
                  ],
                ),

                if (selectedRoot != null) ...[
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Scanning: $selectedRoot',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],

                const SizedBox(height: 8),

                Expanded(
                  child:
                      loading
                          ? const Center(child: CircularProgressIndicator())
                          : items.isEmpty
                          ? EmptyState(
                            title: 'No results yet',
                            subtitle:
                                selectedRoot == null
                                    ? 'Press Scan to find duplicates (hash-based). For best results, choose your project folder.'
                                    : 'Press Scan to find duplicates in your selected folder.',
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
                                subtitle: Text(it.subtitle),
                                secondary: IconButton(
                                  tooltip: 'Reveal in Finder',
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
          LoadingOverlay(
            show: loading,
            title: 'Scanning duplicates…',
            subtitle:
                selectedRoot == null
                    ? 'Tip: choose your project folder for best results'
                    : 'Scanning your selected folder',
          ),
        ],
      ),
    );
  }
}
