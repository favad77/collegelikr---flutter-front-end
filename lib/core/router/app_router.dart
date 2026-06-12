import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/app_bottom_nav_shell.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../features/auth/presentation/pages/registration_page.dart';
import '../../features/auth/presentation/pages/set_new_password_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/whatsapp_login_page.dart';
import '../../features/applications/presentation/pages/applications_page.dart';
import '../../features/billings/presentation/pages/billings_page.dart';
import '../../features/colleges/presentation/pages/colleges_page.dart';
import '../../features/leads/presentation/pages/leads_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/dashboard/presentation/pages/notifications_page.dart';
import '../../features/kyc/presentation/pages/kyc_page.dart';
import '../../features/profile/presentation/pages/about_us_page.dart';
import '../../features/profile/presentation/pages/concern_tickets_page.dart';
import '../../features/profile/presentation/pages/delete_account_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/faq_page.dart';
import '../../features/profile/presentation/pages/payment_info_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/update_password_page.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) {
          return const SplashPage();
        },
      ),
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) {
          return const LoginPage();
        },
      ),
      GoRoute(
        path: '/whatsapp-login',
        builder: (BuildContext context, GoRouterState state) {
          return const WhatsAppLoginPage();
        },
      ),
      GoRoute(
        path: '/register',
        builder: (BuildContext context, GoRouterState state) {
          return const RegistrationPage();
        },
      ),
      GoRoute(
        path: '/otp',
        builder: (BuildContext context, GoRouterState state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          final purpose = state.uri.queryParameters['purpose'] ?? 'login';
          return OtpVerificationPage(phone: phone, purpose: purpose);
        },
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (BuildContext context, GoRouterState state) {
          return const ForgotPasswordPage();
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'set-password',
            builder: (BuildContext context, GoRouterState state) {
              return const SetNewPasswordPage();
            },
          ),
        ],
      ),
      GoRoute(
        path: '/notifications',
        builder: (BuildContext context, GoRouterState state) {
          return const NotificationsPage();
        },
      ),

      // Persistent bottom-nav shell (Dashboard, Colleges, Leads, Applications, Billings).
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppBottomNavShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home/dashboard',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home/colleges',
                builder: (context, state) => const CollegesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home/leads',
                builder: (context, state) => const LeadsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home/applications',
                builder: (context, state) => const ApplicationsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home/billings',
                builder: (context, state) => const BillingsPage(),
              ),
            ],
          ),
        ],
      ),

      // Profile section — outside the bottom-nav shell.
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
        routes: <RouteBase>[
          GoRoute(
            path: 'edit',
            builder: (context, state) => const EditProfilePage(),
          ),
          GoRoute(
            path: 'password',
            builder: (context, state) => const UpdatePasswordPage(),
          ),
          GoRoute(
            path: 'payment-info',
            builder: (context, state) => const PaymentInfoPage(),
          ),
          GoRoute(
            path: 'kyc',
            builder: (context, state) => const KycPage(),
          ),
          GoRoute(
            path: 'concerns',
            builder: (context, state) => const ConcernTicketsPage(),
          ),
          GoRoute(
            path: 'faq',
            builder: (context, state) => const FaqPage(),
          ),
          GoRoute(
            path: 'about',
            builder: (context, state) => const AboutUsPage(),
          ),
          GoRoute(
            path: 'delete',
            builder: (context, state) => const DeleteAccountPage(),
          ),
        ],
      ),
    ],
  );
}
