import 'lang.dart';
import 'package:flutter/material.dart';
import 'plus.dart';

/// خانة بحث فوق أي قائمة؛ match تتجاهل التشكيل والهمزات
class Searchable extends StatefulWidget {
  final Widget Function(bool Function(String) match) builder;
  const Searchable(this.builder, {super.key});
  @override
  State<Searchable> createState() => _SearchableState();
}

class _SearchableState extends State<Searchable> {
  String q = '';
  @override
  Widget build(BuildContext context) => Column(children: [
        TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), labelText: tl('ابحث')), onChanged: (v) => setState(() => q = v.trim())),
        Expanded(child: widget.builder((s) => bare(s).contains(bare(q)))),
      ]);
}
