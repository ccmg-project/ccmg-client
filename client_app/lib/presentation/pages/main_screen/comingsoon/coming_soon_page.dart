import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:client_app/core/tokens/app_color.dart';

class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key});

  static const String lottieAssetPath = 'assets/data/coming-soon.json';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.asset(
                lottieAssetPath,
                height: 250,
                fit: BoxFit.contain,
                repeat: true,
              ),
              const SizedBox(height: 20),
              const Text(
                'Chúng tôi đang nỗ lực hoàn thiện tính năng này. Vui lòng quay lại sau nhé!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColor.gray400,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 200,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  label: const Text(
                    'Quay lại',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.buttonPrimary,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
