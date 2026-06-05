import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/local_datasource.dart';
import '../../data/datasources/remote/deezer_datasource.dart';
import '../../data/repositories/music_repository_impl.dart';
import '../../domain/repositories/music_repository.dart';

final deezerDatasourceProvider = Provider<DeezerDatasource>(
  (_) => DeezerDatasource(),
);

final localDatasourceProvider = FutureProvider<LocalDatasource>(
  (_) => LocalDatasource.create(),
);

final musicRepositoryAsyncProvider = FutureProvider<MusicRepository>((ref) async {
  final remote = ref.read(deezerDatasourceProvider);
  final local = await ref.read(localDatasourceProvider.future);
  return MusicRepositoryImpl(remote, local);
});
