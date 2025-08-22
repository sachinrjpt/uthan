// lib/widgets/header_widget.dart

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:utthan_login/utils/app_colors.dart'; // Corrected import path
import 'package:utthan_login/screens/profile_screen.dart';

class HeaderWidget extends StatelessWidget implements PreferredSizeWidget {
  const HeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const FaIcon(FontAwesomeIcons.bars, color: AppColors.mediumGray),
        onPressed: () {
          Scaffold.of(context).openDrawer();
        },
      ),
      title: Center(
        child: Image.asset(
          'assets/124.png', // Your logo path
          height: 40,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Text(
              'Utthan', // Text fallback if logo doesn't load
              style: TextStyle(
                color: AppColors.darkGray,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
      ),
      actions: [
        // Replaced IconButton with PopupMenuButton for the three dots
        PopupMenuButton<String>(
          icon: const FaIcon(
            FontAwesomeIcons.ellipsisV,
            color: AppColors.mediumGray,
          ),
          onSelected: (String result) {
            // Handle menu item selection
            print('Selected: $result');

            // You can add navigation logic here based on the selected item
            if (result == 'My Profile') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            } else if (result == 'Password Change') {
              // TODO: Implement password change screen navigation
            } else if (result == 'Settings') {
              // TODO: Implement settings screen navigation
            } else if (result == 'Logout') {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }

            // Add more else if statements for other menu items
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'My Profile',
              child: Text('My Profile'),
            ),
            const PopupMenuItem<String>(
              value: 'Password Change',
              child: Text('Password Change'),
            ),
            const PopupMenuItem<String>(
              value: 'Settings',
              child: Text('Settings'),
            ),
            const PopupMenuDivider(), // A visual divider
            const PopupMenuItem<String>(value: 'Logout', child: Text('Logout')),
          ],
          color: Colors.white, // Background color of the popup menu
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              8.0,
            ), // Rounded corners for the popup
          ),
          elevation: 8, // Shadow for the popup menu
        ),
      ],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
