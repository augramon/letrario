import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Exibe a capa de um livro com cache, placeholder e fallback.
///
/// Trata livros sem capa exibindo um ícone neutro.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.imageUrl,
    this.width = 56,
    this.height = 84,
    this.borderRadius = 8,
  });

  final String? imageUrl;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(borderRadius);
    final placeholderColor = theme.colorScheme.surfaceContainerHighest;

    Widget fallback() => Container(
      width: width,
      height: height,
      color: placeholderColor,
      child: Icon(
        Icons.menu_book_outlined,
        color: theme.colorScheme.onSurfaceVariant,
        size: width * 0.5,
      ),
    );

    final url = imageUrl;
    return ClipRRect(
      borderRadius: radius,
      child: (url == null || url.isEmpty)
          ? fallback()
          : CachedNetworkImage(
              imageUrl: url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(
                width: width,
                height: height,
                color: placeholderColor,
              ),
              errorWidget: (_, _, _) => fallback(),
            ),
    );
  }
}
