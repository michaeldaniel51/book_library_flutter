import 'package:book_library/api_service.dart';
import 'package:book_library/auth_service.dart';
import 'package:book_library/login_screen.dart';
import 'package:book_library/token_test_screen.dart';
import 'package:book_library/user_list_screen.dart';
import 'package:book_library/user_model.dart';
import 'package:flutter/material.dart';
import 'book_model.dart';

void main() {
  runApp(const BookHome());
}

class BookHome extends StatelessWidget {
  const BookHome({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
    title: "Book Library",
    theme: ThemeData(
      primarySwatch: Colors.blue,
      useMaterial3: true
    ),
      home: AuthWrapper(),
      routes: {
      '/login' : (context)=> const LoginScreen(),
      '/books': (context)=> const BookListScreen()
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService=  AuthService();

    return FutureBuilder<bool>(
      future: authService.isLoggedIn(),
      builder: (context,snapshot){
        if (snapshot.connectionState == ConnectionState.waiting){
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snapshot.data == true){
          return BookListScreen();
        }else{
          return LoginScreen();
        }
      },
    );
  }
}


class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final ApiService _apiService = ApiService();
   List<Book> _books = [];
   bool _isLoading = false;

   @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async{
     setState(() => _isLoading = true);
     try{
       final books = await _apiService.getAllBooks();
       setState(() {
         _books = books;
         _isLoading = false;
       });
     }catch(e){
       setState(()=> _isLoading = false);
       _showErrorDialog('Failed to Load Books: $e');
     }
  }

    void _showErrorDialog(String message){
     showDialog(context: context,
         builder: (ctx) => AlertDialog(
           title: const Text('Error'),
           content: Text(message),
           actions: [
             TextButton(onPressed: ()=> Navigator.pop(ctx),
                 child: const Text('OK'))
           ],
         ),
     );
    }

  Future<void> _deleteBook (int id) async {
     try{
       await _apiService.deleteBook(id);
       _loadBooks();
       ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Book Deleted Successfully')));
     }catch(e){
      _showErrorDialog('Failed to delete book $e');
     }
  }


    void _showBookForm ({Book? book}) async{
     Navigator.push(context,
         MaterialPageRoute(
             builder: (context)=> BookFormScreen(
               book : book,
               onSave: ()=> _loadBooks(),
             )
         )
     );

    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  AppBar(
        title: Text('Book Library'),
        elevation: 2,
        actions: [
          IconButton(
              onPressed: (){
                Navigator.push(context,
                    MaterialPageRoute(builder: (context)=> const UsersListScreen()));
              },
              tooltip: 'Users',
              icon: Icon(Icons.people)),
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TokenTestScreen(),
                ),
              );
            },
            tooltip: 'Test Token',
          ),
          IconButton(
              onPressed: ()async{
                final authService = AuthService();
                await authService.logout();
                if(context.mounted){
                  Navigator.of(context).pushReplacementNamed('/login');
                }
              },
              tooltip: 'Logout',
              icon: Icon(Icons.logout))
        ],
      ),
      body: _isLoading ? Center(child: CircularProgressIndicator()) :
          _books.isEmpty  ? const Center(
            child: Text('No Books Yet. Add One!',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey
              ),
            ),
          )
              : RefreshIndicator(onRefresh: _loadBooks,
              child: ListView.builder(
                itemCount: _books.length,
                  itemBuilder: (context,index) {
                final book = _books[index];
                return Card(
                  margin: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8),
                child: ListTile(
                  title: Text(
                    book.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Text('by ${book.author}'),
                      SizedBox(height: 4),
                      Text('\$${book.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold
                        ),
                      )
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          onPressed: ()=> _showBookForm(book: book),
                          icon: Icon(Icons.edit,color: Colors.blue),
                      ),
                      IconButton(
                          onPressed: (){
                            showDialog(context: context,
                                builder: (ctx)=> AlertDialog(
                                  title: Text('Delete Book'),
                                  content: Text('Are you sure you want to delete book?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.of(ctx).pop(),
                                        child: Text('Cancel'),
                                    ),
                                    TextButton(onPressed: ()=> {
                                      Navigator.of(ctx).pop(),
                                      _deleteBook(book.id!)
                                    },
                                        child: Text('Delete'),
                                    ),
                                  ],
                                )
                            );
                          },
                          icon: Icon(Icons.delete,color: Colors.red),
                      ),
                    ],
                  ),
                ),
                );
              }
              ),
          ),
      floatingActionButton: FloatingActionButton(onPressed: ()=>
          _showBookForm(),
      child: Icon(Icons.add)),
    );
  }
}

class BookFormScreen extends StatefulWidget {

  final Book? book;
  final VoidCallback onSave;
  const BookFormScreen({super.key, this.book, required this.onSave});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();

}

class _BookFormScreenState extends State<BookFormScreen> {

  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _pagesController;
   bool _isLoading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _titleController = TextEditingController(text: widget.book?.title ?? '');
    _authorController = TextEditingController(text: widget.book?.author ?? '');
    _descriptionController = TextEditingController(text: widget.book?.description ?? '');
    _priceController = TextEditingController(text: widget.book?.price.toString() ?? '');
    _pagesController = TextEditingController(text: widget.book?.pages.toString() ?? '');
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _titleController.dispose();
    _authorController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _pagesController.dispose();
  }

  Future<void> _saveBook()async{
  if(!_formKey.currentState!.validate())return;
  setState(() => _isLoading = true);

  final Book book = Book(id: widget.book?.id,
      title: _titleController.text,
      author: _authorController.text,
      description: _descriptionController.text.isEmpty ? null
          : _descriptionController.text,
      price: double.parse(_priceController.text),
    pages: _pagesController.text.isEmpty ? null
        : int.parse(_pagesController.text)
  );

  try{
    if(widget.book == null){
      await _apiService.createBook(book);
    }else{
      await _apiService.updateBook(book, widget.book!.id!);
    }

    widget.onSave();
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text( widget.book == null ?
      'Book Created Successfully' : 'Book Updated Successfully')
      )
    );

  }catch(e){
    setState(() => _isLoading = false);
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Error'),
          content: Text('Failed To save book : $e'),
          actions: [
            TextButton(
                onPressed: ()=> Navigator.of(ctx).pop(),
                child: const Text('OK'),
            ),
          ],
        )
    );
  }

  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book==null ? 'Add Book':'Edit Book'),
      ),
      body: _isLoading ? const Center(
        child: CircularProgressIndicator()) :
      SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Title',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please Enter a Title';
              }
                return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _authorController,
            decoration: const InputDecoration(
              labelText: 'Author',
              border: OutlineInputBorder(),
            ),
            validator: (value){
              if (value == null || value.isEmpty){
                return 'Please enter Author';
              }
              return null;
            },
          ),
         const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description (Optional)',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _priceController,
            decoration: const InputDecoration(
              labelText: 'Price',
              border: OutlineInputBorder(),
              prefixText: '\$'
            ),
            keyboardType: TextInputType.number,
            validator: (value){
              if (value == null || value.isEmpty){
                return 'Please Enter a Price';
              }
              if(double.tryParse(value) == null){
                return 'Please Enter a valid Number';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _pagesController,
            decoration: const InputDecoration(
              labelText: 'Pages (Optional)',
              border: OutlineInputBorder()
            ),
            keyboardType: TextInputType.number,
          validator: (value){
              if (value != null &&
                  value.isNotEmpty &&
                    int.tryParse(value) == null){
                return 'Please Enter A Valid Number';
              }
              return null;
          },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
                onPressed: _saveBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white
                ),
                child: Text(
                    widget.book == null ? 'Create Book' : 'Update Book',
                style: const TextStyle(fontSize: 16)),
          ),
          ),
        ],
        ),
        ),
      ),
        );
  }
}
