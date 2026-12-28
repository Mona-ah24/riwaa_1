import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LinkCard extends StatelessWidget {
  const LinkCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.path,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? path;

  @override
  Widget build(BuildContext context) {
    final target = path;
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: target == null ? null : const Icon(Icons.arrow_forward_ios),
        onTap: target == null ? null : () => context.go(target),
      ),
    );
  }
}
