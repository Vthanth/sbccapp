import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sbccapp/assets.dart';
import 'package:sbccapp/core/design_system/src/theme_colors.dart';
import 'package:sbccapp/core/design_system/src/theme_fonts.dart';
import 'package:sbccapp/helper/app_common_methods.dart';

class SideDrawer extends StatefulWidget {
  final bool isHomeSelected;

  const SideDrawer({super.key, this.isHomeSelected = false});

  @override
  State<SideDrawer> createState() => _SideDrawerState();
}

class _SideDrawerState extends State<SideDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: ThemeColors.white,
        child: Column(
          children: [
            // Header Section
            _DrawerHeader(),

            // Navigation Items
            Expanded(child: _DrawerNavigationItems(isHomeSelected: widget.isHomeSelected)),

            // Footer Section
            _DrawerFooter(),
          ],
        ),
      ),
    );
  }
}

/// Header section of the drawer with logo and user info
class _DrawerHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ThemeColors.themeBlue, ThemeColors.themeBlue],
        ),
        boxShadow: [
          BoxShadow(color: ThemeColors.themeBlue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Logo
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ThemeColors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(Images.sbcLogo.assetName, width: 40, height: 30, color: ThemeColors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text('SBC', style: ThemeFonts.text20Bold(textColor: ThemeColors.white))),
                ],
              ),
              const SizedBox(height: 16),

              // User Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome Back!', style: ThemeFonts.text16Bold(textColor: ThemeColors.white)),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your account and activities',
                    style: ThemeFonts.text12(textColor: ThemeColors.white.withOpacity(0.8)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Navigation items section
class _DrawerNavigationItems extends StatelessWidget {
  final bool isHomeSelected;

  const _DrawerNavigationItems({required this.isHomeSelected});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _DrawerMenuItem(
          icon: Icons.home_outlined,
          title: 'Home',
          isSelected: isHomeSelected,
          onTap: () {
            Navigator.pop(context);
            if (!isHomeSelected) {
              context.go('/home');
            }
          },
        ),
        _DrawerMenuItem(
          icon: Icons.person_outline,
          title: 'Profile',
          onTap: () {
            Navigator.pop(context);
            context.push('/profile');
          },
        ),
        _DrawerMenuItem(
          icon: Icons.calendar_today_outlined,
          title: 'Attendance Report',
          onTap: () {
            Navigator.pop(context);
            context.push('/attendance');
          },
        ),
        _DrawerMenuItem(
          icon: Icons.people_sharp,
          title: 'Leads',
          onTap: () {
            Navigator.pop(context);
            context.push('/leads');
          },
        ),
        _DrawerMenuItem(
          icon: Icons.access_time_outlined,
          title: 'Logged Tickets',
          onTap: () {
            Navigator.pop(context);
            context.push('/logged-tickets');
          },
        ),
        _DrawerMenuItem(
          icon: Icons.qr_code_scanner_outlined,
          title: 'Product Scan',
          onTap: () {
            Navigator.pop(context);
            context.push('/product-scan');
          },
        ),
        _DrawerMenuItem(
          icon: Icons.receipt_long_outlined,
          title: 'Challan Info',
          onTap: () {
            Navigator.pop(context);
            context.push('/challan-info');
          },
        ),
        const SizedBox(height: 16),
        const _DrawerDivider(),
        const SizedBox(height: 16),
        _DrawerMenuItem(
          icon: Icons.logout_outlined,
          title: 'Logout',
          isDestructive: true,
          onTap: () async {
            AppCommonMethods.logout(context, isFromSideDrawer: true);
          },
        ),
      ],
    );
  }
}

/// Individual menu item widget
class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isDestructive;

  const _DrawerMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isSelected = false,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDestructiveColor = isDestructive ? ThemeColors.notificationRed : null;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? ThemeColors.themeBlue.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected ? Border.all(color: ThemeColors.themeBlue.withOpacity(0.3), width: 1) : null,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? ThemeColors.themeBlue : isDestructiveColor ?? ThemeColors.midGrey,
          size: 22,
        ),
        title: Text(
          title,
          style: ThemeFonts.text14Bold(
            textColor: isSelected ? ThemeColors.themeBlue : isDestructiveColor ?? ThemeColors.primaryBlack,
          ),
        ),
        trailing:
            isSelected
                ? Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(color: ThemeColors.themeBlue, borderRadius: BorderRadius.circular(2)),
                )
                : null,
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// Custom divider widget
class _DrawerDivider extends StatelessWidget {
  const _DrawerDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.transparent, ThemeColors.lightGrey, Colors.transparent]),
      ),
    );
  }
}

/// Footer section with app version and additional info
class _DrawerFooter extends StatefulWidget {
  @override
  State<_DrawerFooter> createState() => _DrawerFooterState();
}

class _DrawerFooterState extends State<_DrawerFooter> {
  String _appVersion = '1.0.0';
  String _buildNumber = '';

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = packageInfo.version;
        _buildNumber = packageInfo.buildNumber;
      });
    } catch (e) {
      // Keep default version if there's an error
      print('Error loading app version: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ThemeColors.primarySand,
        border: Border(top: BorderSide(color: ThemeColors.lightGrey.withOpacity(0.3), width: 1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: ThemeColors.midGrey),
              const SizedBox(width: 8),
              Text('App Version', style: ThemeFonts.text12(textColor: ThemeColors.midGrey)),
              const Spacer(),
              Text('$_appVersion ($_buildNumber)', style: ThemeFonts.text12Bold(textColor: ThemeColors.midGrey)),
            ],
          ),
        ],
      ),
    );
  }
}
