import '../widgets/pengingat.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/profil_viewmodel.dart';
import '../widgets/form_nama.dart';
import '../widgets/latar_gradien.dart';
import '../widgets/soft_glass.dart';

class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});
  @override
  Widget build(BuildContext context) {
    final profil = context.watch<ProfilViewModel>();
    return LatarGradien(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          const Text(
            'Pengaturan',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 24,
              color: SoftGlass.ink,
            ),
          ),
          const SizedBox(height: 22),
          GlassSurface(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFD8F1E2),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: SoftGlass.emerald,
                ),
              ),
              title: const Text(
                'Nama panggilan',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: SoftGlass.ink,
                ),
              ),
              subtitle: Text(
                profil.gagalBaca
                    ? 'Coba muat lagi'
                    : profil.nama.isEmpty
                    ? 'Belum diisi'
                    : profil.nama,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                backgroundColor: SoftGlass.canvas,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                builder: (ctx) => Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(ctx).bottom,
                  ),
                  child: const SafeArea(
                    top: false,
                    child: FormNama(
                      header: Column(
                        children: [
                          SizedBox(
                            width: 40,
                            child: Divider(height: 10, thickness: 4),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Nama panggilan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: SoftGlass.ink,
                            ),
                          ),
                          SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const KartuPengingat(),
        ],
      ),
    );
  }
}
