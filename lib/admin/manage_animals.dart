import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../globals.dart';

class ManageAnimalsPage extends StatefulWidget {
  const ManageAnimalsPage({super.key});

  @override
  State<ManageAnimalsPage> createState() => _ManageAnimalsPageState();
}

class _ManageAnimalsPageState extends State<ManageAnimalsPage> {
  List animals = [];
  List filteredAnimals = [];
  final TextEditingController searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAnimals();
  }

  Future<void> fetchAnimals() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final response = await http.get(Uri.parse("${baseUrl}get_animals.php"));

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);

        setState(() {
          animals = data;
          filteredAnimals = data;
        });
      }
    } catch (e) {
      print("Erreur : $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Erreur de chargement des animaux"),
          backgroundColor: Colors.red[400],
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void filterSearch(String query) {
    final results = animals.where((animal) {
      final name = animal['name'].toString().toLowerCase();
      final species = animal['species'].toString().toLowerCase();
      final breed = animal['breed']?.toString().toLowerCase() ?? '';
      
      return name.contains(query.toLowerCase()) ||
          species.contains(query.toLowerCase()) ||
          breed.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredAnimals = results;
    });
  }

  Future<void> deleteAnimal(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _buildDeleteDialog(name),
    );

    if (confirmed == true) {
      try {
        final response = await http.post(
          Uri.parse("${baseUrl}delete_animal.php"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"id": id}),
        );

        final data = jsonDecode(response.body);

        if (data["success"]) {
          fetchAnimals();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("$name a été supprimé !"),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
        }
      } catch (e) {
        print("Erreur delete : $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Erreur lors de la suppression"),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    }
  }

  Widget _buildDeleteDialog(String name) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.orange),
          SizedBox(width: 12),
          Text("Confirmer la suppression"),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Voulez-vous vraiment supprimer $name ?",
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            "Cette action est irréversible.",
            style: TextStyle(color: Colors.red, fontSize: 14),
          ),
        ],
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text("Annuler"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text("Supprimer"),
        ),
      ],
    );
  }

  Color _getSpeciesColor(String species) {
    switch (species.toLowerCase()) {
      case 'chien':
        return const Color(0xFF3B82F6);
      case 'chat':
        return const Color(0xFF8B5CF6);
      case 'rongeur':
        return const Color(0xFFF59E0B);
      case 'oiseau':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Widget _buildAnimalCard(Map<String, dynamic> animal, int index) {
    final speciesColor = _getSpeciesColor(animal['species'] ?? '');
    
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          // TODO: Naviguer vers les détails de l'animal
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Image de l'animal
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[200],
                ),
                child: animal['image'] != null && animal['image'] != ""
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          "$baseUrl${animal['image']}",
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildPlaceholderIcon(animal['species'] ?? '');
                          },
                        ),
                      )
                    : _buildPlaceholderIcon(animal['species'] ?? ''),
              ),
              
              const SizedBox(width: 16),
              
              // Informations de l'animal
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: speciesColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: speciesColor.withOpacity(0.3)),
                          ),
                          child: Text(
                            animal['species']?.toString().toUpperCase() ?? 'INCONNU',
                            style: TextStyle(
                              color: speciesColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          "${animal['age']} ans",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      animal["name"] ?? 'Sans nom',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    if (animal['breed'] != null && animal['breed'] != "")
                      Text(
                        animal['breed'],
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    
                    const SizedBox(height: 8),
                    
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          animal['location'] ?? 'Localisation inconnue',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Menu d'actions
              PopupMenuButton(
                icon: Icon(Icons.more_vert, color: Colors.grey[600]),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: "edit",
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: Colors.blue[600], size: 20),
                        const SizedBox(width: 8),
                        const Text("Modifier"),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: "delete",
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red[600], size: 20),
                        const SizedBox(width: 8),
                        const Text("Supprimer"),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == "delete") {
                    deleteAnimal(animal['id'].toString(), animal['name'] ?? '');
                  } else if (value == "edit") {
                    Navigator.pushNamed(
                      context,
                      '/admin/edit',
                      arguments: animal,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon(String species) {
    IconData icon;
    Color color;
    
    switch (species.toLowerCase()) {
      case 'chien':
        icon = Icons.pets;
        color = const Color(0xFF3B82F6);
        break;
      case 'chat':
        icon = Icons.catching_pokemon;
        color = const Color(0xFF8B5CF6);
        break;
      case 'rongeur':
        icon = Icons.auto_awesome;
        color = const Color(0xFFF59E0B);
        break;
      case 'oiseau':
        icon = Icons.flight;
        color = const Color(0xFF10B981);
        break;
      default:
        icon = Icons.pets;
        color = const Color(0xFF6B7280);
    }
    
    return Center(
      child: Icon(icon, size: 40, color: color.withOpacity(0.5)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Gestion des Animaux",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF0F4C81),
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchAnimals,
            tooltip: "Actualiser",
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/admin/add'),
        backgroundColor: const Color(0xFF10B981),
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  hintText: "Rechercher un animal...",
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            searchController.clear();
                            filterSearch('');
                          },
                        )
                      : null,
                ),
                onChanged: filterSearch,
              ),
            ),
          ),

          // En-tête des résultats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  "${filteredAnimals.length} animal${filteredAnimals.length > 1 ? 's' : ''} trouvé${filteredAnimals.length > 1 ? 's' : ''}",
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (searchController.text.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      searchController.clear();
                      filterSearch('');
                    },
                    child: const Text("Effacer la recherche"),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Liste des animaux
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0F4C81)),
                    ),
                  )
                : filteredAnimals.isEmpty
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.pets_outlined,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            searchController.text.isEmpty
                                ? "Aucun animal trouvé"
                                : "Aucun animal ne correspond à votre recherche",
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            searchController.text.isEmpty
                                ? "Ajoutez votre premier animal !"
                                : "Essayez avec d'autres termes",
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      )
                    : RefreshIndicator(
                        onRefresh: fetchAnimals,
                        color: const Color(0xFF0F4C81),
                        child: ListView.builder(
                          itemCount: filteredAnimals.length,
                          itemBuilder: (context, index) {
                            return _buildAnimalCard(filteredAnimals[index], index);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}