enum ScanCategory { junk, largeFiles, duplicates, apps }

enum ActionType { moveToTrash, deletePermanently }

class ScanItem {
  final String id;
  final ScanCategory category;
  final String path;
  final int bytes;
  final String title;
  final String subtitle;
  final bool isDirectory;
  final bool safe;
  bool selected;

  ScanItem({
    required this.id,
    required this.category,
    required this.path,
    required this.bytes,
    required this.title,
    required this.subtitle,
    required this.isDirectory,
    required this.safe,
    this.selected = true,
  });

  factory ScanItem.fromJson(Map<dynamic, dynamic> j) => ScanItem(
    id: j['id'],
    category: ScanCategory.values.byName(j['category']),
    path: j['path'],
    bytes: j['bytes'],
    title: j['title'],
    subtitle: j['subtitle'],
    isDirectory: j['isDirectory'],
    safe: j['safe'],
    selected: (j['selected'] ?? true) as bool,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category.name,
    'path': path,
    'bytes': bytes,
    'title': title,
    'subtitle': subtitle,
    'isDirectory': isDirectory,
    'safe': safe,
    'selected': selected,
  };
}

class ScanSummary {
  final int junkBytes;
  final int largeBytes;
  final int duplicateBytes;
  final int appLeftoverBytes;

  const ScanSummary({
    required this.junkBytes,
    required this.largeBytes,
    required this.duplicateBytes,
    required this.appLeftoverBytes,
  });

  int get totalBytes =>
      junkBytes + largeBytes + duplicateBytes + appLeftoverBytes;

  factory ScanSummary.fromJson(Map<dynamic, dynamic> j) => ScanSummary(
    junkBytes: j['junkBytes'],
    largeBytes: j['largeBytes'],
    duplicateBytes: j['duplicateBytes'],
    appLeftoverBytes: j['appLeftoverBytes'],
  );
}
