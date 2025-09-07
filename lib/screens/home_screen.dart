import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../services/auth_service.dart';
// Removed unused: '../models/imc_record.dart'
import '../ui/animated_widgets.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();

  double? _imc;
  String? _category;
  String? _advice;
  Color? _categoryColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Calculateur IMC'),
        backgroundColor: Color(0xFF44C8F4),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bandeau décoratif avec illustration si dispo
            if (MediaQuery.of(context).size.width > 340)
              AnimatedCardIn(
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 8))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Suivi IMC', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                              SizedBox(height: 6),
                              Text('Saisissez vos infos pour un calcul précis', style: TextStyle(color: Colors.grey[700])),
                            ],
                          ),
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.only(topRight: Radius.circular(16), bottomRight: Radius.circular(16)),
                        child: Image.asset('assets/images/imc_gauge.png', width: 140, height: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => SizedBox()),
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: 12),
            Text('Conseils santé', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF44C8F4))),
            SizedBox(height: 10),
            AnimatedCardIn(
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _tip('Buvez au moins 8 verres d\'eau par jour'),
                      _tip('Pratiquez 30 minutes d\'activité physique'),
                      _tip('Consommez 5 fruits et légumes par jour'),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Text(
                        'Entrez vos informations',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF44C8F4),
                        ),
                      ),
                      SizedBox(height: 20),
                      TextFormField(
                        controller: _weightController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Poids (kg)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(
                            Icons.monitor_weight,
                            color: Color(0xFF44C8F4),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer votre poids';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Veuillez entrer un nombre valide';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _heightController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Taille (cm)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(
                            Icons.height,
                            color: Color(0xFF44C8F4),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer votre taille';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Veuillez entrer un nombre valide';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Âge',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(
                            Icons.cake,
                            color: Color(0xFF44C8F4),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer votre âge';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Veuillez entrer un nombre valide';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20),
                      BounceButton(
                        onPressed: _calculateIMC,
                        child: Text('Calculer IMC'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_imc != null) ...[
              SizedBox(height: 20),
              AnimatedCardIn(
                child: Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Résultat IMC',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF44C8F4),
                        ),
                      ),
                      SizedBox(height: 20),
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _categoryColor,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${_imc!.toStringAsFixed(1)}',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'IMC',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        _category!,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _categoryColor,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        _advice!,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveRecord,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFEE1F24),
                            foregroundColor: Colors.white,
                          ),
                          child: Text('Sauvegarder le résultat'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _calculateIMC() {
    if (_formKey.currentState!.validate()) {
      double weight = double.parse(_weightController.text);
      double height =
          double.parse(_heightController.text) / 100; // Conversion en mètres

      setState(() {
        _imc = weight / (height * height);
        _updateCategory();
      });
    }
  }

  void _updateCategory() {
    if (_imc! < 18.5) {
      _category = 'Insuffisance pondérale';
      _advice =
          'Vous pourriez avoir besoin de prendre du poids. Consultez un professionnel de santé pour un plan nutritionnel adapté.';
      _categoryColor = Color(0xFF44C8F4);
    } else if (_imc! < 25) {
      _category = 'Poids normal';
      _advice =
          'Félicitations ! Votre poids est dans la norme. Continuez à maintenir un mode de vie sain avec une alimentation équilibrée et de l\'exercice régulier.';
      _categoryColor = Color(0xFF44B749);
    } else if (_imc! < 30) {
      _category = 'Surpoids';
      _advice =
          'Vous êtes en surpoids. Considérez adopter une alimentation plus équilibrée et augmenter votre activité physique. Un suivi médical peut être bénéfique.';
      _categoryColor = Color(0xFFECC32);
    } else {
      _category = 'Obésité';
      _advice =
          'Votre IMC indique une obésité. Il est recommandé de consulter un médecin pour établir un plan de perte de poids sûr et efficace.';
      _categoryColor = Color(0xFFED1F24);
    }
  }

  Future<void> _saveRecord() async {
    try {
      int? userId = await AuthService().getCurrentUserId();
      if (userId != null) {
        await DatabaseHelper().insertImcRecord(
          userId,
          double.parse(_weightController.text),
          double.parse(_heightController.text),
          int.parse(_ageController.text),
          _imc!,
          _category!,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Résultat sauvegardé avec succès'),
            backgroundColor: Color(0xFF44B749),
          ),
        );

        // Clear fields after save
        setState(() {
          _weightController.clear();
          _heightController.clear();
          _ageController.clear();
          _imc = null;
          _category = null;
          _advice = null;
          _categoryColor = null;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la sauvegarde'),
          backgroundColor: Color(0xFFED1F24),
        ),
      );
    }
  }

  Widget _tip(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: Color(0xFF44B749)),
          SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
