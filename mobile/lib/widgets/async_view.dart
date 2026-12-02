import 'package:flutter/material.dart';

class AsyncView<T> extends StatelessWidget {
  final Future<T> future;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  const AsyncView({
    super.key,
    required this.future,
    required this.onRetry,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Ошибка: ${snap.error}'),
                const SizedBox(height: 8),
                FilledButton(onPressed: onRetry, child: const Text('Повторить')),
              ],
            ),
          );
        }
        return builder(snap.data as T);
      },
    );
  }
}
