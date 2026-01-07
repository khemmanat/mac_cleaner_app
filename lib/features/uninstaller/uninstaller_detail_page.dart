import 'package:flutter/material.dart';
import '../../shared/models/scan_models.dart';
import '../../shared/services/native_bridge.dart';
import '../../shared/utils/format_bytes.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/empty_state.dart';

class UninstallerDetailPage extends StatefulWidget {
  final String appName;
  final String bundleId;
  final String appPath;

  const UninstallerDetailPage({
    super.key,
    required this.appName,
    required this.bundleId,
    required this.appPath,
  });

  @override
  State<UninstallerDetailPage> createState() => _UninstallerDetailPageState();
}

class _UninstallerDetailPageState extends State<UninstallerDetailPage> {
  final api = NativeBridge();
  bool loading = false;
  List<ScanItem> leftovers = [];

  Future<void> findLeftovers() async {
    setState(() => loading = true);
    try {
      final raw = await api.findAppLeftovers(
        bundleId: widget.bundleId,
        appName: widget.appName,
      );
      leftovers = raw.map(ScanItem.fromJson).toList();
      leftovers.sort((a, b) => b.bytes.compareTo(a.bytes));
    } finally {
      setState(() => loading = false);
    }
  }

  int get selectedBytes =>
      leftovers.where((e) => e.selected).fold(0, (p, e) => p + e.bytes);

  Future<void> trashLeftovers() async {
    final ok = await showConfirmDialog(
      context: context,
      title: 'Move leftovers to Trash?',
      message:
          'This will move selected leftovers to Trash.\n\n${formatBytes(selectedBytes)} will be reclaimed (approx).',
      confirmText: 'Move to Trash',
    );
    if (!ok) return;

    final paths =
        leftovers.where((e) => e.selected).map((e) => e.path).toList();
    final moved = await api.moveToTrash(paths);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Moved $moved items to Trash')));
    await findLeftovers();
  }

  Future<void> trashAppBundle() async {
    final ok = await showConfirmDialog(
      context: context,
      title: 'Move app to Trash?',
      message: 'This will move the app bundle to Trash:\n${widget.appPath}',
      confirmText: 'Move app to Trash',
    );
    if (!ok) return;

    final moved = await api.moveToTrash([widget.appPath]);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Moved $moved app to Trash')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.appName)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: Text(widget.appName),
                subtitle: Text(
                  widget.bundleId.isEmpty ? widget.appPath : widget.bundleId,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Reveal in Finder',
                      icon: const Icon(Icons.folder),
                      onPressed: () => api.revealInFinder(widget.appPath),
                    ),
                    IconButton(
                      tooltip: 'Open',
                      icon: const Icon(Icons.open_in_new),
                      onPressed: () => api.openPath(widget.appPath),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                FilledButton(
                  onPressed: loading ? null : findLeftovers,
                  child: const Text('Find leftovers'),
                ),
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed:
                      (loading || leftovers.isEmpty || selectedBytes == 0)
                          ? null
                          : trashLeftovers,
                  child: Text(
                    'Trash leftovers (${formatBytes(selectedBytes)})',
                  ),
                ),
                const Spacer(),
                FilledButton.tonal(
                  onPressed: widget.appPath.isEmpty ? null : trashAppBundle,
                  child: const Text('Trash app'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child:
                  loading
                      ? const Center(child: CircularProgressIndicator())
                      : leftovers.isEmpty
                      ? EmptyState(
                        title: 'No leftovers yet',
                        subtitle:
                            'Press “Find leftovers” to scan common leftover locations.',
                        action: FilledButton(
                          onPressed: findLeftovers,
                          child: const Text('Find leftovers'),
                        ),
                      )
                      : ListView.separated(
                        itemCount: leftovers.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final it = leftovers[i];
                          return CheckboxListTile(
                            value: it.selected,
                            onChanged:
                                (v) => setState(() => it.selected = v ?? false),
                            title: Text(it.path.split('/').last),
                            subtitle: Text(
                              '${it.subtitle} • ${formatBytes(it.bytes)}\n${it.path}',
                            ),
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
    );
  }
}
