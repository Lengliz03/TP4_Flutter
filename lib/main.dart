import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

// Importez vos fichiers selon votre structure
// import 'pizza.dart';
// import 'screens/book_list_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter TP4 Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: HomePage(),
    );
  }
}

// Page d'accueil avec navigation vers les différentes sections
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('TP4 - Menu Principal'),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _buildMenuCard(
            context,
            'Section 1: JSON Demo',
            'Conversion de modèles Dart en JSON',
            Icons.code,
            Colors.blue,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => JsonDemoPage()),
            ),
          ),
          SizedBox(height: 16),
          _buildMenuCard(
            context,
            'Section 2: Path Provider',
            'Accès au système de fichiers',
            Icons.folder,
            Colors.green,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PathProviderPage()),
            ),
          ),
          SizedBox(height: 16),
          _buildMenuCard(
            context,
            'Section 3: Books App',
            'Application responsive avec API',
            Icons.book,
            Colors.orange,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => BooksAppPage()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}

// ============================================================================
// SECTION 1: JSON DEMO - Pizza List
// ============================================================================

class Pizza {
  int id = 0;
  String pizzaName = '';
  String description = '';
  double price = 0;
  String imageUrl = '';

  Pizza.fromJson(Map<String, dynamic> json) {
    this.id = json['id'];
    this.pizzaName = json['pizzaName'];
    this.description = json['description'];
    this.price = json['price'];
    this.imageUrl = json['imageUrl'];
  }
}

class JsonDemoPage extends StatefulWidget {
  @override
  _JsonDemoPageState createState() => _JsonDemoPageState();
}

class _JsonDemoPageState extends State<JsonDemoPage> {
  String pizzaString = '';

  @override
  void initState() {
    super.initState();
    readJsonFile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('JSON - Liste des Pizzas')),
      body: Container(
        child: FutureBuilder(
          future: readJsonFile(),
          builder: (BuildContext context, AsyncSnapshot<List<Pizza>> pizzas) {
            if (pizzas.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (pizzas.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, color: Colors.red, size: 60),
                    SizedBox(height: 16),
                    Text(
                      'Erreur: ${pizzas.error}',
                      style: TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }
            if (!pizzas.hasData || pizzas.data!.isEmpty) {
              return Center(child: Text('Aucune pizza trouvée'));
            }

            return ListView.builder(
              itemCount: pizzas.data!.length,
              itemBuilder: (BuildContext context, int position) {
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange,
                      child: Text(
                        pizzas.data![position].id.toString(),
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      pizzas.data![position].pizzaName,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      pizzas.data![position].description +
                          '\n€ ' +
                          pizzas.data![position].price.toStringAsFixed(2),
                    ),
                    isThreeLine: true,
                    trailing: Icon(Icons.local_pizza, color: Colors.orange),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<List<Pizza>> readJsonFile() async {
    try {
      // Lire le fichier JSON depuis les assets
      String myString = await DefaultAssetBundle.of(context)
          .loadString('assets/pizzalist.json');

      // Décoder le JSON en une liste de Map
      List myMap = jsonDecode(myString);

      // Convertir chaque Map en objet Pizza
      List<Pizza> myPizzas = [];
      myMap.forEach((dynamic pizza) {
        Pizza myPizza = Pizza.fromJson(pizza);
        myPizzas.add(myPizza);
      });

      return myPizzas;
    } catch (e) {
      print('Erreur lors de la lecture du fichier JSON: $e');
      throw e;
    }
  }
}

// ============================================================================
// SECTION 2: PATH PROVIDER - Filesystem Access
// ============================================================================

class PathProviderPage extends StatefulWidget {
  @override
  _PathProviderPageState createState() => _PathProviderPageState();
}

class _PathProviderPageState extends State<PathProviderPage> {
  String documentsPath = 'Chargement...';
  String tempPath = 'Chargement...';
  String databasePath = 'Chargement...';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getPaths();
  }

  Future<void> getPaths() async {
    try {
      // Obtenir le répertoire des documents
      final docDir = await getApplicationDocumentsDirectory();

      // Obtenir le répertoire temporaire
      final tempDir = await getTemporaryDirectory();

      // Obtenir le chemin de la base de données SQLite
      final dbPath = await getDatabasesPath();
      String fullDbPath = '$dbPath/scol.db';

      setState(() {
        documentsPath = docDir.path;
        tempPath = tempDir.path;
        databasePath = fullDbPath;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        documentsPath = 'Erreur: $e';
        tempPath = 'Erreur: $e';
        databasePath = 'Erreur: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Path Provider')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: getPaths,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPathCard(
                      'Documents Directory',
                      documentsPath,
                      Icons.folder,
                      Colors.blue,
                    ),
                    SizedBox(height: 16),
                    _buildPathCard(
                      'Temporary Directory',
                      tempPath,
                      Icons.folder_open,
                      Colors.orange,
                    ),
                    SizedBox(height: 16),
                    _buildPathCard(
                      'Database Path (scol.db)',
                      databasePath,
                      Icons.storage,
                      Colors.green,
                    ),
                    SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: getPaths,
                      icon: Icon(Icons.refresh),
                      label: Text('Rafraîchir les chemins'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.all(16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPathCard(
      String title, String path, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                path,
                style: TextStyle(
                  fontSize: 14.0,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// SECTION 3: BOOKS APP - Placeholder
// ============================================================================

class BooksAppPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Books App')),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.book, size: 100, color: Colors.blue),
              SizedBox(height: 24),
              Text(
                'Books App',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Pour utiliser cette section, importez les fichiers:\n'
                '- models/book.dart\n'
                '- data/http_helper.dart\n'
                '- screens/book_list_screen.dart',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 24),
              Text(
                'Et ajoutez http: ^0.13.4 dans pubspec.yaml',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
    );
  }
}