import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/service_image.dart';
import '../../data/models/service_model.dart';
import 'service_details_screen.dart';

/// Step 2 - Services list with prices per kg/pc
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String _query = '';
  List<LaundryService> _services = laundryServices;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    try {
      final fetched = await ApiClient.instance.fetchServices();
      if (!mounted || fetched.isEmpty) return;
      setState(() => _services = fetched);
    } catch (_) {
      // Offline: keep the bundled catalogue (demo fallback).
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = _services
        .where((s) => s.name.toLowerCase().contains(_query.toLowerCase()) ||
            s.subtitle.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Services', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              final result = await showSearch<String>(
                context: context,
                delegate: _ServiceSearchDelegate(_services),
              );
              if (!mounted) return;
              setState(() => _query = result ?? '');
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ServiceImage(icon: Icons.local_laundry_service, color: Color(0xFF7FB3C8), height: 150),
          const SizedBox(height: 20),
          const Text('Choose Your Service', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 4),
          const Text('Professional care for your clothes', style: TextStyle(color: AppColors.textGrey)),
          if (_query.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Results for "$_query"', style: const TextStyle(color: AppColors.primary)),
          ],
          const SizedBox(height: 16),
          if (services.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Text('No services found', style: TextStyle(color: AppColors.textGrey))),
            ),
          ...services.map((service) => _serviceTile(context, service)),
        ],
      ),
    );
  }

  Widget _serviceTile(BuildContext context, LaundryService service) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ServiceDetailsScreen(service: service)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ServiceImage(icon: service.icon, color: service.color, height: 62, width: 62, borderRadius: 12, artKind: service.artKind),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(service.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark)),
                    const SizedBox(height: 2),
                    Text(service.subtitle, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${service.price.toStringAsFixed(2)} ',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text('/${service.unit}', style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.schedule, size: 13, color: AppColors.textGrey),
                      const SizedBox(width: 3),
                      Text(service.duration, style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
                    ],
                  ),
                ],
              ),
              const Icon(Icons.chevron_right, color: AppColors.textGrey),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceSearchDelegate extends SearchDelegate<String> {
  _ServiceSearchDelegate(this.services);

  final List<LaundryService> services;
  @override
  String get searchFieldLabel => 'Search services';

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, ''),
      );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final matches = services
        .where((s) => s.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ListView(
      children: matches
          .map((s) => ListTile(
                leading: Icon(s.icon, color: AppColors.primary),
                title: Text(s.name),
                subtitle: Text(s.priceLabel),
                onTap: () {
                  final nav = Navigator.of(context);
                  close(context, s.name);
                  nav.push(
                    MaterialPageRoute(builder: (_) => ServiceDetailsScreen(service: s)),
                  );
                },
              ))
          .toList(),
    );
  }
}
