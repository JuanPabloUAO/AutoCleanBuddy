import 'package:flutter/material.dart';
import '../models/scan_models.dart';

class ItemsReviewView extends StatefulWidget {
  final List<ScannedItem> items;
  final ValueChanged<List<ScannedItem>> onSelectionChanged;

  const ItemsReviewView({
    Key? key,
    required this.items,
    required this.onSelectionChanged,
  }) : super(key: key);

  @override
  State<ItemsReviewView> createState() => _ItemsReviewViewState();
}

class _ItemsReviewViewState extends State<ItemsReviewView> {
  late List<ScannedItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.items);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Revisión de Elementos"),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = _items[index];
          final mb = (item.sizeBytes / (1024 * 1024)).toStringAsFixed(2);

          return CheckboxListTile(
            value: item.isSelected,
            onChanged: item.riskLevel == FileRiskLevel.protectedCritical
                ? null
                : (val) {
                    setState(() {
                      item.isSelected = val ?? false;
                    });
                    widget.onSelectionChanged(_items);
                  },
            title: Text(
              item.path.split(RegExp(r'[/\\]')).last,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  item.path,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildRiskBadge(item.riskLevel),
                    const SizedBox(width: 8),
                    Text("$mb MB", style: const TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.reason,
                  style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade700),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRiskBadge(FileRiskLevel risk) {
    Color bg;
    Color fg;
    String text;

    switch (risk) {
      case FileRiskLevel.safeToPurge:
        bg = Colors.green.shade50;
        fg = Colors.green.shade800;
        text = "Seguro";
        break;
      case FileRiskLevel.reviewRecommended:
        bg = Colors.orange.shade50;
        fg = Colors.orange.shade900;
        text = "Revisión Sugerida";
        break;
      case FileRiskLevel.protectedCritical:
        bg = Colors.red.shade50;
        fg = Colors.red.shade800;
        text = "Protegido";
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
