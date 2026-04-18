import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(String email, String password, String fullName, String role);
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
      if (res.user == null) throw const AuthException('No user returned');
      final profile = await client.from('profiles').select().eq('id', res.user!.id).single();
      return UserModel.fromSupabaseUser(res.user!, profile);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserModel> signUp(String email, String password, String fullName, String role) async {
    try {
      final res = await client.auth.signUp(
        email: email, password: password,
        data: {'full_name': fullName},
      );
      if (res.user == null) throw const AuthException('Signup failed');
      await client.from('profiles').upsert({'id': res.user!.id, 'email': email, 'full_name': fullName, 'role': role});
      final profile = await client.from('profiles').select().eq('id', res.user!.id).single();
      return UserModel.fromSupabaseUser(res.user!, profile);
    } on AuthException catch (e) {
      throw AuthException(e.message);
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
