import 'package:flutter/material.dart';
import '../models/redacteur.dart';
import '../db/database_manager.dart';

class RedacteurInterface extends StatefulWidget {
  @override
  _RedacteurInterfaceState createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final DatabaseManager dbManager = DatabaseManager();
  String? _emailError;

  List<Redacteur> _redacteurs = [];

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  Future _refreshList() async {
    final list = await dbManager.getAllRedacteurs();
    setState(() => _redacteurs = list);
  }

  bool _validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  Future _addRedacteur() async {
    final nom = _nomController.text.trim();
    final prenom = _prenomController.text.trim();
    final email = _emailController.text.trim();

    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      return;
    }

    if (!_validateEmail(email)) {
      setState(() {
        _emailError = 'Veuillez entrer un email valide';
      });
      return;
    }

    // Vérifier si l'email existe déjà
    final emailExists = await dbManager.emailExists(email);
    if (emailExists) {
      setState(() {
        _emailError = 'Cet email est déjà utilisé';
      });
      return;
    }

    setState(() {
      _emailError = null;
    });
    final r = Redacteur.create(nom: nom, prenom: prenom, email: email);
    await dbManager.insertRedacteur(r);
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
    await _refreshList();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Rédacteur ajouté avec succès')),
    );
  }

  Future _showEditDialog(Redacteur r) async {
    final nomC = TextEditingController(text: r.nom);
    final prenomC = TextEditingController(text: r.prenom);
    final emailC = TextEditingController(text: r.email);
    String? emailError;

    return showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Modifier rédacteur'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nomC,
                  decoration: InputDecoration(labelText: 'Nom')),
              TextField(
                  controller: prenomC,
                  decoration: InputDecoration(labelText: 'Prénom')),
              TextField(
                controller: emailC,
                decoration: InputDecoration(
                  labelText: 'Email',
                  errorText: emailError,
                ),
                onChanged: (value) {
                  if (emailError != null) {
                    setDialogState(() {
                      emailError = null;
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                final email = emailC.text.trim();
                if (!_validateEmail(email)) {
                  setDialogState(() {
                    emailError = 'Veuillez entrer un email valide';
                  });
                  return;
                }

                // Vérifier si l'email existe déjà (en excluant l'utilisateur actuel)
                final emailExists =
                    await dbManager.emailExists(email, excludeId: r.id);
                if (emailExists) {
                  setDialogState(() {
                    emailError = 'Cet email est déjà utilisé';
                  });
                  return;
                }

                final updated = Redacteur(
                    id: r.id,
                    nom: nomC.text.trim(),
                    prenom: prenomC.text.trim(),
                    email: emailC.text.trim());
                await dbManager.updateRedacteur(updated);
                Navigator.pop(context);
                await _refreshList();
              },
              child: Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  Future _confirmDelete(Redacteur r) async {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Confirmer la suppression'),
        content: Text('Supprimer ${r.nom} ${r.prenom} ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('Non')),
          ElevatedButton(
            onPressed: () async {
              await dbManager.deleteRedacteur(r.id!);
              Navigator.pop(context);
              await _refreshList();
            },
            child: Text('Oui'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Gestion des rédacteurs')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
                controller: _nomController,
                decoration: InputDecoration(labelText: 'Nom')),
            SizedBox(height: 8),
            TextField(
                controller: _prenomController,
                decoration: InputDecoration(labelText: 'Prénom')),
            SizedBox(height: 8),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                errorText: _emailError,
              ),
              onChanged: (value) {
                if (_emailError != null) {
                  setState(() {
                    _emailError = null;
                  });
                }
              },
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              icon: Icon(Icons.add),
              label: Text('Ajouter un Rédacteur'),
              onPressed: _addRedacteur,
            ),
            SizedBox(height: 12),
            Expanded(
              child: _redacteurs.isEmpty
                  ? Center(child: Text('Aucun rédacteur enregistré.'))
                  : ListView.builder(
                      itemCount: _redacteurs.length,
                      itemBuilder: (_, i) {
                        final r = _redacteurs[i];
                        return Card(
                          child: ListTile(
                            title: Text('${r.nom} ${r.prenom}'),
                            subtitle: Text(r.email),
                            trailing:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              IconButton(
                                  icon: Icon(Icons.edit),
                                  onPressed: () => _showEditDialog(r)),
                              IconButton(
                                  icon: Icon(Icons.delete),
                                  onPressed: () => _confirmDelete(r)),
                            ]),
                          ),
                        );
                      },
                    ),
            )
          ],
        ),
      ),
    );
  }
}
