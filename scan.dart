import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/db.dart';
import '../widgets/item_sheet.dart';
import 'item_form.dart';

/// pick=true: تنێ بارکۆدێ دزڤرینیت (بۆ فۆرما زێدەکرنێ)
class ScanPage extends StatefulWidget {
  final bool isOwner;
  final bool pick;
  const ScanPage({super.key, this.isOwner = false, this.pick = false});
  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool busy = false;

  Future<void> onDetect(BarcodeCapture cap) async {
    if (busy) return;
    final code = cap.barcodes.isEmpty ? null : cap.barcodes.first.rawValue;
    if (code == null) return;
    busy = true;
    if (widget.pick) {
      Navigator.pop(context, code);
      return;
    }
    final doc = await Db.item(code);
    if (!mounted) return;
    if (doc.exists) {
      await showItemSheet(context, doc.data()!, widget.isOwner);
    } else if (widget.isOwner) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => ItemForm(barcode: code)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ئەڤ تشتە نەهاتیە تۆمارکرن')));
      await Future.delayed(const Duration(seconds: 2));
    }
    busy = false;
  }

  @override
  Widget build(BuildContext context) {
    final scanner = MobileScanner(onDetect: onDetect);
    return widget.pick ? Scaffold(appBar: AppBar(title: const Text('بارکۆدێ سکان بکە')), body: scanner) : scanner;
  }
}
