import 'package:flutter/material.dart';

class AppShadow {
  AppShadow._();

  static const sm = [
    BoxShadow(
      blurRadius: 2,
      offset: Offset(0, 1),
      color: Color.fromRGBO(0, 0, 0, 0.05),
    ),
  ];

  static const md = [
    BoxShadow(
      blurRadius: 6,
      offset: Offset(0, 4),
      color: Color.fromRGBO(0, 0, 0, 0.1),
    ),
  ];

  static const bottomNav = [
    BoxShadow(
      blurRadius: 10,
      offset: Offset(0, -2),
      color: Color.fromRGBO(0, 0, 0, 0.08),
    ),
  ];
}
