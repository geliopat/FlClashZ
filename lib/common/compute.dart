import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

/// Lets the dashboard's flag count walk groups instead of every membership.
List<Group> indexGroupMembers(List<Group> groups) {
  final names = {for (final group in groups) group.name};
  final flags = <String, String?>{};
  return [
    for (final group in groups)
      () {
        final memberFlags = <String>{};
        final memberGroups = <String>{};
        for (final proxy in group.all) {
          final name = proxy.name;
          final code = flags.putIfAbsent(name, () => name.flagCountryCode);
          if (code != null) {
            memberFlags.add(code);
          } else if (names.contains(name)) {
            memberGroups.add(name);
          }
        }
        return group.copyWith(
          memberFlags: memberFlags.toList(),
          memberGroups: memberGroups.toList(),
        );
      }(),
  ];
}

/// Classify using explicit flags, never infer a country from a server name.
List<Proxy> defaultProxyOrder(List<Proxy> proxies, List<Group> groups) =>
    _DefaultProxyOrder(groups).sort(proxies);

/// One set of sort keys per snapshot, shared by all groups in that snapshot.
/// No work is repeated inside the comparator, and no cache survives a sort.
class _DefaultProxyOrder {
  _DefaultProxyOrder(List<Group> groups)
      : _catalog = {for (final group in groups) group.name: group};

  final Map<String, Group> _catalog;
  final _ranks = <String, int>{};
  final _names = <String, String>{};
  static final _flagPattern = RegExp(r'[\u{1F1E6}-\u{1F1FF}]{2}', unicode: true);

  bool _directOnly(String name, Set<String> active) {
    if (name == 'DIRECT') return true;
    final group = _catalog[name];
    if (group == null || group.all.isEmpty || !active.add(name)) return false;
    final result = group.all.every((p) => _directOnly(p.name, active));
    active.remove(name);
    return result;
  }

  int _rank(String name) => _ranks.putIfAbsent(name, () {
    if (_directOnly(name, {})) return 0;
    final country = name.flagCountryCode;
    final balance = _catalog[name]?.type == GroupType.LoadBalance;
    if (balance) return country == 'RU' ? 1 : country == null ? 3 : 2;
    if (country == 'RU') return 4;
    if (country != null) return 5;
    return 6;
  });

  String _name(String name) => _names.putIfAbsent(name,
      () => name.replaceAll(_flagPattern, '').trim().toLowerCase());

  List<Proxy> sort(List<Proxy> proxies) {
    final indexed = [
      for (final (index, proxy) in proxies.indexed)
        (index: index, proxy: proxy, rank: _rank(proxy.name), name: _name(proxy.name)),
    ];
    indexed.sort((a, b) {
      final order = a.rank.compareTo(b.rank);
      if (order != 0) return order;
      final alphabetical = a.name.compareTo(b.name);
      return alphabetical != 0 ? alphabetical : a.index.compareTo(b.index);
    });
    return [for (final item in indexed) item.proxy];
  }
}

List<Group> computeSort({
  required List<Group> groups,
  required ProxiesSortType sortType,
  required DelayMap delayMap,
  required Map<String, String> selectedMap,
  required String defaultTestUrl,
}) {
  final defaultOrder = sortType == ProxiesSortType.none
      ? _DefaultProxyOrder(groups)
      : null;
  final resolver = sortType == ProxiesSortType.delay
      ? ProxySelectionResolver(groups, selectedMap)
      : null;
  List<Proxy> sortOfDelay({
    required List<Proxy> proxies,
    required DelayMap delayMap,
    required String testUrl,
  }) {
    final delayStates = {
      for (final proxy in proxies)
        proxy.name: resolver!.delay(proxy.name, testUrl, delayMap),
    };
    return List.of(proxies)
      ..sort((a, b) => delayStates[a.name]!.compareTo(delayStates[b.name]!));
  }

  List<Proxy> sortOfName(List<Proxy> proxies) {
    return List.of(proxies)..sort((a, b) => a.name.compareTo(b.name));
  }

  return groups.map((group) {
    final proxies = group.all;
    final newProxies = switch (sortType) {
      ProxiesSortType.none => defaultOrder!.sort(proxies),
      ProxiesSortType.delay => sortOfDelay(
        proxies: proxies,
        delayMap: delayMap,
        testUrl: group.testUrl.takeFirstValid([defaultTestUrl]),
      ),
      ProxiesSortType.name => sortOfName(proxies),
    };
    return group.copyWith(all: newProxies);
  }).toList();
}

/// Built-in adapters whose delay probe always fails, so a timeout says nothing.
const _unprobeableProxyTypes = {
  'Reject',
  'RejectDrop',
  'Pass',
  'PassRule',
  'Rematch',
  'Compatible',
  'Dns',
};

List<Group> computeHideTimeout({
  required List<Group> groups,
  required List<Group> allGroups,
  required DelayMap delayMap,
  required Map<String, String> selectedMap,
  required String defaultTestUrl,
}) {
  final realStates = <String, SelectedProxyState>{};
  final resolver = ProxySelectionResolver(allGroups, selectedMap);
  final proxyTypes = {
    for (final group in allGroups)
      for (final proxy in group.all) proxy.name: proxy.type,
  };
  return groups.map((group) {
    final groupTestUrl = group.testUrl.takeFirstValid([defaultTestUrl]);
    final groupWithNow = resolver.groupOf(group.name) ?? group;
    final selectedName = groupWithNow.getCurrentSelectedName(
      selectedMap[group.name] ?? '',
    );
    final visible = group.all.where((proxy) {
      // A group's delay is its pick's, and hiding it would take away the only
      // way to choose the group where the mode does not show it on its own.
      if (proxy.name == selectedName ||
          resolver.groupOf(proxy.name) != null) {
        return true;
      }
      final state = realStates.putIfAbsent(
        proxy.name,
        () => resolver.resolve(proxy.name),
      );
      if (_unprobeableProxyTypes.contains(proxyTypes[state.proxyName])) {
        return true;
      }
      final testUrl = state.testUrl.takeFirstValid([groupTestUrl]);
      final delay = delayMap[testUrl]?[state.proxyName];
      return delay == null || delay > 0;
    }).toList();
    return group.copyWith(all: visible.isEmpty ? group.all : visible);
  }).toList();
}

/// Resolve many names against one immutable-in-practice group snapshot.
/// A fresh resolver is created for each sort, visibility or probe batch;
/// dynamic picks are never cached across changes to that snapshot.
class ProxySelectionResolver {
  ProxySelectionResolver(List<Group> groups, this._selectedMap)
      : _catalog = {for (final group in groups) group.name: group};

  final Map<String, Group> _catalog;
  final Map<String, String> _selectedMap;

  Group? groupOf(String name) => _catalog[name];

  SelectedProxyState resolve(String proxyName) =>
      resolveState(SelectedProxyState(proxyName: proxyName));

  SelectedProxyState resolveState(SelectedProxyState state) {
    if (state.proxyName.isEmpty) return state;
    var resolved = state.copyWith(group: true);
    final visited = <String>{};
    while (resolved.proxyName.isNotEmpty) {
      final group = _catalog[resolved.proxyName];
      if (group == null) return resolved;
      // Invalid cyclic groups cannot produce a valid probe target.
      if (!visited.add(group.name)) return resolved.copyWith(proxyName: '');
      resolved = resolved.copyWith(testUrl: group.testUrl ?? resolved.testUrl);
      // A balancer's own native probe key is its only fixed identity.
      if (group.type == GroupType.LoadBalance) return resolved;
      final selected = group.getCurrentSelectedName(_selectedMap[group.name] ?? '');
      if (selected.isEmpty) return resolved;
      resolved = resolved.copyWith(proxyName: selected);
    }
    return resolved;
  }

  DelayState delay(String proxyName, String testUrl, DelayMap delayMap) {
    final state = resolve(proxyName);
    final values = delayMap[state.testUrl.takeFirstValid([testUrl])] ?? {};
    final delay = state.proxyName.isEmpty ? null : values[state.proxyName];
    return DelayState(delay: delay ?? 0, group: state.group);
  }
}

SelectedProxyState getRealSelectedProxyState(
  SelectedProxyState state, {
  required List<Group> groups,
  required Map<String, String> selectedMap,
}) => ProxySelectionResolver(groups, selectedMap).resolveState(state);

SelectedProxyState computeRealSelectedProxyState(
  String proxyName, {
  required List<Group> groups,
  required Map<String, String> selectedMap,
}) => ProxySelectionResolver(groups, selectedMap).resolve(proxyName);

String delayTestKey(String testUrl, String proxyName) {
  return '$testUrl\u0000$proxyName';
}

DelayState computeProxyDelayState({
  required String proxyName,
  required String testUrl,
  required List<Group> groups,
  required Map<String, String> selectedMap,
  required DelayMap delayMap,
}) => ProxySelectionResolver(groups, selectedMap).delay(proxyName, testUrl, delayMap);
