import 'package:material_ui/material_ui.dart';
import '../service/book_service.dart';
import '../ui/book_tile.dart';
import '../ui/add_book_screen.dart';
import '../model/book.dart';

class HomeScreen extends StatefulWidget {
const HomeScreen({super.key});

@override
    State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  BookService b = BookService();

  void handleAddBook() {
    Navigator.push(context, MaterialPageRoute(builder: ((context) => AddBookScreen(onBookAdd: (p) {
      setState(() {
        b.bookList.add(p);
      });
    },))));
  }
@override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text("Home"),
          // The actions code lead to AddBookScreen
          actions: [
              TextButton.icon(onPressed: handleAddBook, icon: Icon(Icons.add), label: Text('Add Book'))
          ],
        ), body: Column(spacing: 10, children: [
          // This leads to ReadingStreakScreen
          Container(width: double.infinity, margin: EdgeInsets.all(10),
          decoration: BoxDecoration(border: Border.all(width: 1.5, color: Colors.black), borderRadius: BorderRadius.circular(25)),
          child: Container(margin: EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 25 ,children: [
            Text('Current Streak: ', style: TextStyle(fontSize: 20),), // Add functions
            Text('Highest Streak: ', style: TextStyle(fontSize: 20),) // Add functions
          ],),),)
          // This is the books section and the favorite section
        , Container(margin: EdgeInsets.fromLTRB(15, 0, 0, 0),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Books', style: TextStyle(fontSize: 20),),
            TextButton.icon(onPressed: () {}, icon: Icon(Icons.favorite_border_rounded), label: Text('Favorites'))
          // This is where books are stored  
        ],))
        , (b.bookList.isNotEmpty) ? SingleChildScrollView(child: Column(children: [for (Book b in b.bookList) BookTile(b: b)],),) : Text('No Books')
    ],),
    );
  }
}