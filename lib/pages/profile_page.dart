import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:sbccapp/core/design_system/src/theme_colors.dart';
import 'package:sbccapp/core/design_system/src/theme_fonts.dart';
import 'package:sbccapp/core/service_locator.dart';
import 'package:sbccapp/pages/profile_photo_page.dart';
import 'package:sbccapp/shared_widgets/theme_button.dart';
import 'package:sbccapp/shared_widgets/theme_text_field.dart';
import 'package:sbccapp/stores/user.store.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final userStore = locator<UserStore>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _phoneNumberFocusNode = FocusNode();
  bool _isEditing = false;
  bool _isSaving = false;
  bool _hasChanges = false;
  String _originalName = '';
  String _originalEmail = '';
  String _originalPhoneNumber = '';

  @override
  void initState() {
    userStore.loadProfile();
    _nameController.addListener(_updateHasChanges);
    _emailController.addListener(_updateHasChanges);
    _phoneNumberController.addListener(_updateHasChanges);
    _nameFocusNode.addListener(_onFocusChange);
    _emailFocusNode.addListener(_onFocusChange);
    _phoneNumberFocusNode.addListener(_onFocusChange);
    super.initState();
  }

  @override
  void dispose() {
    _nameController.removeListener(_updateHasChanges);
    _emailController.removeListener(_updateHasChanges);
    _phoneNumberController.removeListener(_updateHasChanges);
    _nameFocusNode.removeListener(_onFocusChange);
    _emailFocusNode.removeListener(_onFocusChange);
    _phoneNumberFocusNode.removeListener(_onFocusChange);
    _nameController.dispose();
    _emailController.dispose();
    _phoneNumberController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneNumberFocusNode.dispose();
    super.dispose();
  }

  void _startEditing() {
    final user = userStore.currentUser;
    if (user == null) {
      return;
    }
    _nameController.text = user.name ?? '';
    _originalName = user.name ?? '';
    _emailController.text = user.email ?? '';
    _originalEmail = user.email ?? '';
    _phoneNumberController.text = user.phoneNumber ?? '';
    _originalPhoneNumber = user.phoneNumber ?? '';
    setState(() {
      _isEditing = true;
    });
    _updateHasChanges();
  }

  void _cancelEditing() {
    setState(() {
      _isEditing = false;
      _nameController.clear();
      _emailController.clear();
      _phoneNumberController.clear();
      _hasChanges = false;
    });
  }

  void _showQRCodeDialog() {
    userStore.loadQRCode();
    showDialog(context: context, builder: (context) => const _QRCodeDialog());
  }

  void _updateHasChanges() {
    final nameChanged = _isEditing && _nameController.text.trim() != _originalName;
    final emailChanged = _isEditing && _emailController.text.trim() != _originalEmail;
    final phoneNumberChanged = _isEditing && _phoneNumberController.text.trim() != _originalPhoneNumber;

    final newHasChanges = nameChanged || emailChanged || phoneNumberChanged;

    if (_hasChanges != newHasChanges) {
      setState(() {
        _hasChanges = newHasChanges;
      });
    }
  }

  void _onFocusChange() {
    // Update hasChanges when focus changes to ensure save button state is correct
    _updateHasChanges();
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name cannot be empty')));
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email cannot be empty')));
      return;
    }

    if (_phoneNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Phone number cannot be empty')));
      return;
    }

    if (_phoneNumberController.text.trim().length > 15) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Phone number cannot be more than 15 characters')));
      return;
    }

    // Basic email validation
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(_emailController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid email address')));
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await userStore.updateProfileData(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneNumberController.text.trim(),
      );
      setState(() {
        _isEditing = false;
        _originalName = _nameController.text.trim();
        _originalEmail = _emailController.text.trim();
        _originalPhoneNumber = _phoneNumberController.text.trim();
        _hasChanges = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update profile: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeColors.primarySand,
      appBar: _ProfileAppBar(
        isEditing: _isEditing,
        onBackPressed: () => context.pop(),
        onEditPressed: _isEditing ? _cancelEditing : _startEditing,
      ),
      body: Observer(
        builder: (_) {
          final user = userStore.currentUser;
          if (user == null) {
            return _LoadingView();
          }
          return _ProfileContent(
            user: user,
            isEditing: _isEditing,
            isSaving: _isSaving,
            hasChanges: _hasChanges,
            nameController: _nameController,
            emailController: _emailController,
            phoneNumberController: _phoneNumberController,
            nameFocusNode: _nameFocusNode,
            emailFocusNode: _emailFocusNode,
            phoneNumberFocusNode: _phoneNumberFocusNode,
            onShowQRCode: _showQRCodeDialog,
            onSaveProfile: _saveProfile,
            onCancelEditing: _cancelEditing,
          );
        },
      ),
    );
  }
}

/// Custom AppBar for profile page
class _ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isEditing;
  final VoidCallback onBackPressed;
  final VoidCallback onEditPressed;

  const _ProfileAppBar({required this.isEditing, required this.onBackPressed, required this.onEditPressed});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: ThemeColors.themeBlue,
      foregroundColor: ThemeColors.white,
      elevation: 0,
      leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBackPressed),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile', style: ThemeFonts.text16Bold(textColor: ThemeColors.white)),
          Text('Manage your account', style: ThemeFonts.text12(textColor: ThemeColors.white.withOpacity(0.8))),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(isEditing ? Icons.close : Icons.edit),
          onPressed: onEditPressed,
          tooltip: isEditing ? 'Cancel' : 'Edit Profile',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Main profile content
class _ProfileContent extends StatelessWidget {
  final dynamic user;
  final bool isEditing;
  final bool isSaving;
  final bool hasChanges;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneNumberController;
  final FocusNode nameFocusNode;
  final FocusNode emailFocusNode;
  final FocusNode phoneNumberFocusNode;
  final VoidCallback onShowQRCode;
  final VoidCallback onSaveProfile;
  final VoidCallback onCancelEditing;

  const _ProfileContent({
    required this.user,
    required this.isEditing,
    required this.isSaving,
    required this.hasChanges,
    required this.nameController,
    required this.emailController,
    required this.phoneNumberController,
    required this.nameFocusNode,
    required this.emailFocusNode,
    required this.phoneNumberFocusNode,
    required this.onShowQRCode,
    required this.onSaveProfile,
    required this.onCancelEditing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Photos Button
                _ProfilePhotosButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfilePhotoPage())),
                ),
                const SizedBox(height: 20),

                // QR Code Button
                _QRCodeButton(onPressed: onShowQRCode),
                const SizedBox(height: 20),

                // Profile Information Cards
                _ProfileInfoCard(
                  title: 'Name',
                  value: user.name,
                  isEditing: isEditing,
                  controller: nameController,
                  focusNode: nameFocusNode,
                  icon: Icons.person_outline,
                  iconColor: ThemeColors.themeBlue,
                ),
                const SizedBox(height: 12),

                _ProfileInfoCard(
                  title: 'Email',
                  value: user.email,
                  isEditing: isEditing,
                  controller: emailController,
                  focusNode: emailFocusNode,
                  icon: Icons.email_outlined,
                  iconColor: ThemeColors.themeBlue,
                  isEmail: true,
                ),
                const SizedBox(height: 12),

                _ProfileInfoCard(
                  title: 'Phone Number',
                  value: user.phoneNumber ?? '',
                  isEditing: isEditing,
                  controller: phoneNumberController,
                  focusNode: phoneNumberFocusNode,
                  icon: Icons.phone_outlined,
                  iconColor: ThemeColors.themeBlue,
                  isPhoneNumber: true,
                ),
                const SizedBox(height: 12),

                // Bottom spacing
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),

        // Save Button Section
        if (isEditing)
          _SaveButtonSection(
            isSaving: isSaving,
            hasChanges: hasChanges,
            onSave: onSaveProfile,
            onCancel: onCancelEditing,
          ),
      ],
    );
  }
}

/// Profile Photos button
class _ProfilePhotosButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _ProfilePhotosButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ThemeColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: ThemeColors.opacitiesBlack10, blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ThemeColors.themeBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.photo_library, color: ThemeColors.themeBlue, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profile Photos', style: ThemeFonts.text16Bold(textColor: ThemeColors.primaryBlack)),
                      Text(
                        'Manage your profile and sign photos',
                        style: ThemeFonts.text12(textColor: ThemeColors.midGrey),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: ThemeColors.midGrey, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// QR Code button
class _QRCodeButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _QRCodeButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ThemeColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: ThemeColors.opacitiesBlack10, blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ThemeColors.themeBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.qr_code, color: ThemeColors.themeBlue, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profile QR Code', style: ThemeFonts.text16Bold(textColor: ThemeColors.primaryBlack)),
                      Text('Share your profile with others', style: ThemeFonts.text12(textColor: ThemeColors.midGrey)),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: ThemeColors.midGrey, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Profile information card
class _ProfileInfoCard extends StatelessWidget {
  final String title;
  final String value;
  final bool isEditing;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final IconData icon;
  final Color iconColor;
  final bool isEmail;
  final bool isPhoneNumber;

  const _ProfileInfoCard({
    required this.title,
    required this.value,
    required this.isEditing,
    required this.controller,
    this.focusNode,
    required this.icon,
    required this.iconColor,
    this.isEmail = false,
    this.isPhoneNumber = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: ThemeColors.opacitiesBlack10, blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Text(title, style: ThemeFonts.text14Bold(textColor: ThemeColors.primaryBlack)),
              ],
            ),
            const SizedBox(height: 16),
            if (isEditing && controller != null) ...[
              isEmail
                  ? ThemeTextField(
                    label: title,
                    controller: controller!,
                    focusNode: focusNode,
                    hint: 'Enter your email',
                    inputType: TextInputType.emailAddress,
                  )
                  : isPhoneNumber
                  ? ThemeTextField(
                    label: title,
                    controller: controller!,
                    focusNode: focusNode,
                    hint: 'Enter your phone number',
                    inputType: TextInputType.phone,
                    maxLength: 15,
                  )
                  : ThemeTextField(
                    label: title,
                    controller: controller!,
                    focusNode: focusNode,
                    hint: 'Enter your $title',
                  ),
            ] else ...[
              Text(value, style: ThemeFonts.text16(textColor: ThemeColors.primaryBlack)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Save button section
class _SaveButtonSection extends StatelessWidget {
  final bool isSaving;
  final bool hasChanges;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const _SaveButtonSection({
    required this.isSaving,
    required this.hasChanges,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeColors.white,
        boxShadow: [BoxShadow(color: ThemeColors.opacitiesBlack10, blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(child: ThemeButton(text: 'Cancel', onPressed: isSaving ? null : onCancel)),
            const SizedBox(width: 16),
            Expanded(
              child: ThemeButton(
                text: 'Save',
                onPressed: (isSaving || !hasChanges) ? null : onSave,
                isLoading: isSaving,
                leadingIcon: Icons.save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading view
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ThemeColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: ThemeColors.themeBlue.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(ThemeColors.themeBlue),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text('Loading profile...', style: ThemeFonts.text14(textColor: ThemeColors.midGrey)),
        ],
      ),
    );
  }
}

/// Error view
class _ErrorView extends StatelessWidget {
  final String error;

  const _ErrorView({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: ThemeColors.notificationRed.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.error_outline, size: 48, color: ThemeColors.notificationRed),
            ),
            const SizedBox(height: 24),
            Text(
              'Error Loading Profile',
              style: ThemeFonts.text20Bold(textColor: ThemeColors.primaryBlack),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(error, style: ThemeFonts.text14(textColor: ThemeColors.midGrey), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Empty state view
class _EmptyStateView extends StatelessWidget {
  const _EmptyStateView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: ThemeColors.lightGrey.withOpacity(0.3), shape: BoxShape.circle),
              child: Icon(Icons.person_outline, size: 48, color: ThemeColors.midGrey),
            ),
            const SizedBox(height: 24),
            Text(
              'No Profile Found',
              style: ThemeFonts.text20Bold(textColor: ThemeColors.primaryBlack),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to load your profile information.',
              style: ThemeFonts.text14(textColor: ThemeColors.midGrey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// QR Code dialog with modern design
class _QRCodeDialog extends StatelessWidget {
  const _QRCodeDialog();

  @override
  Widget build(BuildContext context) {
    final userStore = locator<UserStore>();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Container(
        decoration: BoxDecoration(
          color: ThemeColors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: ThemeColors.opacitiesBlack10, blurRadius: 30, offset: const Offset(0, 15))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [ThemeColors.themeBlue, ThemeColors.themeBlue.withOpacity(0.8)],
                ),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ThemeColors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.qr_code, color: ThemeColors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Profile QR Code', style: ThemeFonts.text16Bold(textColor: ThemeColors.white)),
                          Text(
                            'Share your profile with others',
                            style: ThemeFonts.text12(textColor: ThemeColors.white.withOpacity(0.8)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: ThemeColors.white, size: 24),
                      style: IconButton.styleFrom(
                        backgroundColor: ThemeColors.white.withOpacity(0.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Observer(
                builder: (_) {
                  return userStore.qrCode.maybeWhen(
                    (qrCodeBytes) => _QRCodeContent(qrCodeBytes: qrCodeBytes),
                    loading: () => const _QRCodeLoadingView(),
                    error:
                        (error, message) => _QRCodeErrorView(
                          message: message ?? 'Failed to load QR code',
                          onRetry: () => userStore.loadQRCode(),
                        ),
                    orElse: () => const SizedBox.shrink(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// QR Code content
class _QRCodeContent extends StatelessWidget {
  final Uint8List qrCodeBytes;

  const _QRCodeContent({required this.qrCodeBytes});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // QR Code Container with enhanced styling
        SizedBox(
          width: 220,
          height: 220,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Image.memory(qrCodeBytes, width: 180, height: 180, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 24),

        // Instructions
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ThemeColors.themeBlue.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeColors.themeBlue.withOpacity(0.2), width: 1),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: ThemeColors.themeBlue, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Scan this QR code with your camera or QR scanner app to view this profile',
                  style: ThemeFonts.text14(textColor: ThemeColors.themeBlue),
                  textAlign: TextAlign.left,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// QR Code loading view
class _QRCodeLoadingView extends StatelessWidget {
  const _QRCodeLoadingView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Loading Container with enhanced styling
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ThemeColors.primarySand, ThemeColors.white],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: ThemeColors.themeBlue.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8)),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: ThemeColors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: ThemeColors.themeBlue.withOpacity(0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(ThemeColors.themeBlue),
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 16),
                Text('Generating QR Code...', style: ThemeFonts.text14Bold(textColor: ThemeColors.themeBlue)),
                const SizedBox(height: 4),
                Text('Please wait a moment', style: ThemeFonts.text12(textColor: ThemeColors.midGrey)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// QR Code error view
class _QRCodeErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _QRCodeErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Error Container with enhanced styling
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ThemeColors.notificationRed.withOpacity(0.05), ThemeColors.white],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: ThemeColors.notificationRed.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: ThemeColors.notificationRed.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.error_outline, size: 48, color: ThemeColors.notificationRed),
                ),
                const SizedBox(height: 16),
                Text('Failed to Generate', style: ThemeFonts.text16Bold(textColor: ThemeColors.notificationRed)),
                const SizedBox(height: 8),
                Text(message, style: ThemeFonts.text12(textColor: ThemeColors.midGrey), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Retry Button
        ThemeButton(text: 'Try Again', onPressed: onRetry, leadingIcon: Icons.refresh),
      ],
    );
  }
}
