import 'package:material_ui/material_ui.dart';
import '../main.dart';
import '../model/book.dart';
import '../model/reading_progress.dart';
import '../service/reading_progress_service.dart';
import 'add_book_screen.dart';
import 'book_tile.dart';
import './show_book_details.dart';
import './reading_streak.dart';
import 'reading_progress_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ReadingProgressService _service = ReadingProgressService();
  bool _favoritesOnly = false;
  status? _statusFilter;

  @override
  void initState() {
    super.initState();
    _seedInitialLibrary();
  }

  void _seedInitialLibrary() {
    final DateTime now = DateTime.now();
    final DateTime twoDaysAgo = now.subtract(const Duration(days: 2));
    final DateTime yesterday = now.subtract(const Duration(days: 1));

    final Book dune = Book(
      title: 'Dune',
      author: 'Frank Herbert',
      totalPages: 420,
    )..isFavorite = true;

    final Book atomicHabits = Book(
      title: 'Atomic Habits',
      author: 'James Clear',
      totalPages: 320,
    )..isFavorite = true;

    final Book designOfThings = Book(
      title: 'The Design of Everyday Things',
      author: 'Don Norman',
      totalPages: 368,
    );

    final Book med = Book(
      title: 'Meditations',
      author: 'Marcus Aurelius',
      totalPages: 254,
    );

    _service.addBook(dune);
    _service.addBook(atomicHabits);
    _service.addBook(designOfThings);
    _service.addBook(med);

    // Seed Dune reading history (189/420 = 45%, matching wireframe)
    dune.readingProgress.currentpage = 189;
    _service.calculateProgress(dune);
    _service.recordReadingActivity(dune, twoDaysAgo, 9);
    _service.recordReadingActivity(dune, yesterday, 180);

    // Seed Atomic Habits as finished
    atomicHabits.readingProgress.currentpage = 320;
    _service.calculateProgress(atomicHabits);
    _service.recordReadingActivity(atomicHabits, now, 42);

    // Seed Design of Everyday Things as currently reading
    designOfThings.readingProgress.currentpage = 96;
    _service.calculateProgress(designOfThings);
    _service.recordReadingActivity(designOfThings, yesterday, 36);
  }

  int gettotalPagesRead() {
    int total = 0;
    for (final Book book in _service.bookList) {
      total += book.readingProgress.currentpage;
    }
    return total;
  }

  int get _finishedCount {
    return _service.bookList
        .where((b) => b.readingProgress.currentStatus == status.finished)
        .length;
  }

  List<Book> get _filteredBooks {
    return _service.bookList.where((Book book) {
      if (_favoritesOnly && !book.isFavorite) return false;
      if (_statusFilter != null &&
          book.readingProgress.currentStatus != _statusFilter) {
        return false;
      }
      return true;
    }).toList();
  }

  void _handleAddBook() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddBookScreen(
          onBookAdd: (Book added) {
            setState(() {
              _service.addBook(added);
            });
          },
        ),
      ),
    );
  }

  Future<void> _handleOpenProgress(Book book) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReadingProgressScreen(
          book: book,
          progressService: _service,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _toggleFavorite(Book book) {
    setState(() {
      book.isFavorite = !book.isFavorite;
    });
  }

  void _showBookDetails(Book book) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ShowBookDetails(book: book);
      },
    );
  }

  Widget _buildHeroStreakCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ReadingStreak(service: _service, totalPagesRead: gettotalPagesRead()),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : AppColors.accent,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Book> books = _filteredBooks;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Colors.white,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Home',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.5,
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                '${_service.bookList.length} books · $_finishedCount finished',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _handleAddBook,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add Book'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(child: _buildHeroStreakCard()),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 14),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Books',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSubtle,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${books.length}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const Spacer(),
                            _buildFilterChip(
                              label: 'Favorites',
                              icon: _favoritesOnly
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              selected: _favoritesOnly,
                              onTap: () => setState(
                                () => _favoritesOnly = !_favoritesOnly,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip(
                                label: 'All',
                                selected: _statusFilter == null,
                                onTap: () =>
                                    setState(() => _statusFilter = null),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Reading',
                                selected: _statusFilter == status.reading,
                                onTap: () => setState(
                                  () => _statusFilter = status.reading,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Finished',
                                selected: _statusFilter == status.finished,
                                onTap: () => setState(
                                  () => _statusFilter = status.finished,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Unread',
                                selected: _statusFilter == status.unread,
                                onTap: () => setState(
                                  () => _statusFilter = status.unread,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (books.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                    sliver: SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 42,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.menu_book_outlined,
                                size: 30,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Books Found',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _favoritesOnly || _statusFilter != null
                                  ? 'Try clearing your active filters to see your full library.'
                                  : 'Add your first book to start tracking your reading streak.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (_favoritesOnly || _statusFilter != null)
                              OutlinedButton(
                                onPressed: () => setState(() {
                                  _favoritesOnly = false;
                                  _statusFilter = null;
                                }),
                                child: const Text('Show All Books'),
                              )
                            else
                              ElevatedButton.icon(
                                onPressed: _handleAddBook,
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Add Book'),
                              ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
                    sliver: SliverList.builder(
                      itemCount: books.length,
                      itemBuilder: (context, index) {
                        final Book book = books[index];
                        return BookTile(
                          b: book,
                          onProgressPressed: () => _handleOpenProgress(book),
                          onFavoriteToggle: () => _toggleFavorite(book),
                          onDetailsPressed: () => _showBookDetails(book),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
