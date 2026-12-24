import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_development_project/model/book.dart';
import 'package:mobile_development_project/model/reading_activity.dart';
import 'package:mobile_development_project/model/reading_progress.dart';
import 'package:mobile_development_project/service/reading_progress_service.dart';
import 'package:mobile_development_project/ui/reading_progress_screen.dart';

void main() {
  test('ReadingProgressService updates page, delta activity, status, and streak', () {
    final service = ReadingProgressService();
    final book = Book(title: 'Dune', author: 'Frank Herbert', totalPages: 420);
    service.addBook(book);

    service.updateCurrentPage(book.id, 100);
    expect(book.readingProgress.currentpage, 100);
    expect(book.readingProgress.currentStatus, status.reading);
    expect(book.readingActivity.length, 1);
    expect(book.readingActivity.first.pagesRead, 100);
    expect(service.getCurrentStreak(), 1);
    expect(service.getLongestStreak(), 1);

    service.updateCurrentPage(book.id, 180);
    expect(book.readingProgress.currentpage, 180);
    expect(book.readingActivity.length, 2);
    expect(book.readingActivity.last.pagesRead, 80);

    service.updateCurrentPage(book.id, 420);
    expect(book.readingProgress.currentStatus, status.finished);
    expect(book.readingProgress.percentage, 100);

    expect(() => service.updateCurrentPage(book.id, 421), throwsException);
    expect(() => service.updateCurrentPage(book.id, 100), throwsException);
  });

  testWidgets('ReadingProgressScreen displays history, calculates progress, validates, and saves', (tester) async {
    final service = ReadingProgressService();
    final book = Book(title: 'Test Book', author: 'Author', totalPages: 420);
    book.readingProgress.currentpage = 189;
    book.readingProgress.percentage = (189 / 420) * 100;
    book.readingProgress.currentStatus = status.reading;
    book.readingActivity.addAll([
      ReadingActivity(
        id: '1',
        bookId: book.id,
        activityDate: DateTime(2026, 12, 11),
        pagesRead: 9,
      ),
      ReadingActivity(
        id: '2',
        bookId: book.id,
        activityDate: DateTime(2026, 12, 12),
        pagesRead: 180,
      ),
    ]);
    service.addBook(book);

    await tester.pumpWidget(
      MaterialApp(
        home: ReadingProgressScreen(book: book, progressService: service),
      ),
    );

    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Reading History'), findsOneWidget);
    expect(find.text('Current Page: 189/420'), findsOneWidget);
    expect(find.text('(45%)'), findsOneWidget);
    expect(find.text('- 11/12/2026 (Fri)'), findsOneWidget);
    expect(find.text('Read 9 pages (+2%)'), findsOneWidget);
    expect(find.text('- 12/12/2026 (Sat)'), findsOneWidget);
    expect(find.text('Read 180 pages (+43%)'), findsOneWidget);
    expect(find.text('Update Progress'), findsOneWidget);
    expect(find.text('Calculated Progress: --%'), findsOneWidget);
    expect(find.text('Error: Invalid Page Entry'), findsNothing);

    // Invalid entry (<= current page)
    await tester.enterText(find.byType(TextField), '100');
    await tester.pump();
    expect(find.text('Error: Invalid Page Entry'), findsOneWidget);
    expect(find.text('Calculated Progress: --%'), findsOneWidget);

    // Invalid entry (> total pages)
    await tester.enterText(find.byType(TextField), '500');
    await tester.pump();
    expect(find.text('Error: Invalid Page Entry'), findsOneWidget);

    // Valid entry
    await tester.enterText(find.byType(TextField), '210');
    await tester.pump();
    expect(find.text('Error: Invalid Page Entry'), findsNothing);
    expect(find.text('Calculated Progress: 50%'), findsOneWidget);

    // Save Progress
    await tester.ensureVisible(find.text('Save Progress'));
    await tester.tap(find.text('Save Progress'));
    await tester.pump();
    expect(book.readingProgress.currentpage, 210);
    expect(find.text('Current Page: 210/420'), findsOneWidget);
    expect(find.text('(50%)'), findsOneWidget);
    expect(find.text('Read 21 pages (+5%)'), findsOneWidget);
  });
}
