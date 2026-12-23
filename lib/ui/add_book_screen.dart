import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../model/book.dart';
import '../model/reading_progress.dart';
import 'package:image_picker/image_picker.dart';

class AddBookScreen extends StatefulWidget{
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController authorController = TextEditingController();
  final TextEditingController totalPageController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  File? imageFile;

  // The thing that allows the user to get images
  void handleAddBook() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        imageFile = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Book'),
      ),
      body: Column(children: [
        GestureDetector(onTap: () => handleAddBook(), child: Container(height: 300, width: double.infinity, decoration: BoxDecoration(border: Border.all(width: 1.5, color: Colors.black), borderRadius: BorderRadius.circular(25)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
          Text('+ Add Image (Optional)'),
          Text((imageFile != null) ? 'Image has been selected' : 'No Selected Image')
        ],),)
      ), // 
        TextField(controller: titleController, )
      , TextField(controller: authorController, )
      , TextField(controller: totalPageController, )],)
    );
  }
}