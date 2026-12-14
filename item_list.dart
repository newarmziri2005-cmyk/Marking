import 'package:flutter/material.dart';
import '../services/db.dart';
import '../widgets/item_sheet.dart';

class ItemList extends StatefulWidget {
  final bool isOwner;
  const ItemList({super.key, required this.isOwner});
  @override
  State<ItemList> createState() => _ItemListState();
}

class _ItemListState extends State<ItemList> {
  String q = '';
  static const lowStock = 5;

  @override
  Widget build(BuildContext context) => Column(children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'گەڕیان ب ناڤ یان بارکۆد', border: OutlineInputBorder()),
            onChanged: (v) => setState(() => q = v.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: StreamBuilder(
            stream: Db.items(),
            builder: (c, s) {
              if (!s.hasData) return const Center(child: CircularProgressIndicator());
              final docs = s.data!.docs.where((d) =>
                  q.isEmpty ||
                  (d['name'] as String).toLowerCase().contains(q) ||
                  (d['barcode'] as String).contains(q));
              return ListView(children: [
                for (final d in docs)
                  Builder(builder: (_) {
                    final m = d.data();
                    final total = ((m['stockShop'] ?? 0) as num) + ((m['stockWarehouse'] ?? 0) as num);
                    final exp = (m['expiry'] as dynamic)?.toDate() as DateTime?;
                    final soon = exp != null && exp.difference(DateTime.now()).inDays <= 30;
                    return ListTile(
                      leading: m['photoUrl'] != null
                          ? CircleAvatar(backgroundImage: NetworkImage(m['photoUrl']))
                          : const CircleAvatar(child: Icon(Icons.image)),
                      title: Text(m['name']),
                      subtitle: Text('${m['sellPrice']}  •  ماوی: $total'),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (total <= lowStock) const Icon(Icons.warning_amber, color: Colors.orange),
                        if (soon) const Icon(Icons.timer, color: Colors.red),
                      ]),
                      onTap: () => showItemSheet(context, m, widget.isOwner),
                    );
                  }),
              ]);
            },
          ),
        ),
      ]);
}
