import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const SmartMenuApp());
}

class SmartMenuColors {
  static const Color primaryGreen = Color(0xFF16F877);
  static const Color primaryTeal = Color(0xFF016F77);
  static const Color accentOrange = Color(0xFFFF8606);
  static const Color neutralGray = Color(0xFF7F7F7F);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color darkBackground = Color(0xFF0A0A0A);
  static const Color cardBackground = Color(0xFF1A1A1A);
  static const Color inputBackground = Color(0xFF2A2A2A);
}

class SmartMenuApp extends StatelessWidget {
  const SmartMenuApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return MaterialApp(
      title: 'SmartMenu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
        scaffoldBackgroundColor: SmartMenuColors.darkBackground,
        colorScheme: const ColorScheme.dark(
          primary: SmartMenuColors.primaryGreen,
          secondary: SmartMenuColors.primaryTeal,
          tertiary: SmartMenuColors.accentOrange,
          surface: SmartMenuColors.cardBackground,
          onPrimary: SmartMenuColors.black,
          onSecondary: SmartMenuColors.white,
          onSurface: SmartMenuColors.white,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _rememberMe = false;
  
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _performLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      setState(() => _isLoading = false);
      _showSuccessMessage();
    }
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: SmartMenuColors.primaryGreen),
            const SizedBox(width: 12),
            const Text('¡Bienvenido a SmartMenu!'),
          ],
        ),
        backgroundColor: SmartMenuColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: SmartMenuColors.primaryGreen.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Image.asset(
          'images/marca.jpg',
          width: 120,
          height: 120,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildCustomTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: SmartMenuColors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && !_isPasswordVisible,
        validator: validator,
        style: const TextStyle(
           color: SmartMenuColors.white,
           fontSize: 16,
         ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: SmartMenuColors.primaryGreen),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                    color: SmartMenuColors.neutralGray,
                  ),
                  onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                )
              : null,
          filled: true,
          fillColor: SmartMenuColors.inputBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: SmartMenuColors.neutralGray.withValues(alpha: 0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: SmartMenuColors.primaryGreen, width: 2),
          ),
          labelStyle: const TextStyle(color: SmartMenuColors.neutralGray),
          hintStyle: TextStyle(color: SmartMenuColors.neutralGray.withValues(alpha: 0.7)),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [SmartMenuColors.primaryGreen, SmartMenuColors.primaryTeal],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: SmartMenuColors.primaryGreen.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _performLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: SmartMenuColors.black,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Iniciar Sesión',
                 style: TextStyle(
                   fontSize: 18,
                   fontWeight: FontWeight.w600,
                   color: SmartMenuColors.black,
                 ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              SmartMenuColors.darkBackground,
              SmartMenuColors.cardBackground.withOpacity(0.8),
              SmartMenuColors.darkBackground,
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      
                      _buildLogo(),
                      
                      const SizedBox(height: 40),
                      
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [SmartMenuColors.primaryGreen, SmartMenuColors.primaryTeal],
                        ).createShader(bounds),
                        child: const Text(
                           'SmartMenu',
                           style: TextStyle(
                             fontSize: 36,
                             fontWeight: FontWeight.w700,
                             color: SmartMenuColors.white,
                           ),
                         ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      Text(
                         'Accede a tu cuenta',
                         style: TextStyle(
                           fontSize: 16,
                           color: SmartMenuColors.neutralGray.withOpacity(0.8),
                         ),
                       ),
                      
                      const SizedBox(height: 50),
                      
                      _buildCustomTextField(
                        controller: _emailController,
                        label: 'Email',
                        hint: 'Ingresa tu email',
                        icon: Icons.email_outlined,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return 'Email requerido';
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
                            return 'Email inválido';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 24),
                      
                      _buildCustomTextField(
                        controller: _passwordController,
                        label: 'Contraseña',
                        hint: 'Ingresa tu contraseña',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return 'Contraseña requerida';
                          if (value!.length < 6) return 'Mínimo 6 caracteres';
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 20),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: _rememberMe,
                                onChanged: (value) => setState(() => _rememberMe = value ?? false),
                                activeColor: SmartMenuColors.primaryGreen,
                                checkColor: SmartMenuColors.black,
                              ),
                              const Text(
                                 'Recordarme',
                                 style: TextStyle(
                                   color: SmartMenuColors.neutralGray,
                                 ),
                               ),
                            ],
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                               '¿Olvidaste tu contraseña?',
                               style: TextStyle(
                                 color: SmartMenuColors.accentOrange,
                                 fontWeight: FontWeight.w500,
                               ),
                             ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 40),
                      
                      _buildLoginButton(),
                      
                      const SizedBox(height: 30),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                             '¿No tienes cuenta? ',
                             style: TextStyle(
                               color: SmartMenuColors.neutralGray.withOpacity(0.8),
                             ),
                           ),
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                               'Regístrate',
                               style: TextStyle(
                                 color: SmartMenuColors.primaryGreen,
                                 fontWeight: FontWeight.w600,
                               ),
                             ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
