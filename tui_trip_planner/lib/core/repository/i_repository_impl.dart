abstract interface class IRepositoryImpl<TSource> {
  TSource get source;
  TSource? get cache;
}
