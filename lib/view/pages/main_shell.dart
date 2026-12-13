import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/navigasi_viewmodel.dart';
import '../widgets/soft_glass.dart';
import 'beranda_page.dart';
import 'riwayat_page.dart';
import 'rekap_page.dart';

/// Tiga tab MVP memakai navigasi kaca yang sama.
class MainShell extends StatelessWidget {
  const MainShell({super.key});
  static const _halaman = [BerandaPage(), RiwayatPage(), RekapPage()];
  @override
  Widget build(BuildContext context) => Consumer<NavigasiViewModel>(
    builder: (context, nav, _) {
      final bar = SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: GlassSurface(
          blur: true,
          radius: 30,
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              _tab(nav, 0, Icons.home_rounded, 'Beranda'),
              _tab(nav, 1, Icons.receipt_long_rounded, 'Riwayat'),
              _tab(nav, 2, Icons.bar_chart_rounded, 'Rekap'),
            ],
          ),
        ),
      );
      return Scaffold(
        backgroundColor: SoftGlass.canvas,
        body: Stack(
          fit: StackFit.expand,
          children: [
            _halaman[nav.tab],
            Align(alignment: Alignment.bottomCenter, child: bar),
          ],
        ),
      );
    },
  );

  Widget _tab(NavigasiViewModel nav, int index, IconData icon, String label) {
    final active = nav.tab == index;
    final color = active ? SoftGlass.emerald : SoftGlass.muted;
    return Expanded(
      child: Semantics(
        selected: active,
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => nav.pilih(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: active
                    ? SoftGlass.lime.withValues(alpha: .65)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
