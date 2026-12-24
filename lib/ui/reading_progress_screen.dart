import 'package:material_ui/material_ui.dart';
import '../main.dart';
import '../model/book.dart';
import '../model/reading_activity.dart';
import '../model/reading_progress.dart';
import '../service/reading_progress_service.dart';
import 'book_cover.dart';

class ReadingProgressScreen extends StatefulWidget {
  final Book book;
  final ReadingProgressService? progressService;

  const ReadingProgressScreen({
    super.key,
    required this.book,
    this.progressService,
  });

  @override
  State<ReadingProgressScreen> createState() => _ReadingProgressScreenState();
}

class _ReadingProgressScreenState extends State<ReadingProgressScreen> {
  final TextEditingController _pageController = TextEditingController();
  late final ReadingProgressService _service;

  double? _calculatedPercentage;
  int? _previewPage;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.progressService ?? ReadingProgressService();
    if (_service.getBookbyId(widget.book.id) == null) {
      _service.addBook(widget.book);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool _isValidPage(int? page) {
    if (page == null) return false;
    final int currentPage = widget.book.readingProgress.currentpage;
    return page > 0 && page > currentPage && page <= widget.book.totalPages;
  }

  void _onPageChanged(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _calculatedPercentage = null;
        _previewPage = null;
        _errorMessage = null;
      });
      return;
    }

    final int? parsed = int.tryParse(trimmed);
    setState(() {
      if (_isValidPage(parsed)) {
        _previewPage = parsed;
        _calculatedPercentage = (parsed! / widget.book.totalPages) * 100;
        _errorMessage = null;
      } else {
        _previewPage = null;
        _calculatedPercentage = null;
        _errorMessage = 'Error: Invalid Page Entry';
      }
    });
  }

  void _applyQuickAdd(int targetPage) {
    final int clamped = targetPage.clamp(
      widget.book.readingProgress.currentpage,
      widget.book.totalPages,
    );
    if (clamped <= widget.book.readingProgress.currentpage) return;
    final String text = clamped.toString();
    _pageController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _onPageChanged(text);
  }

  void _saveProgress() {
    final int? parsed = int.tryParse(_pageController.text.trim());
    if (!_isValidPage(parsed)) {
      setState(() {
        _errorMessage = 'Error: Invalid Page Entry';
      });
      return;
    }

    final int previousPage = widget.book.readingProgress.currentpage;
    try {
      _service.updateCurrentPage(widget.book.id, parsed!);
      final int delta = parsed - previousPage;
      setState(() {
        _pageController.clear();
        _previewPage = null;
        _calculatedPercentage = null;
        _errorMessage = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.book.readingProgress.currentStatus == status.finished
                ? 'Congratulations! Book finished!'
                : 'Saved +$delta ${delta == 1 ? 'page' : 'pages'} — now on page $parsed',
          ),
        ),
      );
    } catch (_) {
      setState(() {
        _errorMessage = 'Error: Invalid Page Entry';
      });
    }
  }

  String _formatActivityDate(DateTime date) {
    const List<String> weekdays = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String year = date.year.toString();
    final String weekday = weekdays[date.weekday - 1];
    return '$day/$month/$year ($weekday)';
  }

  int _activityPercentDelta(ReadingActivity activity) {
    return ((activity.pagesRead / widget.book.totalPages) * 100).round();
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        children: [
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 1.2),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 15,
                      color: AppColors.textPrimary,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Back',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Progress',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          const SizedBox(width: 82),
        ],
      ),
    );
  }

  Widget _buildHeroProgressCard() {
    final Book book = widget.book;
    final int currentPage = book.readingProgress.currentpage;
    final int currentPercent = book.readingProgress.percentage.round().clamp(
      0,
      100,
    );
    final double ratio =
        (book.totalPages > 0 ? currentPage / book.totalPages : 0.0).clamp(
          0.0,
          1.0,
        );
    final int pagesLeft = (book.totalPages - currentPage).clamp(
      0,
      book.totalPages,
    );
    final bool isFinished =
        book.readingProgress.currentStatus == status.finished;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1B1E).withValues(alpha: 0.045),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              BookCover(book: book, width: 66, height: 96, borderRadius: 10),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isFinished
                            ? AppColors.goldSoft
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isFinished
                                ? Icons.workspace_premium_rounded
                                : Icons.schedule_rounded,
                            size: 14,
                            color: isFinished
                                ? AppColors.gold
                                : AppColors.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isFinished
                                ? 'Completed!'
                                : '$pagesLeft ${pagesLeft == 1 ? 'page' : 'pages'} left',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isFinished
                                  ? AppColors.gold
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 78,
                height: 78,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: ratio),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: value,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: AppColors.surfaceSubtle,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isFinished ? AppColors.gold : AppColors.primary,
                          ),
                        ),
                        Center(
                          child: Text(
                            '($currentPercent%)',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_stories_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Text(
                  'Current Page: $currentPage/${book.totalPages}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${book.readingActivity.length} '
                  '${book.readingActivity.length == 1 ? 'entry' : 'entries'}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateProgressCard() {
    final Book book = widget.book;
    final int currentPage = book.readingProgress.currentpage;
    final bool isFinished = currentPage >= book.totalPages;
    final String calculatedText = _calculatedPercentage != null
        ? '${_calculatedPercentage!.round()}%'
        : '--%';
    final double currentRatio =
        (book.totalPages > 0 ? currentPage / book.totalPages : 0.0).clamp(
          0.0,
          1.0,
        );
    final double previewRatio = _calculatedPercentage != null
        ? (_calculatedPercentage! / 100).clamp(0.0, 1.0)
        : currentRatio;
    final int? sessionDelta =
        _previewPage != null ? _previewPage! - currentPage : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1B1E).withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Update Progress',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _pageController,
            keyboardType: TextInputType.number,
            enabled: !isFinished,
            onChanged: _onPageChanged,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: isFinished
                  ? 'You have finished this book'
                  : 'New current page',
              prefixIcon: const Icon(
                Icons.bookmark_add_outlined,
                color: AppColors.textMuted,
              ),
              suffixIcon: _pageController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _pageController.clear();
                        _onPageChanged('');
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                    )
                  : null,
            ),
          ),
          if (!isFinished) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickAddChip(
                  label: '+10',
                  onTap: () => _applyQuickAdd(currentPage + 10),
                ),
                _QuickAddChip(
                  label: '+25',
                  onTap: () => _applyQuickAdd(currentPage + 25),
                ),
                _QuickAddChip(
                  label: '+50',
                  onTap: () => _applyQuickAdd(currentPage + 50),
                ),
                _QuickAddChip(
                  label: 'Finish',
                  highlight: true,
                  onTap: () => _applyQuickAdd(book.totalPages),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Calculated Progress: $calculatedText',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    if (sessionDelta != null && sessionDelta > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '+$sessionDelta ${sessionDelta == 1 ? 'page' : 'pages'}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 8,
                    child: Stack(
                      children: [
                        Container(color: AppColors.border),
                        FractionallySizedBox(
                          widthFactor: previewRatio,
                          child: Container(color: const Color(0xFF81B29A)),
                        ),
                        FractionallySizedBox(
                          widthFactor: currentRatio,
                          child: Container(
                            color: isFinished
                                ? AppColors.gold
                                : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.errorSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.errorBorder),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: isFinished ? null : _saveProgress,
              icon: const Icon(Icons.check_rounded, size: 20),
              label: Text(isFinished ? 'Book Completed' : 'Save Progress'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingHistoryCard() {
    final List<ReadingActivity> history = widget.book.readingActivity;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1B1E).withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Reading History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (history.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 30,
                    color: AppColors.textMuted,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'No reading history yet.',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Log your first reading session above!',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                for (int i = 0; i < history.length; i++)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 24,
                          child: Column(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i == history.length - 1
                                      ? AppColors.accent
                                      : AppColors.primary,
                                  border: Border.all(
                                    color: i == history.length - 1
                                        ? AppColors.accentSoft
                                        : AppColors.primarySoft,
                                    width: 3,
                                  ),
                                ),
                              ),
                              if (i < history.length - 1)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    color: AppColors.border,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.only(
                              bottom: i < history.length - 1 ? 12 : 0,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '- ${_formatActivityDate(history[i].activityDate)}',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Read ${history[i].pagesRead} '
                                        '${history[i].pagesRead == 1 ? 'page' : 'pages'} '
                                        '(+${_activityPercentDelta(history[i])}%)',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.successSoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '+${_activityPercentDelta(history[i])}%',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroProgressCard(),
                        const SizedBox(height: 18),
                        _buildUpdateProgressCard(),
                        const SizedBox(height: 18),
                        _buildReadingHistoryCard(),
                      ],
                    ),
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

class _QuickAddChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool highlight;

  const _QuickAddChip({
    required this.label,
    required this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlight ? AppColors.primarySoft : AppColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
