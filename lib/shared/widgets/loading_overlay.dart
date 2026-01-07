import 'dart:async';
import 'package:flutter/material.dart';

class LoadingOverlay extends StatefulWidget {
  final bool show;
  final String title;
  final String? subtitle;

  const LoadingOverlay({
    super.key,
    required this.show,
    required this.title,
    this.subtitle,
  });

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay> {
  late final Stopwatch _sw = Stopwatch();
  Timer? _timer;

  String get _elapsed {
    final s = _sw.elapsed.inSeconds;
    if (s < 60) return '${s}s';
    final m = s ~/ 60;
    final r = s % 60;
    return '${m}m ${r}s';
  }

  @override
  void didUpdateWidget(covariant LoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.show && !oldWidget.show) {
      _sw
        ..reset()
        ..start();
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }

    if (!widget.show && oldWidget.show) {
      _sw.stop();
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.show) return const SizedBox.shrink();

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: false, // block touches behind
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: widget.show ? 1 : 0,
          child: Container(
            color: Colors.black.withOpacity(0.35),
            alignment: Alignment.center,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 180),
              scale: widget.show ? 1 : 0.98,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Material(
                  elevation: 12,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.subtitle ?? 'This may take a moment…',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Elapsed: $_elapsed',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 10),
                              const LinearProgressIndicator(), // indeterminate
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
