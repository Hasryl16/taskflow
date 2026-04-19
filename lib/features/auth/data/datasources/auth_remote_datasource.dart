import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(String email, String password, String fullName);
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
  Stream<UserModel?> get authStateChanges;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient client;
  AuthRemoteDataSourceImpl(this.client);

  @override
  Future<UserModel> signIn(String email, String password) async {
    try {
      final res = await client.auth.signInWithPassword(email: email, password: password);
      if (res.user == null) throw const AppAuthException('No user returned');
      final profile = await client.from('profiles').select().eq('id', res.user!.id).single();
      return UserModel.fromSupabaseUser(res.user!, profile);
    } on AuthException catch (e) {
      // Catches Supabase's AuthException (from gotrue)
      throw AppAuthException(e.message);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserModel> signUp(String email, String password, String fullName) async {
    try {
      final res = await client.auth.signUp(
        email: email, password: password,
        data: {'full_name': fullName},
      );
      if (res.user == null) throw const AppAuthException('Signup failed');
      // Do not send role — DB trigger handle_new_user sets default 'employee'
      await client.from('profiles').upsert({
        'id': res.user!.id,
        'email': email,
        'full_name': fullName,
        // NO role field — DB trigger handles it with default 'employee'
      });
      final profile = await client.from('profiles').select().eq('id', res.user!.id).single();
      return UserModel.fromSupabaseUser(res.user!, profile);
    } on AuthException catch (e) {
      // Catches Supabase's AuthException (from gotrue)
      throw AppAuthException(e.message);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> signOut() async => client.auth.signOut();

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = client.auth.currentUser;
    if (user == null) return null;
    try {
      final profile = await client.from('profiles').select().eq('id', user.id).single();
      return UserModel.fromSupabaseUser(user, profile);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<UserModel?> get authStateChanges => client.auth.onAuthStateChange.asyncMap((event) async {
    final user = event.session?.user;
    if (user == null) return null;
    try {
      final profile = await client.from('profiles').select().eq('id', user.id).single();
      return UserModel.fromSupabaseUser(user, profile);
    } catch (_) {
      return null;
    }
  });
}
