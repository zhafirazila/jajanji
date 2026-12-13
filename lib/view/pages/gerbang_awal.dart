// LAYER: View (halaman).
// Fungsi file: halaman pertama yang dibuka. Menunggu data selesai dimuat, lalu menentukan
// SEKALI apakah menampilkan Welcome (belum ada transaksi) atau langsung halaman utama.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/status.dart';
import '../../viewmodel/pengeluaran_viewmodel.dart';
import 'main_shell.dart';
import 'welcome_page.dart';

/// Dengan gerbang ini, pengguna lama tidak dipaksa melihat layar Welcome
/// setiap kali membuka aplikasi.
class GerbangAwal extends StatefulWidget {
  const GerbangAwal({super.key});

  @override
  State<GerbangAwal> createState() => _GerbangAwalState();
}

class _GerbangAwalState extends State<GerbangAwal> {
  /// Keputusan tampilan yang diambil satu kali, saat data pertama selesai dimuat.
  /// Tanpa variabel ini, menghapus semua transaksi di tengah pemakaian akan
  /// tiba-tiba memunculkan Welcome lagi karena halaman ini ikut dibangun ulang.
  bool? _tampilWelcome;

  @override
  Widget build(BuildContext context) {
    // Consumer mendengarkan PengeluaranViewModel dan membangun ulang saat statusnya berubah
    return Consumer<PengeluaranViewModel>(
      builder: (context, vm, _) {
        switch (vm.status) {
          case Status.error:
            return Scaffold(
              body: Center(child: Text('Gagal memuat data: ${vm.pesanError}')),
            );
          case Status.completed:
            _tampilWelcome ??=
                vm.items.isEmpty; // ??= hanya mengisi kalau masih null
            return _tampilWelcome! ? const WelcomePage() : const MainShell();
          default:
            // notStarted dan loading: tampilkan indikator putar
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
        }
      },
    );
  }
}
