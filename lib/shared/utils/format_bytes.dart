String formatBytes(int bytes) {
  double b = bytes.toDouble();
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  int i = 0;
  while (b >= 1024 && i < units.length - 1) {
    b /= 1024;
    i++;
  }
  return '${b.toStringAsFixed(i == 0 ? 0 : 1)} ${units[i]}';
}
