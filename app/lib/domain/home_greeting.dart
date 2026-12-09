import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_greeting.g.dart';

@riverpod
String homeGreeting(Ref ref) {
  return 'Arvi Home';
}
