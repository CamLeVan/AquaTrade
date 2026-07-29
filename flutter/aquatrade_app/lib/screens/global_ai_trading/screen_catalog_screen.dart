import 'package:flutter/material.dart';

import '../../data/models/listing_model.dart';
import 'admin_console_screen.dart';
import 'create_listing_screen.dart';
import 'marketplace_screen.dart';
import 'payment_status_screen.dart';
import 'ai_analysis_screen.dart';
import 'alerts_screen.dart';
import 'asset_detail_screen.dart';
import 'content_hub_screen.dart';
import 'create_order_screen.dart';
import 'exchange_screen.dart';
import 'kyc_verification_screen.dart';
import 'login_screen.dart';
import 'market_trends_screen.dart';
import 'messages_screen.dart';
import 'news_feed_screen.dart';
import 'onboarding_flow_screen.dart';
import 'portfolio_dashboard_screen.dart';
import 'register_screen.dart';
import 'risk_controls_screen.dart';
import 'settings_screen.dart';
import 'trade_tickets_screen.dart';
import 'user_directory_screen.dart';
import 'wallet_funding_screen.dart';

class ScreenCatalogScreen extends StatelessWidget {
  const ScreenCatalogScreen({super.key});

  static final groups = <_CatalogGroup>[
    _CatalogGroup(
      'Chợ & Sản phẩm',
      [
        _CatalogItem('Marketplace', MarketplaceScreen.new),
        _CatalogItem('Asset Detail', () => AssetDetailScreen(listing: _previewListing)),
        _CatalogItem('Create Listing', CreateListingScreen.new),
        _CatalogItem('Create Order', CreateOrderScreen.new),
        _CatalogItem('Payment Status', () => const PaymentStatusScreen(isSuccess: true)),
        _CatalogItem('Trade Tickets', TradeTicketsScreen.new),
        _CatalogItem('Wallet Funding', WalletFundingScreen.new),
      ],
    ),
    _CatalogGroup(
      'Thị trường & Nội dung',
      [
        _CatalogItem('Market Trends', MarketTrendsScreen.new),
        _CatalogItem('Alerts', AlertsScreen.new),
        _CatalogItem('News Feed', NewsFeedScreen.new),
        _CatalogItem('Content Hub', ContentHubScreen.new),
        _CatalogItem('AI Analysis', () => const AiAnalysisScreen()),
      ],
    ),
    _CatalogGroup(
      'Trang chủ & Vận hành',
      [
        _CatalogItem('Portfolio Dashboard', PortfolioDashboardScreen.new),
        _CatalogItem('Exchange', ExchangeScreen.new),
        _CatalogItem('Risk Controls', RiskControlsScreen.new),
        _CatalogItem('Messages', MessagesScreen.new),
        _CatalogItem('User Directory', UserDirectoryScreen.new),
        _CatalogItem('Admin Console', AdminConsoleScreen.new),
        _CatalogItem('Settings', SettingsScreen.new),
      ],
    ),
    _CatalogGroup(
      'Tài khoản',
      [
        _CatalogItem('Login', LoginScreen.new),
        _CatalogItem('Register', RegisterScreen.new),
        _CatalogItem('KYC Verification', KycVerificationScreen.new),
        _CatalogItem('Onboarding Flow', OnboardingFlowScreen.new),
      ],
    ),
  ];

  static final _previewListing = ListingModel(
    id: 'preview-listing',
    title: 'Tôm sú size 20',
    category: ListingCategory.TOM,
    species: 'Tôm sú',
    province: 'Cà Mau',
    sizeMin: 18,
    sizeMax: 22,
    pricePerFish: 250000,
    estimatedQuantity: 500,
    availableQuantity: 500,
    thumbnailUrl: 'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=800&auto=format&fit=crop&q=60',
    status: ListingStatus.AVAILABLE,
    sellerName: 'Trang trại Demo',
    aiVerified: true,
    aiHealthScore: 92,
    qualityLabel: 'Loại A',
    isFavorite: false,
    createdAt: DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AquaTrade UI Preview'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (final group in groups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                group.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  for (int i = 0; i < group.items.length; i++) ...[
                    ListTile(
                      title: Text(group.items[i].title),
                      subtitle: const Text('Tap to open'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => group.items[i].builder(),
                        ),
                      ),
                    ),
                    if (i < group.items.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CatalogGroup {
  const _CatalogGroup(this.title, this.items);
  final String title;
  final List<_CatalogItem> items;
}

class _CatalogItem {
  const _CatalogItem(this.title, this.builder);
  final String title;
  final Widget Function() builder;
}

