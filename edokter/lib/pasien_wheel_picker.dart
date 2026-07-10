import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PasienWheelPicker extends StatelessWidget {
  final List<Map<String, dynamic>> pasien;

  const PasienWheelPicker({super.key, required this.pasien});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      width: double.infinity,
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: Colors.black.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: CupertinoPicker(
          itemExtent: 38,
          looping: true,
          squeeze: 1.2,
          magnification: 1.15,
          useMagnifier: true,
          diameterRatio: 1.2,

          onSelectedItemChanged: (i) {},

          children:
              pasien.isEmpty
                  ? [
                    const Center(
                      child: Text(
                        "Belum ada pasien",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ),
                  ]
                  : pasien.map((p) {
                    return Center(
                      child: Text(
                        "${p["nm_pasien"]} • Reg ${p["no_reg"]}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
        ),
      ),
    );
  }
}
