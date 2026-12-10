import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../../shared/localization.dart';
import '../file_server/file_server_paths.dart';

class DirectoryBreadcrumb extends StatelessWidget {
  const DirectoryBreadcrumb({
    required this.directory,
    required this.root,
    required this.onOpen,
    this.locked = false,
    this.currentKey,
    this.collapseRoot = false,
    super.key,
  });

  final String directory;
  final String root;
  final ValueChanged<String> onOpen;
  final bool locked;
  final Key? currentKey;
  final bool collapseRoot;

  @override
  Widget build(BuildContext context) {
    final crumbs = <(String, String)>[];
    if (directory.startsWith(root)) {
      crumbs.add((context.l10n.rootDirectory, root));
      var path = root;
      for (final segment
          in directory
              .substring(root.length)
              .split('/')
              .where((s) => s.isNotEmpty)) {
        path = '$path$segment/';
        crumbs.add((Uri.decodeComponent(segment), path));
      }
    } else if (directory.isNotEmpty) {
      crumbs.add((displayFileServerPath(directory), directory));
    }

    final ancestors = crumbs.length > 1
        ? crumbs.sublist(collapseRoot ? 0 : 1, crumbs.length - 1)
        : const <(String, String)>[];
    return FBreadcrumb(
      children: [
        if (crumbs.length > 1 && !collapseRoot)
          FBreadcrumbItem(
            onPress: locked ? null : () => onOpen(root),
            child: Text(crumbs.first.$1),
          ),
        if (ancestors.isNotEmpty)
          FBreadcrumbItem.collapsed(
            key: const ValueKey('directory-ancestors'),
            semanticsLabel: context.l10n.parentDirectories,
            maxHeight: 320,
            menu: [
              FItemGroup(
                children: [
                  for (final (label, path) in ancestors)
                    FItem(
                      key: ValueKey('directory-ancestor-$path'),
                      title: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onPress: locked ? null : () => onOpen(path),
                    ),
                ],
              ),
            ],
          ),
        if (crumbs.isNotEmpty)
          Expanded(
            child: FBreadcrumbItem(
              current: true,
              child: Text(
                crumbs.last.$1,
                key: currentKey,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
          ),
      ],
    );
  }
}
