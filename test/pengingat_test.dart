import 'package:flutter_test/flutter_test.dart';
import 'package:project_mobile_app/viewmodel/pengingat_viewmodel.dart';

class _Contoh implements LayananPengingat {
  int menit = -1;
  bool izinAda = true;
  bool baru = true;
  @override
  Future<int> baca() async => menit;
  @override
  Future<int> ubah(int nilai) async {
    if (!izinAda && nilai >= 0) return -2;
    menit = nilai;
    return nilai;
  }

  @override
  Future<void> izin() async {}
  @override
  Future<bool> tawar() async {
    final hasil = baru;
    baru = false;
    return hasil;
  }
}

void main() {
  test('Pengingat bisa diganti dan dinonaktifkan', () async {
    final api = _Contoh();
    final vm = PengingatViewModel(api);
    await vm.proses(480);
    expect(vm.label, '08:00');
    await vm.proses(1235);
    expect(vm.label, '20:35');
    await vm.proses(-1);
    expect(vm.aktif, isFalse);
    expect(api.menit, -1);
    vm.dispose();
  });
  test('Izin ditolak memberi pesan dan tidak mengaktifkan pengingat', () async {
    final api = _Contoh()..izinAda = false;
    final vm = PengingatViewModel(api);
    await vm.proses(720);
    expect(vm.aktif, isFalse);
    expect(vm.pesan, isNotNull);
    expect(api.menit, -1);
    vm.dispose();
  });
  test('Mode demo tidak memunculkan permintaan izin', () async {
    final vm = PengingatViewModel(null);
    expect(vm.tersedia, isFalse);
    expect(await vm.tawar(), isFalse);
    vm.dispose();
  });
}
