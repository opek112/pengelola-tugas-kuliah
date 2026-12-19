
import 'package:flutter/material.dart';

enum BodyStatus { loading, error, empty, success }

class StateBody extends StatelessWidget {
  final BodyStatus status;
  final Widget child;
  final String? message;
  final VoidCallback? onRetry;

  const StateBody({
    super.key,
    required this.status,
    required this.child,
    this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case BodyStatus.loading:
        return const Center(
          child: CircularProgressIndicator(),
        );

      case BodyStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(message ?? 'Terjadi kesalahan'),
              const SizedBox(height: 12),
              if (onRetry != null)
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Coba Lagi'),
                ),
            ],
          ),
        );

      case BodyStatus.empty:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.inbox_outlined,
                size: 56,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              Text(message ?? 'Belum ada data'),
            ],
          ),
        );

      case BodyStatus.success:
        return child;
    }
  }
}
