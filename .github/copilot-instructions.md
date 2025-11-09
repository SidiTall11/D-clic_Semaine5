# Guide de développement pour Redacteur App

Cette application Flutter est conçue pour la gestion des rédacteurs avec une base de données SQLite locale.

## Architecture

### Structure du projet
- `lib/`
  - `main.dart` - Point d'entrée de l'application
  - `db/` - Couche d'accès aux données
    - `database_manager.dart` - Gestion de la base de données SQLite
  - `models/` - Modèles de données
    - `redacteur.dart` - Modèle pour les rédacteurs
  - `screens/` - Interfaces utilisateur
    - `redacteur_interface.dart` - Interface principale CRUD

### Modèle de données
La base de données utilise une table unique `redacteurs` avec la structure suivante :
```sql
CREATE TABLE redacteurs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nom TEXT NOT NULL,
  prenom TEXT NOT NULL,
  email TEXT NOT NULL
)
```

## Patterns importants

### Gestion de la base de données
- Utilisation du pattern Singleton pour `DatabaseManager`
- Initialisation lazy de la base de données
- Méthodes CRUD asynchrones avec `Future`

### Interface utilisateur
- Architecture StatefulWidget pour la gestion d'état
- Actualisation de la liste via `setState` après chaque opération
- Validation des entrées avant sauvegarde

## Workflow de développement

### Configuration initiale
```bash
flutter pub get  # Installation des dépendances
flutter run     # Lancement de l'application
```

### Dépendances clés
- `sqflite: ^2.4.2` - Base de données SQLite
- `path: ^1.8.3` - Gestion des chemins
- `path_provider: ^2.0.15` - Accès aux répertoires système

### Tests
Placez les tests dans le dossier `test/` en suivant la convention de nommage `*_test.dart`

## Points d'intégration

### Base de données
Pour étendre les fonctionnalités de la base de données :
1. Ajoutez les nouvelles colonnes/tables dans `_createDB()`
2. Incrémentez la version dans `_initDB()`
3. Gérez la migration dans `onUpgrade`

### Interface utilisateur
Suivez le pattern existant dans `redacteur_interface.dart` pour :
- Gestion d'état avec `StatefulWidget`
- Validation des entrées
- Dialogues de confirmation
- Actualisation après modifications