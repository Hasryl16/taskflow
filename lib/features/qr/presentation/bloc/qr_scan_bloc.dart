import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../tasks/domain/entities/task_entity.dart';
import '../../../tasks/domain/repositories/task_repository.dart';

// Events
abstract class QRScanEvent extends Equatable {
  const QRScanEvent();
  @override List<Object?> get props => [];
}
class StartScan extends QRScanEvent {
  const StartScan();
}
class CodeScanned extends QRScanEvent {
  final String code;
  const CodeScanned(this.code);
  @override List<Object?> get props => [code];
}
class ManualCodeEntered extends QRScanEvent {
  final String code;
  const ManualCodeEntered(this.code);
  @override List<Object?> get props => [code];
}

// States
abstract class QRScanState extends Equatable {
  const QRScanState();
  @override List<Object?> get props => [];
}
class QRScanIdle extends QRScanState {
  const QRScanIdle();
}
class QRScanning extends QRScanState {
  const QRScanning();
}
class QRValidating extends QRScanState {
  const QRValidating();
}
class QRValidated extends QRScanState {
  final TaskEntity task;
  const QRValidated(this.task);
  @override List<Object?> get props => [task];
}
class QRInvalid extends QRScanState {
  final String reason;
  const QRInvalid(this.reason);
  @override List<Object?> get props => [reason];
}
class QRError extends QRScanState {
  final String message;
  const QRError(this.message);
  @override List<Object?> get props => [message];
}

class QRScanBloc extends Bloc<QRScanEvent, QRScanState> {
  final TaskRepository taskRepo;
  bool _scanned = false;

  QRScanBloc(this.taskRepo) : super(const QRScanIdle()) {
    on<StartScan>((e, emit) { _scanned = false; emit(const QRScanning()); });
    on<CodeScanned>(_onCode);
    on<ManualCodeEntered>(_onCode);
  }

  Future<void> _onCode(QRScanEvent event, Emitter<QRScanState> emit) async {
    if (_scanned) return;
    _scanned = true;
    final code = event is CodeScanned ? event.code : (event as ManualCodeEntered).code;
    emit(const QRValidating());
    final result = await taskRepo.getTaskByQrCode(code);
    result.fold(
      (f) => emit(const QRInvalid('Task not found or not assigned to you')),
      (task) => emit(QRValidated(task)),
    );
  }
}
