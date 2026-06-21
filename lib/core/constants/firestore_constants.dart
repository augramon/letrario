/// Nomes de coleções e campos do Cloud Firestore, centralizados.
class FirestoreConstants {
  FirestoreConstants._();

  // Coleções.
  static const String usersCollection = 'users';
  static const String librarySubcollection = 'library';
  static const String reviewsSubcollection = 'reviews';

  // Campos do usuário.
  static const String fieldName = 'name';
  static const String fieldEmail = 'email';
  static const String fieldPhotoUrl = 'photoUrl';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';

  // Campos compartilhados de biblioteca/resenha.
  static const String fieldUserId = 'userId';
  static const String fieldBookId = 'bookId';
  static const String fieldTitle = 'title';
  static const String fieldBookTitle = 'bookTitle';
  static const String fieldAuthors = 'authors';
  static const String fieldCoverUrl = 'coverUrl';
  static const String fieldIsbn = 'isbn';
  static const String fieldReadingStatus = 'readingStatus';
  static const String fieldIsFavorite = 'isFavorite';
  static const String fieldAddedAt = 'addedAt';
  static const String fieldFinishedAt = 'finishedAt';

  // Campos de resenha.
  static const String fieldRating = 'rating';
  static const String fieldReviewTitle = 'reviewTitle';
  static const String fieldReviewText = 'reviewText';
  static const String fieldVisibility = 'visibility';
  static const String fieldReadingFinishedAt = 'readingFinishedAt';
}
