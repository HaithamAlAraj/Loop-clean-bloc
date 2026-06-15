import '../../../../core/common/cubit/app_user_cubit.dart';
import '../../../../core/themes/color_palette.dart';
import '../../../../core/config/app_routes.dart';
import '../state_management/auth_bloc.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/glow_blob.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import 'package:get/get.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late final Animation<double> fadeIn;
  late final Animation<Offset> slideUp;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final loginFormKey = GlobalKey<FormState>();
  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    fadeIn = CurvedAnimation(parent: controller, curve: Curves.easeOutCubic);
    slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic));
    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String? emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, state) => state is AuthSuccess,
      listener: (context, state) {
        final user = (state as AuthSuccess).user;
        context.read<AppUserCubit>().setUser(user);
        Get.offAllNamed(AppRoutes.dashboard);
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) => Scaffold(
          body: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.fromARGB(255, 15, 32, 39),
                      Color.fromARGB(255, 59, 107, 128),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: -40,
                left: -30,
                child: GlowBlob(
                  size: 50.w,
                  color: const Color(0xFF3A7BD5).withValues(alpha: 0.35),
                ),
              ),
              Positioned(
                bottom: -60,
                right: -40,
                child: GlowBlob(
                  size: 60.w,
                  color: const Color(0xFF00D2FF).withValues(alpha: 0.25),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 7.w),
                  child: FadeTransition(
                    opacity: fadeIn,
                    child: SlideTransition(
                      position: slideUp,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 30,
                              offset: Offset(0, 18),
                            ),
                          ],
                        ),
                        child: Form(
                          key: loginFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 6.w,
                                    backgroundColor: Color(0xFF0F2027),
                                    child: Icon(
                                      Icons.lock_outline,
                                      color: Colors.white,
                                      size: 6.w,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Expanded(
                                    child: Text(
                                      'Welcome',
                                      style: TextStyle(
                                        color: Color(0xFF0E1C24),
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Sign in with your email and password to continue.',
                                style: TextStyle(
                                  color: Color(0xFF516D7B),
                                  fontSize: 17.sp,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              CustomTextfield(
                                label: 'Email',
                                hint: 'name@example.com',
                                keyboardType: TextInputType.emailAddress,
                                prefixIcon: Icons.alternate_email,
                                controller: emailController,
                                validator: emailValidator,
                              ),
                              SizedBox(height: 2.h),
                              CustomTextfield(
                                label: 'Password',
                                hint: 'Your password',
                                obscureText: obscurePassword,
                                prefixIcon: Icons.lock_outline,
                                suffixIcon: GestureDetector(
                                  onTap: () => setState(
                                    () => obscurePassword = !obscurePassword,
                                  ),
                                  child: Icon(
                                    obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: const Color(0xFF607D8B),
                                  ),
                                ),
                                controller: passwordController,
                                validator: passwordValidator,
                              ),
                              SizedBox(height: 2.h),
                              RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    color: Color(0xFF516D7B),
                                    fontSize: 16.sp,
                                  ),
                                  children: [
                                    const TextSpan(
                                      text: 'Forgot your password? ',
                                    ),
                                    TextSpan(
                                      text: 'Click here',
                                      style: const TextStyle(
                                        color: Color(0xFF0F2027),
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          emailController.clear();
                                          passwordController.clear();
                                          Get.offAll(
                                            () => ForgotPasswordScreen(),
                                          );
                                        },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 3.h),
                              ElevatedButton(
                                onPressed: state is AuthLoading
                                    ? null
                                    : () {
                                        if (loginFormKey.currentState!
                                            .validate()) {
                                          context.read<AuthBloc>().add(
                                            LoginSubmitted(
                                              email: emailController.text,
                                              password: passwordController.text,
                                            ),
                                          );
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorPalette.primary,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: state is AuthLoading
                                    ? SizedBox(
                                        height: 7.w,
                                        width: 7.w,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        'Login',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                              SizedBox(height: 3.h),
                              Center(
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      color: Color(0xFF516D7B),
                                      fontSize: 16.sp,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'Do not have an account? ',
                                      ),
                                      TextSpan(
                                        text: 'Sign Up',
                                        style: const TextStyle(
                                          color: Color(0xFF0F2027),
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            emailController.clear();
                                            passwordController.clear();
                                            Get.offAll(() => SignupScreen());
                                          },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
