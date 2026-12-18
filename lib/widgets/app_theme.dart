import 'package:flutter/material.dart';

/// Palet warna runtime. Bisa ganti terang/gelap.
class AppColors {
  AppColors._();

  static bool _dark = true;

  static bool get isDark => _dark;
  static set isDark(bool v) => _dark = v;

  // Aksen
  static Color get primary =>
      _dark ? const Color(0xFF3B82F6) : const Color(0xFF0B7F72);
  static Color get primaryDark =>
      _dark ? const Color(0xFF93C5FD) : const Color(0xFF08635A);
  static Color get primarySoft =>
      _dark ? const Color(0xFF16243D) : const Color(0xFFE3F4F0);
  static Color get primaryTint =>
      _dark ? const Color(0xFF111B2E) : const Color(0xFFF0F9F7);
  static Color get checkbox =>
      _dark ? const Color(0xFF4B5563) : const Color(0xFF9DB1AA);

  // Latar
  static Color get background =>
      _dark ? const Color(0xFF0A0C10) : const Color(0xFFF6F9F8);
  static Color get surface =>
      _dark ? const Color(0xFF12161D) : Colors.white;
  static Color get surfaceElevated =>
      _dark ? const Color(0xFF1A1F28) : Colors.white;

  // Teks
  static Color get text =>
      _dark ? const Color(0xFFE6EAF0) : const Color(0xFF10201D);
  static Color get textSecondary =>
      _dark ? const Color(0xFF8B95A5) : const Color(0xFF475A55);
  static Color get textMuted =>
      _dark ? const Color(0xFF5A6373) : const Color(0xFF6B7D77);

  // Garis
  static Color get border =>
      _dark ? const Color(0xFF1F2530) : const Color(0xFFE1EAE7);
  static Color get borderInput =>
      _dark ? const Color(0xFF2A3240) : const Color(0xFFC9D8D3);
  static Color get chip =>
      _dark ? const Color(0xFF1A1F28) : const Color(0xFFE4ECE9);

  // Status
  static Color get success =>
      _dark ? const Color(0xFF34D399) : const Color(0xFF0B5A2E);
  static Color get successSoft =>
      _dark ? const Color(0xFF0F2A22) : const Color(0xFFE3F5EA);
  static Color get warning =>
      _dark ? const Color(0xFFFBBF24) : const Color(0xFF92400E);
  static Color get warningSoft =>
      _dark ? const Color(0xFF2E2410) : const Color(0xFFFEF3C7);
  static Color get danger =>
      _dark ? const Color(0xFFF87171) : const Color(0xFFB42318);
  static Color get dangerSoft =>
      _dark ? const Color(0xFF2E1515) : const Color(0xFFFDECEA);

  // Admin
  static Color get admin =>
      _dark ? const Color(0xFFE6EAF0) : const Color(0xFF10201D);
  static Color get adminBadge => const Color(0xFFFBBF24);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: b,
    ).copyWith(
      primary: AppColors.primary,
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primarySoft,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final aktif = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
            color: aktif ? AppColors.primaryDark : AppColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final aktif = states.contains(WidgetState.selected);
          return IconThemeData(
            color: aktif ? AppColors.primaryDark : AppColors.textMuted,
          );
        }),
      ),
      dividerTheme: DividerThemeData(color: AppColors.border, thickness: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Tombol utama (lebar penuh)
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withAlpha(120),
          disabledForegroundColor: Colors.white70,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(label),
                ],
              ),
      ),
    );
  }
}

/// Tombol kedua (surface berbingkai)
class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.text,
          side: BorderSide(color: AppColors.borderInput),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}

/// Kolom isian dengan label di atasnya.
class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final bool password;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final void Function(String)? onSubmitted;
  final int maxLines;

  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.icon,
    this.password = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onSubmitted,
    this.maxLines = 1,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _sembunyi = true;

  OutlineInputBorder _garis(Color warna, {double lebar = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: warna, width: lebar),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          obscureText: widget.password && _sembunyi,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          onFieldSubmitted: widget.onSubmitted,
          maxLines: widget.password ? 1 : widget.maxLines,
          style: TextStyle(fontSize: 16, color: AppColors.text),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(color: AppColors.textMuted),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            prefixIcon: widget.icon == null
                ? null
                : Icon(widget.icon, size: 20, color: AppColors.textMuted),
            border: _garis(AppColors.borderInput),
            enabledBorder: _garis(AppColors.borderInput),
            focusedBorder: _garis(AppColors.primary, lebar: 2),
            errorBorder: _garis(AppColors.danger),
            focusedErrorBorder: _garis(AppColors.danger, lebar: 2),
            suffixIcon: widget.password
                ? IconButton(
                    tooltip: _sembunyi
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    icon: Icon(
                      _sembunyi
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => setState(() => _sembunyi = !_sembunyi),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Kartu surface berbingkai tipis.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Container(
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: radius,
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Pesan singkat di bawah layar
void showSnack(BuildContext context, String pesan, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: error ? AppColors.danger : AppColors.surfaceElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}

/// Warna teks untuk label tingkat kemungkinan
Color warnaLabel(String? label) {
  switch (label) {
    case 'Tinggi':
      return AppColors.danger;
    case 'Sedang':
      return AppColors.warning;
    default:
      return AppColors.success;
  }
}

/// Warna latar lembut untuk label tingkat kemungkinan
Color warnaLabelSoft(String? label) {
  switch (label) {
    case 'Tinggi':
      return AppColors.dangerSoft;
    case 'Sedang':
      return AppColors.warningSoft;
    default:
      return AppColors.successSoft;
  }
}

/// Mengubah nama ikon dari database jadi ikon Flutter
IconData ikonKategori(String ikon) {
  switch (ikon) {
    case 'power':
      return Icons.power_settings_new;
    case 'monitor':
      return Icons.desktop_windows_outlined;
    case 'beep':
      return Icons.volume_up_outlined;
    case 'lambat':
      return Icons.speed;
    case 'windows':
      return Icons.window_outlined;
    case 'aplikasi':
      return Icons.apps_outlined;
    case 'virus':
      return Icons.bug_report_outlined;
    case 'driver':
      return Icons.settings_input_component_outlined;
    case 'restart':
      return Icons.local_fire_department_outlined;
    case 'harddisk':
      return Icons.storage_outlined;
    case 'keyboard':
      return Icons.keyboard_outlined;
    case 'jaringan':
      return Icons.lan_outlined;
    default:
      return Icons.computer_outlined;
  }
}