import 'package:flutter/material.dart';

import '../../model/kategori.dart';
import '../../shared/format.dart';
import '../../viewmodel/filter_riwayat_viewmodel.dart';
import 'soft_glass.dart';
import 'tombol_utama.dart';

/// Pilihan sementara disimpan di lembar ini. Menutup tanpa Terapkan
/// membiarkan filter sebelumnya tetap berlaku.
Future<void> bukaFilter(BuildContext context, FilterRiwayatViewModel vm) async {
  var kategori = vm.kategori;
  var awal = vm.awal;
  var akhir = vm.akhir;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: SoftGlass.canvas,
    builder: (sheet) => StatefulBuilder(
      builder: (ctx, ubah) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Filter riwayat',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 21,
                                color: SoftGlass.ink,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Tutup',
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Kategori',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final k in <Kategori?>[null, ...Kategori.values])
                            ChoiceChip(
                              avatar: k == null
                                  ? null
                                  : Icon(k.ikon, color: k.warna, size: 19),
                              label: Text(k?.nama ?? 'Semua kategori'),
                              selected: kategori == k,
                              selectedColor: SoftGlass.lime,
                              showCheckmark: false,
                              onSelected: (_) => ubah(() => kategori = k),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Tanggal transaksi',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.date_range_outlined),
                              label: Text(
                                awal == null
                                    ? 'Semua tanggal'
                                    : '${tanggalPendek(awal!)} – ${tanggalPendek(akhir!)}',
                              ),
                              onPressed: () async {
                                final rentang = await showDateRangePicker(
                                  context: ctx,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                  helpText: 'Pilih tanggal awal dan akhir',
                                  saveText: 'Pilih',
                                  cancelText: 'Batal',
                                  confirmText: 'Pilih',
                                  fieldStartLabelText: 'Mulai',
                                  fieldEndLabelText: 'Sampai',
                                  initialDateRange: awal == null
                                      ? null
                                      : DateTimeRange(
                                          start: awal!,
                                          end: akhir!,
                                        ),
                                );
                                if (rentang != null && ctx.mounted) {
                                  ubah(() {
                                    awal = rentang.start;
                                    akhir = rentang.end;
                                  });
                                }
                              },
                            ),
                          ),
                          if (awal != null)
                            IconButton(
                              tooltip: 'Hapus tanggal',
                              icon: const Icon(Icons.close),
                              onPressed: () => ubah(() {
                                awal = null;
                                akhir = null;
                              }),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              TombolUtama(
                label: 'Terapkan',
                onTap: () {
                  if (vm.terapkan(
                    kategori: kategori,
                    awal: awal,
                    akhir: akhir,
                  )) {
                    Navigator.pop(ctx);
                  }
                },
                alternatif: 'Hapus semua filter',
                onAlternatif: () {
                  vm.reset();
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    ),
  );
}
