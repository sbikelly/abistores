import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_login_screen.dart';
import 'screens/product_catalog_screen.dart';
import 'services/admin_auth_service.dart';
import 'services/sample_data_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize sample data in background
  SampleDataService.populateSampleData();
  
  runApp(const AbiStoresApp());
}

class AbiStoresApp extends StatelessWidget {
  const AbiStoresApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ProductProvider()),
        ChangeNotifierProvider(create: (context) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'AbiStores',
      theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2196F3),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
        ),
        home: const AppHomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AppHomeScreen extends StatelessWidget {
  const AppHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: AdminAuthService().isLoggedIn(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isAdminLoggedIn = snapshot.data ?? false;

        if (isAdminLoggedIn) {
          return FutureBuilder(
            future: AdminAuthService().getCurrentAdmin(),
            builder: (context, adminSnapshot) {
              if (adminSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              
              final admin = adminSnapshot.data;
              if (admin != null) {
                return AdminDashboardScreen(admin: admin);
              } else {
                return const AdminLoginScreen();
              }
            },
          );
        }

        // Show the regular customer app
        return const ProductCatalogScreen();
      },
    );
  }
}
