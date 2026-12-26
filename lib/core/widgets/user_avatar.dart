import 'package:flutter/material.dart';

/// Circle avatar; shows the first letter if there is no picture.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.url, required this.name, this.radius = 20});

  final String? url;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final image = (url == null || url!.isEmpty) ? null : NetworkImage(url!);
    return CircleAvatar(
      radius: radius,
      foregroundImage: image,
      onForegroundImageError: image == null ? null : (_, _) {},
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: TextStyle(fontSize: radius * 0.8),
      ),
    );
  }
}
