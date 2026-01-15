import 'package:flutter/material.dart';

class SigninOrSignup extends StatelessWidget {
  const SigninOrSignup({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'Signin or Signup Page',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}