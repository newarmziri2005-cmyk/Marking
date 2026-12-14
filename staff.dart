import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../services/db.dart';

class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final n = TextEditingController(), e = TextEditingController(), p = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('کارمەندەکێ نوی'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: n, decoration: const InputDecoration(labelText: 'ناڤ')),
            TextField(controller: e, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'ئیمەیل')),
            TextField(controller: p, decoration: const InputDecoration(labelText: 'پاسوۆرد (6+ پیت)')),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('نەخێر')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('زێدەکرن')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    // ئەپەکێ دووەم بۆ ئەوی خودان نەچیتە دەرڤە ل دەمێ چێکرنا ئەکاونتی
    final app = await Firebase.initializeApp(name: 'secondary', options: Firebase.app().options);
    try {
      final cred = await FirebaseAuth.instanceFor(app: app)
          .createUserWithEmailAndPassword(email: e.text.trim(), password: p.text);
      await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
        'name': n.text.trim(),
        'email': e.text.trim(),
        'role': 'staff',
      });
    } on FirebaseAuthException catch (ex) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ex.message ?? 'هەلە')));
    }
    await app.delete();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton(onPressed: () => _add(context), child: const Icon(Icons.person_add)),
        body: StreamBuilder(
          stream: Db.users(),
          builder: (c, s) {
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            return ListView(children: [
              for (final u in s.data!.docs)
                ListTile(
                  leading: Icon(u['role'] == 'owner' ? Icons.verified_user : Icons.person),
                  title: Text(u['name'] ?? ''),
                  subtitle: Text(u['email'] ?? ''),
                  trailing: u['role'] == 'owner'
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.block),
                          tooltip: 'ڕاگرتنا دەسەڵاتی',
                          onPressed: () => u.reference.delete(),
                        ),
                ),
            ]);
          },
        ),
      );
}
