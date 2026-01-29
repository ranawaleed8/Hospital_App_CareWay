import 'package:flutter/material.dart';
import 'package:flutter/material.dart';

class MedicineList extends StatelessWidget {
  final List<dynamic> meds;
  const MedicineList({super.key, required this.meds});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: meds.length,
      itemBuilder: (context, i) {
        final m = meds[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: SizedBox(
              width: 60,
              height: 60,
              child: Image.network(
                "http://back.stoneempireegypt.com${m["image"]}",
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => const Icon(Icons.broken_image, size: 40),
              ),
            ),
            title: Text(
              m["name"] ?? "",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("Price: ${m["price"]} - Qty: ${m["quantity"]}"),
          ),
        );
      },
    );
  }
}
