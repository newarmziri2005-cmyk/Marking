import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'item_form.dart';
import 'item_list.dart';
import 'scan.dart';
import 'staff.dart';

class HomeScreen extends StatefulWidget {
  final bool isOwner;
  const HomeScreen({super.key, required this.isOwner});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int i = 0;
  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ItemList(isOwner: widget.isOwner),
      ScanPage(isOwner: widget.isOwner),
      if (widget.isOwner) const StaffScreen(),
    ];
    final dests = <NavigationDestination>[
      const NavigationDestination(icon: Icon(Icons.inventory_2), label: 'کەلوپەل'),
      const NavigationDestination(icon: Icon(Icons.qr_code_scanner), label: 'سکان'),
      if (widget.isOwner) const NavigationDestination(icon: Icon(Icons.people), label: 'کارمەند'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isOwner ? 'خودان' : 'کارمەند'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut()),
        ],
      ),
      body: IndexedStack(index: i, children: pages),
      floatingActionButton: widget.isOwner && i == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ItemForm())),
              child: const Icon(Icons.add))
          : null,
      bottomNavigationBar: NavigationBar(selectedIndex: i, destinations: dests, onDestinationSelected: (v) => setState(() => i = v)),
    );
  }
}
