import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/dependency_injection.dart';
import '../../features/auth/domain/auth_models.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/location_onboarding_screen.dart';
import '../../features/auth/presentation/screens/language_picker_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/auth/presentation/screens/privacy_consent_screen.dart';
import '../../features/auth/presentation/screens/phone_otp_screen.dart';
import '../../features/auth/presentation/screens/mock_identity_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/home/presentation/screens/farmer_home_screen.dart';
import '../../features/home/presentation/screens/farmer_my_crops_screen.dart';
import '../../features/home/presentation/screens/business_home_screen.dart';
import '../../features/profile/presentation/screens/farmer_profile_setup_screen.dart';
import '../../features/profile/presentation/screens/business_profile_setup_screen.dart';
import '../../features/profile/presentation/screens/business_verification_screen.dart';
import '../../features/profile/presentation/screens/farmer_profile_screen.dart';
import '../../features/profile/presentation/screens/account_deletion_screen.dart';
import '../../features/disease_detection/domain/diagnosis_models.dart';
import '../../features/disease_detection/presentation/screens/camera_scan_screen.dart';
import '../../features/disease_detection/presentation/screens/scan_result_screen.dart';
import '../../features/disease_detection/presentation/screens/scan_history_screen.dart';
import '../../features/voice/presentation/screens/voice_assistant_screen.dart';
import '../../features/schemes/domain/scheme_models.dart';
import '../../features/schemes/presentation/screens/schemes_list_screen.dart';
import '../../features/schemes/presentation/screens/scheme_detail_screen.dart';
import '../../features/marketplace/domain/marketplace_models.dart';
import '../../features/marketplace/presentation/screens/farmer_market_screen.dart';
import '../../features/marketplace/presentation/screens/create_listing_screen.dart';
import '../../features/marketplace/presentation/screens/business_find_crops_screen.dart';
import '../../features/marketplace/presentation/screens/listing_detail_screen.dart';
import '../../features/marketplace/presentation/screens/order_tracking_screen.dart';
import '../../features/marketplace/presentation/screens/business_orders_screen.dart';
import '../../features/chat/domain/chat_models.dart';
import '../../features/chat/presentation/screens/chat_inbox_screen.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/calls/presentation/screens/call_screen.dart';
import '../../features/satellite/presentation/screens/farm_boundary_map_screen.dart';
import '../../features/insurance/presentation/screens/insurance_home_screen.dart';
import '../../features/insurance/presentation/screens/insurance_apply_screen.dart';
import '../../features/insurance/presentation/screens/crop_loss_report_screen.dart';
import 'route_names.dart';

// Phase 6 Placeholder Screen
class PlaceholderScreen extends StatelessWidget {
  final String title;
  final String? subtitle;

  const PlaceholderScreen({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 12),
                Text(
                  subtitle!,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Shell Scaffolds
class FarmerShellScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const FarmerShellScaffold({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.eco_outlined),
            activeIcon: Icon(Icons.eco),
            label: 'My Crops',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Market',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class BusinessShellScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const BusinessShellScaffold({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            activeIcon: Icon(Icons.search),
            label: 'Find Crops',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business_outlined),
            activeIcon: Icon(Icons.business),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final currentUser = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: false,
    redirect: (BuildContext context, GoRouterState state) {
      final path = state.uri.path;

      // Allow public routes
      final isPublicRoute = path == RouteNames.splash ||
          path.startsWith('/onboarding') ||
          path == RouteNames.phoneAuth ||
          path == RouteNames.identityCheck ||
          path == RouteNames.login;

      if (currentUser == null) {
        if (!isPublicRoute) {
          return RouteNames.locationOnboarding;
        }
        return null;
      }

      // Check Business Verification Guard:
      // "Pending users cannot use the marketplace"
      if (currentUser.isBusiness &&
          currentUser.businessStatus == BusinessVerificationStatus.pending) {
        if (path.startsWith('/business/find-crops') ||
            path.startsWith('/market')) {
          return RouteNames.businessVerificationStatus;
        }
      }

      // Prevent Farmer from accessing Business shell and vice-versa
      if (currentUser.isFarmer && path.startsWith('/business')) {
        return RouteNames.farmerHome;
      }
      if (currentUser.isBusiness && path.startsWith('/farmer')) {
        return RouteNames.businessHome;
      }

      return null;
    },
    routes: [
      // 1. Splash Screen
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // 2. Location Explanation
      GoRoute(
        path: RouteNames.locationOnboarding,
        builder: (context, state) => const LocationOnboardingScreen(),
      ),

      // 3. Language Suggestion & Full 23-Locale Picker
      GoRoute(
        path: RouteNames.languagePicker,
        builder: (context, state) {
          final detectedState = state.uri.queryParameters['detectedState'];
          return LanguagePickerScreen(detectedState: detectedState);
        },
      ),

      // 4. Role Selection (Farmer vs Business)
      GoRoute(
        path: RouteNames.roleSelection,
        builder: (context, state) => const RoleSelectionScreen(),
      ),

      // 5. Purpose-Wise Privacy Consent
      GoRoute(
        path: RouteNames.privacyConsent,
        builder: (context, state) {
          final role = state.uri.queryParameters['role'] ?? 'farmer';
          return PrivacyConsentScreen(role: role);
        },
      ),

      // 6. Phone OTP Auth (Mock OTP 123456)
      GoRoute(
        path: RouteNames.phoneAuth,
        builder: (context, state) {
          final role = state.uri.queryParameters['role'] ?? 'farmer';
          return PhoneOtpScreen(role: role);
        },
      ),

      // 7. Demo Identity Check (Mock Aadhaar Safety)
      GoRoute(
        path: RouteNames.identityCheck,
        builder: (context, state) {
          final userId = state.uri.queryParameters['userId'] ?? 'demo-user';
          final role = state.uri.queryParameters['role'] ?? 'farmer';
          return MockIdentityScreen(userId: userId, role: role);
        },
      ),

      // 8a. Farmer Profile Setup
      GoRoute(
        path: RouteNames.farmerProfileSetup,
        builder: (context, state) => const FarmerProfileSetupScreen(),
      ),

      // 8b. Business Profile Setup
      GoRoute(
        path: RouteNames.businessProfileSetup,
        builder: (context, state) => const BusinessProfileSetupScreen(),
      ),

      // 9. Business Verification Status
      GoRoute(
        path: RouteNames.businessVerificationStatus,
        builder: (context, state) => const BusinessVerificationScreen(),
      ),

      // 10. Login
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),

      // Farmer Bottom Navigation Shell (5 Tabs)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return FarmerShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.farmerHome,
                builder: (context, state) => const FarmerHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.farmerMyCrops,
                builder: (context, state) => const FarmerMyCropsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.farmerMarket,
                builder: (context, state) => const FarmerMarketScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.farmerMessages,
                builder: (context, state) => const ChatInboxScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.farmerProfile,
                builder: (context, state) => const FarmerProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Business Bottom Navigation Shell (5 Tabs)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return BusinessShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.businessHome,
                builder: (context, state) => const BusinessHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.businessFindCrops,
                builder: (context, state) => const BusinessFindCropsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.businessOrders,
                builder: (context, state) => const BusinessOrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.businessMessages,
                builder: (context, state) => const ChatInboxScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.businessProfile,
                builder: (context, state) => const PlaceholderScreen(
                  title: 'Business Profile',
                  subtitle: 'Corporate details & warehouse address',
                ),
              ),
            ],
          ),
        ],
      ),

      // Feature: Disease Scan
      GoRoute(
        path: RouteNames.scanCrop,
        builder: (context, state) => const CameraScanScreen(),
      ),
      GoRoute(
        path: RouteNames.scanResult,
        builder: (context, state) {
          final record = state.extra as DiagnosisRecord? ??
              DiagnosisRecord(
                id: 'diag-fallback',
                cropName: 'Tomato',
                likelyDiseaseOrPest: 'Early Blight (DEMO)',
                confidencePercentage: 88.0,
                confidenceLevel: DiagnosisConfidenceLevel.high,
                severity: 'Moderate',
                symptoms: ['Dark rings on lower leaves'],
                preventionTips: ['Ensure air circulation'],
                photoPaths: ['mock_assets/sample.jpg'],
                timestamp: DateTime.now(),
              );
          return ScanResultScreen(record: record);
        },
      ),
      GoRoute(
        path: RouteNames.scanHistory,
        builder: (context, state) => const ScanHistoryScreen(),
      ),

      // Feature: Voice Assistant
      GoRoute(
        path: RouteNames.voiceAssistant,
        builder: (context, state) => const VoiceAssistantScreen(),
      ),

      // Feature: Schemes
      GoRoute(
        path: RouteNames.schemesList,
        builder: (context, state) => const SchemesListScreen(),
      ),
      GoRoute(
        path: RouteNames.schemeDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'scheme-01';
          final initial = state.extra as GovtScheme?;
          return SchemeDetailScreen(schemeId: id, initialScheme: initial);
        },
      ),

      // Feature: Marketplace & Negotiation
      GoRoute(
        path: RouteNames.createListing,
        builder: (context, state) => const CreateListingScreen(),
      ),
      GoRoute(
        path: RouteNames.listingDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'lst-101';
          final initial = state.extra as CropListing?;
          return ListingDetailScreen(listingId: id, initialListing: initial);
        },
      ),
      GoRoute(
        path: '/market/orders/:orderId',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? 'ORD-MOCK-9912';
          final initial = state.extra as MarketplaceOrder?;
          return OrderTrackingScreen(orderId: orderId, initialOrder: initial);
        },
      ),

      // Feature: Chat & Messages
      GoRoute(
        path: RouteNames.chatDetail,
        builder: (context, state) {
          final threadId = state.pathParameters['threadId'] ?? 'th-101';
          final initial = state.extra as ChatThread?;
          return ChatDetailScreen(threadId: threadId, initialThread: initial);
        },
      ),

      // Feature: Calls (Audio & Video)
      GoRoute(
        path: RouteNames.activeCall,
        builder: (context, state) {
          final callId = state.pathParameters['callId'] ?? 'call-demo-01';
          return CallScreen(callId: callId);
        },
      ),

      // Feature: Satellite Farm Polygon & NDVI
      GoRoute(
        path: RouteNames.farmBoundaryMap,
        builder: (context, state) => const FarmBoundaryMapScreen(),
      ),

      // Feature: Insurance & Loss Claims (Phase 6)
      GoRoute(
        path: RouteNames.insuranceHome,
        builder: (context, state) => const InsuranceHomeScreen(),
      ),
      GoRoute(
        path: RouteNames.insuranceApply,
        builder: (context, state) {
          final planId = state.pathParameters['planId'] ?? 'plan-priv-01';
          return InsuranceApplyScreen(planId: planId);
        },
      ),
      GoRoute(
        path: RouteNames.cropLossReport,
        builder: (context, state) => const CropLossReportScreen(),
      ),
      GoRoute(
        path: RouteNames.deleteAccount,
        builder: (context, state) => const AccountDeletionScreen(),
      ),
    ],
  );
});
