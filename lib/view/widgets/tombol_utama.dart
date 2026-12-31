import 'package:flutter/material.dart';

import 'soft_glass.dart';

/// Satu pola untuk seluruh aksi halaman. Letakkan di luar isi yang digulir,
/// di dalam SafeArea halaman, agar tidak menutupi kolom terakhir.
class TombolUtama extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final String? alternatif;
  final VoidCallback? onAlternatif;
  final IconData? ikon;
  const TombolUtama({
    super.key,
    required this.label,
    required this.onTap,
    this.alternatif,
    this.onAlternatif,
    this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final tinggi =
        media.size.height - media.viewInsets.bottom - media.padding.vertical;
    final ringkas = tinggi < 360;
    final gaya = FilledButton.styleFrom(
      minimumSize: Size(0, ringkas ? 48 : 54),
      backgroundColor: SoftGlass.lime,
      foregroundColor: SoftGlass.emerald,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );
    final teks = Text(label, textAlign: TextAlign.center);
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: tinggi.clamp(0.0, double.infinity) * .62,
        ),
        child: SingleChildScrollView(
          primary: false,
          padding: EdgeInsets.fromLTRB(
            20,
            ringkas ? 2 : 10,
            20,
            ringkas ? 2 : 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (ikon == null)
                FilledButton(style: gaya, onPressed: onTap, child: teks)
              else
                FilledButton.icon(
                  style: gaya,
                  onPressed: onTap,
                  icon: Icon(ikon),
                  label: teks,
                ),
              if (alternatif != null)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: SoftGlass.emerald,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: onAlternatif,
                  child: Text(alternatif!, textAlign: TextAlign.center),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
