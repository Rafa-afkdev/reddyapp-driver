import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/order_entity.dart';
import '../../../domain/usecases/get_pending_orders_usecase.dart';
import '../../../domain/usecases/get_driver_history_usecase.dart';
import '../../../domain/usecases/accept_order_usecase.dart';
import 'orders_event.dart';
import 'orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final GetPendingOrdersUseCase getPendingOrdersUseCase;
  final GetDriverHistoryUseCase getDriverHistoryUseCase;
  final AcceptOrderUseCase acceptOrderUseCase;

  List<OrderEntity> _latestPending = [];
  List<OrderEntity> _latestHistory = [];
  StreamSubscription? _pendingSubscription;
  StreamSubscription? _historySubscription;

  OrdersBloc({
    required this.getPendingOrdersUseCase,
    required this.getDriverHistoryUseCase,
    required this.acceptOrderUseCase,
  }) : super(OrdersInitial()) {
    on<OrdersLoadRequested>(_onOrdersLoadRequested);
    on<OrdersStreamUpdated>(_onOrdersStreamUpdated);
    on<OrdersToggleOnlineRequested>(_onOrdersToggleOnlineRequested);
    on<OrdersAcceptRequested>(_onOrdersAcceptRequested);
    on<OrdersAddressChanged>(_onOrdersAddressChanged);
  }

  Future<void> _onOrdersLoadRequested(
    OrdersLoadRequested event,
    Emitter<OrdersState> emit,
  ) async {
    emit(OrdersLoading());

    await _pendingSubscription?.cancel();
    await _historySubscription?.cancel();

    _pendingSubscription = getPendingOrdersUseCase().listen(
      (orders) {
        _latestPending = orders;
        add(OrdersStreamUpdated(pendingOrders: _latestPending, historyOrders: _latestHistory));
      },
      onError: (e) {
        add(OrdersStreamUpdated(pendingOrders: _latestPending, historyOrders: _latestHistory));
      },
    );

    _historySubscription = getDriverHistoryUseCase(event.driverId).listen(
      (orders) {
        _latestHistory = orders;
        add(OrdersStreamUpdated(pendingOrders: _latestPending, historyOrders: _latestHistory));
      },
      onError: (e) {
        add(OrdersStreamUpdated(pendingOrders: _latestPending, historyOrders: _latestHistory));
      },
    );
  }

  void _onOrdersStreamUpdated(
    OrdersStreamUpdated event,
    Emitter<OrdersState> emit,
  ) {
    final currentState = state;
    if (currentState is OrdersLoaded) {
      emit(currentState.copyWith(
        pendingOrders: event.pendingOrders,
        historyOrders: event.historyOrders,
      ));
    } else {
      emit(OrdersLoaded(
        pendingOrders: event.pendingOrders,
        historyOrders: event.historyOrders,
        isOnline: false,
        selectedAddress: null,
      ));
    }
  }

  void _onOrdersToggleOnlineRequested(
    OrdersToggleOnlineRequested event,
    Emitter<OrdersState> emit,
  ) {
    final currentState = state;
    if (currentState is OrdersLoaded) {
      emit(currentState.copyWith(isOnline: !currentState.isOnline));
    }
  }

  Future<void> _onOrdersAcceptRequested(
    OrdersAcceptRequested event,
    Emitter<OrdersState> emit,
  ) async {
    try {
      await acceptOrderUseCase(event.orderId, event.driverId);
    } catch (e) {
      // Manejar error en caso de que falle la actualización
    }
  }

  void _onOrdersAddressChanged(
    OrdersAddressChanged event,
    Emitter<OrdersState> emit,
  ) {
    final currentState = state;
    if (currentState is OrdersLoaded) {
      if (event.selectedAddress == null) {
        emit(currentState.copyWith(clearSelectedAddress: true));
      } else {
        emit(currentState.copyWith(selectedAddress: event.selectedAddress));
      }
    }
  }

  @override
  Future<void> close() async {
    await _pendingSubscription?.cancel();
    await _historySubscription?.cancel();
    return super.close();
  }
}
