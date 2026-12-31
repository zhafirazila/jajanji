import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/navigasi_viewmodel.dart';
import '../widgets/soft_glass.dart';
import 'beranda_page.dart';
import 'form_pengeluaran_page.dart';
import 'riwayat_page.dart';
import 'rekap_page.dart';
import 'pengaturan_page.dart';

/// Catat adalah aksi. Menutup form mengembalikan pengguna ke tab asal.
class MainShell extends StatelessWidget {
  const MainShell({super.key});
  static const _halaman = [
    BerandaPage(),
    RiwayatPage(),
    RekapPage(),
    PengaturanPage(),
  ];
  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigasiViewModel>();
    return Scaffold(
      backgroundColor: SoftGlass.canvas,
      body: _halaman[nav.tab],
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(10, 0, 10, 8),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                const Positioned.fill(
                  top: 12,
                  child: GlassSurface(
                    radius: 34,
                    padding: EdgeInsets.zero,
                    child: SizedBox.expand(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _tab(
                        nav,
                        0,
                        Icons.home_outlined,
                        Icons.home_rounded,
                        'Beranda',
                      ),
                      _tab(
                        nav,
                        1,
                        Icons.receipt_long_outlined,
                        Icons.receipt_long_rounded,
                        'Riwayat',
                      ),
                      Expanded(
                        child: Tooltip(
                          message: 'Tambah Pengeluaran',
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(28),
                              onTap: () => bukaFormPengeluaran(context),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: SoftGlass.lime,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: SoftGlass.green.withValues(
                                            alpha: .18,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.add_rounded,
                                      size: 33,
                                      color: SoftGlass.emerald,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  _label('Catat', true),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      _tab(
                        nav,
                        2,
                        Icons.bar_chart_outlined,
                        Icons.bar_chart_rounded,
                        'Rekap',
                      ),
                      _tab(
                        nav,
                        3,
                        Icons.settings_outlined,
                        Icons.settings_rounded,
                        'Pengaturan',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String label, bool aktif) => SizedBox(
    height: 18,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: aktif ? FontWeight.w800 : FontWeight.w500,
          color: aktif ? SoftGlass.emerald : SoftGlass.muted,
        ),
      ),
    ),
  );
  Widget _tab(
    NavigasiViewModel nav,
    int i,
    IconData normal,
    IconData terpilih,
    String teks,
  ) {
    final aktif = nav.tab == i;
    return Expanded(
      child: Semantics(
        selected: aktif,
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: () => nav.pilih(i),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(1, 10, 1, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    aktif ? terpilih : normal,
                    color: aktif ? SoftGlass.emerald : SoftGlass.muted,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  _label(teks, aktif),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
