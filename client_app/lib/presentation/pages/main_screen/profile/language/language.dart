import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/localization/providers/locale_provider.dart';
import 'package:client_app/core/localization/app_translation.dart';

class LanguageSettingsPage extends ConsumerStatefulWidget {
  const LanguageSettingsPage({super.key});

  @override
  ConsumerState<LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends ConsumerState<LanguageSettingsPage> {
  final List<Map<String, dynamic>> _languages = [
    {'icon': Icons.language, 'title': 'Tiếng Việt', 'code': 'vi'},
    {'icon': Icons.language, 'title': 'English (US)', 'code': 'en'},
  ];

  Widget _buildLanguageTile({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1877F2).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF1877F2), size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2432),
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check, color: AppColor.brandSecondary, size: 26),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        title: Text(
          'language'.tr(ref),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black,
            fontSize: 20,
          ),
        ),
        backgroundColor: AppColor.appBackground,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < _languages.length; i++) ...[
                _buildLanguageTile(
                  icon: _languages[i]['icon'],
                  title: _languages[i]['title'],
                  isSelected: currentLocale == _languages[i]['code'],
                  onTap: () {
                    ref.read(localeProvider.notifier).setLocale(_languages[i]['code']);
                  },
                ),
                if (i < _languages.length - 1)
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
