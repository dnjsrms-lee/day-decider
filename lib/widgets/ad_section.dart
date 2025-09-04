import 'package:flutter/material.dart';

class AdSection extends StatelessWidget {
  const AdSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: const Text(
        '광고가 표시될 공간 (AdSense / Ad Manager)',
        style: TextStyle(color: Colors.grey, fontSize: 12),
      ),
    );
  }
}
