import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/db.dart';
import 'scan.dart';

class ItemForm extends StatefulWidget {
  final String? barcode;
  const ItemForm({super.key, this.barcode});
  @override
  State<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<ItemForm> {
  final code = TextEditingController();
  final name = TextEditingController();
  final sell = TextEditingController();
  final buy = TextEditingController();
  final shop = TextEditingController(text: '0');
  final wh = TextEditingController(text: '0');
  DateTime? expiry;
  File? photo, barPhoto;
  String? photoUrl, barPhotoUrl;
  bool loading = false;
  bool get isEdit => widget.barcode != null && existing;
  bool existing = false;

  @override
  void initState() {
    super.initState();
    if (widget.barcode != null) {
      code.text = widget.barcode!;
      _load();
    }
  }

  Future<void> _load() async {
    final d = await Db.item(widget.barcode!);
    if (!d.exists) return;
    final m = d.data()!;
    final b = await Db.buyPrice(widget.barcode!);
    setState(() {
      existing = true;
      name.text = m['name'] ?? '';
      sell.text = '${m['sellPrice'] ?? ''}';
      buy.text = b?.toString() ?? '';
      shop.text = '${m['stockShop'] ?? 0}';
      wh.text = '${m['stockWarehouse'] ?? 0}';
      expiry = (m['expiry'] as dynamic)?.toDate();
      photoUrl = m['photoUrl'];
      barPhotoUrl = m['barcodePhotoUrl'];
    });
  }

  Future<File?> _snap() async {
    final x = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70, maxWidth: 1200);
    return x == null ? null : File(x.path);
  }

  Future<void> save() async {
    if (code.text.trim().isEmpty || name.text.trim().isEmpty || sell.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('بارکۆد، ناڤ و نرخ پێدڤینە')));
      return;
    }
    setState(() => loading = true);
    try {
      final id = code.text.trim();
      if (photo != null) photoUrl = await Db.upload(photo!, 'items/$id/photo.jpg');
      if (barPhoto != null) barPhotoUrl = await Db.upload(barPhoto!, 'items/$id/barcode.jpg');
      await Db.saveItem(
        barcode: id,
        name: name.text.trim(),
        sell: double.parse(sell.text),
        buy: double.tryParse(buy.text) ?? 0,
        shop: int.tryParse(shop.text) ?? 0,
        warehouse: int.tryParse(wh.text) ?? 0,
        expiry: expiry,
        photoUrl: photoUrl,
        barcodePhotoUrl: barPhotoUrl,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('هەلە: $e')));
    }
    if (mounted) setState(() => loading = false);
  }

  Widget _photoBtn(String label, File? f, String? url, VoidCallback onTap) => Expanded(
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 120,
            decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
            child: f != null
                ? Image.file(f, fit: BoxFit.cover)
                : url != null
                    ? Image.network(url, fit: BoxFit.cover)
                    : Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.camera_alt), Text(label)]),
          ),
        ),
      );

  Widget _field(TextEditingController c, String l, {bool num = false, Widget? suffix, bool enabled = true}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          enabled: enabled,
          keyboardType: num ? const TextInputType.numberWithOptions(decimal: true) : null,
          decoration: InputDecoration(labelText: l, border: const OutlineInputBorder(), suffixIcon: suffix),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(isEdit ? 'گۆهۆڕینا تشتی' : 'تشتەکێ نوی'), actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                await Db.deleteItem(code.text);
                if (mounted) Navigator.pop(context);
              },
            ),
        ]),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            _photoBtn('وێنەیێ تشتی', photo, photoUrl, () async {
              final f = await _snap();
              if (f != null) setState(() => photo = f);
            }),
            const SizedBox(width: 12),
            _photoBtn('وێنەیێ بارکۆدی', barPhoto, barPhotoUrl, () async {
              final f = await _snap();
              if (f != null) setState(() => barPhoto = f);
            }),
          ]),
          const SizedBox(height: 16),
          _field(code, 'بارکۆد',
              enabled: !isEdit,
              suffix: IconButton(
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: () async {
                  final r = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const ScanPage(pick: true)));
                  if (r != null) setState(() => code.text = r);
                },
              )),
          _field(name, 'ناڤێ تشتی'),
          _field(sell, 'نرخێ فرۆتنێ', num: true),
          _field(buy, 'نرخێ کڕینێ', num: true),
          Row(children: [
            Expanded(child: _field(shop, 'ژمارا ل مارکێتی', num: true)),
            const SizedBox(width: 12),
            Expanded(child: _field(wh, 'ژمارا ل مەخزەنی', num: true)),
          ]),
          ListTile(
            shape: RoundedRectangleBorder(side: const BorderSide(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
            title: Text(expiry == null ? 'ڕێکەفتا بسەرچوونێ' : expiry.toString().substring(0, 10)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(
                  context: context,
                  initialDate: expiry ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2050));
              if (d != null) setState(() => expiry = d);
            },
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: loading ? null : save, child: loading ? const CircularProgressIndicator() : const Text('پاشەکەفتکرن')),
        ]),
      );
}
