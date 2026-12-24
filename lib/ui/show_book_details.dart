import 'package:material_ui/material_ui.dart';
import '../model/book.dart';
import 'book_cover.dart';
import '../main.dart';

class ShowBookDetails extends StatefulWidget {
  final Book book;
  final void Function(Book) onDelete;
  const ShowBookDetails({super.key, required this.book, required this.onDelete});

  @override
  State<ShowBookDetails> createState() => _ShowBookDetailsState(); 
}

class _ShowBookDetailsState extends State<ShowBookDetails> {
  int getPagesLeft() {
    return widget.book.totalPages - widget.book.readingProgress.currentpage;
  }

  int getPercent() {
    return widget.book.readingProgress.percentage.round().clamp(0, 100);
  }

  void handleDelete() {
    widget.onDelete(widget.book);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    BookCover(
                      book: widget.book,
                      width: 68,
                      height: 100,
                      borderRadius: 10,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.book.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.book.author,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${widget.book.readingProgress.currentpage} of ${widget.book.totalPages} pages · ${getPercent()}%',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _DetailStatBox(
                        label: 'Pages Left',
                        value: '${getPagesLeft()}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailStatBox(
                        label: 'Sessions',
                        value: '${widget.book.readingActivity.length}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailStatBox(
                        label: 'Favorite',
                        value: widget.book.isFavorite ? 'Yes' : 'No',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      handleDelete();
                    },
                    icon: const Icon(Icons.delete, size: 19),
                    label: const Text('Remove Book'),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class _DetailStatBox extends StatelessWidget {
  final String label;
  final String value;

  const _DetailStatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}