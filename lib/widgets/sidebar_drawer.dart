import 'package:flutter/material.dart';
import '../models/menu_item.dart';

class SidebarDrawer extends StatelessWidget {
  final List<MenuItem> menuItems;
  final Function(String route) onItemTap;

  const SidebarDrawer({
    Key? key,
    required this.menuItems,
    required this.onItemTap,
  }) : super(key: key);

  Widget buildMenuItem(MenuItem item) {
    if (item.children.isEmpty) {
      return ListTile(
        title: Text(item.title),
        leading: Icon(_getIconData(item.icon)),
        onTap: item.route != null ? () => onItemTap(item.route!) : null,
      );
    } else {
      return ExpansionTile(
        title: Text(item.title),
        leading: Icon(_getIconData(item.icon)),
        children: item.children.map(buildMenuItem).toList(),
      );
    }
  }

  IconData _getIconData(String? iconName) {
    switch (iconName) {
      case 'home':
        return Icons.home;
      case 'clock':
        return Icons.access_time;
      case 'box':
        return Icons.inventory;
      case 'calendar':
        return Icons.calendar_today;
      case 'leaf':
        return Icons.eco;
      case 'users':
        return Icons.group;
      case 'trash':
        return Icons.delete;
      case 'wallet':
        return Icons.account_balance_wallet;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: menuItems.map(buildMenuItem).toList(),
      ),
    );
  }
}
