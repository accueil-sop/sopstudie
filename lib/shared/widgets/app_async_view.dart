// lib/shared/widgets/app_async_view.dart
import 'package:flutter/material.dart';

class AppAsyncView<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback onRetry;
  final bool Function(T data)? isEmpty;
  final String emptyTitle;
  final String emptyMessage;

  const AppAsyncView({
    super.key,
    required this.future,
    required this.builder,
    required this.onRetry,
    this.isEmpty,
    this.emptyTitle = "Aucune donnée",
    this.emptyMessage = "Il n'y a rien à afficher pour le moment.",
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        // 1. État de chargement
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        // 2. État d'erreur
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                const SizedBox(height: 16),
                const Text("Une erreur est survenue"),
                TextButton(onPressed: onRetry, child: const Text("Réessayer")),
              ],
            ),
          );
        }

        final data = snapshot.data;

        // 3. État Vide
        if (data == null || (isEmpty != null && isEmpty!(data))) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off_rounded, size: 64, color: cs.primary.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),
                  Text(emptyTitle, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(emptyMessage, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),
          );
        }


        // 4. État Succès
        return builder(context, data);
      },
    );
  }
}