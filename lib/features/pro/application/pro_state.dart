class ProState {
  final bool isPro;
  const ProState(this.isPro);

  factory ProState.initial() => const ProState(false);
}
