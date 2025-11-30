import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../globals.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ClientRequestsPage extends StatefulWidget {
  const ClientRequestsPage({super.key});

  @override
  State<ClientRequestsPage> createState() => _ClientRequestsPageState();
}

class _ClientRequestsPageState extends State<ClientRequestsPage> {
  List requests = [];
  bool loading = true;
  String? errorMessage;
  String? clientEmail;

  @override
  void initState() {
    super.initState();
    _loadUserEmailAndRequests();
  }

  Future<void> _loadUserEmailAndRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    
    if (email == null) {
      setState(() {
        errorMessage = "No user email found. Please login again.";
        loading = false;
      });
      return;
    }
    
    setState(() {
      clientEmail = email;
    });
    
    await fetchMyRequests();
  }

  Future<void> fetchMyRequests() async {
    if (clientEmail == null) return;
    
    setState(() {
      loading = true;
      errorMessage = null;
    });
    
    try {
      print("Fetching requests for email: $clientEmail");
      
      final response = await http.get(
        Uri.parse("${baseUrl}get_client_requests.php?email=${Uri.encodeComponent(clientEmail!)}"),
      );

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data is List) {
          setState(() {
            requests = data;
            loading = false;
          });
        } else if (data['error'] != null) {
          setState(() {
            errorMessage = data['error'];
            loading = false;
          });
        } else {
          setState(() {
            errorMessage = "Unexpected response format";
            loading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = "Server error: ${response.statusCode}";
          loading = false;
        });
      }
    } catch (e) {
      print("Error: $e");
      setState(() {
        errorMessage = "Connection error: $e";
        loading = false;
      });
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

  String getStatusText(String status) {
    switch (status) {
      case 'approved':
        return 'Approved ✅';
      case 'rejected':
        return 'Rejected ❌';
      default:
        return 'Pending ⏳';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Adoption Requests"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchMyRequests,
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: fetchMyRequests,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Error: $errorMessage",
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: fetchMyRequests,
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  )
                : requests.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              "No adoption requests yet",
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Submit your first adoption request from an animal's details page!",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: requests.length,
                        itemBuilder: (context, index) {
                          final request = requests[index];
                          return Card(
                            margin: const EdgeInsets.all(12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Animal Info
                                  Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                          "${baseUrl}${request['animal_image']}",
                                          width: 80,
                                          height: 80,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            width: 80,
                                            height: 80,
                                            color: Colors.grey[300],
                                            child: const Icon(Icons.pets),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              request['animal_name'] ?? 'Unknown Animal',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                              ),
                                            ),
                                            Text(
                                              request['animal_species'] ?? '',
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 12),
                                  const Divider(),

                                  // Request Details
                                  const Text(
                                    "Your Message:",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    request['message'] ?? 'No message provided',
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // Status and Date
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Chip(
                                        label: Text(getStatusText(request['status'])),
                                        backgroundColor: getStatusColor(request['status']).withOpacity(0.2),
                                        labelStyle: TextStyle(
                                          color: getStatusColor(request['status']),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        _formatDate(request['created_at']),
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
                          );
                        },
                      ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}