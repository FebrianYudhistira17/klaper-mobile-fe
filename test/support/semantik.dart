import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Semua `SemanticsData` di pohon saat ini, akar ke daun. Yang dibaca
/// pembaca layar persis data ini — bukan parameter widget.
///
/// Akarnya diambil dari `RenderView` milik binding, bukan
/// `WidgetsBinding.pipelineOwner` (deprecated) dan bukan
/// `rootPipelineOwner` — yang terakhir tidak punya `semanticsOwner` di arsitektur
/// multi-view, dan daftar kosong akan membuat audit "lolos" tanpa mengukur apa
/// pun. Karena itu pohon yang tidak ditemukan adalah error, bukan nol temuan.
///
/// Pemanggil wajib menyalakan semantik lebih dulu (`tester.ensureSemantics()`)
/// dan memastikan sudah ada frame sesudahnya.
List<SemanticsData> pohonSemantik() {
  final hasil = <SemanticsData>[];
  for (final view in WidgetsBinding.instance.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root == null) {
      continue;
    }
    void jalan(SemanticsNode node) {
      hasil.add(node.getSemanticsData());
      node.visitChildren((child) {
        jalan(child);
        return true;
      });
    }

    jalan(root);
  }
  if (hasil.isEmpty) {
    throw StateError(
      'pohon semantik tidak ditemukan — `ensureSemantics()` aktif dan '
      'layout sudah di-flush? Audit tidak boleh lolos karena nol node.',
    );
  }
  return hasil;
}
