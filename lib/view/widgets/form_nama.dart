import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/profil_viewmodel.dart';
import 'soft_glass.dart';
import 'tombol_utama.dart';

/// Satu formulir untuk Welcome dan Pengaturan.
class FormNama extends StatefulWidget {
  final VoidCallback? onLewati;
  final Widget header;
  const FormNama({super.key, required this.header, this.onLewati});
  @override
  State<FormNama> createState() => _FormNamaState();
}

class _FormNamaState extends State<FormNama> {
  late final TextEditingController nama;
  bool sibuk = false;
  String? pesan;
  bool get awal => widget.onLewati != null;
  @override
  void initState() {
    super.initState();
    nama = TextEditingController(text: context.read<ProfilViewModel>().nama);
  }

  @override
  void dispose() {
    nama.dispose();
    super.dispose();
  }

  Future<void> simpan({bool kosong = false}) async {
    if (sibuk) return;
    FocusScope.of(context).unfocus();
    setState(() {
      sibuk = true;
      pesan = null;
    });
    final ok = await context.read<ProfilViewModel>().simpan(
      kosong ? '' : nama.text,
    );
    if (!mounted) return;
    if (awal && kosong) {
      widget.onLewati!();
      return;
    }
    if (!ok) {
      setState(() {
        sibuk = false;
        pesan = 'Nama belum tersimpan. Coba lagi.';
      });
    } else if (!awal && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profil = context.watch<ProfilViewModel>();
    return Column(
      mainAxisSize: awal ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Flexible(
          fit: awal ? FlexFit.tight : FlexFit.loose,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(22, awal ? 22 : 8, 22, 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    widget.header,
                    if (profil.gagalBaca)
                      TextButton(
                        onPressed: () async {
                          await profil.muat();
                          if (mounted) nama.text = profil.nama;
                        },
                        child: const Text('Gagal membaca nama. Coba lagi.'),
                      )
                    else ...[
                      if (!awal) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            ProfilViewModel.salam(nama.text),
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: SoftGlass.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      TextField(
                        controller: nama,
                        textAlign: awal ? TextAlign.center : TextAlign.start,
                        textAlignVertical: TextAlignVertical.center,
                        enabled: !sibuk,
                        maxLength: 24,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() => pesan = null),
                        decoration: InputDecoration(
                          counterText: '',
                          errorText: pesan,
                          hintText: 'Nama panggilan (opsional)',
                          hintStyle: const TextStyle(fontSize: 14),
                          prefixIcon: awal
                              ? null
                              : const Icon(
                                  Icons.person_outline_rounded,
                                  color: SoftGlass.emerald,
                                ),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: .92),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: Color(0xFFCCE5D9),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 19,
                          ),
                        ),
                      ),
                      const SizedBox(height: 11),
                      Text(
                        awal
                            ? 'Bisa diubah nanti di Pengaturan.'
                            : 'Kosongkan untuk memakai sapaan tanpa nama.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: SoftGlass.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (!profil.gagalBaca)
          TombolUtama(
            label: sibuk
                ? 'Menyimpan…'
                : awal
                ? 'Mulai Mencatat'
                : 'Simpan perubahan',
            onTap: sibuk ? null : () => simpan(),
            alternatif: awal
                ? 'Lewati'
                : profil.nama.isNotEmpty
                ? 'Hapus nama'
                : null,
            onAlternatif: sibuk ? null : () => simpan(kosong: true),
          ),
      ],
    );
  }
}
