import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/service_model.dart';
import '../screens/service_details_screen.dart';

class ServiceSearchDelegate extends SearchDelegate<String> {
  ServiceSearchDelegate(this.services);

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
                    MaterialPageRoute(
                        builder: (_) => ServiceDetailsScreen(service: s)),
                  );
                },
              ))
          .toList(),
    );
  }
}
