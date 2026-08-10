import 'package:e_fooodie/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';
import 'models/customer/user_profile_model.dart';
import 'screens/customer/onboarding_screen.dart';
import 'screens/customer/login_screen.dart';
import 'screens/customer/sign_up.dart';
import 'screens/customer/home_menu_screen.dart';
import 'screens/restaurant/restaurant_dashboard.dart';
import 'screens/rider/rider_dashboard.dart';
import 'screens/admin/admin_dashboard_wrapper.dart';
import 'providers/customer/user_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Check if Firebase app already exists
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      print('✅ Firebase initialized successfully!');
    } else {
      print('✅ Firebase already initialized!');
    }

    // 🌐 Realtime Database URL ko Regional Endpoint (Asia) par point kar rahe hain:
    FirebaseDatabase.instance.databaseURL =
    "https://e-fooodie-default-rtdb.asia-southeast1.firebasedatabase.app";

  } catch (e) {
    print('⚠️ Firebase initialization error: $e');
    if (Firebase.apps.isNotEmpty) {
      print('✅ Using existing Firebase app');
    }
  }

  runApp(const ProviderScope(child: EFoodieApp()));
}

class AuthWrapper extends ConsumerStatefulWidget {
  const AuthWrapper({super.key});

  @override
  ConsumerState<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends ConsumerState<AuthWrapper> {
  bool _isLoading = true;
  Widget? _homeWidget;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      await _loadUserProfile(user.uid);
    } else {
      if (mounted) {
        setState(() {
          _homeWidget = const OnboardingScreen();
          _isLoading = false;
        });
      }
    }

    // ✅ Real-time auth state listener
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      if (!mounted) return;

      if (user != null) {
        setState(() => _isLoading = true);
        await _loadUserProfile(user.uid);
      } else {
        if (mounted) {
          setState(() {
            _homeWidget = const OnboardingScreen();
            _isLoading = false;
          });
        }
      }
    });
  }

  Future<void> _loadUserProfile(String uid) async {
    try {
      final snapshot = await RTDBService.getUser(uid);

      if (!mounted) return;

      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final role = data['role'] ?? 'customer';

        final userProfile = UserProfileModel(
          name: data['name'] ?? '',
          email: data['email'] ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          userRole: role,
        );
        ref.read(userProvider.notifier).setUserProfile(userProfile);

        if (mounted) {
          setState(() {
            _homeWidget = _getDashboardByRole(role);
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _homeWidget = const OnboardingScreen();
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('❌ Error loading profile: $e');
      if (mounted) {
        setState(() {
          _homeWidget = const OnboardingScreen();
          _isLoading = false;
        });
      }
    }
  }

  Widget _getDashboardByRole(String role) {
    switch (role) {
      case 'admin':
        return const AdminDashboardWrapper();
      case 'restaurant':
        return const RestaurantDashboard();
      case 'rider':
        return const RiderDashboard();
      default:
        return const HomeMenuScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    return _homeWidget ?? const OnboardingScreen();
  }
}

class EFoodieApp extends StatelessWidget {
  const EFoodieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Foodie',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'SF Pro Display',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE21B70),
          primary: const Color(0xFFE21B70),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF222222)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
      },
    );
  }
}