import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/pengingat_viewmodel.dart';
import 'soft_glass.dart';

Future<void> _jam(BuildContext context, PengingatViewModel vm) async {
  final awal = vm.aktif ? vm.menit : 1200;
  final jam = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: awal ~/ 60, minute: awal % 60),
    helpText: 'Jam pengingat harian',
    cancelText: 'Batal',
    confirmText: 'Simpan',
    builder: (ctx, child) => MediaQuery(
      data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
  );
  if (jam == null || !context.mounted) return;
  await vm.proses(jam.hour * 60 + jam.minute);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(vm.pesan ?? 'Pengingat harian aktif pukul ${vm.label}'),
    ),
  );
}

Future<void> tawarkanPengingat(BuildContext context) async {
  final vm = context.read<PengingatViewModel>();
  final tampil = await vm.tawar();
  if (!tampil ||
      !context.mounted ||
      ModalRoute.of(context)?.isCurrent != true) {
    return;
  }
  final ya = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: SoftGlass.canvas,
    builder: (ctx) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.notifications_active_outlined,
              color: SoftGlass.emerald,
              size: 34,
            ),
            const SizedBox(height: 14),
            const Text(
              'Mau diingatkan setiap hari?',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
            ),
            const SizedBox(height: 10),
            const Text(
              'Pengeluaranmu sudah tersimpan. Pilih jam pengingat untuk mencatat, atau aktifkan nanti di Pengaturan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 52),
                backgroundColor: SoftGlass.lime,
                foregroundColor: SoftGlass.emerald,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Aktifkan'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Nanti Saja'),
            ),
          ],
        ),
      ),
    ),
  );
  if (ya == true && context.mounted) {
    await _jam(context, vm);
  }
}

class KartuPengingat extends StatefulWidget {
  const KartuPengingat({super.key});
  @override
  State<KartuPengingat> createState() => _KartuPengingatState();
}

class _KartuPengingatState extends State<KartuPengingat>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PengingatViewModel>().proses();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<PengingatViewModel>().proses();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PengingatViewModel>();
    if (!vm.tersedia) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: GlassSurface(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text(
                'Pengingat harian',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                vm.aktif
                    ? 'Setiap hari pukul ${vm.label}'
                    : 'Ingatkan aku untuk mencatat',
              ),
              value: vm.aktif,
              onChanged: vm.sibuk
                  ? null
                  : (aktif) async {
                      if (aktif) {
                        await _jam(context, vm);
                      } else {
                        await vm.proses(-1);
                      }
                    },
            ),
            if (vm.aktif)
              TextButton.icon(
                icon: const Icon(Icons.schedule),
                onPressed: vm.sibuk ? null : () => _jam(context, vm),
                label: const Text('Ubah jam'),
              ),
            if (vm.pesan != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(vm.pesan!),
              ),
            if (vm.menit == -2)
              TextButton(
                onPressed: vm.bukaIzin,
                child: const Text('Buka setelan Android'),
              ),
          ],
        ),
      ),
    );
  }
}
