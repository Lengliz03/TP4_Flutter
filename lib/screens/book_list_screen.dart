import 'package:flutter/material.dart';
import '../data/http_helper.dart';
import '../models/book.dart';

class BookListScreen extends StatefulWidget {
  @override
  _BookListScreenState createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  List<Book> books = [];
  late bool isLargeScreen;
  late HttpHelper helper;
  List<Color> bgColors = [];

  @override
  void initState() {
    super.initState();
    helper = HttpHelper();
    
    // Récupérer les livres sur Flutter
    helper.getBooks('flutter').then((List<Book> value) {
      // Initialiser les couleurs de fond pour chaque livre
      for (int i = 0; i < value.length; i++) {
        bgColors.add(Colors.white);
      }
      setState(() {
        books = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Déterminer si l'écran est large (responsive design)
    if (MediaQuery.of(context).size.width > 600) {
      isLargeScreen = true;
    } else {
      isLargeScreen = false;
    }

    return Scaffold(
      appBar: AppBar(title: Text('Flutter Books')),
      body: books.isEmpty
          ? Center(child: CircularProgressIndicator())
          : GridView.count(
              // Adapter l'aspect ratio selon la taille de l'écran
              childAspectRatio: isLargeScreen ? 8 : 5,
              // 2 colonnes pour grand écran, 1 pour petit écran
              crossAxisCount: isLargeScreen ? 2 : 1,
              children: List.generate(books.length, (index) {
                return Card(
                  margin: EdgeInsets.all(8),
                  elevation: 2,
                  child: ListTile(
                    title: Text(
                      books[index].title,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      books[index].authors,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    leading: CircleAvatar(
                      backgroundImage: books[index].thumbnail == ''
                          ? null
                          : NetworkImage(books[index].thumbnail),
                      child: books[index].thumbnail == ''
                          ? Icon(Icons.book)
                          : null,
                    ),
                    onTap: () {
                      // Action au clic (optionnel)
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(books[index].title),
                          content: SingleChildScrollView(
                            child: Text(books[index].description),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('Fermer'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
    );
  }
}