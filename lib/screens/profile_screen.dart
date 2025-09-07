import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/database_helper.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userData;
  List<Map<String, dynamic>> _stats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      int? userId = await AuthService().getCurrentUserId();
      if (userId != null) {
        // Charger les données utilisateur
        final db = await DatabaseHelper().database;
        List<Map<String, dynamic>> users = await db.query(
          'users',
          where: 'id = ?',
          whereArgs: [userId],
        );

        if (users.isNotEmpty) {
          _userData = users.first;
        }

        // Charger les statistiques
        List<Map<String, dynamic>> records = await DatabaseHelper()
            .getImcRecords(userId);
        _calculateStats(records);
      }
    } catch (e) {
      print('Erreur lors du chargement des données: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _calculateStats(List<Map<String, dynamic>> records) {
    if (records.isNotEmpty) {
      double totalImc = 0;
      double minImc = records.first['imc'];
      double maxImc = records.first['imc'];

      for (var record in records) {
        double imc = record['imc'];
        totalImc += imc;
        if (imc < minImc) minImc = imc;
        if (imc > maxImc) maxImc = imc;
      }

      double averageImc = totalImc / records.length;

      _stats = [
        {
          'label': 'Nombre d\'enregistrements',
          'value': '${records.length}',
          'icon': Icons.assessment,
          'color': Color(0xFF44C8F4),
        },
        {
          'label': 'IMC moyen',
          'value': '${averageImc.toStringAsFixed(1)}',
          'icon': Icons.trending_neutral,
          'color': Color(0xFF44B749),
        },
        {
          'label': 'IMC minimum',
          'value': '${minImc.toStringAsFixed(1)}',
          'icon': Icons.trending_down,
          'color': Color(0xFFECC32),
        },
        {
          'label': 'IMC maximum',
          'value': '${maxImc.toStringAsFixed(1)}',
          'icon': Icons.trending_up,
          'color': Color(0xFFED1F24),
        },
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Profil'),
        backgroundColor: Color(0xFF44C8F4),
        foregroundColor: Colors.white,
        actions: [IconButton(icon: Icon(Icons.logout), onPressed: _logout)],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Informations utilisateur
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Color(0xFF44C8F4),
                            child: Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 20),
                          Text(
                            _userData?['username'] ?? 'Utilisateur',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF44C8F4),
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            _userData?['email'] ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Membre depuis: ${_formatDate(_userData?['created_at'])}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  // Statistiques
                  Text(
                    'Statistiques',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF44C8F4),
                    ),
                  ),
                  SizedBox(height: 16),
                  if (_stats.isEmpty)
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.bar_chart,
                                size: 60,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Aucune statistique disponible',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Commencez par calculer votre IMC',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 360;
                        final crossAxisCount = isNarrow ? 1 : 2;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.2,
                          ),
                          itemCount: _stats.length,
                          itemBuilder: (context, index) {
                            var stat = _stats[index];
                            return Card(
                              elevation: 3,
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      stat['icon'],
                                      size: 40,
                                      color: stat['color'],
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      stat['value'],
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: stat['color'],
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      stat['label'],
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  SizedBox(height: 30),
                  // Conseils déplacés vers la page d'accueil
                ],
              ),
            ),
    );
  }

  // Conseils déplacés vers l'accueil — helper retiré

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      DateTime date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return '';
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Déconnexion'),
        content: Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await AuthService().logout();
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/login', (route) => false);
            },
            child: Text(
              'Déconnexion',
              style: TextStyle(color: Color(0xFFED1F24)),
            ),
          ),
        ],
      ),
    );
  }
}
