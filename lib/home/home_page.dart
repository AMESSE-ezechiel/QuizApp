import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/token_service.dart';
import '../auth/login_page.dart';
import '../pages/phases_page.dart'; // <- Assure-toi d'importer ta page Phases

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic> user = {};
  Map<String, dynamic> stats = {};
  List<dynamic> phases = [];
  bool isLoading = true;

  Future<void> _loadData() async {
    try {
      final u = await ApiService.getUser();
      final s = await ApiService.getUserStats();
      final p = await ApiService.getPhases();

      setState(() {
        user = u;
        stats = s;
        phases = p;
      });
    } catch (e) {
      debugPrint("Erreur chargement: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    await TokenService.deleteToken();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Accueil"),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
        backgroundColor: Colors.blueAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.person, color: Colors.blueAccent),
                      title: Text(user['name'] ?? "Utilisateur"),
                      subtitle: Text(user['email'] ?? ""),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.star, color: Colors.orange),
                      title: const Text("Points"),
                      subtitle: Text("${stats['points'] ?? 0} pts"),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text("Phases disponibles",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ...phases.map((p) => Card(
                        child: ListTile(
                          title: Text(p['name'] ?? "Phase"),
                          subtitle: Text(p['description'] ?? ""),
                        ),
                      )),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigue vers la page des phases
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PhasesPage()),
          );
        },
        child: const Icon(Icons.list),
        backgroundColor: Colors.blueAccent,
        tooltip: "Voir les phases",
      ),
    );
  }
}
