import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/status.dart';
import '../../viewmodel/pengeluaran_viewmodel.dart';
import '../../viewmodel/profil_viewmodel.dart';
import 'main_shell.dart';
import 'welcome_page.dart';

class GerbangAwal extends StatefulWidget {
  const GerbangAwal({super.key});
  @override
  State<GerbangAwal> createState() => _GerbangAwalState();
}

class _GerbangAwalState extends State<GerbangAwal> {
  bool masuk = false;
  @override
  Widget build(BuildContext context) {
    final data = context.watch<PengeluaranViewModel>();
    final profil = context.watch<ProfilViewModel>();
    if (masuk) return const MainShell();
    if (data.status == Status.error) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: data.muat,
            child: const Text('Gagal memuat transaksi. Coba lagi'),
          ),
        ),
      );
    }
    if (data.status != Status.completed || !profil.siap) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // Pengguna versi lama yang sudah memiliki transaksi langsung ke Beranda.
    if (!profil.selesai && !profil.gagalBaca && data.items.isEmpty) {
      return WelcomePage(onLewati: () => setState(() => masuk = true));
    }
    masuk = true;
    if (!profil.selesai && !profil.gagalBaca) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !profil.selesai) profil.simpan('');
      });
    }
    return const MainShell();
  }
}
