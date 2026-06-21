import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/book_cover.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/models/book.dart';
import '../controllers/search_controller.dart';

/// Página de busca de livros na Google Books API.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    ref.read(searchQueryProvider.notifier).update(value);
    // Reconstrói para atualizar o botão de limpar.
    setState(() {});
  }

  void _clear() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).clear();
    FocusScope.of(context).unfocus();
    setState(() {});
  }

  String _errorMessage(Object? error) {
    return error is AppException
        ? error.message
        : 'Algo deu errado. Tente novamente.';
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider).trim();
    final results = ref.watch(searchResultsProvider);

    // Erros com resultados antigos em tela viram um aviso discreto.
    ref.listen<AsyncValue<List<Book>>>(searchResultsProvider, (_, next) {
      if (next.hasError && next.hasValue && !next.isLoading) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(_errorMessage(next.error))),
          );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'Título, autor ou ISBN',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Limpar',
                        onPressed: _clear,
                      ),
              ),
            ),
          ),
          // Barra fina durante a digitação, mantendo os resultados anteriores.
          if (results.isLoading && query.length >= kMinSearchLength)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(child: _buildResults(query, results)),
        ],
      ),
    );
  }

  Widget _buildResults(String query, AsyncValue<List<Book>> results) {
    if (query.length < kMinSearchLength) {
      return const EmptyState(
        icon: Icons.search,
        title: 'Busque por livros',
        message:
            'Digite o título, autor ou ISBN para encontrar milhares de títulos.',
      );
    }

    // Erro sem nenhum resultado anterior: ocupa a tela com opção de tentar.
    if (results.hasError && !results.hasValue) {
      return AppError(
        message: _errorMessage(results.error),
        onRetry: () => ref.invalidate(searchResultsProvider),
      );
    }

    final books = results.value ?? const <Book>[];
    if (books.isEmpty) {
      if (results.isLoading) {
        return const AppLoading(message: 'Buscando...');
      }
      return EmptyState(
        icon: Icons.menu_book_outlined,
        title: 'Nenhum resultado',
        message: 'Não encontramos livros para "$query".',
      );
    }

    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: books.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, indent: 88, endIndent: 16),
      itemBuilder: (context, index) {
        final book = books[index];
        return _BookTile(
          book: book,
          onTap: () => _showBookDetails(book),
        );
      },
    );
  }

  void _showBookDetails(Book book) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _BookDetailsSheet(book: book),
    );
  }
}

/// Item da lista de resultados.
class _BookTile extends StatelessWidget {
  const _BookTile({required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = [
      book.authorsLabel,
      if (book.year != null) book.year!,
    ].join('  •  ');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: BookCover(imageUrl: book.thumbnailUrl),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: book.averageRating == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, size: 16, color: Colors.amber),
                const SizedBox(width: 2),
                Text(
                  book.averageRating!.toStringAsFixed(1),
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
      onTap: onTap,
    );
  }
}

/// Folha inferior com os detalhes de um livro.
class _BookDetailsSheet extends StatelessWidget {
  const _BookDetailsSheet({required this.book});

  final Book book;

  /// Remove tags HTML simples que às vezes vêm na descrição da API.
  String? get _plainDescription {
    final raw = book.description;
    if (raw == null) return null;
    return raw.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final description = _plainDescription;

    final meta = <String>[
      if (book.year != null) book.year!,
      if (book.pageCount != null) '${book.pageCount} págs.',
      if (book.categories.isNotEmpty) book.categories.first,
    ];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookCover(imageUrl: book.thumbnailUrl, width: 88, height: 132),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.title, style: theme.textTheme.titleLarge),
                      if (book.subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          book.subtitle!,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        book.authorsLabel,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (book.averageRating != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 18, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              book.averageRating!.toStringAsFixed(1),
                              style: theme.textTheme.labelLarge,
                            ),
                            if (book.ratingsCount != null)
                              Text(
                                '  (${book.ratingsCount})',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (meta.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final label in meta) Chip(label: Text(label)),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Sobre',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              description == null || description.isEmpty
                  ? 'Sem descrição disponível.'
                  : description,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        );
      },
    );
  }
}
