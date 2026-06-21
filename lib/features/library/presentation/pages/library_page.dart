import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_state.dart';

/// Página da biblioteca (placeholder do MVP base).
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minha biblioteca')),
      body: const EmptyState(
        icon: Icons.menu_book_outlined,
        title: 'Sua biblioteca está vazia',
        message:
            'Os livros que você adicionar aparecerão aqui, organizados por '
            'status de leitura.',
      ),
    );
  }
}
