/// Peran pengguna (PRD §2.3, diringkas ux.md §4.1). Model domain lain —
/// persetujuan, temuan, audit — membutuhkannya, jadi ia tidak tinggal di
/// dalam satu fitur.
enum Peran { operatorTu, adminSekolah, superAdmin }

extension PeranX on Peran {
  /// Label glosarium PRD — dipakai apa adanya di UI, bukan diterjemahkan.
  String get label => switch (this) {
    Peran.operatorTu => 'OPERATOR_TU',
    Peran.adminSekolah => 'ADMIN_SEKOLAH',
    Peran.superAdmin => 'SUPER_ADMIN',
  };

  /// UX.md §11.1 — ADMIN_SEKOLAH tidak menerima NIK/KK; field tidak dirender.
  bool get dapatMelihatNik => this != Peran.adminSekolah;

  /// Satu-satunya peran yang menyetujui pengajuan (§5.5, §5.9).
  bool get bolehMenyetujui => this == Peran.superAdmin;
}
