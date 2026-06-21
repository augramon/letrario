/// Constantes e configuração da Google Books API.
class ApiConstants {
  ApiConstants._();

  /// Base da Google Books API.
  static const String booksBaseUrl = 'https://www.googleapis.com/books/v1';

  /// Caminho de busca de volumes.
  static const String volumesPath = '/volumes';

  /// Chave da Google Books API lida em tempo de compilação.
  ///
  /// Pode ser sobrescrita com:
  /// `flutter run --dart-define=GOOGLE_BOOKS_API_KEY=SUA_CHAVE`
  ///
  /// O padrão é a chave dedicada da Books API do projeto. Requisições anônimas,
  /// sem chave, esbarram em cotas baixíssimas por IP (HTTP 429), por isso a
  /// chave é necessária.
  static const String googleBooksApiKey = String.fromEnvironment(
    'GOOGLE_BOOKS_API_KEY',
    defaultValue: 'AIzaSyCT3o_t9fIOXz0SYWCR9s69-TOQlxBluLA',
  );

  /// Indica se há uma chave configurada.
  static bool get hasApiKey => googleBooksApiKey.isNotEmpty;

  /// Timeouts de rede (ms).
  static const int connectTimeoutMs = 15000;
  static const int receiveTimeoutMs = 20000;

  /// Quantidade de resultados por página na busca (40 é o máximo da API).
  ///
  /// Usamos o teto porque a lista é filtrada (ISBN, deduplicação de edições e
  /// remoção de resumos/guias), o que reduz a quantidade efetiva exibida.
  static const int searchPageSize = 40;

  /// Idioma priorizado na busca (parâmetro `langRestrict` da Google Books).
  ///
  /// `pt` cobre tanto pt-BR quanto pt-PT. Esvaziar a string remove a restrição.
  static const String languageRestriction = 'pt';

  /// Páginas buscadas e agregadas por consulta.
  ///
  /// Uma única página (40 itens) costuma ser dominada por edições dos títulos
  /// mais populares, escondendo outros volumes da mesma franquia. Buscamos
  /// algumas páginas e deduplicamos entre elas para cobrir a obra inteira.
  static const int maxSearchPages = 3;
}
