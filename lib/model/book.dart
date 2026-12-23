import './reading_progress.dart';
import './reading_activity.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Book {

    final String id = uuid.v4();
    late String title;
    String author;
    late int totalPages;
    List<ReadingActivity> readingActivity = [];
    late ReadingProgress readingProgress = ReadingProgress(bookId: id);
    String? coverImagePath;
    bool isFavorite = false;

    Book({required String title, required this.author, required int totalPages, this.coverImagePath}) {
      if (title.isEmpty) {
        throw Exception('Title must not be empty.');
      }
      this.title = title;

      if (totalPages <= 0) {
        throw Exception('Total Pages must be greater than zero.');
      }
      this.totalPages = totalPages;
    }

}