import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/network/connectivity_info.dart';
import '../../../../core/database/app_database.dart';

// Events
abstract class SyncEvent extends Equatable {
  const SyncEvent();
  @override List<Object?> get props => [];
}
class CheckConnectivity extends SyncEvent {
  const CheckConnectivity();
}
class SyncRequested extends SyncEvent {
  const SyncRequested();
}

// States
abstract class SyncState extends Equatable {
  const SyncState();
  @override List<Object?> get props => [];
}
class SyncInitial extends SyncState {
  const SyncInitial();
}
class SyncOnline extends SyncState {
  const SyncOnline();
}
class SyncOffline extends SyncState {
  final int pendingCount;
  const SyncOffline(this.pendingCount);
  @override List<Object?> get props => [pendingCount];
}
class Syncing extends SyncState {
  const Syncing();
}
class SyncComplete extends SyncState {
  const SyncComplete();
}
class SyncError extends SyncState {
  final String message;
  const SyncError(this.message);
  @override List<Object?> get props => [message];
}

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final ConnectivityInfo connectivity;

  SyncBloc(this.connectivity) : super(const SyncInitial()) {
    on<CheckConnectivity>(_onCheck);
    on<SyncRequested>(_onSync);
  }

  Future<void> _onCheck(CheckConnectivity event, Emitter<SyncState> emit) async {
    final online = await connectivity.isConnected;
    if (!online) {
      final db = await AppDatabase.instance.db;
      final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM sync_queue WHERE synced = 0')) ?? 0;
      emit(SyncOffline(count));
    } else {
      emit(const SyncOnline());
    }
  }

  Future<void> _onSync(SyncRequested event, Emitter<SyncState> emit) async {
    emit(const Syncing());
    // Sync logic placeholder - Phase 4 full implementation
    emit(const SyncComplete());
  }
}
