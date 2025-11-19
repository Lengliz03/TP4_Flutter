import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart';
import '../models/book.dart';

class HttpHelper {
  final String authority = 'www.googleapis.com';
  final String path = '/books/v1/volumes';

  // Méthode pour récupérer les livres depuis l'API Google Books
  Future<List<Book>> getBooks(String query) async {
    // Construire les paramètres de la requête
    Map<String, dynamic> params = {
      'q': query,
      'maxResults': '40',
    };

    // Créer l'URI
    Uri uri = Uri.https(authority, path, params);
    
    // Effectuer la requête HTTP GET
    Response result = await http.get(uri);
    
    // Vérifier si la requête a réussi
    if (result.statusCode == 200) {
      // Décoder la réponse JSON
      final jsonResponse = json.decode(result.body);
      final booksMap = jsonResponse['items'];
      
      // Convertir la liste de maps en liste de Books
      List<Book> books = booksMap.map<Book>((i) => Book.fromJson(i)).toList();
      return books;
    } else {
      // En cas d'erreur, retourner une liste vide
      return [];
    }
  }
}