/// Supabase project settings.
///
/// Fill these in from your Supabase dashboard:
/// Project Settings -> API Keys. Use the "anon public" key (Legacy API keys
/// tab) or the newer "publishable" key (sb_publishable_...); both work.
/// Do NOT put the service_role / secret key here.
class Config {
  static const String supabaseUrl = 'https://ywtpdohuvdfjtbuugkkx.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_O9axLVxNoY-Bw7VdgXe4Dw_Mfdp4Fjl';

  /// Internal email domain used to turn reg numbers / usernames into
  /// Supabase Auth emails. The user never sees this.
  static const String emailDomain = 'has.test';
}
