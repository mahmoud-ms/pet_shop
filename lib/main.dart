import 'package:flutter/material.dart';
import 'auth/login_page.dart';
import 'auth/register_page.dart';
import 'admin/admin_home.dart';
import 'admin/manage_animals.dart';
import 'admin/add_animal.dart';
import 'admin/adoption_requests.dart';
import 'admin/settings_page.dart';
import 'admin/edit_animal.dart';

import 'client/client_home.dart';
import 'client/animal_details.dart';
import 'client/adoption_form.dart';
import 'client/client_requests.dart';
void main() {
  runApp(const PetAdoptionApp());
}

class PetAdoptionApp extends StatelessWidget {
  const PetAdoptionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Pet Adoption",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/admin/home': (context) => const AdminHomePage(),
        '/admin/animals': (context) => const ManageAnimalsPage(),
        '/admin/add': (context) => const AddAnimalPage(),
        '/admin/requests': (context) => const AdoptionRequestsPage(),
        '/admin/settings': (context) => const AdminSettingsPage(),
        '/admin/edit': (context) => const EditAnimalPage(),

        '/client/home': (context) => const ClientHomePage(),
        '/client/animal_details': (context) => const AnimalDetailsPage(),
        '/client/adopt': (context) => const AdoptionFormPage(),
        '/client/requests': (context) => const ClientRequestsPage(),
      },
    );
  }
}
