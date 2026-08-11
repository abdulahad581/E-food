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

late final FirebaseDatabase regionalDatabase;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    FirebaseApp app;
    if (Firebase.apps.isEmpty) {
      app = await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      print('✅ Firebase initialized successfully!');
    } else {
      app = Firebase.app();
      print('✅ Using existing Firebase app!');
    }

    // Regional Instance Connection
    regionalDatabase = FirebaseDatabase.instanceFor(
      app: app,
      databaseURL: "https://e-fooodie-default-rtdb.asia-southeast1.firebasedatabase.app",
    );

    FirebaseDatabase.instance.databaseURL =
    "https://e-fooodie-default-rtdb.asia-southeast1.firebasedatabase.app";

  } catch (e) {
    print('⚠️ Firebase initialization error: $e');
  }

  runApp(const ProviderScope(child: EFoodieApp()));
}

// 🟢 EDITED: Ab yahan sirf aapki Image show hogi, bilkul bhi Icons show nahi honge
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/E-Foodie.png',
              width: 180,
              height: 180,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Debug console mein exact error print hoga
                print('❌ Image load error: $error');
                // Icon ki jagah bilkul blank rakh diya hai taakay koi icon show na ho
                return const SizedBox(width: 180, height: 180);
              },
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(
              color: Color(0xFFE21B70),
            ),
          ],
        ),
      ),
    );
  }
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
      return const SplashScreen();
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