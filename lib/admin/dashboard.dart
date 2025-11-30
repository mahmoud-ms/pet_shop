import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../globals.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int totalAnimals = 0;
  int available = 0;
  int adopted = 0;
  int requests = 0;

  @override
  void initState() {
    super.initState();
    fetchDashboardStats();
  }

  Future<void> fetchDashboardStats() async {
    try {
      final response = await http.get(Uri.parse("${baseUrl}get_dashboard_stats.php"));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          totalAnimals = data["animals_total"];
          available = data["animals_available"];
          adopted = data["animals_adopted"];
          requests = data["requests_total"];
        });
      }
    } catch (e) {
      print("Erreur Dashboard: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F4C81),
        elevation: 2,
        foregroundColor: Colors.white,
        title: const Text(
          "Dashboard Admin",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            const Text(
              "Aperçu général",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),

            const SizedBox(height: 16),

            // 🔥 Statistiques
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    color: const Color(0xFF10B981),
                    icon: Icons.pets,
                    label: "Total Animaux",
                    value: "$totalAnimals",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    color: const Color(0xFFF59E0B),
                    icon: Icons.hourglass_bottom,
                    label: "Disponibles",
                    value: "$available",
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _statCard(
                    color: const Color(0xFF3B82F6),
                    icon: Icons.check_circle,
                    label: "Adoptés",
                    value: "$adopted",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    color: const Color(0xFF8B5CF6),
                    icon: Icons.assignment,
                    label: "Demandes",
                    value: "$requests",
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------
  // 🔷 TEMPLATE DE CARTE STATISTIQUE
  // ---------------------------------------
  Widget _statCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            blurRadius: 5,
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          )
        ],
      ),
    );
  }
}
