import 'package:flutter/material.dart';
import 'package:immich_ui/extensions/build_context_extensions.dart';

class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Card(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(vertical: 5.0),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          minVerticalPadding: 10,
          leading: Icon(icon, color: context.colorScheme.onSurface, size: 24),
          title: Text(
            title,
            style: context.textTheme.bodyLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            subtitle,
            style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant, height: 1.3),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
