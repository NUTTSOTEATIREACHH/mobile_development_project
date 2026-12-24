import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../model/book.dart';

/// In-memory cover bytes lookup keyed by book id so user-picked images
/// render cleanly on both Web and mobile without relying on dart:io File.
final Map<String, Uint8List> bookCoverBytesCache = {};

class BookCover extends StatelessWidget {
  final Book book;
  final double width;
  final double height;
  final double borderRadius;

  const BookCover({
    super.key,
    required this.book,
    this.width = 76,
    this.height = 112,
    this.borderRadius = 10,
  });

  static const List<List<Color>> _palettes = [
    [Color(0xFF1F3B36), Color(0xFF336058)], // Deep Forest
    [Color(0xFF8C3B2B), Color(0xFFC26444)], // Terracotta
    [Color(0xFF28374E), Color(0xFF475F84)], // Midnight Slate
    [Color(0xFF5A3E36), Color(0xFF8C6355)], // Espresso Walnut
    [Color(0xFF3D365C), Color(0xFF6B5D96)], // Twilight Plum
    [Color(0xFF7A5A1A), Color(0xFFB58932)], // Antique Ochre
  ];

  List<Color> _paletteForBook() {
    int hash = 0;
    for (int i = 0; i < book.title.length; i++) {
      hash = (hash * 31 + book.title.codeUnitAt(i)) & 0x7fffffff;
    }
    return _palettes[hash % _palettes.length];
  }

  @override
  Widget build(BuildContext context) {
    final Uint8List? cachedBytes = bookCoverBytesCache[book.id];
    final List<Color> colors = _paletteForBook();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.24),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: cachedBytes != null
            ? Image.memory(
                cachedBytes,
                fit: BoxFit.cover,
                width: width,
                height: height,
              )
            : _buildEditorialCover(colors),
      ),
    );
  }

  Widget _buildEditorialCover(List<Color> colors) {
    final bool compact = width < 64;
    final List<String> words = book.title
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final String shortLabel = compact
        ? (words.isNotEmpty ? words.first[0].toUpperCase() : 'B')
        : (words.length <= 3 ? book.title : words.take(3).join(' '));

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
          ),
        ),
        Positioned(
          right: -width * 0.35,
          top: -height * 0.15,
          child: Container(
            width: width * 0.9,
            height: width * 0.9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.09),
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: compact ? 5 : 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.28),
                  Colors.white.withValues(alpha: 0.10),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? 6 : 12,
            compact ? 6 : 12,
            compact ? 6 : 8,
            compact ? 6 : 10,
          ),
          child: compact
              ? Center(
                  child: Text(
                    shortLabel,
                    style: TextStyle(
                      color: const Color(0xFFF9F4E8),
                      fontSize: width * 0.42,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 18,
                      height: 2,
                      color: const Color(0xFFF5D89A).withValues(alpha: 0.85),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        shortLabel,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFF9F4E8),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          height: 1.18,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 7.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
