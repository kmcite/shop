import 'package:flutter/widgets.dart';

typedef ProviderFactory<T> = T Function(BuildContext context);

_ReactiveObserver? _activeObserver;
final Map<Object, void Function()> _pendingTasks = {};
int _batchDepth = 0;
bool _flushingTasks = false;

T batch<T>(T Function() action) {
  _batchDepth++;
  try {
    return action();
  } finally {
    _batchDepth--;
    if (_batchDepth == 0) _flushTasks();
  }
}

T untracked<T>(T Function() action) {
  final previousObserver = _activeObserver;
  _activeObserver = null;
  try {
    return action();
  } finally {
    _activeObserver = previousObserver;
  }
}

void _scheduleTask(Object key, void Function() task) {
  if (_batchDepth > 0 || _flushingTasks) {
    _pendingTasks[key] = task;
    return;
  }
  task();
}

void _flushTasks() {
  if (_flushingTasks) return;
  _flushingTasks = true;
  try {
    while (_pendingTasks.isNotEmpty) {
      final key = _pendingTasks.keys.first;
      final task = _pendingTasks.remove(key)!;
      task();
    }
  } finally {
    _flushingTasks = false;
  }
}

abstract class _ReactiveObserver {
  void _dependOn(ReadSignal<dynamic> dependency);
  void _invalidate();
}

abstract class ReadSignal<T> {
  final Set<_ReactiveObserver> _dependents = {};
  final Set<void Function(T)> _listeners = {};

  T get value {
    _activeObserver?._dependOn(this);
    return _read();
  }

  /// Reads the current value without registering a reactive dependency.
  T peek() => _read();

  T _read();

  void Function() listen(
    void Function(T value) listener, {
    bool fireImmediately = false,
  }) {
    final current = value;
    _listeners.add(listener);
    if (fireImmediately) untracked(() => listener(current));
    return () {
      _listeners.remove(listener);
    };
  }

  void _notifyListeners(T current) {
    if (_listeners.isEmpty) return;
    if (_listeners.length == 1) {
      final listener = _listeners.first;
      untracked(() => listener(current));
      return;
    }
    for (final listener in List.of(_listeners, growable: false)) {
      if (_listeners.contains(listener)) {
        untracked(() => listener(current));
      }
    }
  }

  void _notifyDependents() {
    if (_dependents.isEmpty) return;
    if (_dependents.length == 1) {
      _dependents.first._invalidate();
      return;
    }
    for (final dependent in List.of(_dependents, growable: false)) {
      dependent._invalidate();
    }
  }
}

class Signal<T> extends ReadSignal<T> {
  Signal(this._value);

  T _value;

  /// Exposes a read-only view of this signal.
  ReadSignal<T> get readonly => this;

  @override
  T _read() => _value;

  set value(T next) {
    if (_value == next) return;
    _value = next;
    batch(() {
      _notifyDependents();
      if (_listeners.isNotEmpty) {
        _scheduleTask(this, _notifyCurrentListeners);
      }
    });
  }

  void _notifyCurrentListeners() => _notifyListeners(_value);

  void update(T Function(T current) update) {
    value = update(value);
  }
}

class Computed<T> extends ReadSignal<T> implements _ReactiveObserver {
  Computed(this._compute);

  final T Function() _compute;
  Set<ReadSignal<dynamic>> _dependencies = {};
  Set<ReadSignal<dynamic>> _nextDependencies = {};
  T? _cachedValue;
  T? _previousValue;
  bool _hasValue = false;
  bool _hadValueBeforeInvalidation = false;
  bool _dirty = true;
  bool _computing = false;
  bool _notificationPending = false;
  bool _disposed = false;

  @override
  T _read() {
    if (!_dirty) return _cachedValue as T;
    if (_computing) {
      throw StateError('A computed signal cannot depend on itself.');
    }

    final nextDependencies = _nextDependencies..clear();
    final previousObserver = _activeObserver;
    _activeObserver = this;
    _computing = true;

    late final T nextValue;
    try {
      nextValue = _compute();
    } finally {
      _activeObserver = previousObserver;
      _computing = false;
    }

    if (!_disposed) {
      for (final dependency in _dependencies) {
        if (!nextDependencies.contains(dependency)) {
          dependency._dependents.remove(this);
        }
      }
      for (final dependency in nextDependencies) {
        if (!_dependencies.contains(dependency)) {
          dependency._dependents.add(this);
        }
      }
      final previousDependencies = _dependencies;
      _dependencies = nextDependencies;
      _nextDependencies = previousDependencies..clear();
    } else {
      nextDependencies.clear();
    }

    _cachedValue = nextValue;
    _hasValue = true;
    _dirty = false;
    return nextValue;
  }

  @override
  void _dependOn(ReadSignal<dynamic> dependency) {
    _nextDependencies.add(dependency);
  }

  @override
  void _invalidate() {
    if (_disposed) return;
    if (!_dirty) {
      _dirty = true;
      if (!_notificationPending) {
        _previousValue = _cachedValue;
        _hadValueBeforeInvalidation = _hasValue;
      }
      _notifyDependents();
    }
    if (_listeners.isEmpty || _notificationPending) return;

    _notificationPending = true;
    _scheduleTask(this, _flushNotification);
  }

  void _flushNotification() {
    if (_disposed) {
      _notificationPending = false;
      return;
    }
    final nextValue = _read();
    final changed = _hadValueBeforeInvalidation && _previousValue != nextValue;
    _notificationPending = false;
    if (changed) _notifyListeners(nextValue);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _pendingTasks.remove(this);
    for (final dependency in _dependencies) {
      dependency._dependents.remove(this);
    }
    _dependencies.clear();
    _nextDependencies.clear();
    _listeners.clear();
  }
}

class Effect implements _ReactiveObserver {
  Effect(this._callback) {
    _run();
  }

  final void Function() _callback;
  Set<ReadSignal<dynamic>> _dependencies = {};
  Set<ReadSignal<dynamic>> _nextDependencies = {};
  bool _disposed = false;
  bool _running = false;
  bool _rerunRequested = false;

  @override
  void _dependOn(ReadSignal<dynamic> dependency) {
    _nextDependencies.add(dependency);
  }

  @override
  void _invalidate() {
    if (_disposed) return;
    if (_running) {
      _rerunRequested = true;
      return;
    }
    _scheduleTask(this, _run);
  }

  void _run() {
    if (_disposed) return;
    if (_running) {
      _rerunRequested = true;
      return;
    }

    final nextDependencies = _nextDependencies..clear();
    final previousObserver = _activeObserver;
    _activeObserver = this;
    _running = true;
    try {
      _callback();
    } finally {
      _activeObserver = previousObserver;
      _running = false;
    }

    if (!_disposed) {
      for (final dependency in _dependencies) {
        if (!nextDependencies.contains(dependency)) {
          dependency._dependents.remove(this);
        }
      }
      for (final dependency in nextDependencies) {
        if (!_dependencies.contains(dependency)) {
          dependency._dependents.add(this);
        }
      }
      final previousDependencies = _dependencies;
      _dependencies = nextDependencies;
      _nextDependencies = previousDependencies..clear();
    } else {
      nextDependencies.clear();
    }

    if (_rerunRequested) {
      _rerunRequested = false;
      _invalidate();
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _pendingTasks.remove(this);
    for (final dependency in _dependencies) {
      dependency._dependents.remove(this);
    }
    _dependencies.clear();
    _nextDependencies.clear();
  }
}

Signal<T> signal<T>(T initialValue) => Signal(initialValue);

Computed<T> computed<T>(T Function() compute) => Computed(compute);

Effect effect(void Function() callback) => Effect(callback);

abstract interface class Controller {
  void dispose();
}

abstract interface class Repository {
  void dispose();
}

abstract interface class Service {
  void dispose();
}

abstract class Provider<T> {
  const Provider(this.create);

  final ProviderFactory<T> create;
  void dispose(T value);

  ProviderOverride<T> overrideWith(ProviderFactory<T> create) {
    return ProviderOverride._(this, create);
  }

  ProviderOverride<T> overrideWithValue(T value) {
    return ProviderOverride._(this, (_) => value);
  }

  T call(BuildContext context) => context.read(this);
}

class ControllerProvider<T extends Controller> extends Provider<T> {
  const ControllerProvider(super.create);

  @override
  void dispose(T value) => value.dispose();
}

class RepositoryProvider<T extends Repository> extends Provider<T> {
  const RepositoryProvider(super.create);

  @override
  void dispose(T value) => value.dispose();
}

class ServiceProvider<T extends Service> extends Provider<T> {
  const ServiceProvider(super.create);

  @override
  void dispose(T value) => value.dispose();
}

ControllerProvider<T> controllerProvider<T extends Controller>(
  ProviderFactory<T> create,
) {
  return ControllerProvider(create);
}

RepositoryProvider<T> repositoryProvider<T extends Repository>(
  ProviderFactory<T> create,
) {
  return RepositoryProvider(create);
}

ServiceProvider<T> serviceProvider<T extends Service>(
  ProviderFactory<T> create,
) {
  return ServiceProvider(create);
}

class ProviderOverride<T> {
  ProviderOverride._(this.provider, this.create);

  final Provider<T> provider;
  final ProviderFactory<T> create;
}

class ProviderContainer {
  ProviderContainer({List<ProviderOverride<Object?>> overrides = const []})
    : _overrides = _indexOverrides(overrides);

  final Map<Provider<dynamic>, ProviderOverride<dynamic>> _overrides;
  final Map<Provider<dynamic>, dynamic> _instances = {};
  final List<Provider<dynamic>> _creationOrder = [];
  bool _disposed = false;

  T read<T>(BuildContext context, Provider<T> provider) {
    if (_disposed) {
      throw StateError('Cannot read from a disposed ProviderContainer.');
    }

    final existing = _instances[provider];
    if (existing != null || _instances.containsKey(provider)) {
      return existing as T;
    }

    final override = _overrides[provider];
    final value = override == null
        ? provider.create(context)
        : override.create(context);
    _instances[provider] = value;
    _creationOrder.add(provider);
    return value;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;

    Object? firstError;
    StackTrace? firstStackTrace;
    for (var i = _creationOrder.length - 1; i >= 0; i--) {
      final provider = _creationOrder[i];
      final value = _instances[provider];
      try {
        provider.dispose(value);
      } on Object catch (error, stackTrace) {
        firstError ??= error;
        firstStackTrace ??= stackTrace;
      }
    }
    _creationOrder.clear();
    _instances.clear();

    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace!);
    }
  }

  static Map<Provider<dynamic>, ProviderOverride<dynamic>> _indexOverrides(
    List<ProviderOverride<Object?>> overrides,
  ) {
    if (overrides.isEmpty) return const {};
    final indexed = <Provider<dynamic>, ProviderOverride<dynamic>>{};
    for (final override in overrides) {
      if (indexed.containsKey(override.provider)) {
        throw ArgumentError('A provider can only be overridden once.');
      }
      indexed[override.provider] = override;
    }
    return Map.unmodifiable(indexed);
  }
}

class ProviderScope extends StatefulWidget {
  const ProviderScope({
    required this.child,
    this.overrides = const [],
    super.key,
  });

  final Widget child;
  final List<ProviderOverride<Object?>> overrides;

  static ProviderContainer of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_ProviderScope>()
        ?.container;
    if (scope == null) {
      throw FlutterError(
        'ProviderScope.of() called with a BuildContext that does not contain '
        'a ProviderScope.',
      );
    }
    return scope;
  }

  static ProviderContainer? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ProviderScope>()
        ?.container;
  }

  @override
  State<ProviderScope> createState() => _ProviderScopeState();
}

class _ProviderScopeState extends State<ProviderScope> {
  late ProviderContainer _container;

  @override
  void initState() {
    super.initState();
    _container = ProviderContainer(overrides: widget.overrides);
  }

  @override
  void didUpdateWidget(covariant ProviderScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.overrides, widget.overrides)) {
      final previousContainer = _container;
      _container = ProviderContainer(overrides: widget.overrides);
      previousContainer.dispose();
    }
  }

  @override
  void dispose() {
    _container.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ProviderScope(container: _container, child: widget.child);
  }
}

class _ProviderScope extends InheritedWidget {
  const _ProviderScope({required this.container, required super.child});

  final ProviderContainer container;

  @override
  bool updateShouldNotify(_ProviderScope oldWidget) {
    return !identical(container, oldWidget.container);
  }
}

extension ProviderExtension on BuildContext {
  T read<T>(Provider<T> provider) =>
      ProviderScope.of(this).read(this, provider);
  T call<T>(Provider<T> provider) => read(provider);
}

class SignalBuilder extends StatefulWidget {
  const SignalBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context) builder;

  @override
  State<SignalBuilder> createState() => _SignalBuilderState();
}

class _SignalBuilderState extends State<SignalBuilder> {
  Effect? _effect;
  Widget? _child;

  @override
  void dispose() {
    _effect?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _effect?.dispose();
    var isBuilding = true;
    _effect = effect(() {
      if (isBuilding) {
        _child = widget.builder(context);
      } else if (mounted) {
        setState(() {});
      }
    });
    isBuilding = false;
    return _child!;
  }
}
