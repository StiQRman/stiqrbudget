import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_theme.dart';

class SiteNavLinks extends StatelessWidget {
  final String activeRoute;

  const SiteNavLinks({super.key, required this.activeRoute});

  Future<void> _openStaticPage(String path) async {
    final uri = kIsWeb
        ? Uri.base.resolve(path)
        : Uri.parse('https://stiqrbudget.com$path');
    await launchUrl(uri, mode: LaunchMode.platformDefault);
  }

  void _navigateInternal(BuildContext context, String route) {
    if (route == activeRoute) return;
    if (route == '/') {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false);
    } else {
      Navigator.of(context).pushNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accent = Theme.of(context).colorScheme.primary;

    final items = <Widget>[
      _navItem(
        context,
        label: 'Home',
        isActive: activeRoute == '/',
        colors: colors,
        accent: accent,
        onTap: () => _navigateInternal(context, '/'),
      ),
      _navItem(
        context,
        label: 'About',
        isActive: activeRoute == '/about',
        colors: colors,
        accent: accent,
        onTap: () => _navigateInternal(context, '/about'),
      ),
      _navItem(
        context,
        label: 'Pricing',
        isActive: activeRoute == '/pricing',
        colors: colors,
        accent: accent,
        onTap: () => _navigateInternal(context, '/pricing'),
      ),
      _navItem(
        context,
        label: 'Blog',
        isActive: activeRoute == '/blog',
        colors: colors,
        accent: accent,
        onTap: () => _navigateInternal(context, '/blog'),
      ),
      _navItem(
        context,
        label: 'Try Demo',
        isActive: activeRoute == '/demo',
        colors: colors,
        accent: accent,
        onTap: () => _navigateInternal(context, '/demo'),
      ),
      _navItem(
        context,
        label: 'Privacy',
        isActive: activeRoute == '/privacy',
        colors: colors,
        accent: accent,
        onTap: () => _navigateInternal(context, '/privacy'),
      ),
      if (kIsWeb) ...[
        _navItem(
          context,
          label: 'AI Facts',
          isActive: false,
          colors: colors,
          accent: accent,
          onTap: () => _openStaticPage('/ai-facts.html'),
        ),
        _navItem(
          context,
          label: 'Compare',
          isActive: false,
          colors: colors,
          accent: accent,
          onTap: () => _openStaticPage('/compare.html'),
        ),
        _navItem(
          context,
          label: 'llms.txt',
          isActive: false,
          colors: colors,
          accent: accent,
          onTap: () => _openStaticPage('/llms.txt'),
        ),
      ],
    ];

    final separated = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) {
        separated.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              '·',
              style: TextStyle(
                color: colors.textSecondary.withValues(alpha: 0.6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }
      separated.add(items[i]);
    }

    const compareTargets = <(String, String)>[
      ('vs YNAB', '/compare/ynab.html'),
      ('vs EveryDollar', '/compare/everydollar.html'),
      ('vs Goodbudget', '/compare/goodbudget.html'),
      ('vs Spreadsheets', '/compare/spreadsheets.html'),
    ];
    final compareItems = <Widget>[
      Text(
        'Compare:',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: colors.textSecondary.withValues(alpha: 0.8),
        ),
      ),
    ];
    for (var i = 0; i < compareTargets.length; i++) {
      if (i > 0) {
        compareItems.add(
          Text(
            '·',
            style: TextStyle(
              color: colors.textSecondary.withValues(alpha: 0.6),
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }
      final (label, path) = compareTargets[i];
      compareItems.add(
        _navItem(
          context,
          label: label,
          isActive: false,
          colors: colors,
          accent: accent,
          fontSize: 12.5,
          onTap: () => _openStaticPage(path),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: separated,
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: compareItems,
        ),
      ],
    );
  }

  Widget _navItem(
    BuildContext context, {
    required String label,
    required bool isActive,
    required AppColors colors,
    required Color accent,
    required VoidCallback onTap,
    double fontSize = 13.5,
  }) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          color: isActive ? accent : colors.textSecondary,
        ),
      ),
    );
  }
}
