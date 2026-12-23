import 'dart:io';

import 'package:material_ui/material_ui.dart';
import '../model/book.dart';
import '../model/reading_progress.dart';

class BookTile extends StatefulWidget {
  final Book b;
  const BookTile({super.key, required this.b});

  @override
  State<BookTile> createState() => _BookTileState();
}

class _BookTileState extends State<BookTile>{
  String handleCurrentStatus(status s) {
    switch (s) {
      case status.unread:
        return 'Unread';
      case status.reading:
        return 'Reading (${widget.b.readingProgress.percentage})'; 
      case status.finished:
        return 'Finished';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
    child: Row(children: [
      Column(children: [
        Row(children: [Image.asset((widget.b.coverImagePath != null) ? widget.b.coverImagePath! : 'lib/assets/placeholderImage.png', height: 200, width: 200, fit: BoxFit.cover),
        Column(children: [
          Text('${widget.b.title} - ${widget.b.author}'),
          Text(handleCurrentStatus(widget.b.readingProgress.currentStatus))
        ],)],)
        // Buttons
        , Row(children: [
          ElevatedButton(onPressed: () {}, child: Text('Details')), // Not in the scope
          ElevatedButton(onPressed: () {}, child: Text('Progress'))
        ],)
      ],)
    ],));
  }
}