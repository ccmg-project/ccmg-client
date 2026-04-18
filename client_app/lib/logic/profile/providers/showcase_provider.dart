import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final showcaseProvider = NotifierProvider<ShowcaseNotifier, bool>(() {
  return ShowcaseNotifier();
});

class ShowcaseNotifier extends Notifier<bool> {
  @override
  bool build() {
    _init();
    return false;
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenTour = prefs.getBool('hasSeenProfileTour') ?? false;
    state = !hasSeenTour; // if hasSeen is false, state (shouldShowTour) is true
  }

  Future<void> completeTour() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenProfileTour', true);
    state = false;
  }
}
