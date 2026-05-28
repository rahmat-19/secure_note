import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/encryption_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController noteController = TextEditingController();

  final EncryptionService encryptionService = EncryptionService();

  String encryptedNote = '';
  String decryptedNote = '';

  Future<void> saveNote() async {
    final prefs = await SharedPreferences.getInstance();

    final String note = noteController.text.trim();

    if (note.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Input kosong'),
          content: const Text('Silakan masukkan catatan sebelum dienkripsi.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK')),
          ],
        ),
      );
      return;
    }

    String encrypted = encryptionService.encryptData(note);

    await prefs.setString('secure_note', encrypted);

    setState(() {
      encryptedNote = encrypted;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Catatan terenkripsi dan disimpan'),
      ),
    );
  }

  Future<void> loadNote() async {
    final prefs = await SharedPreferences.getInstance();

    String? savedData = prefs.getString('secure_note');

    if (savedData != null) {
      String decrypted = encryptionService.decryptData(savedData);

      setState(() {
        encryptedNote = savedData;
        decryptedNote = decrypted;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Notes'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: noteController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Masukkan Catatan Rahasia',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: saveNote,
                      child: const Text('Encrypt & Save'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: loadNote,
                      child: const Text('Load Note'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const Text(
                'Encrypted Data:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Colors.grey.shade200,
                child: Text(encryptedNote),
              ),
              const SizedBox(height: 20),
              const Text(
                'Decrypted Data:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Colors.grey.shade200,
                child: Text(decryptedNote),
              ),
            ],
          ),
        ),
      ),
    );
  }
}