import 'package:flutter/material.dart';
import '../screens/item_form.dart';
import '../services/db.dart';

String fmtDate(dynamic ts) => ts == null ? '—' : ts.toDate().toString().substring(0, 10);

Future<void> showItemSheet(BuildContext context, Map<String, dynamic> d, bool isOwner) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (d['photoUrl'] != null)
              Center(child: Image.network(d['photoUrl'], height: 160, fit: BoxFit.contain)),
            const SizedBox(height: 8),
            Text(d['name'] ?? '', style: Theme.of(context).textTheme.headlineSmall),
            Text('بارکۆد: ${d['barcode']}'),
            const Divider(),
            Text('نرخێ فرۆتنێ: ${d['sellPrice']}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
            Text('ل مارکێتی: ${d['stockShop'] ?? 0} دانە'),
            Text('ل مەخزەنی: ${d['stockWarehouse'] ?? 0} دانە'),
            Text('بسەرچوون: ${fmtDate(d['expiry'])}'),
            if (isOwner) ...[
              FutureBuilder<double?>(
                future: Db.buyPrice(d['barcode']),
                builder: (c, s) => Text('نرخێ کڕینێ: ${s.data ?? '...'}'),
              ),
              const SizedBox(height: 8),
              const Text('مێژوویا نرخی:', style: TextStyle(fontWeight: FontWeight.bold)),
              StreamBuilder(
                stream: Db.history(d['barcode']),
                builder: (c, s) => Column(
                  children: [
                    for (final h in s.data?.docs ?? [])
                      ListTile(dense: true, title: Text('${h['sell']}'), trailing: Text(fmtDate(h['at']))),
                  ],
                ),
              ),
              FilledButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text('گۆهۆڕین'),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ItemForm(barcode: d['barcode'])));
                },
              ),
            ],
          ]),
        ),
      ),
    ),
  );
}
