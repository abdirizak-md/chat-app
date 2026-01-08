import 'package:flutter/material.dart';

class UserTile extends StatelessWidget {
  final Function()? onTap;
  final String text;
  const UserTile({super.key, required this.onTap, required this.text});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(25),
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [Icon(Icons.person), SizedBox(width: 10), Text(text)],
        ),
      ),
    );
  }
}
