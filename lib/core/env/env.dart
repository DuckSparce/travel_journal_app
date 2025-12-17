import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env.dev') 
abstract class Env {
  @EnviedField(varName: 'SUPABASE_URL', obfuscate: true)
  static final String supabaseUrl = _Env.supabaseUrl;

  @EnviedField(varName: 'SUPABASE_KEY', obfuscate: true)
  static final String supabaseKey = _Env.supabaseKey;
}