import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/character_model.dart';
import 'character/character_create_edit_screen.dart';
import 'character/character_sheet_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<List<Character>> _charactersFuture;

  @override
  void initState() {
    super.initState();
    _loadCharacters();
  }

  void _loadCharacters() {
    setState(() {
      _charactersFuture = DBHelper.instance.getAllCharacters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои персонажи'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CharacterCreateEditScreen(),
                ),
              );
              if (result == true) _loadCharacters();
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Character>>(
        future: _charactersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Ошибка: ${snapshot.error}'));
          }

          final characters = snapshot.data ?? [];

          if (characters.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('Нет персонажей',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  const Text('Нажми + чтобы создать первого'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: characters.length,
            itemBuilder: (context, index) {
              final char = characters[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(char.name.isNotEmpty
                        ? char.name[0].toUpperCase()
                        : '?'),
                  ),
                  title: Text(char.name),
                  subtitle: Text(
                      '${char.characterClass} ${char.level} ур. • ${char.race}'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    final changed = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CharacterSheetScreen(character: char),
                      ),
                    );
                    if (changed == true) _loadCharacters();
                  },
                  onLongPress: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Удалить?'),
                        content: Text('Удалить "${char.name}"?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Отмена')),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Удалить',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await DBHelper.instance.delete(char.id!);
                      _loadCharacters();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
