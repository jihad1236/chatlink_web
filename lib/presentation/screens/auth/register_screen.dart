import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../main_navigation_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController();
  final _bioController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _selectedGender;
  String? _selectedLocation;

  static const List<String> _cities = [
    'Delhi',
    'Mumbai',
    'Bengaluru',
    'Pune',
    'Hyderabad',
    'Goa',
    'Kolkata',
    'Jaipur',
  ];

  static const List<String> _availableInterests = [
    'Travel',
    'Music',
    'Coffee',
    'Reading',
    'Fitness',
    'Cooking',
    'Photography',
    'Art',
    'Movies',
  ];

  final Set<String> _selectedInterests = {};

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final wallet = context.read<WalletProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final success = await auth.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      age: int.tryParse(_ageController.text) ?? 18,
      gender: _selectedGender ?? 'Female',
      location: _selectedLocation ?? 'Delhi',
      bio: _bioController.text.trim(),
      tags: _selectedInterests.toList(growable: false),
    );
    if (!mounted) return;
    if (success) {
      await wallet.awardSignupBonus();
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            '🎉 Welcome to HeartLink! 500 Bonus Points credited to your Wallet!',
          ),
          backgroundColor: AppConstants.primaryPink,
          duration: Duration(seconds: 4),
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Could not create account. Please try again.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fieldFill = isDark
        ? const Color(0xFF1F142D)
        : const Color(0xFFF3F4F6);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: WebContentWrapper(
        maxWidth: 480,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/HeartLink Neon Glossy Emblem (1).png',
                      height: 88,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'Join HeartLink Verified Community',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      'A safe, respectful & private space to connect.',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? Colors.white60
                            : AppConstants.textDarkSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Name
                  TextFormField(
                    controller: _nameController,
                    autofillHints: const [],
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'Enter your full name',
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: AppConstants.primaryPink,
                      ),
                      filled: true,
                      fillColor: fieldFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 14),

                  // Age & Gender Row
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Age (18+)',
                            prefixIcon: const Icon(
                              Icons.cake_outlined,
                              color: AppConstants.primaryPink,
                            ),
                            filled: true,
                            fillColor: fieldFill,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          validator: (v) {
                            final age = int.tryParse(v ?? '');
                            if (age == null || age < 18) return 'Must be 18+';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedGender,
                          isExpanded: true,
                          hint: const Text('Select'),
                          decoration: InputDecoration(
                            labelText: 'Gender',
                            prefixIcon: const Icon(
                              Icons.transgender,
                              color: AppConstants.primaryPink,
                            ),
                            filled: true,
                            fillColor: fieldFill,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          dropdownColor: isDark
                              ? const Color(0xFF1F142D)
                              : Colors.white,
                          items: const [
                            DropdownMenuItem(
                              value: 'Female',
                              child: Text('Female'),
                            ),
                            DropdownMenuItem(
                              value: 'Male',
                              child: Text('Male'),
                            ),
                            DropdownMenuItem(
                              value: 'Non-Binary',
                              child: Text('Non-Binary'),
                            ),
                          ],
                          validator: (v) =>
                              v == null ? 'Select gender' : null,
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedGender = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // City / Location
                  DropdownButtonFormField<String>(
                    initialValue: _selectedLocation,
                    isExpanded: true,
                    hint: const Text('Select your city'),
                    decoration: InputDecoration(
                      labelText: 'City / Location',
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        color: AppConstants.primaryPink,
                      ),
                      filled: true,
                      fillColor: fieldFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    dropdownColor: isDark
                        ? const Color(0xFF1F142D)
                        : Colors.white,
                    items: _cities
                        .map(
                          (city) =>
                              DropdownMenuItem(value: city, child: Text(city)),
                        )
                        .toList(growable: false),
                    validator: (v) => v == null ? 'Select your city' : null,
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedLocation = v);
                    },
                  ),
                  const SizedBox(height: 14),

                  // Bio / About Me
                  TextFormField(
                    controller: _bioController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'About You (Bio)',
                      hintText: 'Share your vibe, hobbies, or what you are looking for...',
                      prefixIcon: const Icon(
                        Icons.edit_note_rounded,
                        color: AppConstants.primaryPink,
                      ),
                      filled: true,
                      fillColor: fieldFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Interests
                  const Text(
                    'Select Your Interests',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _availableInterests
                        .map((interest) {
                          final selected = _selectedInterests.contains(
                            interest,
                          );
                          return FilterChip(
                            label: Text(
                              interest,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : (isDark
                                          ? Colors.white70
                                          : Colors.black87),
                              ),
                            ),
                            selected: selected,
                            selectedColor: AppConstants.primaryPink,
                            backgroundColor: fieldFill,
                            checkmarkColor: Colors.white,
                            onSelected: (val) {
                              setState(() {
                                if (val) {
                                  _selectedInterests.add(interest);
                                } else if (_selectedInterests.length > 1) {
                                  _selectedInterests.remove(interest);
                                }
                              });
                            },
                          );
                        })
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 14),

                  // Email
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [],
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: AppConstants.primaryPink,
                      ),
                      filled: true,
                      fillColor: fieldFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Enter a valid email'
                        : null,
                  ),
                  const SizedBox(height: 14),

                  // Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    autofillHints: const [],
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'Create Password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppConstants.primaryPink,
                      ),
                      filled: true,
                      fillColor: fieldFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Must be at least 6 characters'
                        : null,
                  ),
                  const SizedBox(height: 24),

                  // Sign Up Button
                  Consumer<AuthProvider>(
                    builder: (context, auth, _) {
                      return Container(
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: AppConstants.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ElevatedButton(
                          onPressed: auth.isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: auth.isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  'Join HeartLink',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
