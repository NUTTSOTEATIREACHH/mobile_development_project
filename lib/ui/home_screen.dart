import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
const HomeScreen({super.key});

@override
    State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
@override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text("Home"),
          // The actions code lead to AddBookScreen
          actions: [
              TextButton.icon(onPressed: () {}, icon: Icon(Icons.add), label: Text('Add Book'))
          ],
        ), body: Row(spacing: 50, children: [Expanded(
          // This leads to ReadingStreakScreen
          child: Container(height: 125, margin: EdgeInsets.all(10),
          decoration: BoxDecoration(border: Border.all(width: 1.5, color: Colors.black), borderRadius: BorderRadius.circular(25)),
          child: Container(margin: EdgeInsets.all(10), child:Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 25 ,children: [
            Text('Current Streak: ', style: TextStyle(fontSize: 20),),
            Text('Highest Streak: ', style: TextStyle(fontSize: 20),)
          ],),),))
        ],),
    );
  }
}