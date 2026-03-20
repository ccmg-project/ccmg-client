import 'package:client_app/common/app_button.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/atoms/app_button.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  final PageController pageController = PageController();
  int currentIndex = 0;

  @override
  void dispose() {
    pageController.dispose(); // 🔥 tránh leak
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              pageController.jumpToPage(2); // skip tới trang cuối
            },
            child: Text(
              'Skip',
              style: TextStyle(
                color: AppColor.textpriCol,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          PageView(
            controller: pageController,
            onPageChanged: (value) {
              setState(() {
                currentIndex = value;
              });
            },
            children: [
              _screenIntro(
                'Online Learning',
                'We provide online classes and pre-recorded lectures.',
              ),
              _screenIntro(
                'Learn Anytime',
                'Access your lessons anytime, anywhere.',
              ),
              _screenIntro(
                'Get Certificate',
                'Track your progress and get certified.',
              ),
            ],
          ),

          /// 🔻 Bottom Section
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _indicator(),
                  AppButton(
                    content:
                        currentIndex == 2 ? 'Start' : 'Next',
                    onPressed: () {
                      if (currentIndex == 2) {
                        // TODO: chuyển sang login / home
                      } else {
                        pageController.nextPage(
                          duration:
                              const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _indicator() {
    return SmoothPageIndicator(
      controller: pageController,
      count: 3,
      effect: ExpandingDotsEffect(
        activeDotColor: AppColor.buttonprimaryCol,
        dotColor: Colors.grey.shade400,
        dotHeight: 10,
        dotWidth: 10,
      ),
    );
  }

  Widget _screenIntro(String title, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColor.textpriCol,
              fontWeight: FontWeight.w700,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColor.textpriCol.withOpacity(0.7),
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}