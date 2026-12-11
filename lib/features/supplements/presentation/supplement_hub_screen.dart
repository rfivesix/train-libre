import 'package:material_ui/material_ui.dart';

import '../catalog/supplement_catalog.dart';
import '../catalog/supplement_catalog_screen.dart';
import '../data/sources/supplement_local_data_source.dart';
import '../data/supplement_repository_impl.dart';
import '../domain/repositories/supplement_repository.dart';

class SupplementHubScreen extends StatelessWidget {
  const SupplementHubScreen({super.key, this.repository, this.catalog});
  final SupplementRepository? repository;
  final SupplementCatalog? catalog;

  @override
  Widget build(BuildContext context) => SupplementCatalogScreen(
    repository:
        repository ??
        SupplementRepositoryImpl(
          localDataSource: SupplementLocalDataSource.instance,
        ),
    catalog: catalog,
  );
}
