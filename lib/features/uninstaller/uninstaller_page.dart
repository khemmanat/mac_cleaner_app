import 'package:flutter/material.dart';

import '../../shared/services/native_bridge.dart';
import '../../shared/widgets/empty_state.dart';
import 'uninstaller_detail_page.dart';

class UninstallerPage extends StatefulWidget {
  const UninstallerPage({super.key});

  @override
  State<UninstallerPage> createState() => _UninstallerPageState();
}

class _UninstallerPageState extends State<UninstallerPage> {
  final api = NativeBridge();

  bool loading = false;
  List<Map<String, dynamic>> apps = [];
  String query = '';

  Future<void> loadApps() async {
    setState(() => loading = true);
    try {
      apps = await api.listInstalledApps();
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    loadApps();
  }

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final filtered =
        apps.where((a) {
          final name = (a['appName'] ?? '').toString().toLowerCase();
          final bid = (a['bundleId'] ?? '').toString().toLowerCase();
          final path = (a['appPath'] ?? '').toString().toLowerCase();
          if (q.isEmpty) return true;
          return name.contains(q) || bid.contains(q) || path.contains(q);
        }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Uninstaller'),
        actions: [
          IconButton(
            tooltip: 'Reload',
            onPressed: loading ? null : loadApps,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search app name, bundle id, or path…',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
            const SizedBox(height: 12),
            Expanded(
              child:
                  loading
                      ? const Center(child: CircularProgressIndicator())
                      : filtered.isEmpty
                      ? EmptyState(
                        title: 'No apps found',
                        subtitle: 'Try changing your search or reload.',
                        action: FilledButton(
                          onPressed: loadApps,
                          child: const Text('Reload'),
                        ),
                      )
                      : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final a = filtered[i];
                          final appName = (a['appName'] ?? '').toString();
                          final bundleId = (a['bundleId'] ?? '').toString();
                          final appPath = (a['appPath'] ?? '').toString();

                          return ListTile(
                            title: Text(appName),
                            subtitle: Text(
                              bundleId.isEmpty ? appPath : bundleId,
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              // ✅ wait for detail page to finish, then refresh list
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => UninstallerDetailPage(
                                        appName: appName,
                                        bundleId: bundleId,
                                        appPath: appPath,
                                      ),
                                ),
                              );
                              await loadApps();
                            },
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
