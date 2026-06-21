import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers.dart';
import '../../data/repositories/books_repository.dart';
import '../../data/services/books_service.dart';
import '../../domain/models/book.dart';

final booksServiceProvider = Provider<BooksService>((ref) {
  return BooksService(ref.watch(dioProvider));
});

final booksRepositoryProvider = Provider<BooksRepository>((ref) {
  return BooksRepository(ref.watch(booksServiceProvider));
});

/// Mínimo de caracteres para disparar uma busca.
const int kMinSearchLength = 2;

/// Termo de busca atual (atualizado a cada digitação).
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;

  void clear() => state = '';
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

/// Resultados da busca, com debounce e cancelamento.
///
/// Recalcula a cada mudança de [searchQueryProvider]: aguarda o debounce e, se
/// o termo mudar nesse intervalo, esta instância é descartada e a requisição
/// em andamento é cancelada — evitando respostas fora de ordem e gasto de cota.
final searchResultsProvider = FutureProvider.autoDispose<List<Book>>((
  ref,
) async {
  final query = ref.watch(searchQueryProvider).trim();
  if (query.length < kMinSearchLength) return const <Book>[];

  var disposed = false;
  final cancelToken = CancelToken();
  ref.onDispose(() {
    disposed = true;
    cancelToken.cancel();
  });

  // Debounce: espera o usuário parar de digitar antes de chamar a API.
  await Future<void>.delayed(
    const Duration(milliseconds: AppConstants.searchDebounceMs),
  );
  if (disposed) return const <Book>[];

  return ref
      .watch(booksRepositoryProvider)
      .search(query, cancelToken: cancelToken);
});
