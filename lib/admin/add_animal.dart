import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../globals.dart';
import 'package:file_picker/file_picker.dart';
class AddAnimalPage extends StatefulWidget {
  const AddAnimalPage({super.key});

  @override
  State<AddAnimalPage> createState() => _AddAnimalPageState();
}

class _AddAnimalPageState extends State<AddAnimalPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController speciesController = TextEditingController();
  final TextEditingController breedController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String status = "available";
  String selectedSpecies = "Chien";
  bool _isLoading = false;

  File? selectedImage;
  final ImagePicker picker = ImagePicker();

  // Liste des espèces disponibles
  final List<String> speciesList = [
    "Chien",
    "Chat",
    "Rongeur",
    "Oiseau",
    "Reptile",
    "Autre"
  ];

  // Liste des statuts
  final List<String> statusList = [
    "available",
    "reserved",
    "adopted"
  ];
  // Note: add this import at the top of the file:
  // 

    Future<void> _pickImage() async {
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          selectedImage = File(pickedFile.path);
        });
      }
    }

    Future<void> _takePhoto() async {
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          selectedImage = File(pickedFile.path);
        });
      }
    }

    Future<void> _pickFromFiles() async {
      try {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );

        if (result != null && result.files.isNotEmpty) {
          final path = result.files.single.path;
          if (path != null) {
            setState(() {
              selectedImage = File(path);
            });
          } else {
            // On some platforms (web) there may be no path; handle accordingly if needed.
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Impossible d'obtenir le chemin du fichier sélectionné"),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de la sélection du fichier : $e"),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    }

    Future<void> _addAnimal() async {
      if (!_formKey.currentState!.validate()) return;
      if (selectedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Veuillez sélectionner une image"),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

    try {
      var request = http.MultipartRequest(
        "POST", 
        Uri.parse("${baseUrl}add_animal.php")
      );

      // Ajouter les champs texte
      request.fields["name"] = nameController.text;
      request.fields["species"] = selectedSpecies;
      request.fields["breed"] = breedController.text;
      request.fields["age"] = ageController.text;
      request.fields["location"] = locationController.text;
      request.fields["description"] = descriptionController.text;
      request.fields["status"] = status;

      // Ajouter l'image
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        selectedImage!.path,
      ));

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();
      var data = jsonDecode(responseBody);

      if (data["success"]) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Animal ajouté avec succès !"),
            backgroundColor: Colors.green[400],
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Erreur inconnue"),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur : $e"),
          backgroundColor: Colors.red[400],
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Choisir une image"),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.blue),
                title: const Text("Galerie"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.green),
                title: const Text("Appareil photo"),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder, color: Colors.orange),
                title: const Text("Fichiers"),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromFiles();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Ajouter un Animal",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF0F4C81),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Section Image
            _buildImageSection(),
            const SizedBox(height: 24),

            // Informations de base
            _buildSectionTitle("Informations de base"),
            const SizedBox(height: 16),
            _buildNameField(),
            const SizedBox(height: 16),
            _buildSpeciesField(),
            const SizedBox(height: 16),
            _buildBreedField(),
            const SizedBox(height: 16),
            _buildAgeField(),

            // Localisation
            const SizedBox(height: 24),
            _buildSectionTitle("Localisation"),
            const SizedBox(height: 16),
            _buildLocationField(),

            // Description
            const SizedBox(height: 24),
            _buildSectionTitle("Description"),
            const SizedBox(height: 16),
            _buildDescriptionField(),

            // Statut
            const SizedBox(height: 24),
            _buildSectionTitle("Statut"),
            const SizedBox(height: 16),
            _buildStatusField(),

            // Bouton d'ajout
            const SizedBox(height: 32),
            _buildSubmitButton(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1F2937),
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Photo de l'animal",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _showImageSourceDialog,
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selectedImage == null ? Colors.grey[300]! : Colors.green,
                width: selectedImage == null ? 1 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: selectedImage == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 50,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Ajouter une photo",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Cliquez pour choisir",
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.file(
                      selectedImage!,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
        ),
        if (selectedImage != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _showImageSourceDialog,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text("Changer la photo"),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF0F4C81),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: nameController,
      decoration: InputDecoration(
        labelText: "Nom de l'animal *",
        prefixIcon: const Icon(Icons.pets, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) => value!.isEmpty ? "Veuillez entrer un nom" : null,
    );
  }

  Widget _buildSpeciesField() {
    return DropdownButtonFormField<String>(
      initialValue: selectedSpecies,
      decoration: InputDecoration(
        labelText: "Espèce *",
        prefixIcon: const Icon(Icons.category, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      items: speciesList.map((String species) {
        return DropdownMenuItem<String>(
          value: species,
          child: Text(species),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          selectedSpecies = newValue!;
        });
      },
      validator: (value) => value == null ? "Veuillez sélectionner une espèce" : null,
    );
  }

  Widget _buildBreedField() {
    return TextFormField(
      controller: breedController,
      decoration: InputDecoration(
        labelText: "Race",
        prefixIcon: const Icon(Icons.emoji_nature, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildAgeField() {
    return TextFormField(
      controller: ageController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: "Âge (années) *",
        prefixIcon: const Icon(Icons.cake, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) {
        if (value!.isEmpty) return "Veuillez entrer l'âge";
        if (double.tryParse(value) == null) return "Âge invalide";
        return null;
      },
    );
  }

  Widget _buildLocationField() {
    return TextFormField(
      controller: locationController,
      decoration: InputDecoration(
        labelText: "Lieu de refuge",
        prefixIcon: const Icon(Icons.location_on, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: descriptionController,
      maxLines: 4,
      decoration: InputDecoration(
        labelText: "Description et caractère",
        alignLabelWithHint: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildStatusField() {
    return DropdownButtonFormField<String>(
      initialValue: status,
      decoration: InputDecoration(
        labelText: "Statut d'adoption *",
        prefixIcon: const Icon(Icons.info, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      items: [
        DropdownMenuItem(
          value: "available",
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              const Text("Disponible"),
            ],
          ),
        ),
        DropdownMenuItem(
          value: "reserved",
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              const Text("Réservé"),
            ],
          ),
        ),
        DropdownMenuItem(
          value: "adopted",
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              const Text("Adopté"),
            ],
          ),
        ),
      ],
      onChanged: (String? newValue) {
        setState(() {
          status = newValue!;
        });
      },
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _addAnimal,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF10B981),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                "Ajouter l'animal",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}