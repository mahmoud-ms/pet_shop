import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../globals.dart';

class AdoptionRequestsPage extends StatefulWidget {
  const AdoptionRequestsPage({super.key});

  @override
  State<AdoptionRequestsPage> createState() => _AdoptionRequestsPageState();
}

class _AdoptionRequestsPageState extends State<AdoptionRequestsPage> {
  List requests = [];

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    try {
      final response = await http.get(Uri.parse("${baseUrl}get_requests.php"));
      if (response.statusCode == 200) {
        setState(() {
          requests = jsonDecode(response.body);
        });
      }
    } catch (e) {
      print("Erreur : $e");
    }
  }

  Future<void> updateStatus(int id, String status) async {
    try {
      final response = await http.post(
        Uri.parse("${baseUrl}update_request.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id, "status": status}),
      );

      final data = jsonDecode(response.body);
      if (data["success"]) {
        fetchRequests();
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteRequest(int id) async {
    try {
      final response = await http.post(
        Uri.parse("${baseUrl}delete_request.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id": id}),
      );

      final data = jsonDecode(response.body);
      if (data["success"]) {
        fetchRequests();
      }
    } catch (e) {
      print(e);
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Demandes d'adoption"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      body: RefreshIndicator(
        onRefresh: fetchRequests,
        child: ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final req = requests[index];

          return Card(
            margin: const EdgeInsets.all(12),
            child: ListTile(
              title: Text(
                "${req['client_name']} → ${req['animal_name']}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Email: ${req['user_email']}"),
                  Text("Phone: ${req['phone']}"),
                  Text("Message: ${req['message']}"),
                  const SizedBox(height: 5),
                  Chip(
                    label: Text(req['status']),
                    backgroundColor: getStatusColor(req['status']).withOpacity(0.2),
                    labelStyle: TextStyle(color: getStatusColor(req['status'])),
                  ),
                ],
              ),

              trailing: PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(value: "approve", child: Text("Accepter")),
                  const PopupMenuItem(value: "reject", child: Text("Refuser")),
                  const PopupMenuItem(value: "delete", child: Text("Supprimer")),
                ],
                onSelected: (value) {
                  if (value == "approve") {
                    updateStatus(req["id"], "approved");
                  } else if (value == "reject") {
                    updateStatus(req["id"], "rejected");
                  } else if (value == "delete") {
                    deleteRequest(req["id"]);
                  }
                },
              ),
            ),
          );
        },
      ),
      )
    );
  }
}
