import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../globals.dart';

class EditAnimalPage extends StatefulWidget {
  const EditAnimalPage({super.key});

  @override
  State<EditAnimalPage> createState() => _EditAnimalPageState();
}

class _EditAnimalPageState extends State<EditAnimalPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController speciesController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String status = "available";
  File? newImage;
  final ImagePicker picker = ImagePicker();
  String oldImage = "";
  String id = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animal = ModalRoute.of(context)!.settings.arguments as Map;

    id = animal["id"].toString();
    nameController.text = animal["name"];
    speciesController.text = animal["species"];
    ageController.text = animal["age"].toString();
    descriptionController.text = animal["description"] ?? "";
    status = animal["status"] ?? "available";
    oldImage = animal["image"] ?? "";
  }

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        newImage = File(picked.path);
      });
    }
  }

  Future<void> updateAnimal() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      var url = Uri.parse("${baseUrl}update_animal.php");
      var request = http.MultipartRequest("POST", url);

      request.fields["id"] = id;
      request.fields["name"] = nameController.text;
      request.fields["species"] = speciesController.text;
      request.fields["age"] = ageController.text;
      request.fields["description"] = descriptionController.text;
      request.fields["status"] = status;
      request.fields["old_image"] = oldImage;

      if (newImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          newImage!.path,
        ));
      }

      var response = await request.send();
      var body = await response.stream.bytesToString();
      var data = jsonDecode(body);

      if (data["success"]) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Animal mis à jour avec succès !")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"])),
        );
      }
    } catch (e) {
      print("Erreur : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier l’animal"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [

              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[200],
                    border: Border.all(color: Colors.grey),
                  ),
                  child: newImage != null
                      ? Image.file(newImage!, fit: BoxFit.cover)
                      : oldImage.isNotEmpty
                          ? Image.network("$baseUrl$oldImage",
                              fit: BoxFit.cover)
                          : const Center(child: Text("Choisir une image")),
                ),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Nom",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Veuillez entrer un nom" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: speciesController,
                decoration: const InputDecoration(
                  labelText: "Espèce",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Veuillez entrer une espèce" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Âge",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Veuillez entrer l’âge" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(
                  labelText: "Statut",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: "available", child: Text("Disponible")),
                  DropdownMenuItem(value: "reserved", child: Text("Réservé")),
                  DropdownMenuItem(value: "adopted", child: Text("Adopté")),
                ],
                onChanged: (v) {
                  status = v!;
                },
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: updateAnimal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Enregistrer les modifications"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
