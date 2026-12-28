import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/overlays/overlay_manager.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/app_list_view.dart';

/// Asks for one of [options], each a label and its value.
Future<T?> pickOne<T extends Object>(String title, List<(String, T)> options) =>
    getIt<OverlayManager>().bottomSheet<T>(
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(maxHeight: context.height * 0.7),
        decoration: BoxDecoration(
          color: context.colorScheme.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: .min,
            children: [
              Padding(
                padding: AppPaddings.allLg,
                child: Text(title, style: context.textTheme.titleMedium),
              ),
              Flexible(
                child: Material(
                  type: MaterialType.transparency,
                  child: AppListView.builder(
                    shrinkWrap: true,
                    animated: false,
                    itemCount: options.length,
                    itemBuilder: (context, i) => ListTile(
                      title: Text(options[i].$1),
                      onTap: () => AppNavigation.pop<T>(options[i].$2, context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
