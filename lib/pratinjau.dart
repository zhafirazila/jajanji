// Jalankan dengan flutter run -t lib/pratinjau.dart untuk melihat alur pengguna
// baru tanpa membaca atau menulis database asli. Semua data hanya di memori.
import 'package:flutter/widgets.dart';

import 'main.dart' show JajanjiApp;
import 'repository/pengeluaran_repository.dart';
import 'repository/profil_repository.dart';

void main() {
  runApp(
    Banner(
      message: 'DEMO',
      location: BannerLocation.topEnd,
      layoutDirection: TextDirection.ltr,
      textDirection: TextDirection.ltr,
      child: JajanjiApp(
        repository: PengeluaranRepositoryMemori(),
        favorit: PengeluaranRepositoryMemori(),
        profil: ProfilRepositoryMemori(),
      ),
    ),
  );
}
