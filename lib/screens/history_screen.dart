import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../services/auth_service.dart';
import '../models/imc_record.dart';

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<ImcRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    int? userId = await AuthService().getCurrentUserId();
    if (userId != null) {
      List<Map<String, dynamic>> recordsData = await DatabaseHelper()
          .getImcRecords(userId);
      setState(() {
        _records = recordsData.map((data) => ImcRecord.fromMap(data)).toList();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Historique IMC'),
        backgroundColor: Color(0xFF44C8F4),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _records.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey),
                  SizedBox(height: 20),
                  Text(
                    'Aucun enregistrement trouvé',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: _records.length,
              itemBuilder: (context, index) {
                ImcRecord record = _records[index];
                Color categoryColor = _getCategoryColor(record.imc);

                return Card(
                  elevation: 3,
                  margin: EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(16),
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: categoryColor,
                      ),
                      child: Center(
                        child: Text(
                          '${record.imc.toStringAsFixed(1)}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      record.category,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: categoryColor,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Poids: ${record.weight}kg • Taille: ${record.height}cm • Âge: ${record.age} ans',
                        ),
                        Text('Date: ${_formatDate(record.createdAt)}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Modifier',
                          icon: Icon(Icons.edit, color: Colors.grey[700]),
                          onPressed: () => _editRecord(record),
                        ),
                        IconButton(
                          tooltip: 'Supprimer',
                          icon: Icon(Icons.delete, color: Color(0xFFED1F24)),
                          onPressed: () => _deleteRecord(record),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Color _getCategoryColor(double imc) {
    if (imc < 18.5) return Color(0xFF44C8F4);
    if (imc < 25) return Color(0xFF44B749);
    if (imc < 30) return Color(0xFFECC32);
    return Color(0xFFED1F24);
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    DateTime date = DateTime.parse(dateStr);
    return '${date.day}/${date.month}/${date.year}';
  }

  void _editRecord(ImcRecord record) {
    showDialog(
      context: context,
      builder: (context) => EditRecordDialog(
        record: record,
        onSaved: () {
          _loadRecords();
        },
      ),
    );
  }

  void _deleteRecord(ImcRecord record) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer l\'enregistrement'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer cet enregistrement ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await DatabaseHelper().deleteImcRecord(record.id!);
              Navigator.pop(context);
              _loadRecords();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Enregistrement supprimé'),
                  backgroundColor: Color(0xFFED1F24),
                ),
              );
            },
            child: Text(
              'Supprimer',
              style: TextStyle(color: Color(0xFFED1F24)),
            ),
          ),
        ],
      ),
    );
  }
}

class EditRecordDialog extends StatefulWidget {
  final ImcRecord record;
  final VoidCallback onSaved;

  EditRecordDialog({required this.record, required this.onSaved});

  @override
  _EditRecordDialogState createState() => _EditRecordDialogState();
}

class _EditRecordDialogState extends State<EditRecordDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _weightController;
  late TextEditingController _heightController;
  late TextEditingController _ageController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(
      text: widget.record.weight.toString(),
    );
    _heightController = TextEditingController(
      text: widget.record.height.toString(),
    );
    _ageController = TextEditingController(text: widget.record.age.toString());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Modifier l\'enregistrement'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: 'Poids (kg)', prefixIcon: Icon(Icons.monitor_weight)),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requis';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalide';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: 'Taille (cm)', prefixIcon: Icon(Icons.height)),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requis';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalide';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            TextFormField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Âge', prefixIcon: Icon(Icons.cake_outlined)),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Requis';
                }
                if (int.tryParse(value) == null) {
                  return 'Invalide';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actionsPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _saveChanges,
          style: ElevatedButton.styleFrom(minimumSize: Size(120, 44), backgroundColor: Color(0xFF44B749)),
          child: Text('Sauvegarder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  void _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      double weight = double.parse(_weightController.text);
      double height = double.parse(_heightController.text);
      int age = int.parse(_ageController.text);

      double imc = weight / ((height / 100) * (height / 100));
      String category = _getCategory(imc);

      await DatabaseHelper().updateImcRecord(
        widget.record.id!,
        weight,
        height,
        age,
        imc,
        category,
      );

      Navigator.pop(context);
      widget.onSaved();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Enregistrement modifié avec succès'),
          backgroundColor: Color(0xFF44B749),
        ),
      );
    }
  }

  String _getCategory(double imc) {
    if (imc < 18.5) return 'Insuffisance pondérale';
    if (imc < 25) return 'Poids normal';
    if (imc < 30) return 'Surpoids';
    return 'Obésité';
  }
}
