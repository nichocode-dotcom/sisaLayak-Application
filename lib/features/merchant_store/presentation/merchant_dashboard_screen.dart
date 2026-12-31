import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/utils/app_snackbar.dart';
import 'package:sisa_layak_app/features/merchant_scan/data/merchant_orders_repository.dart';
import 'package:sisa_layak_app/features/merchant_scan/presentation/merchant_orders_page.dart';
import 'package:sisa_layak_app/features/merchant_scan/presentation/merchant_scan_controller.dart';
import 'package:sisa_layak_app/features/merchant_scan/presentation/merchant_scan_page.dart';
import 'package:sisa_layak_app/features/merchant_store/data/merchant_store_repository.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_bundle.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_bundle_form_screen.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_bundles_page.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_home_page.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_store_controller.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_store_profile_screen.dart';

class MerchantDashboardScreen extends StatefulWidget {
  const MerchantDashboardScreen({
    super.key,
    this.repository,
    this.ordersRepository,
  });

  final MerchantStoreRepository? repository;
  final MerchantOrdersRepository? ordersRepository;

  @override
  State<MerchantDashboardScreen> createState() =>
      _MerchantDashboardScreenState();
}

class _MerchantDashboardScreenState extends State<MerchantDashboardScreen> {
  int _selectedIndex = 0;
  late final MerchantStoreController _storeController;
  late final MerchantScanController _scanController;

  @override
  void initState() {
    super.initState();
    _storeController = MerchantStoreController(repository: widget.repository);
    _scanController = MerchantScanController(
      repository: widget.ordersRepository,
    );
    _storeController.loadAll();
    _scanController.loadOrders();
  }

  @override
  void dispose() {
    _storeController.dispose();
    _scanController.dispose();
    super.dispose();
  }

  void _openBundleForm([MerchantBundle? bundle]) {
    AppSnackbar.clear(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MerchantBundleFormScreen(
          controller: _storeController,
          initialBundle: bundle,
        ),
      ),
    );
  }

  void _switchTab(int index) {
    AppSnackbar.clear(context);
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _scanController,
      builder: (context, _) {
        final pages = [
          MerchantHomePage(
            controller: _storeController,
            pendingOrdersCount: _scanController.pendingOrders.length,
            onOpenStoreProfile: () => _switchTab(4),
            onOpenCreateBundle: _openBundleForm,
            onOpenBundlesTab: () => _switchTab(1),
          ),
          MerchantBundlesPage(
            controller: _storeController,
            onCreateBundle: _openBundleForm,
            onEditBundle: _openBundleForm,
          ),
          MerchantOrdersPage(
            controller: _scanController,
            onOpenScanner: () => _switchTab(3),
            onOpenBundlesTab: () => _switchTab(1),
          ),
          MerchantScanPage(controller: _scanController),
          MerchantStoreProfileScreen(
            controller: _storeController,
            isTab: true,
          ),
        ];

        return Scaffold(
          body: IndexedStack(index: _selectedIndex, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _switchTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Gerai',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: 'Paket',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Pesanan',
              ),
              NavigationDestination(
                icon: Icon(Icons.qr_code_scanner_outlined),
                selectedIcon: Icon(Icons.qr_code_scanner),
                label: 'Pindai',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          ),
        );
      },
    );
  }
}
