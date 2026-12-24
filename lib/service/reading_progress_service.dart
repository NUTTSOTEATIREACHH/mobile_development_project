import '../model/book.dart';
import '../model/reading_progress.dart';
import 'reading_streak_service.dart';

class ReadingProgressService extends ReadingStreakService {
  void updateCurrentPage(String bookId, int page) {
    Book? found = getBookbyId(bookId);
    if (found == null) {
      throw Exception('Book cannot be found.');
    }

    final int previousPage = found.readingProgress.currentpage;
    if (page > 0 && page > previousPage && page <= found.totalPages) {
      final int pagesRead = page - previousPage;
      found.readingProgress.currentpage = page;
      calculateProgress(found);
      recordReadingActivity(found, DateTime.now(), pagesRead);
    } else {
      throw Exception('Invalid Page Entry');
    }

    bookList[bookList.indexWhere((p) => p.id == found.id)] = found;
  }

  void calculateProgress(Book book) {
    book.readingProgress.percentage =
        (book.readingProgress.currentpage / book.totalPages) * 100;
    if (book.readingProgress.percentage == 100) {
      _setReadingStatus(book, status.finished);
    } else if (book.readingProgress.percentage > 0) {
      _setReadingStatus(book, status.reading);
    } else {
      _setReadingStatus(book, status.unread);
    }
  }

  void _setReadingStatus(Book book, status newStatus) {
    book.readingProgress.currentStatus = newStatus;
  }

  String getProgressText(String bookId) {
    for (Book b in bookList) {
      if (b.id == bookId) {
        return 'Reading Percentage: ${b.readingProgress.percentage.round()}%';
      }
    }

    throw Exception('Book cannot be found');
  }
}