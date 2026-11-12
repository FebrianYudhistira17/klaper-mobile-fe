import 'package:flutter/material.dart';

import '../tokens/spacing.dart';
import '../tokens/typography.dart';

/// App bar — DESIGN.md §7 "App bar 64dp".
///
/// Dua baris seperti spesimen: judul layar di atas, satu baris meta di bawah
/// (jumlah siswa · TA · semester). Tingginya tetap 64dp — teks kedua masuk ke
/// dalam, bukan menambah tinggi, karena §7 menyebut satu angka.
class KlapperAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KlapperAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.bottom,
  });

  final String title;

  /// Meta layar — bukan h1. Judul halaman kerja tetap satu `h1` di badan
  /// (`KlapperPageHeading`, §3 "tepat satu h1 per layar").
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;

  /// [KlapperTabs] biasanya di sini; tinggi tab ditambahkan ke [preferredSize].
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(
    KlapperSpacing.appBarHeight + (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      leading: leading,
      automaticallyImplyLeading: leading != null,
      actions: actions,
      bottom: bottom,
      // §3 menuntut tepat satu `h1` per layar kerja dan ia tinggal di badan
      // (`KlapperPageHeading`); Material menandai judul app bar sebagai header
      // + namesRoute, jadi penanda itu dilepas di sini.
      excludeHeaderSemantics: true,
      // Judul + meta sebagai satu blok kiri, tanpa mengubah toolbarHeight
      // theme (§10: nilai geometri tinggal di token).
      title: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.appBarTheme.titleTextStyle,
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KlapperTypography.appBarSubtitle.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      titleSpacing: leading == null
          ? KlapperSpacing.s16
          : KlapperSpacing.appBarTitleGap,
    );
  }
}

/// Tombol navigasi ikon-saja di app bar — target 48dp, plate + hairline
/// seperti spesimen (§6 "ikon-tombol"). Dinamai `KlapperIconButton` di
/// komponen form; versi app bar ini hanya bungkus `IconButton` agar layar
/// tidak mengulang ukuran.
class KlapperAppBarAction extends StatelessWidget {
  const KlapperAppBarAction({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });

  final IconData icon;

  /// §5: tooltip pada tombol ikon WAJIB sama dengan label semantiknya.
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    icon: Icon(icon),
    tooltip: tooltip,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(KlapperSpacing.touchTarget),
    ),
  );
}
