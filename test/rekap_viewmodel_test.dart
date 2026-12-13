import 'package:flutter_test/flutter_test.dart';
import 'package:project_mobile_app/model/kategori.dart';
import 'package:project_mobile_app/model/pengeluaran.dart';
import 'package:project_mobile_app/viewmodel/rekap_viewmodel.dart';

void main() {
  late RekapViewModel vm;
  late DateTime bulan;
  late List<Pengeluaran> data;

  setUp(() {
    // Arrange: data uji di memori, tanpa SQLite atau data pengguna.
    vm = RekapViewModel();
    bulan = vm.bulan;
    data = [
      Pengeluaran(
        kategori: Kategori.makanan,
        nominal: 50000,
        tunai: true,
        tanggal: bulan,
      ),
      Pengeluaran(
        kategori: Kategori.jajan,
        nominal: 15000,
        tunai: false,
        tanggal: bulan,
      ),
    ];
  });

  tearDown(() {
    vm.dispose();
  });

  group('Perhitungan rekap pengeluaran bulanan', () {
    test('Total pengeluaran merupakan jumlah transaksi bulan terpilih', () {
      // Arrange: dua transaksi dari setUp, Rp50.000 dan Rp15.000.
      // Act
      final hasil = vm.hitung(data);
      // Assert
      expect(hasil.total, 65000);
    });

    test('Nominal dan persentase Tunai serta Digital sesuai', () {
      // Arrange: transaksi Tunai Rp50.000 dan Digital Rp15.000.
      // Act
      final hasil = vm.hitung(data);
      final persenTunai = hasil.persen(hasil.tunai);
      final persenDigital = hasil.persen(hasil.digital);
      // Assert: persentase dibulatkan ke bilangan bulat.
      expect(hasil.tunai, 50000);
      expect(hasil.digital, 15000);
      expect(persenTunai, 77);
      expect(persenDigital, 23);
    });

    test('Transaksi di luar bulan dan tahun terpilih tidak dihitung', () {
      // Arrange: tambahkan transaksi bulan lalu dan tahun lalu.
      data.addAll([
        Pengeluaran(
          kategori: Kategori.makanan,
          nominal: 10000,
          tunai: true,
          tanggal: DateTime(bulan.year, bulan.month - 1),
          dicatatPada: bulan,
        ),
        Pengeluaran(
          kategori: Kategori.jajan,
          nominal: 20000,
          tunai: false,
          tanggal: DateTime(bulan.year - 1, bulan.month),
          dicatatPada: bulan,
        ),
      ]);
      // Act
      final hasil = vm.hitung(data);
      // Assert: tanggal transaksi, bukan waktu pencatatan, menentukan periode.
      expect(hasil.total, 65000);
      expect(hasil.tunai, 50000);
      expect(hasil.digital, 15000);
    });

    test('Bulan tanpa transaksi menghasilkan total dan persentase nol', () {
      // Arrange
      final dataKosong = <Pengeluaran>[];
      // Act
      final hasil = vm.hitung(dataKosong);
      final persentase = hasil.persen(hasil.tunai);
      // Assert
      expect(hasil.total, 0);
      expect(hasil.tunai, 0);
      expect(hasil.digital, 0);
      expect(hasil.kosong, isTrue);
      expect(hasil.perKategori, isEmpty);
      expect(persentase, 0);
    });

    test('Nominal kategori yang sama dijumlahkan dan diurutkan', () {
      // Arrange: tambahkan Rp10.000 pada kategori Makanan.
      data.add(
        Pengeluaran(
          kategori: Kategori.makanan,
          nominal: 10000,
          tunai: false,
          tanggal: bulan,
        ),
      );
      // Act
      final hasil = vm.hitung(data);
      // Assert
      expect(hasil.total, 75000);
      expect(hasil.perKategori.length, 2);
      expect(hasil.perKategori[0].key, Kategori.makanan);
      expect(hasil.perKategori[0].value, 60000);
      expect(hasil.perKategori[1].key, Kategori.jajan);
      expect(hasil.perKategori[1].value, 15000);
    });
  });
}
