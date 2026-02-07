import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/supported_locales.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../core/services/local_storage.dart';

/// Language selection page
class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  String _selectedLocale = 'en';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadSelectedLocale();
  }

  Future<void> _loadSelectedLocale() async {
    final storage = getIt<LocalStorage>();
    final locale = storage.getLocale();
    if (locale != null && mounted) {
      setState(() => _selectedLocale = locale);
    }
  }

  Future<void> _saveLocale(String localeCode) async {
    final storage = getIt<LocalStorage>();
    await storage.setLocale(localeCode);
    setState(() => _selectedLocale = localeCode);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Language changed to ${SupportedLocales.getName(localeCode)}',),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  List<MapEntry<String, String>> get _filteredLocales {
    final locales = SupportedLocales.localeEntries;
    if (_searchQuery.isEmpty) return locales;

    return locales.where((entry) {
      final name = entry.value.toLowerCase();
      final code = entry.key.toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || code.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredLocales = _filteredLocales;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Language'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search languages...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Language list
          Expanded(
            child: ListView.builder(
              itemCount: filteredLocales.length,
              itemBuilder: (context, index) {
                final entry = filteredLocales[index];
                final code = entry.key;
                final name = entry.value;
                final isSelected = _selectedLocale == code;
                final isRTL = SupportedLocales.isRTL(code);

                return ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      code
                          .toUpperCase()
                          .substring(0, code.length > 2 ? 2 : code.length),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: isSelected
                                ? Theme.of(context)
                                    .colorScheme
                                    .onPrimaryContainer
                                : null,
                            fontWeight: isSelected ? FontWeight.bold : null,
                          ),
                    ),
                  ),
                  title: Text(
                    name,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: isSelected ? FontWeight.bold : null,
                        ),
                  ),
                  subtitle: Row(
                    children: [
                      Text(code),
                      if (isRTL) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).colorScheme.tertiaryContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'RTL',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onTertiaryContainer,
                                      fontSize: 10,
                                    ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  trailing: isSelected
                      ? Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () => _saveLocale(code),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
