import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  // Controllers
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();
  final _locationController = TextEditingController();
  final _jobTypeController = TextEditingController();
  final _healthController = TextEditingController();
  final _bioController = TextEditingController();

  bool _loading = true;

  // Images
  String? _remoteProfileImageUrl; // from backend
  Uint8List? _pickedBytes; // preview for both Web + Mobile
  XFile? _pickedFile; // original file for mobile upload path

  // Completion
  int _completion = 0;

  // Animation
  late final AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _loadProfile();
    _loadCompletion();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    _jobTypeController.dispose();
    _healthController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // ========= Data =========
  Future<void> _loadProfile() async {
    final result = await _authService.getProfile();

    if (!mounted) return;

    if (result["success"] == true) {
      final profile = result["data"];
      setState(() {
        _usernameController.text = profile["username"] ?? "";
        _emailController.text = profile["email"] ?? "";
        _ageController.text = (profile["age"] ?? "").toString();
        _locationController.text = profile["location"] ?? "";
        _jobTypeController.text = profile["job_type"] ?? "";
        _healthController.text = profile["health_conditions"] ?? "";
        _bioController.text = profile["bio"] ?? "";
        _remoteProfileImageUrl = profile["profile_picture"];
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load profile: ${result["error"]}")),
      );
    }
  }

  Future<void> _loadCompletion() async {
    final result = await _authService.getProfileCompletion();
    if (!mounted) return;
    if (result["success"] == true) {
      setState(() => _completion = result["data"]["completion"]);
    }
  }

  // ========= Image picking & upload (Web + Mobile) =========
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    setState(() {
      _pickedFile = picked;
      _pickedBytes = bytes; // for preview everywhere
    });

    // Upload
    Map<String, dynamic> result;
    if (kIsWeb) {
      result = await _authService.uploadProfilePicture(
        "",
        bytes: bytes,
        filename: picked.name,
      );
    } else {
      // Mobile: use file path (still preview with bytes)
      result = await _authService.uploadProfilePicture(picked.path);
    }

    if (!mounted) return;

    if (result["success"] == true) {
      setState(() {
        // Prefer the backend’s final URL (in case it processes/renames)
        _remoteProfileImageUrl = result["data"]["profile_picture"];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile picture updated")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: ${result["error"]}")),
      );
    }
  }

  Future<void> _showChangePasswordDialog() async {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) {
        return _GlassDialog(
          title: "Change Password",
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _NeoTextField(controller: oldCtrl, label: "Old Password", obscure: true),
              const SizedBox(height: 12),
              _NeoTextField(controller: newCtrl, label: "New Password", obscure: true),
              const SizedBox(height: 12),
              _NeoTextField(controller: confirmCtrl, label: "Confirm Password", obscure: true),
            ],
          ),
          onPrimary: () async {
            final result = await _authService.changePassword(
              oldCtrl.text,
              newCtrl.text,
              confirmCtrl.text,
            );
            if (!mounted) return;
            Navigator.pop(ctx);
            if (result["success"] == true) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Password changed successfully")),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Failed: ${result["error"]}")),
              );
            }
          },
          primaryText: "Save",
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final result = await _authService.updateProfile({
      "username": _usernameController.text,
      "email": _emailController.text,
      "age": int.tryParse(_ageController.text),
      "location": _locationController.text,
      "job_type": _jobTypeController.text,
      "health_conditions": _healthController.text,
      "bio": _bioController.text,
    });

    if (!mounted) return;

    if (result["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: ${result["error"] ?? "unknown error"}")),
      );
    }
  }

  // ========= UI =========
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _authService.logout();
              if (!mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Gradient background
          const _NeonGradientBackground(),
          // Particles (subtle)
          const _SoftParticles(),
          // Content
          _loading
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Header Card with avatar
                          _GlassCard(
                            padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                            child: Column(
                              children: [
                                _AvatarGlow(
                                  controller: _glowCtrl,
                                  child: _buildAvatarStack(),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _usernameController.text.isEmpty
                                      ? "Your Username"
                                      : _usernameController.text,
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    shadows: const [
                                      Shadow(blurRadius: 12, color: Colors.black54)
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _emailController.text.isEmpty
                                      ? "email@domain.com"
                                      : _emailController.text,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _CompletionRing(percent: _completion),
                                const SizedBox(height: 8),
                                Text(
                                  "Profile Completion: $_completion%",
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Account info
                          _GlassCard(
                            child: Column(
                              children: [
                                _NeoTextField(
                                  controller: _usernameController,
                                  label: "Username",
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty) ? "Enter a username" : null,
                                ),
                                const SizedBox(height: 12),
                                _NeoTextField(
                                  controller: _emailController,
                                  label: "Email",
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty) ? "Enter an email" : null,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Details
                          _GlassCard(
                            child: Column(
                              children: [
                                _NeoTextField(
                                  controller: _ageController,
                                  label: "Age",
                                  keyboardType: TextInputType.number,
                                ),
                                const SizedBox(height: 12),
                                _NeoTextField(
                                  controller: _jobTypeController,
                                  label: "Job Type",
                                ),
                                const SizedBox(height: 12),
                                _NeoTextField(
                                  controller: _locationController,
                                  label: "Location",
                                  icon: Icons.location_on_outlined,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Health + Bio
                          _GlassCard(
                            child: Column(
                              children: [
                                _NeoTextField(
                                  controller: _healthController,
                                  label: "Health Conditions",
                                ),
                                const SizedBox(height: 12),
                                _NeoTextField(
                                  controller: _bioController,
                                  label: "Bio",
                                  maxLines: 3,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Security
                          _GlassCard(
                            child: Row(
                              children: [
                                const Icon(Icons.lock_outline, color: Colors.white70),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    "Update your password",
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                _NeonButton(
                                  onPressed: _showChangePasswordDialog,
                                  text: "Change",
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Save
                          SizedBox(
                            width: double.infinity,
                            child: _NeonButton(
                              onPressed: _saveProfile,
                              text: "Save Changes",
                              large: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildAvatarStack() {
    ImageProvider? provider;

    if (_pickedBytes != null) {
      provider = MemoryImage(_pickedBytes!);
    } else if (_remoteProfileImageUrl != null &&
        _remoteProfileImageUrl!.isNotEmpty) {
      provider = NetworkImage(_remoteProfileImageUrl!);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const SweepGradient(
              colors: [
                Color(0xFF6EE7F9),
                Color(0xFFA78BFA),
                Color(0xFFF472B6),
                Color(0xFF6EE7F9),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.35),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 52,
            backgroundColor: Colors.black.withOpacity(0.2),
            child: CircleAvatar(
              radius: 48,
              backgroundImage: provider,
              child: provider == null
                  ? const Icon(Icons.person, size: 48, color: Colors.white70)
                  : null,
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Tooltip(
            message: "Change profile picture",
            child: InkWell(
              onTap: _pickImage,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFFEC4899)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFEC4899).withOpacity(0.5),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 18),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

//
// ======= Reusable themed widgets =======
//

class _NeonGradientBackground extends StatelessWidget {
  const _NeonGradientBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-1.0, -1.0),
          end: Alignment(1.0, 1.0),
          colors: [
            Color(0xFF0F172A), // slate-900
            Color(0xFF111827), // gray-900
            Color(0xFF1F1147), // deep purple tint
          ],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.4, -0.8),
            radius: 1.2,
            colors: [
              const Color(0xFF60A5FA).withOpacity(0.20),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class _SoftParticles extends StatelessWidget {
  const _SoftParticles();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          _glowDot(const Offset(120, 180), const Color(0xFF60A5FA)),
          _glowDot(const Offset(280, 420), const Color(0xFFF472B6)),
          _glowDot(const Offset(40, 620), const Color(0xFFA78BFA)),
        ],
      ),
    );
  }

  Widget _glowDot(Offset pos, Color color) {
    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.12),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.18), blurRadius: 64, spreadRadius: 16),
          ],
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _GlassCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _NeonButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final bool large;

  const _NeonButton({
    required this.onPressed,
    required this.text,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ButtonStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 22, vertical: large ? 18 : 12),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          return Colors.transparent;
        }),
        shadowColor: const WidgetStatePropertyAll(Color(0xFFEC4899)),
        elevation: const WidgetStatePropertyAll(0),
      ),
      onPressed: onPressed,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFFEC4899)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55EC4899),
              blurRadius: 18,
              spreadRadius: 1,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: large ? 18 : 12),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              fontSize: large ? 16 : 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _NeoTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool obscure;
  final IconData? icon;
  final String? Function(String?)? validator;

  const _NeoTextField({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.maxLines = 1,
    this.obscure = false,
    this.icon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: icon != null
            ? Icon(icon, color: Colors.white70)
            : null,
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF8B5CF6)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}

class _CompletionRing extends StatelessWidget {
  final int percent;
  const _CompletionRing({required this.percent});

  @override
  Widget build(BuildContext context) {
    final target = (percent.clamp(0, 100)) / 100.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: 96,
          height: 96,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: value,
                strokeWidth: 10,
                backgroundColor: Colors.white.withOpacity(0.12),
                valueColor: const AlwaysStoppedAnimation(Color(0xFF60A5FA)),
              ),
              Text(
                "${(value * 100).round()}%",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AvatarGlow extends StatelessWidget {
  final Widget child;
  final AnimationController controller;

  const _AvatarGlow({required this.child, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final t = controller.value;
        final blur = 16 + (t * 16);
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withOpacity(0.35 + t * 0.2),
                blurRadius: blur,
                spreadRadius: 1 + t * 2,
              ),
              BoxShadow(
                color: const Color(0xFFEC4899).withOpacity(0.28 + (1 - t) * 0.2),
                blurRadius: blur * 0.9,
                spreadRadius: 1,
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

class _GlassDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final VoidCallback onPrimary;
  final String primaryText;

  const _GlassDialog({
    required this.title,
    required this.content,
    required this.onPrimary,
    required this.primaryText,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: _GlassCard(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                )),
            const SizedBox(height: 12),
            content,
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: _NeonButton(onPressed: onPrimary, text: primaryText),
            ),
          ],
        ),
      ),
    );
  }
}
