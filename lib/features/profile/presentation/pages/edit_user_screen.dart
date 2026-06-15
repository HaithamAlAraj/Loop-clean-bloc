import '../../../../core/common/cubit/app_user_cubit.dart';
import '../../../../core/themes/color_palette.dart';
import '../state_management/profile_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditUserScreen extends StatefulWidget {
  const EditUserScreen({super.key});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final formKey = GlobalKey<FormState>();
  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late String gender;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppUserCubit>().currentUser;
    firstNameController = TextEditingController(text: user?.firstName ?? '');
    lastNameController = TextEditingController(text: user?.lastName ?? '');
    emailController = TextEditingController(text: user?.email ?? '');
    phoneController = TextEditingController(text: user?.phoneNumber ?? '');
    gender = normalizeGender(user?.gender);
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  String normalizeGender(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'm':
      case 'male':
        return 'M';
      case 'f':
      case 'female':
        return 'F';
      case 'unknown':
      case 'other':
      case 'prefer not to say':
      case '':
        return 'Unknown';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) =>
          previous is ProfileLoading && current is ProfileSuccess,
      listener: (context, state) {
        if (state is ProfileSuccess && state.user != null) {
          context.read<AppUserCubit>().setUser(state.user!);
        }
      },
      builder: (context, profileState) => Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profile'),
          centerTitle: true,
          backgroundColor: ColorPalette.primary,
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  _buildTextField(
                    controller: firstNameController,
                    label: 'First name',
                    icon: Icons.badge_outlined,
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: lastNameController,
                    label: 'Last name',
                    icon: Icons.perm_identity,
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: emailController,
                    label: 'Email',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      return value.contains('@')
                          ? null
                          : 'Enter a valid email';
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: phoneController,
                    label: 'Phone number',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (value) =>
                        value == null || value.trim().length < 6
                        ? 'Enter a valid number'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: gender,
                    decoration: _inputDecoration('Gender', Icons.wc),
                    items: const [
                      DropdownMenuItem(value: 'M', child: Text('Male')),
                      DropdownMenuItem(value: 'F', child: Text('Female')),
                      DropdownMenuItem(
                        value: 'Unknown',
                        child: Text('Prefer not to say'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => gender = value);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        final normalized = normalizeGender(gender);
                        final genderForApi = normalized == 'M'
                            ? 'Male'
                            : normalized == 'F'
                            ? 'Female'
                            : null;
                        final currentUser =
                            context.read<AppUserCubit>().currentUser;
                        context.read<ProfileBloc>().add(
                          SaveProfile(
                            id: currentUser?.id ?? '',
                            firstName: firstNameController.text.trim(),
                            lastName: lastNameController.text.trim(),
                            email: currentUser?.email ?? '',
                            phone: phoneController.text.trim(),
                            gender: genderForApi,
                            profileImageUrl:
                                currentUser?.profileImageUrl,
                            points: currentUser?.points ?? 0,
                            evaluatedValue:
                                currentUser?.evaluatedValue ?? 0,
                            minRedemptionThreshold:
                                currentUser?.minRedemptionThreshold ?? 0,
                          ),
                        );
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save changes'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorPalette.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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

  TextFormField _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      decoration: _inputDecoration(label, icon),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: ColorPalette.primary),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ColorPalette.primary, width: 1.4),
      ),
    );
  }
}
