import 'package:go_router/go_router.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/scanner/scanner_screen.dart';
import '../../features/scanner/scan_result_screen.dart';
import '../../features/recipes/recipe_details_screen.dart';
import '../../features/recipes/upload_recipe_screen.dart';
import '../../features/ai_chat/ai_chat_screen.dart';
import '../../features/premium/premium_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/notifications_screen.dart';

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String scanner = '/scanner';
  static const String scanResult = '/scanner/result';
  static const String recipeDetails = '/recipe/:id';
  static const String uploadRecipe = '/upload-recipe';
  static const String aiChat = '/ai-chat';
  static const String premium = '/premium';
  static const String settings = '/settings';
  static const String notifications = '/notifications';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: scanner,
        builder: (context, state) => const ScannerScreen(),
      ),
      GoRoute(
        path: scanResult,
        builder: (context, state) => const ScanResultScreen(),
      ),
      GoRoute(
        path: recipeDetails,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'tuscan-creamy-chicken';
          return RecipeDetailsScreen(recipeId: id);
        },
      ),
      GoRoute(
        path: uploadRecipe,
        builder: (context, state) => const UploadRecipeScreen(),
      ),
      GoRoute(
        path: aiChat,
        builder: (context, state) => const AIChatScreen(),
      ),
      GoRoute(
        path: premium,
        builder: (context, state) => const PremiumScreen(),
      ),
      GoRoute(
        path: settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
  );
}
