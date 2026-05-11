import 'package:flutter/material.dart';
import '../../templates/auth/auth_template.dart';
import '../../organisms/auth/signup_form_organism.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthTemplate(
      child: SignupFormOrganism(),
    );
  }
}
