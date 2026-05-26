import 'package:flutter/material.dart';
import 'package:projet_pfe/views/auth/login.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:projet_pfe/core/constants/app_Strings.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/core/constants/app_images.dart';
import 'package:projet_pfe/views/onboarding/onboarding_page.dart';
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {

  final PageController controller = PageController();
  bool onLastPage = false;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Stack(
        children: [

          PageView(
            controller: controller,

            onPageChanged: (index) {
              setState(() {
                onLastPage = (index == 2);
              });
            },

            children: const [

              OnboardingPage(
                image: AppImages.onboarding4,
                title: AppStrings.title1,
                description: AppStrings.desc1,
              ),

              OnboardingPage(
                image: AppImages.onboarding5,
                title: AppStrings.title2,
                description: AppStrings.desc2,
              ),

              OnboardingPage(
                image: AppImages.onboarding3,
                title: AppStrings.title3,
                description: AppStrings.desc3,
              ),

            ],
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [

                    /// SKIP
                    GestureDetector(
                      onTap: () {
                        controller.jumpToPage(2);
                      },
                      child: const Text(
                        AppStrings.skip,
                        style: TextStyle(color: AppColors.secondary),
                      ),
                    ),

                    /// INDICATOR
                    SmoothPageIndicator(
                      controller: controller,
                      count: 3,
                      effect: const WormEffect(
                        activeDotColor: AppColors.primary_color,
                        dotColor: AppColors.dot_color,
                        dotHeight: 7,
                        dotWidth: 7,
                      ),
                    ),

                    /// NEXT / DONE
                    onLastPage
                        ? GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const Login(),
                                ),
                              );
                            },
                            child: const Text(
                              AppStrings.done,
                              style: TextStyle(color: AppColors.secondary),
                            ),
                          )
                        : GestureDetector(
                            onTap: () {
                              controller.nextPage(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.ease,
                              );
                            },
                            child: const Text(
                              AppStrings.next,
                              style: TextStyle(color: AppColors.secondary),
                            ),
                          ),

                  ],
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }
}