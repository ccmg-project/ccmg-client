import 'package:client_app/presentation/atoms/app_button.dart';
import 'package:flutter/material.dart';
import '../../../../../common/app_button.dart';

const Color primaryBlue = Color(0xFF1877F2);

class SecurityPage extends StatefulWidget {
  const SecurityPage({super.key});

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  bool rememberMe = true;
  bool biometric = true;
  bool faceId = false;
  bool fingerprint = false;

  void _toggleBiometric(bool value) {
    setState(() {
      biometric = value;
      if (!value) {
        faceId = false;
        fingerprint = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Bảo mật"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionCard(
                  children: [
                    _buildSwitch(
                      title: "Ghi nhớ tôi",
                      value: rememberMe,
                      onChanged: (v) => setState(() => rememberMe = v),
                    ),
                    _buildSwitch(
                      title: "Nhận dạng sinh trắc",
                      value: biometric,
                      onChanged: _toggleBiometric,
                    ),
                    if (biometric) ...[
                      _buildSwitch(
                        title: "Face ID",
                        value: faceId,
                        onChanged: (v) => setState(() => faceId = v),
                      ),
                      _buildSwitch(
                        title: "Vân tay",
                        value: fingerprint,
                        onChanged: (v) => setState(() => fingerprint = v),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 16),

                _buildSectionCard(
                  children: [
                    ListTile(
                      title: const Text("Google Authenticator"),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // TODO: navigate
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ===== BUTTONS =====
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // PIN
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    onPressed: () {},
                    child: const Text(
                      "Đổi mã PIN",
                      style: TextStyle(color: primaryBlue),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // PASSWORD
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    content: "Đổi mật khẩu",
                    onPressed: () {
                      debugPrint("Change password clicked");
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= UI COMPONENTS =================

  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitch({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: primaryBlue,
      title: Text(title),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
    );
  }
}