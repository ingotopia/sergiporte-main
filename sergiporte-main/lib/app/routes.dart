import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/animations/motion_tokens.dart';
import '../ui/screens/catalogue/dish_screen.dart';
import '../ui/screens/catalogue/festivity_screen.dart';
import '../ui/screens/catalogue/municipality_screen.dart';
import '../ui/screens/diary/diary_screen.dart';
import '../ui/screens/diary/experience_form_screen.dart';
import '../ui/screens/diary/experience_screen.dart';
import '../ui/screens/profile/about_screen.dart';
import '../ui/screens/profile/favourites_screen.dart';
import '../ui/screens/profile/privacy_screen.dart';
import '../ui/screens/profile/references_screen.dart';
import 'app_services.dart';

/// Cross-fade route used between the splash and the first screen. Hero
/// widgets (the five-star symbol) fly between both screens during the fade.
/// With [instant] (reduced motion) the new screen replaces the old one at
/// once and no Hero flight takes place.
PageRoute<T> fadeRoute<T>(Widget page, {bool instant = false}) {
  final Duration duration = instant ? Duration.zero : SergiporteMotion.routeFade;
  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      return page;
    },
    transitionsBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      return FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
        child: child,
      );
    },
  );
}

/// The app's services, available below the root of the app once start-up
/// has finished.
extension AppServicesContext on BuildContext {
  AppServices get services => Provider.of<AppServicesHolder>(this, listen: false).services;
}

/// Detail pages, pushed over the shell on the root navigator
/// (docs/navigation.md: the deepest page is two steps from a tab).
abstract final class AppRoutes {
  static Future<void> _push(BuildContext context, Widget page) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(builder: (BuildContext context) => page),
    );
  }

  static Future<void> dish(BuildContext context, String id) => _push(context, DishScreen(dishId: id));

  static Future<void> municipality(BuildContext context, int ibgeCode) =>
      _push(context, MunicipalityScreen(ibgeCode: ibgeCode));

  static Future<void> festivity(BuildContext context, String id) =>
      _push(context, FestivityScreen(festivityId: id));

  static Future<void> newExperience(BuildContext context, {String? dishId, int? municipalityCode}) =>
      _push(context, ExperienceFormScreen(dishId: dishId, municipalityCode: municipalityCode));

  static Future<void> editExperience(BuildContext context, int id) =>
      _push(context, ExperienceFormScreen(experienceId: id));

  static Future<void> experience(BuildContext context, int id) =>
      _push(context, ExperienceScreen(experienceId: id));

  static Future<void> diary(BuildContext context) => _push(context, const DiaryScreen());

  static Future<void> favourites(BuildContext context) => _push(context, const FavouritesScreen());

  static Future<void> references(BuildContext context) => _push(context, const ReferencesScreen());

  static Future<void> privacy(BuildContext context) => _push(context, const PrivacyScreen());

  static Future<void> about(BuildContext context) => _push(context, const AboutScreen());

  /// Opens a reference outside the app, with a message when it cannot.
  static Future<void> openLink(BuildContext context, String address) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool opened = await context.services.links.open(address);
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir a fonte. Verifique a conexão.')),
      );
    }
  }
}
