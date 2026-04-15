import "dart:io";

import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:go_router/go_router.dart";
import "package:google_fonts/google_fonts.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:image_picker/image_picker.dart";

import "package:playbondhu/core/constants/app_constants.dart";
import "package:playbondhu/core/router/role_home_path.dart";
import "package:playbondhu/core/theme/app_theme.dart";
import "package:playbondhu/features/auth/domain/bd_phone.dart";
import "package:playbondhu/features/auth/domain/user_role.dart";
import "package:playbondhu/features/auth/presentation/providers/auth_notifier.dart";
import "package:playbondhu/features/auth/presentation/utils/auth_error_messages.dart";

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  UserRole _role = UserRole.player;
  File? _photoFile;
  bool _phoneLocked = false;
  bool _seededFields = false;

  void _seedFromSession() {
    if (_seededFields) return;
    _seededFields = true;
    final fbPhone = FirebaseAuth.instance.currentUser?.phoneNumber;
    final pending = ref.read(authNotifierProvider).pendingPhoneE164;
    if (fbPhone != null && fbPhone.isNotEmpty) {
      _phoneLocked = true;
      _phoneController.text = _displayLocalFromE164(fbPhone);
    } else if (pending != null && pending.isNotEmpty) {
      _phoneLocked = true;
      _phoneController.text = _displayLocalFromE164(pending);
    }
    final name = FirebaseAuth.instance.currentUser?.displayName;
    if (name != null && name.isNotEmpty) {
      _nameController.text = name;
    }
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email != null && email.isNotEmpty) {
      _emailController.text = email;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _seedFromSession();
  }

  String _displayLocalFromE164(String e164) {
    if (e164.startsWith(BdPhone.prefix)) {
      return e164.substring(BdPhone.prefix.length);
    }
    return e164.replaceAll(RegExp(r"\D"), "");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 88,
    );
    if (file != null) {
      setState(() => _photoFile = File(file.path));
    }
  }

  String? _validateName(String? v) {
    final t = v?.trim() ?? "";
    if (t.length < 2) return AppStrings.validationNameInvalid;
    return null;
  }

  String? _validateEmail(String? v) {
    final t = v?.trim() ?? "";
    if (t.isEmpty) return null;
    if (!RegExp(r"^[^@]+@[^@]+\.[^@]+$").hasMatch(t)) {
      return AppStrings.validationEmailInvalid;
    }
    return null;
  }

  String? _validatePhone() {
    if (_phoneLocked) return null;
    final e164 = BdPhone.tryParseToE164(_phoneController.text);
    if (e164 == null) return BdPhone.validationMessage();
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final phoneError = _validatePhone();
    if (phoneError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(phoneError),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.cardDark,
        ),
      );
      return;
    }

    final phoneE164 = _phoneLocked
        ? (FirebaseAuth.instance.currentUser?.phoneNumber ??
            ref.read(authNotifierProvider).pendingPhoneE164 ??
            "")
        : (BdPhone.tryParseToE164(_phoneController.text) ?? "");

    if (phoneE164.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(BdPhone.validationMessage()),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.cardDark,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    try {
      await ref.read(authNotifierProvider.notifier).completeRegistration(
            displayName: _nameController.text,
            phoneE164: phoneE164,
            role: _role,
            email: _emailController.text.trim().isEmpty
                ? null
                : _emailController.text.trim(),
            photoFile: _photoFile,
          );
      if (!mounted) return;
      context.go(homePathForRole(_role));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authErrorMessage(e)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.cardDark,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authNotifierProvider).isLoading;

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: Text(
          AppStrings.authRegisterTitle,
          style: GoogleFonts.syne(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppInsets.screen,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.authRegisterSubtitle,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    height: 1.45,
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: AppTheme.cardDark,
                        backgroundImage:
                            _photoFile != null ? FileImage(_photoFile!) : null,
                        child: _photoFile == null
                            ? Icon(
                                Icons.person_rounded,
                                size: 48,
                                color: Colors.white.withValues(alpha: 0.35),
                              )
                            : null,
                      ),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Material(
                          color: AppTheme.primaryGreen,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: loading ? null : _pickPhoto,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 18,
                                color: Color(0xFF052E16),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: TextButton(
                    onPressed: loading ? null : _pickPhoto,
                    child: Text(
                      _photoFile == null
                          ? AppStrings.authAddPhoto
                          : AppStrings.authChangePhoto,
                      style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _nameController,
                  enabled: !loading,
                  style: GoogleFonts.dmSans(color: Colors.white),
                  decoration: InputDecoration(labelText: AppStrings.authFieldName),
                  validator: _validateName,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppSpacing.md),
                if (_phoneLocked)
                  InputDecorator(
                    decoration: InputDecoration(
                      labelText: AppStrings.authFieldPhone,
                    ),
                    child: Text(
                      "${BdPhone.prefix} ${_phoneController.text}",
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm + 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Text(
                          BdPhone.prefix,
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneController,
                          enabled: !loading,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r"[0-9]")),
                            LengthLimitingTextInputFormatter(11),
                          ],
                          style: GoogleFonts.dmSans(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: AppStrings.authFieldPhone,
                            hintText: AppStrings.authPhoneHint,
                          ),
                          validator: (_) => _validatePhone(),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _emailController,
                  enabled: !loading,
                  style: GoogleFonts.dmSans(color: Colors.white),
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: AppStrings.authFieldEmail,
                  ),
                  validator: _validateEmail,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  "I am a…",
                  style: GoogleFonts.syne(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _RoleCard(
                  title: AppStrings.authRolePlayer,
                  subtitle: AppStrings.authRolePlayerDesc,
                  selected: _role == UserRole.player,
                  onTap: loading ? null : () => setState(() => _role = UserRole.player),
                ),
                const SizedBox(height: AppSpacing.sm),
                _RoleCard(
                  title: AppStrings.authRoleTurfOwner,
                  subtitle: AppStrings.authRoleTurfOwnerDesc,
                  selected: _role == UserRole.turfOwner,
                  onTap: loading ? null : () => setState(() => _role = UserRole.turfOwner),
                ),
                const SizedBox(height: AppSpacing.sm),
                _RoleCard(
                  title: AppStrings.authRoleVendor,
                  subtitle: AppStrings.authRoleVendorDesc,
                  selected: _role == UserRole.vendor,
                  onTap: loading ? null : () => setState(() => _role = UserRole.vendor),
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: loading ? null : _submit,
                    child: loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(AppStrings.authContinue),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(
              color: selected ? AppTheme.primaryGreen : Colors.white.withValues(alpha: 0.1),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? AppTheme.primaryGreen : Colors.white38,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.syne(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
