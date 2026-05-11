import 'package:flutter/material.dart';
import '../../templates/auth/auth_template.dart';
import '../../organisms/auth/login_form_organism.dart';

class SigninPage extends StatelessWidget {
  const SigninPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthTemplate(
      child: LoginFormOrganism(),
    );
  }
}
