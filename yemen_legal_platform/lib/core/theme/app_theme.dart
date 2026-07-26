import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- Legacy & Core Palette (Backward Compatibility) ---
  static const Color primaryColor = Color(0xFF0F1A30);
  static const Color primaryDark = Color(0xFF0A1124);
  static const Color primaryDarker = Color(0xFF060A17);
  static const Color charcoal = Color(0xFF13192B);
  static const Color charcoalLight = Color(0xFF1B223D);
  static const Color surfaceDark = Color(0xFF080C1B);

  // --- Gold Accent ---
  static const Color goldColor = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFE5B83C);
  static const Color goldDark = Color(0xFFC5A028);

  // --- Extended Palette ---
  static const Color teal = Color(0xFF26A69A);
  static const Color emerald = Color(0xFF10B981);
  static const Color amber = Color(0xFFF59E0B);
  static const Color rose = Color(0xFFEF4444);
  static const Color steelBlue = Color(0xFF5C8DB8);

  // --- Glass / Frost Colors ---
  static Color glassLight = Colors.white.withAlpha(180);
  static Color glassDark = const Color(0xFF1A1A2E).withAlpha(200);
  static Color glassBorderLight = Colors.white.withAlpha(60);
  static Color glassBorderDark = Colors.white.withAlpha(15);

  // --- Animations ---
  static const Duration fastDuration = Duration(milliseconds: 200);
  static const Duration normalDuration = Duration(milliseconds: 350);
  static const Duration slowDuration = Duration(milliseconds: 600);
  static const Curve defaultCurve = Curves.easeInOutCubic;
  static const Curve bounceCurve = Curves.elasticOut;

  // --- Dark Luxury Tokens ---
  static const Color bgPrimary = Color(0xFF0A1124);
  static const Color bgSecondary = Color(0xFF101F42);
  static const Color surfaceCard = Color(0xCC1A2B4C);
  static const Color surfaceCardSolid = Color(0xFF1A2B4C);
  
  static const Color goldPrimary = Color(0xFFD4AF37);
  static const Color goldMuted = Color(0xFFC5A059);

  // Financial & Status Badges
  static const Color successGreen = Color(0xFF10B981);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color cardBorder = Color(0x22FFFFFF);

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFD4AF37), Color(0xFFFFDF00), Color(0xFFAA771C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color textHeading = Color(0xFFFFFFFF);
  static const Color textBody = Color(0xFFE0E6ED);
  static const Color textSubtitle = Color(0xFF8A99AD);
  static const Color goldBorder = Color(0x33D4AF37);

  static List<BoxShadow> get glassShadow => [
    const BoxShadow(
      color: Color(0x33000000),
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  static ThemeData get lightTheme => _buildTheme(Brightness.light);
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);
  static ThemeData get darkLuxuryTheme => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final Color bg = isDark ? bgPrimary : const Color(0xFFF0F2F5);
    final Color appBarBg = isDark ? primaryDarker : primaryColor;
    final Color cardBg = isDark ? surfaceCardSolid : Colors.white;
    final Color inputBg = isDark ? bgSecondary : Colors.grey[50]!;
    final Color borderColor = isDark ? goldBorder : Colors.grey[300]!;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: bg,
      colorScheme: isDark
          ? const ColorScheme.dark(
              primary: goldColor,
              secondary: goldLight,
              tertiary: teal,
              surface: surfaceCardSolid,
              onPrimary: primaryDark,
              onSecondary: primaryDark,
              error: rose,
            )
          : const ColorScheme.light(
              primary: primaryColor,
              secondary: goldColor,
              tertiary: teal,
              surface: Colors.white,
              onPrimary: Colors.white,
              onSecondary: primaryDark,
              error: rose,
            ),
      textTheme: GoogleFonts.tajawalTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: appBarBg,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: goldColor, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: rose, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        labelStyle: TextStyle(color: isDark ? goldColor : primaryColor, fontWeight: FontWeight.w600),
        hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey[400]),
        prefixIconColor: isDark ? goldColor : primaryColor,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: goldColor,
          foregroundColor: primaryDark,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w800, fontSize: 16),
          elevation: 4,
          shadowColor: goldColor.withAlpha(80),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: isDark ? 8 : 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: cardBg,
        shadowColor: isDark ? Colors.black54 : Colors.black12,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}

// --- Reusable UI Components ---

class GoldGradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool isLoading;

  const GoldGradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.goldGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.goldColor.withAlpha(60),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: isLoading ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryDark),
                  )
                else ...[
                  if (icon != null) ...[
                    Icon(icon, color: AppTheme.primaryDark, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    text,
                    style: const TextStyle(
                      color: AppTheme.primaryDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GlassmorphicCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  const GlassmorphicCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.goldBorder, width: 1),
        boxShadow: AppTheme.glassShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: padding ?? const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class DynamicPDFModal extends StatelessWidget {
  final String title;
  final String documentUrl;
  final VoidCallback onPrint;
  final VoidCallback onExport;

  const DynamicPDFModal({
    super.key,
    required this.title,
    required this.documentUrl,
    required this.onPrint,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.bgSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.goldBorder),
      ),
      child: Container(
        width: 600,
        height: 700,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textHeading)),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.textSubtitle),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(color: AppTheme.goldBorder),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.bgPrimary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.goldBorder),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.picture_as_pdf_rounded, size: 64, color: AppTheme.goldColor),
                      SizedBox(height: 12),
                      Text('معاينة المستند القانوني (PDF)', style: TextStyle(color: AppTheme.textBody, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onPrint,
                  icon: const Icon(Icons.print_rounded, size: 18),
                  label: const Text('طباعة'),
                  style: OutlinedButton.styleFrom(foregroundColor: AppTheme.goldColor, side: const BorderSide(color: AppTheme.goldBorder)),
                ),
                const SizedBox(width: 12),
                GoldGradientButton(
                  text: 'تصدير / تحميل',
                  icon: Icons.download_rounded,
                  onPressed: onExport,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
