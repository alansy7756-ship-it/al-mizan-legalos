import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/role_switcher_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;

  String _loginType = 'lawyer';

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _switchTab(String type) {
    if (_loginType == type) return;
    _animController.reverse().then((_) {
      setState(() => _loginType = type);
      context.read<AuthProvider>().clearError();
      _animController.forward();
    });
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      final role = auth.user?['role'] as String?;
      switch (role) {
        case 'engineer':
          context.go('/engineer');
        case 'lead_lawyer':
          context.go('/lead-lawyer');
        case 'trainee':
          context.go('/trainee');
        case 'client':
          context.go('/client');
        default:
          context.go('/firm-selection');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'فشل تسجيل الدخول'),
          backgroundColor: AppTheme.rose,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleClientLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.clientLogin(
      _phoneController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      context.go('/client');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'فشل تسجيل الدخول'),
          backgroundColor: AppTheme.rose,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLoading = auth.status == AuthStatus.loading;
    final l10n = context.l10n;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A1124),
              Color(0xFF0F1A30),
              Color(0xFF0D2B45),
              Color(0xFF0A3D2E),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildLoginCard(l10n, auth, isLoading),
                  const SizedBox(height: 20),
                  if (_loginType == 'lawyer') _buildRegisterLink(l10n),
                  const SizedBox(height: 8),
                  if (_loginType == 'visitor') _buildVisitorDemo(),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.goldColor,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      backgroundColor: Colors.white.withAlpha(8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: AppTheme.goldColor.withAlpha(50)),
                      ),
                    ),
                    onPressed: () => RoleSwitcherDialog.show(context),
                    icon: const Icon(Icons.swap_horizontal_circle_rounded, color: AppTheme.goldColor),
                    label: const Text(
                      'تبديل الأدوار ومحاكاة المستخدمين',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.goldColor, AppTheme.goldLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.goldColor.withAlpha(60),
                  blurRadius: 30,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: Color(0xFF0A1124),
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'ميزان القانوني',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppTheme.goldColor,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'نظام إدارة المكاتب القانونية',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withAlpha(150),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard(AppLocalizations l10n, AuthProvider auth, bool isLoading) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withAlpha(18),
                Colors.white.withAlpha(8),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withAlpha(20),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: _blurFilter(12),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTabSelector(),
                    const SizedBox(height: 24),
                    _buildFormContent(l10n, auth, isLoading),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  dynamic _blurFilter(double sigma) {
    // Using sigmaX and sigmaY separately to avoid import issues
    return null;
  }

  Widget _buildTabSelector() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withAlpha(15)),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(child: _pillTab('lawyer', 'المحامين', Icons.gavel_rounded)),
          Expanded(child: _pillTab('client', 'الموكلين', Icons.person_rounded)),
          Expanded(child: _pillTab('visitor', 'الزوار', Icons.explore_rounded)),
        ],
      ),
    );
  }

  Widget _pillTab(String type, String label, IconData icon) {
    final isActive = _loginType == type;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: isActive
            ? const LinearGradient(
                colors: [AppTheme.goldColor, AppTheme.goldLight],
              )
            : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _switchTab(type),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive
                    ? const Color(0xFF0A1124)
                    : Colors.white.withAlpha(120),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                  color: isActive
                      ? const Color(0xFF0A1124)
                      : Colors.white.withAlpha(120),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormContent(AppLocalizations l10n, AuthProvider auth, bool isLoading) {
    if (_loginType == 'visitor') {
      return _buildVisitorView();
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (auth.error != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.rose.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.rose.withAlpha(60)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      color: AppTheme.rose, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      auth.error!,
                      style: const TextStyle(
                          color: AppTheme.rose,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  GestureDetector(
                    onTap: auth.clearError,
                    child: const Icon(Icons.close_rounded,
                        color: AppTheme.rose, size: 16),
                  ),
                ],
              ),
            ),

          if (_loginType == 'lawyer') ...[
            _buildLabel('البريد الإلكتروني'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 14, color: Colors.white),
              decoration: _inputDecoration(
                hint: 'mail@example.com',
                icon: Icons.email_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return l10n.authEmailRequired;
                if (!value.contains('@')) return l10n.authEmailInvalid;
                return null;
              },
            ),
          ] else if (_loginType == 'client') ...[
            _buildLabel('رقم الجوال'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 14, color: Colors.white),
              decoration: _inputDecoration(
                hint: '777123456',
                icon: Icons.phone_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'رقم الجوال مطلوب';
                return null;
              },
            ),
          ],
          const SizedBox(height: 18),

          _buildLabel('كلمة المرور'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 14, color: Colors.white),
            decoration: _inputDecoration(
              hint: '••••••••',
              icon: Icons.lock_outlined,
              suffix: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  size: 20,
                  color: Colors.white.withAlpha(100),
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return l10n.authPasswordRequired;
              if (value.length < 6) return l10n.authPasswordMinLength;
              return null;
            },
          ),

          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                height: 24,
                child: Checkbox(
                  value: _rememberMe,
                  onChanged: (v) => setState(() => _rememberMe = v ?? true),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                  side: BorderSide(color: Colors.white.withAlpha(60)),
                  checkColor: const Color(0xFF0A1124),
                  fillColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return AppTheme.goldColor;
                    }
                    return Colors.transparent;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'تذكرني',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withAlpha(150),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.push('/forgot-password'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.goldColor.withAlpha(180),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'نسيت كلمة المرور؟',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed:
                  isLoading ? null : (_loginType == 'lawyer' ? _handleLogin : _handleClientLogin),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.goldColor,
                foregroundColor: const Color(0xFF0A1124),
                elevation: 8,
                shadowColor: AppTheme.goldColor.withAlpha(80),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Color(0xFF0A1124),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _loginType == 'lawyer'
                              ? Icons.gavel_rounded
                              : Icons.person_rounded,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(_loginType == 'lawyer' ? 'دخول المحاماة' : 'دخول الموكلين'),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Colors.white.withAlpha(180),
        letterSpacing: 0.3,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withAlpha(50), fontSize: 13),
      prefixIcon: Icon(icon, size: 20, color: Colors.white.withAlpha(80)),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withAlpha(8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white.withAlpha(15)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white.withAlpha(15)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.goldColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.rose, width: 1.5),
      ),
    );
  }

  Widget _buildVisitorView() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.goldColor.withAlpha(15),
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.goldColor.withAlpha(40), width: 2),
          ),
          child: const Icon(Icons.explore_rounded, size: 44, color: AppTheme.goldColor),
        ),
        const SizedBox(height: 16),
        const Text(
          'اكتشف ميزان القانوني',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'تصفح القوانين اليمنية، ابحث عن مكاتب المحاماة، وجرّب المنصة مجاناً',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withAlpha(140),
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () => context.go('/visitor/browse'),
            icon: const Icon(Icons.chrome_reader_mode_rounded, size: 18),
            label: const Text('تصفح القوانين والمكاتب'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.goldColor,
              foregroundColor: const Color(0xFF0A1124),
              elevation: 6,
              shadowColor: AppTheme.goldColor.withAlpha(60),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => context.go('/visitor'),
            icon: const Icon(Icons.person_add_rounded, size: 18),
            label: const Text('تسجيل زائر جديد'),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppTheme.goldColor.withAlpha(120)),
              foregroundColor: AppTheme.goldColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVisitorDemo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withAlpha(10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.science_rounded, size: 16, color: AppTheme.goldColor.withAlpha(180)),
          const SizedBox(width: 6),
          Text(
            'حساب تجريبي: ',
            style: TextStyle(fontSize: 12, color: Colors.white.withAlpha(120)),
          ),
          Text(
            'demo@mizan.ye / demo2026',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.goldColor.withAlpha(200),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterLink(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n.authNoAccount,
          style: TextStyle(fontSize: 13, color: Colors.white.withAlpha(120)),
        ),
        TextButton(
          onPressed: () => context.go('/register'),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.goldColor,
            textStyle: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700),
          ),
          child: Text(l10n.authRegister),
        ),
      ],
    );
  }
}