// View: latar bersama untuk halaman selain Beranda.
import 'package:flutter/material.dart';

import 'soft_glass.dart';

class LatarGradien extends StatelessWidget {
  final Widget child;
  const LatarGradien({super.key, required this.child});
  @override
  Widget build(BuildContext context) =>
      GlassBackground(light: true, child: SafeArea(child: child));
}
