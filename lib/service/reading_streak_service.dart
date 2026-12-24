import '../model/book.dart';
import '../model/reading_activity.dart';
import 'book_service.dart';

class ReadingStreakService extends BookService {
  int currentStreak = 0;
  int longestStreak = 0;
  List<DateTime> readingDays = [];

  void recordReadingActivity(Book book, DateTime date, int pagesRead) {
    book.readingActivity.add(
      ReadingActivity(
        id: (book.readingActivity.length + 1).toString(),
        bookId: book.id,
        activityDate: date,
        pagesRead: pagesRead,
      ),
    );

    // Convert DateTime to just only the DMY
    // Then add the dmy to reading days if it's not already there
    DateTime dmy = DateTime.utc(date.year, date.month, date.day);
    if (!readingDays.contains(dmy)) {
      readingDays.add(dmy);
      readingDays.sort();
    }

    recalculateStreaks();
  }

  int getCurrentStreak() {
    return currentStreak;
  }

  int getLongestStreak() {
    return longestStreak;
  }

  List<DateTime> getReadingDays(DateTime start, DateTime end) {
    DateTime startdmy = DateTime.utc(start.year, start.month, start.day - 1);
    DateTime enddmy = DateTime.utc(end.year, end.month, end.day + 1);

    List<DateTime> result = [];
    for (DateTime dt in readingDays) {
      if (dt.isAfter(startdmy) && dt.isBefore(enddmy)) {
        result.add(dt);
      }
    }

    return result;
  }

  void recalculateStreaks() {
    if (readingDays.isEmpty) {
      currentStreak = 0;
      longestStreak = 0;
      return;
    }

    readingDays.sort();

    int recordedStreak = 1;
    int maxStreak = 1;

    for (int i = 0; i < readingDays.length - 1; i++) {
      if (readingDays[i + 1].difference(readingDays[i]) ==
          const Duration(days: 1)) {
        recordedStreak++;
      } else {
        recordedStreak = 1;
      }

      if (recordedStreak > maxStreak) {
        maxStreak = recordedStreak;
      }
    }

    currentStreak = recordedStreak;

    if (maxStreak > longestStreak) {
      longestStreak = maxStreak;
    }
  }
}