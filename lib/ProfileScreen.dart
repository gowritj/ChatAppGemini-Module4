import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser!;
  final _nameController = TextEditingController();
  bool _loading = false;

  Future<DocumentSnapshot<Map<String, dynamic>>> _loadUserDoc() {
    return FirebaseFirestore.instance.collection('users').doc(user.uid).get();
  }

  Future<void> _updateName(String newName) async {
    if (newName.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({'name': newName.trim()});
      await user.updateDisplayName(newName.trim());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showEditDialog(String currentName) {
    _nameController.text = currentName;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateName(_nameController.text);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _loadUserDoc(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('No profile data found'));
          }
          final data = snapshot.data!.data()!;
          final name = (data['name'] ?? user.displayName ?? '').toString();
          final email = (data['email'] ?? user.email ?? '').toString();
          final createdAtRaw = data['createdAt'];
          String createdAtText = 'Unknown';
          if (createdAtRaw is Timestamp) {
            createdAtText = DateFormat.yMMMd().format(createdAtRaw.toDate());
          } else if (createdAtRaw is DateTime) {
            createdAtText = DateFormat.yMMMd().format(createdAtRaw);
          } else if (createdAtRaw != null) {
            createdAtText = createdAtRaw.toString();
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Name: $name', style: const TextStyle(fontSize: 16))),
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => _showEditDialog(name)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Email: $email', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Text('Created: $createdAtText', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                if (_loading) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
              ],
            ),
          );
        },
      ),
    );
  }
}