import 'package:flutter/material.dart';

import '../widgets/soft_glass.dart';
import '../widgets/form_nama.dart';
import '../widgets/latar_gradien.dart';

class WelcomePage extends StatelessWidget {
  final VoidCallback onLewati;
  const WelcomePage({super.key, required this.onLewati});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: LatarGradien(
      child: FormNama(onLewati: onLewati, header: const _Salam()),
    ),
  );
}

class _Salam extends StatelessWidget {
  const _Salam();
  @override
  Widget build(BuildContext context) {
    final pendek = MediaQuery.sizeOf(context).height < 680;
    final mengetik = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Column(
      children: [
        if (!mengetik) ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'jajanji.',
              style: TextStyle(
                color: SoftGlass.emerald,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.4,
              ),
            ),
          ),
          SizedBox(height: pendek ? 8 : 32),
          ExcludeSemantics(
            child: SizedBox(
              height: pendek ? 128 : 180,
              child: const FittedBox(child: _Dompet()),
            ),
          ),
          SizedBox(height: pendek ? 14 : 26),
        ],
        const Text(
          'Halo, kenalan dulu!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 28,
            letterSpacing: -.8,
            color: SoftGlass.ink,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Mau dipanggil siapa?',
          style: TextStyle(color: SoftGlass.muted, fontSize: 16),
        ),
        const SizedBox(height: 22),
      ],
    );
  }
}

/// Ilustrasi vektor lokal. Tidak memerlukan aset atau jaringan.
class _Dompet extends StatelessWidget {
  const _Dompet();
  @override
  Widget build(BuildContext context) {
    Widget kartu(double sudut, Color warna) => Transform.rotate(
      angle: sudut,
      child: Container(
        width: 118,
        height: 72,
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white54, width: 2),
        ),
      ),
    );
    return SizedBox(
      width: 224,
      height: 184,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: .42),
            ),
          ),
          Positioned(top: 31, left: 48, child: kartu(-.31, SoftGlass.green)),
          Positioned(top: 42, left: 59, child: kartu(.12, SoftGlass.lime)),
          Positioned(
            top: 64,
            child: Transform.rotate(
              angle: -.08,
              child: Container(
                width: 153,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(23),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF219574), SoftGlass.emerald],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: SoftGlass.emerald.withValues(alpha: .16),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: 54,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: SoftGlass.mint,
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(20),
                      ),
                    ),
                    child: const Icon(
                      Icons.circle,
                      size: 12,
                      color: SoftGlass.emerald,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 15,
            right: 22,
            child: Transform.rotate(
              angle: .18,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD66D),
                  shape: BoxShape.circle,
                  border: Border.all(width: 4, color: const Color(0xFFFFECB1)),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Rp',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF935400),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 8,
            top: 40,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFFE9AA27),
              size: 27,
            ),
          ),
          const Positioned(
            right: 7,
            bottom: 31,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFFE9AA27),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
