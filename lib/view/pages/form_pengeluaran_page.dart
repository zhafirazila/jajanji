import '../widgets/pengingat.dart';

// LAYER: View (halaman).
// Fungsi file: form Tambah dan Edit Pengeluaran (US-01, US-02, US-03, serta edit di US-04).
// Halaman yang sama dipakai untuk dua mode, ditentukan oleh parameter [awal].
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/kategori.dart';
import '../../model/pengeluaran.dart';
import '../../shared/format.dart';
import '../../shared/ribuan_input_formatter.dart';
import '../../shared/warna.dart';
import '../../viewmodel/form_pengeluaran_viewmodel.dart';
import '../../viewmodel/pengeluaran_viewmodel.dart';
import '../widgets/latar_gradien.dart';
import '../widgets/soft_glass.dart';
import '../widgets/tombol_utama.dart';
import 'sukses_page.dart';
import '../../viewmodel/favorit_viewmodel.dart';
import '../widgets/pilih_favorit.dart';

/// Fungsi bantu untuk membuka form dari halaman mana pun.
/// [awal] diisi untuk mode edit. [ganti] true menggantikan halaman saat ini
/// (dipakai tombol "Catat lagi" di layar Sukses supaya halaman tidak menumpuk).
void bukaFormPengeluaran(
  BuildContext context, {
  Pengeluaran? awal,
  bool ganti = false,
}) {
  final rute = MaterialPageRoute(
    builder: (_) => FormPengeluaranPage(awal: awal),
  );
  if (ganti) {
    Navigator.pushReplacement(context, rute);
  } else {
    Navigator.push(context, rute);
  }
}

/// Pilihan kategori, metode, dan tanggal disimpan di FormPengeluaranViewModel.
/// Yang tetap di halaman ini hanya hal yang terikat siklus hidup widget,
/// yaitu controller teks dan kunci Form.
class FormPengeluaranPage extends StatefulWidget {
  final Pengeluaran? awal;
  final bool editFavorit;
  const FormPengeluaranPage({super.key, this.awal, this.editFavorit = false})
    : assert(!editFavorit || awal != null);

  @override
  State<FormPengeluaranPage> createState() => _FormPengeluaranPageState();
}

class _FormPengeluaranPageState extends State<FormPengeluaranPage> {
  /// Kunci untuk memicu validasi seluruh kolom Form sekaligus.
  final _formKey = GlobalKey<FormState>();

  /// Controller menghubungkan kolom teks dengan kode, supaya isinya bisa dibaca
  /// dan diisi awal (untuk mode edit).
  late final TextEditingController _nominalC;
  late final TextEditingController _catatanC;

  /// Mencegah tombol simpan tertekan dua kali dan membuat transaksi ganda.
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    // Mode edit: form diisi dengan data transaksi sebelumnya (US-04 AC-06)
    _nominalC = TextEditingController(text: a == null ? '' : ribuan(a.nominal));
    _catatanC = TextEditingController(text: a?.catatan ?? '');
  }

  @override
  void dispose() {
    // Controller wajib dibuang agar tidak terjadi kebocoran memori
    _nominalC.dispose();
    _catatanC.dispose();
    super.dispose();
  }

  /// Membuka kalender, lalu menyerahkan tanggal pilihan ke ViewModel.
  Future<void> _pilihTanggal(FormPengeluaranViewModel vm) async {
    final pilih = await showDatePicker(
      context: context,
      initialDate: vm.tanggal,
      firstDate: DateTime(2020),
      lastDate:
          DateTime.now(), // tanggal masa depan tidak bisa dipilih (US-03 AC-03)
    );
    if (pilih != null) vm.pilihTanggal(pilih);
  }

  /// Alur simpan: validasi, bangun objek (ViewModel form), simpan (ViewModel utama),
  /// lalu pindah ke layar Sukses (mode tambah) atau kembali dengan pesan (mode edit).
  Future<void> _simpan(FormPengeluaranViewModel vm) async {
    // Kedua validasi dijalankan agar semua pesan error tampil sekaligus
    final nominalOk = _formKey.currentState!.validate();
    final kategoriOk = vm.validasiKategori();
    if (!nominalOk || !kategoriOk || _menyimpan) {
      return;
    } // data tidak valid tidak disimpan (US-01 AC-07)

    // Objek navigasi diambil sebelum await, karena memakai context setelah await
    // bisa bermasalah kalau halaman sudah tertutup
    final pvm = context.read<PengeluaranViewModel>();
    final nav = Navigator.of(context);
    final pesan = ScaffoldMessenger.of(context);
    final data = vm.bangun(nominal: _nominalC.text, catatan: _catatanC.text);

    setState(() => _menyimpan = true);
    try {
      if (widget.editFavorit) {
        final berhasil = await context.read<FavoritViewModel>().ubah(data);
        if (!mounted) return;
        if (!berhasil) {
          setState(() => _menyimpan = false);
          pesan.showSnackBar(
            const SnackBar(content: Text('Favorit yang sama sudah ada')),
          );
          return;
        }
        nav.pop();
      } else if (vm.modeEdit) {
        await pvm.ubah(data);
        if (!mounted) return;
        nav.pop();
        pesan.showSnackBar(const SnackBar(content: Text('Perubahan disimpan')));
      } else {
        final pertama = pvm.items.isEmpty;
        final tersimpan = await pvm.tambah(data);
        if (!mounted) return;
        nav.pushReplacement(
          MaterialPageRoute(
            builder: (ctx) => SuksesPage(
              data: tersimpan,
              setelahSimpan: pertama ? tawarkanPengingat : null,
            ),
          ),
        );
      }
    } catch (e) {
      // Kalau penyimpanan gagal, tombol aktif lagi dan pengguna diberi tahu
      if (!mounted) return;
      setState(() => _menyimpan = false);
      pesan.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  /// Judul kecil di atas tiap bagian form.
  Widget _label(String teks) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(
      teks,
      style: const TextStyle(fontWeight: FontWeight.w700, color: Warna.teks),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // ViewModel form dibuat sekali untuk halaman ini. Metode pembayaran awal diambil dari
    // transaksi terakhir lewat tunaiTerakhir (US-02 AC-06).
    return ChangeNotifierProvider<FormPengeluaranViewModel>(
      create: (ctx) => FormPengeluaranViewModel(
        awal: widget.awal,
        tunaiDefault: ctx.read<PengeluaranViewModel>().tunaiTerakhir,
      ),
      // Consumer membuat tampilan form ikut berubah saat pilihan di ViewModel berubah
      child: Consumer<FormPengeluaranViewModel>(
        builder: (context, vm, _) => PopScope(
          canPop: !_menyimpan,
          child: Scaffold(
            body: LatarGradien(
              child: Column(
                children: [
                  // Bar judul dengan tombol kembali
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 20, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _menyimpan
                              ? null
                              : () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Warna.teks,
                            size: 20,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            widget.editFavorit
                                ? 'Edit favorit'
                                : vm.modeEdit
                                ? 'Edit Pengeluaran'
                                : 'Tambah Pengeluaran',
                            style: const TextStyle(
                              color: Warna.teks,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Expanded + SingleChildScrollView: form bisa di-scroll saat keyboard muncul
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: GlassSurface(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!vm.modeEdit)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    icon: const Icon(
                                      Icons.star_rounded,
                                      color: SoftGlass.emerald,
                                    ),
                                    label: const Text('Pilih favorit'),
                                    onPressed: _menyimpan
                                        ? null
                                        : () async {
                                            FocusScope.of(context).unfocus();
                                            final p = await pilihFavorit(
                                              context,
                                              (favorit) {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        FormPengeluaranPage(
                                                          awal: favorit,
                                                          editFavorit: true,
                                                        ),
                                                  ),
                                                );
                                              },
                                            );
                                            if (p == null || !context.mounted) {
                                              return;
                                            }
                                            _formKey.currentState?.reset();
                                            _nominalC.text = ribuan(p.nominal);
                                            _catatanC.text = p.catatan;
                                            vm.pilihKategori(p.kategori);
                                            vm.pilihMetode(p.tunai);
                                            vm.pilihTanggal(p.tanggal);
                                          },
                                  ),
                                ),
                              // ---------- Nominal ----------
                              // Hanya angka, otomatis berpemisah ribuan, divalidasi oleh ViewModel
                              const Text(
                                'Nominal',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Warna.teks,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _nominalC,
                                keyboardType: TextInputType.number,
                                inputFormatters: [RibuanInputFormatter()],
                                decoration: const InputDecoration(
                                  prefixText: 'Rp ',
                                  hintText: '0',

                                  isDense: true,
                                ),
                                validator: vm.validasiNominal,
                              ),

                              // ---------- Kategori ----------
                              // Shortcut ikon 3 kolom. Belum ada yang terpilih di form baru (US-01 AC-08)
                              _label('Kategori'),
                              GridView.count(
                                crossAxisCount: 3,
                                shrinkWrap:
                                    true, // tinggi grid mengikuti isinya
                                physics: const NeverScrollableScrollPhysics(), // scroll ditangani induknya
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                mainAxisExtent:
                                    58 +
                                    MediaQuery.textScalerOf(context).scale(12) *
                                        2,
                                children: Kategori.values.map((k) {
                                  final aktif = k == vm.kategori; // kategori terpilih ditandai visual
                                  return GestureDetector(
                                    onTap: () => vm.pilihKategori(k),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 150,
                                      ),
                                      decoration: BoxDecoration(
                                        color: aktif
                                            ? const Color(0xFFE3F5E8)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: aktif
                                              ? Warna.hijauUtama
                                              : Colors.black12,
                                          width: aktif ? 2 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 34,
                                            height: 34,
                                            decoration: BoxDecoration(
                                              color: k.warna.withValues(
                                                alpha: .18,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(11),
                                            ),
                                            child: Icon(
                                              k.ikon,
                                              color: Color.lerp(
                                                k.warna,
                                                Colors.black,
                                                .22,
                                              ),
                                              size: 22,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            k.nama,
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              // Pesan error muncul kalau pengguna menyimpan tanpa memilih kategori
                              if (vm.errorKategori != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    vm.errorKategori!,
                                    style: const TextStyle(
                                      color: Warna.merah,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),

                              // ---------- Metode pembayaran ----------
                              _label('Metode Pembayaran'),
                              Row(
                                children: [
                                  Expanded(
                                    child: _PilihMetode(
                                      nama: 'Tunai',
                                      ikon: Icons.payments_rounded,
                                      aktif: vm.tunai,
                                      onTap: () => vm.pilihMetode(true),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _PilihMetode(
                                      nama: 'Digital',
                                      ikon: Icons.qr_code_2_rounded,
                                      aktif: !vm.tunai,
                                      onTap: () => vm.pilihMetode(false),
                                    ),
                                  ),
                                ],
                              ),

                              // ---------- Tanggal ----------
                              // Default hari ini, bisa diubah lewat kalender (US-03)
                              if (!widget.editFavorit) ...[
                                _label('Tanggal'),
                                InkWell(
                                  onTap: () => _pilihTanggal(vm),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.black26),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_rounded,
                                          size: 18,
                                          color: Warna.teksRedup,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            tanggalPendek(vm.tanggal),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ], // Tanggal tidak disimpan sebagai pilihan template.
                              _label('Catatan (opsional)'),
                              TextFormField(
                                controller: _catatanC,
                                decoration: const InputDecoration(
                                  hintText: 'Contoh: Makan siang',

                                  isDense: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  TombolUtama(
                    label: _menyimpan
                        ? 'Menyimpan…'
                        : vm.modeEdit
                        ? 'Simpan Perubahan'
                        : 'Simpan Pengeluaran',
                    onTap: _menyimpan ? null : () => _simpan(vm),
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

/// Kotak pilihan metode pembayaran (Tunai atau Digital). Berwarna hijau saat dipilih.
class _PilihMetode extends StatelessWidget {
  final String nama;
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;
  const _PilihMetode({
    required this.nama,
    required this.ikon,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: aktif ? const Color(0xFFE3F5E8) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: aktif ? Warna.hijauUtama : Colors.black12,
            width: aktif ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              ikon,
              size: 20,
              color: aktif ? Warna.hijauUtama : Warna.teksRedup,
            ),
            const SizedBox(width: 6),
            Text(nama, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
