import 'package:flutter/material.dart';
import '../../templates/auth/auth_template.dart';
import '../../organisms/auth/social_auth_organism.dart';

class SocialSigninPage extends StatelessWidget {
  const SocialSigninPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthTemplate(
      child: SocialAuthOrganism(),
    );
  }
}
