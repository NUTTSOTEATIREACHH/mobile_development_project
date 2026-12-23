import 'dart:io';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../model/book.dart';
import 'package:image_picker/image_picker.dart';

class AddBookScreen extends StatefulWidget{
  final void Function(Book) onBookAdd;
  const AddBookScreen({super.key, required this.onBookAdd});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController authorController = TextEditingController();
  final TextEditingController totalPageController = TextEditingController();

  String? error;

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

  void handleCreate() {
    // Error Checking
    // Check if any of the fields are filled
    if (titleController.text.isNotEmpty && authorController.text.isNotEmpty && totalPageController.text.isNotEmpty) {
      // Check if the total pages isn't zero or below
      if (int.tryParse(totalPageController.text)! > 0) {
        // Create Book
        Book temp = Book(title: titleController.text, author: authorController.text, totalPages: int.tryParse(totalPageController.text)!, 
        coverImagePath: (imageFile != null) ? imageFile!.path : null);
        widget.onBookAdd(temp);
        Navigator.pop(context);
      } else {
        setState(() {
          error = "Error: Total pages must be more than zero";
        });
      }
    } else {
      setState(() {
        error = "Error: One or more fields are empty";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Book'),
      ),
      body: Container(margin: EdgeInsets.all(10), child: Column(children: [
        // Add Image Functionally
        GestureDetector(onTap: () => handleAddBook(), child: Container(height: 300, width: double.infinity, decoration: BoxDecoration(border: Border.all(width: 1.5, color: Colors.black), borderRadius: BorderRadius.circular(25)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
          Text('+ Add Image (Optional)'),
          Text((imageFile != null) ? 'Image has been selected' : 'No Selected Image')
        ],),)
      ), // Text Fields for adding books
        TextField(controller: titleController, decoration: InputDecoration(label: Text('Title (Required)')),)
      , TextField(controller: authorController, decoration: InputDecoration(label: Text('Author (Required)')))
      , TextField(inputFormatters: [FilteringTextInputFormatter.digitsOnly], 
        controller: totalPageController, decoration: InputDecoration(label: Text('Total Pages (Required)')))
      , Spacer()
      , if (error != null) Text(error!, style: TextStyle(color: Colors.red))
      , ElevatedButton(onPressed: handleCreate, child: SizedBox(height: 50, width: double.infinity, child: 
        Center(child: Text('Create',))),)],))
    );
  }
}