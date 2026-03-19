import 'package:flutter/material.dart';

class AppGradient {
  AppGradient._();

  static const primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A56DB), Color(0xFF1E429F)],
  );
}
