// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(count) =>
      "${Intl.plural(count, other: '${count} selected')}";

  static String m1(name) => "Added ${name} to local proxies";

  static String m2(name) => "${name} is already in local proxies";

  static String m3(count, skipped) =>
      "${count} to add, ${skipped} skipped as existing";

  static String m4(detail) => "Couldn\'t clear the data: ${detail}";

  static String m5(code) =>
      "Windows refused to run FlClashCore.exe (error ${code}). An app control policy such as Smart App Control or AppLocker blocks unsigned programs; allow FlClashX in that policy or turn it off, then try again.";

  static String m6(name) =>
      "The app failed to finish launching twice in a row. To break the loop, the profile ${name} has been deselected and automatic setup was skipped. You can select it again at any time.";

  static String m7(count, label) =>
      "${Intl.plural(count, one: '1 SUB-RULE rule was dropped, since custom profiles do not support sub-rules', other: '${label} SUB-RULE rules were dropped, since custom profiles do not support sub-rules')}";

  static String m8(message) => "The core cannot parse this proxy: ${message}";

  static String m9(proxy, target) =>
      "${proxy} dials through ${target}, which leads back to ${proxy}, so the dial loops";

  static String m10(name) =>
      "The name ${name} is already used by another proxy or proxy group";

  static String m11(path) =>
      "Proxy groups reference each other in a loop: ${path}";

  static String m12(name) =>
      "The empty fallback must be a proxy, but ${name} does not exist or is a proxy group";

  static String m13(name, message) =>
      "${name} is not a valid regex: ${message}";

  static String m14(name) => "The dialer proxy ${name} does not exist";

  static String m15(names) => "These proxy providers do not exist: ${names}";

  static String m16(names) =>
      "These proxies or policies do not exist: ${names}";

  static String m17(name) =>
      "${name} is a built-in policy name and cannot be used here";

  static String m18(count) =>
      "${count} items have problems, and applying this profile may fail";

  static String m19(count) =>
      "${Intl.plural(count, one: '1 day ago', other: '${count} days ago')}";

  static String m20(count) => "${Intl.plural(count, other: '${count}d ago')}";

  static String m21(label) =>
      "Are you sure you want to delete the selected ${label}?";

  static String m22(label) => "Are you sure you want to delete this ${label}?";

  static String m23(label) => "${label} details";

  static String m24(name) =>
      "Dialing through ${name} leads back to the proxy that uses it, so the connection was stopped";

  static String m25(label) => "${label} cannot be empty";

  static String m26(label) => "${label} already exists";

  static String m27(address) =>
      "The external controller lets you control the core at ${address}.";

  static String m28(count) => "${count} items failed";

  static String m29(label, message) => "${label}: ${message}";

  static String m30(count) =>
      "Active drivers: ${count} · FlClashZ ownership unconfirmed";

  static String m31(count) =>
      "Up to ${count} recent entries. Disk archives are unchanged.";

  static String m32(count) => "Last ${count} days";

  static String m33(name) => "${name} is already up to date";

  static String m34(name) => "${name} updated";

  static String m35(count) =>
      "${Intl.plural(count, one: '1 group', other: '${count} groups')}";

  static String m36(count) => "${count} timed out";

  static String m37(action) =>
      "Already used by “${action}”. Saving moves it here.";

  static String m38(modifiers) => "Include at least one of ${modifiers}";

  static String m39(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m40(count) => "${Intl.plural(count, other: '${count}h ago')}";

  static String m41(target) => "${target} is an invalid policy";

  static String m42(proxyName) => "${proxyName} is an invalid proxy";

  static String m43(providerName) =>
      "${providerName} is an invalid proxy provider";

  static String m44(ruleSet) => "${ruleSet} is an invalid rule set";

  static String m45(subRule) => "${subRule} is an invalid SUB_RULE";

  static String m46(count) =>
      "${Intl.plural(count, one: '1 item', other: '${count} items')}";

  static String m47(line, message) => "Line ${line}: ${message}";

  static String m48(appName) =>
      "1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check ${appName} in the list\n\nWhen you are done, return to the app to continue. Thank you for your cooperation.";

  static String m49(label, max) => "${label} must be at most ${max} characters";

  static String m50(size) => "Released ${size}";

  static String m51(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m52(count) => "${Intl.plural(count, other: '${count}m ago')}";

  static String m53(count) =>
      "${Intl.plural(count, one: '1 month ago', other: '${count} months ago')}";

  static String m54(count) => "${Intl.plural(count, other: '${count}mo ago')}";

  static String m55(code) =>
      "The server denied access (HTTP ${code}). The link may have expired, or the credentials are wrong";

  static String m56(code) => "The server rejected the request (HTTP ${code})";

  static String m57(code) =>
      "Nothing was found at this address (HTTP ${code}). Check that the URL is correct";

  static String m58(detail) => "Network request failed: ${detail}";

  static String m59(code) =>
      "The server ran into a problem (HTTP ${code}). Try again later";

  static String m60(label) => "No ${label} yet";

  static String m61(label, min, max) =>
      "${label} must be between ${min} and ${max}";

  static String m62(label) => "${label} must be a number";

  static String m63(label) => "${label} must be between 1024 and 49151";

  static String m64(port) => "Port ${port}";

  static String m65(name) => "Profile ${name} added";

  static String m66(days) =>
      "${Intl.plural(days, one: '1 day', other: '${days} days')}";

  static String m67(hours) =>
      "${Intl.plural(hours, one: '1 hour', other: '${hours} hours')}";

  static String m68(total) => "left of ${total}";

  static String m69(minutes) =>
      "${Intl.plural(minutes, one: '1 minute', other: '${minutes} minutes')}";

  static String m70(date) => "until ${date}";

  static String m71(label, profiles) =>
      "${label} is still used by ${profiles}, which will not work properly once it is deleted. Are you sure you want to delete it?";

  static String m72(count, label) =>
      "${Intl.plural(count, one: '1 proxy', other: '${label} proxies')}";

  static String m73(name, count) => "${name} and others (${count} proxies)";

  static String m74(removed) =>
      "These proxies will be deleted: ${removed}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?";

  static String m75(removed, added) =>
      "These proxies will be deleted: ${removed}. These will be added: ${added}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?";

  static String m76(name) =>
      "${name} is the MATCH target. Pick another target before turning it off or deleting it";

  static String m77(name) =>
      "${name} is the target of added rules. Point them elsewhere before turning it off or deleting it";

  static String m78(name) => "${name} is not in this profile";

  static String m79(name) => "${name} is already a name in this profile";

  static String m80(name) =>
      "${name} takes its nodes from a provider, which chains do not support yet";

  static String m81(name) =>
      "${name} has proxies that cannot dial through another hop, such as direct";

  static String m82(name) =>
      "The filter of ${name} uses syntax this app cannot read yet";

  static String m83(label) =>
      "${label} is still named by rules, proxy groups, dialer proxies, DNS or NTP in this profile, which stop working once it is deleted. Are you sure you want to delete it?";

  static String m84(count, label) =>
      "${Intl.plural(count, one: '1 proxy group', other: '${label} proxy groups')}";

  static String m85(count, label) =>
      "${Intl.plural(count, one: '1 rule', other: '${label} rules')}";

  static String m86(appName) => "${appName} (Safe mode)";

  static String m87(count) =>
      "${Intl.plural(count, one: '1 second', other: '${count} seconds')}";

  static String m88(count) => "${count} in effect";

  static String m89(count) =>
      "${Intl.plural(count, one: '1 issue', other: '${count} issues')}";

  static String m90(count) =>
      "${Intl.plural(count, one: '1 setting', other: '${count} settings')}";

  static String m91(link) => "No proxy could be read from ${link}";

  static String m92(label) => "${label} must be a single item";

  static String m93(days) =>
      "Your subscription expires in ${Intl.plural(days, one: '1 day', other: '${days} days')}";

  static String m94(value) => "Peak ${value}";

  static String m95(value) => "Total ${value}";

  static String m96(transport) => "${transport} Headers";

  static String m97(label) => "${label} must be a URL";

  static String m98(appName) =>
      "You did not allow ${appName} to connect as a VPN";

  static String m99(count) =>
      "${Intl.plural(count, one: '1 year ago', other: '${count} years ago')}";

  static String m100(count) => "${Intl.plural(count, other: '${count}y ago')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "aboutCoreSha256": MessageLookupByLibrary.simpleMessage("Core sha256"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Access control"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Only selected apps go through the VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "Access control picks which apps use the proxy.",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "App access control is disabled",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Selected apps are excluded from the VPN",
    ),
    "accessControlSelectedCount": m0,
    "accessControlSettings": MessageLookupByLibrary.simpleMessage(
      "Access control settings",
    ),
    "account": MessageLookupByLibrary.simpleMessage("Account"),
    "action": MessageLookupByLibrary.simpleMessage("Action"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage("Test all delays"),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("Direct mode"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage("Global mode"),
    "actionMode": MessageLookupByLibrary.simpleMessage("Switch mode"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("Rule mode"),
    "actionStart": MessageLookupByLibrary.simpleMessage("Start/Stop"),
    "actionTun": MessageLookupByLibrary.simpleMessage("TUN"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage(
      "Update profiles",
    ),
    "actionView": MessageLookupByLibrary.simpleMessage("Show/Hide"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("Add proxy"),
    "addFilters": MessageLookupByLibrary.simpleMessage("Add filters"),
    "addFromClipboard": MessageLookupByLibrary.simpleMessage(
      "Add from clipboard",
    ),
    "addNodes": MessageLookupByLibrary.simpleMessage("Add nodes"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage(
      "Add override entry",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Add profile"),
    "addProxyChain": MessageLookupByLibrary.simpleMessage("Add a chain"),
    "addProxyChainHop": MessageLookupByLibrary.simpleMessage("Add a hop"),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage("Add proxy group"),
    "addRule": MessageLookupByLibrary.simpleMessage("Add rule"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage("Add setting"),
    "addSsid": MessageLookupByLibrary.simpleMessage("Add SSID"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage(
      "Add to local proxies",
    ),
    "addedRules": MessageLookupByLibrary.simpleMessage("Added rules"),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage(
      "Additional parameters",
    ),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage("Name prefix"),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage("Name suffix"),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "advancedConfig": MessageLookupByLibrary.simpleMessage(
      "Advanced configuration",
    ),
    "advancedConfigDesc": MessageLookupByLibrary.simpleMessage(
      "Advanced configuration holds network, DNS, added rules, and scripts.",
    ),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage(
      "Encrypted profile",
    ),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage("Age secret key"),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "This profile is encrypted with age and needs an age secret key to decrypt",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("I agree"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage(
      "All referenced proxies",
    ),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "All referenced proxy providers",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Allow apps to bypass VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Allow LAN"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("Allowed IPs"),
    "alreadyInLocalProxies": m2,
    "announcement": MessageLookupByLibrary.simpleMessage("Announcement"),
    "answers": MessageLookupByLibrary.simpleMessage("Answers"),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "App access control",
    ),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage("No local proxies"),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage(
      "Append system DNS",
    ),
    "applied": MessageLookupByLibrary.simpleMessage("Applied"),
    "applyNow": MessageLookupByLibrary.simpleMessage("Apply now"),
    "authentication": MessageLookupByLibrary.simpleMessage("Authentication"),
    "authenticationDesc": MessageLookupByLibrary.simpleMessage(
      "Authentication asks for a username and password on the local proxy port.",
    ),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "The system proxy is not applied while authentication is on.",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("Authorize"),
    "authorized": MessageLookupByLibrary.simpleMessage("Authorized"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Auto check for updates",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Auto close connections",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Auto close connections drops open connections when you switch proxies.",
    ),
    "autoInclude": MessageLookupByLibrary.simpleMessage("Auto-include"),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Auto launch"),
    "autoRestartMihomo": MessageLookupByLibrary.simpleMessage(
      "Auto-restart Mihomo",
    ),
    "autoRestartZapret": MessageLookupByLibrary.simpleMessage(
      "Auto-restart Zapret",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Auto run"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Auto run starts the proxy when the app opens.",
    ),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Auto-set system DNS",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Auto update"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto-update interval",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "basicInfo": MessageLookupByLibrary.simpleMessage("Basic info"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage("Basic strategies"),
    "batchAdd": MessageLookupByLibrary.simpleMessage("Batch add"),
    "batchImport": MessageLookupByLibrary.simpleMessage("Batch import"),
    "batchListInputTip": MessageLookupByLibrary.simpleMessage(
      "One item per line, or separated by commas",
    ),
    "batchMapInputTip": MessageLookupByLibrary.simpleMessage(
      "One entry per line: key, a space, then value",
    ),
    "batchPreviewTip": m3,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage(
      "One URL per line",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Ignore battery optimization keeps the app running in the background.",
    ),
    "beta": MessageLookupByLibrary.simpleMessage("Beta"),
    "bind": MessageLookupByLibrary.simpleMessage("Bind"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Blacklist mode"),
    "blockConnection": MessageLookupByLibrary.simpleMessage("Block connection"),
    "brightness": MessageLookupByLibrary.simpleMessage("Brightness"),
    "buyPlan": MessageLookupByLibrary.simpleMessage("Renew subscription"),
    "buyTraffic": MessageLookupByLibrary.simpleMessage("Buy traffic"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Bypass domains"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Bypass domains apply only while the system proxy is on.",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Bypass private addresses",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "With Bypass private addresses on, LAN, loopback and multicast addresses skip TUN.",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("Cache algorithm"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "The cache is corrupted. Clear it?",
    ),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("Cache size"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Allow camera access in system settings to scan QR codes, or choose a QR code image from the album.",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Camera permission required",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "Camera unavailable",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("Deselect all"),
    "cannotSave": MessageLookupByLibrary.simpleMessage("Can\'t save"),
    "cardNormal": MessageLookupByLibrary.simpleMessage("Normal"),
    "cardRow": MessageLookupByLibrary.simpleMessage("Row"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "Failed to switch proxy; the previous selection has been restored",
    ),
    "changeServer": MessageLookupByLibrary.simpleMessage("Change server"),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage(
      "Breaking changes",
    ),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("New features"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage("Bug fixes"),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage("Performance"),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("Reverts"),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Check for updates"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "The app is already up to date",
    ),
    "cipher": MessageLookupByLibrary.simpleMessage("Cipher"),
    "clearData": MessageLookupByLibrary.simpleMessage("Clear data"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "This deletes all profiles, settings, and local data, then closes the app. Open it again to start fresh.",
    ),
    "clearDataFailed": m4,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage("Clear DNS cache"),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to clear DNS cache",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage(
      "Client fingerprint",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Export to clipboard",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Import from clipboard",
    ),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t copy to the clipboard. The selection may be too large",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeConnections": MessageLookupByLibrary.simpleMessage(
      "Close connections",
    ),
    "color": MessageLookupByLibrary.simpleMessage("Color"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("Color style"),
    "compact": MessageLookupByLibrary.simpleMessage("Compact"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to clear all data?",
    ),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to delete this proxy group?",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to exit the current window?",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to force crash the core?",
    ),
    "congestionControl": MessageLookupByLibrary.simpleMessage(
      "Congestion control",
    ),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "TCP congestion control",
    ),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "TCP congestion control works only with the mips stack.",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connecting": MessageLookupByLibrary.simpleMessage("Connecting…"),
    "connection": MessageLookupByLibrary.simpleMessage("Connection"),
    "connectionStats": MessageLookupByLibrary.simpleMessage("Connection stats"),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Live connections, recent requests and DNS queries",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivity: "),
    "content": MessageLookupByLibrary.simpleMessage("Content"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage(
      "Content cannot be empty",
    ),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "Control global added rules",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copy environment variables",
    ),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copy link"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copied successfully"),
    "core": MessageLookupByLibrary.simpleMessage("Core"),
    "coreBlockedByPolicyTip": m5,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Windows Smart App Control blocked FlClashCore.exe because it is not signed. Open Windows Security → App & browser control → Smart App Control settings, choose Off, then start FlClashX again. Smart App Control cannot be turned back on without reinstalling Windows.",
    ),
    "coreRestartByCommandFailed": MessageLookupByLibrary.simpleMessage(
      "The command could not restart the core",
    ),
    "coreRestartedByCommand": MessageLookupByLibrary.simpleMessage(
      "Core restarted by a command",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Core status"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("Crash detected"),
    "crashDetectedTip": m6,
    "crashTest": MessageLookupByLibrary.simpleMessage("Crash test"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "creationTime": MessageLookupByLibrary.simpleMessage("Creation time"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "Holds the start button and can\'t be removed",
    ),
    "custom": MessageLookupByLibrary.simpleMessage("Custom"),
    "customColor": MessageLookupByLibrary.simpleMessage("Custom color"),
    "customImportDroppedSubRules": m7,
    "customIssueCoreRejected": m8,
    "customIssueDialerLoop": m9,
    "customIssueDuplicateName": m10,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage(
      "The name is empty",
    ),
    "customIssueGroupLoop": m11,
    "customIssueInvalidEmptyFallback": m12,
    "customIssueInvalidFilter": m13,
    "customIssueMissingDialer": m14,
    "customIssueMissingProviders": m15,
    "customIssueMissingProxies": m16,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "No proxies or proxy providers are selected, so the core rejects this group",
    ),
    "customIssueReservedName": m17,
    "customIssuesSummary": m18,
    "customProfile": MessageLookupByLibrary.simpleMessage("Custom"),
    "customProfileResources": MessageLookupByLibrary.simpleMessage(
      "Custom profile resources",
    ),
    "customProfileResourcesDesc": MessageLookupByLibrary.simpleMessage(
      "Custom profile resources are the proxies, rule providers, filters, and icon sets you add yourself for custom profiles to use.",
    ),
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "dark": MessageLookupByLibrary.simpleMessage("Dark"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Dashboard"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage(
      "Available to add",
    ),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "Failed to save the change; it has been rolled back",
    ),
    "daysAgo": m19,
    "daysAgoShort": m20,
    "daysShort": MessageLookupByLibrary.simpleMessage("d"),
    "defaultSelected": MessageLookupByLibrary.simpleMessage(
      "Default selection",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("Default"),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "The configuration must be a YAML mapping with a name and a type",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("Delay"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("Failed"),
    "delayTest": MessageLookupByLibrary.simpleMessage("Delay test"),
    "delayTestAll": MessageLookupByLibrary.simpleMessage("Test every delay"),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage(
      "Delay test timeout",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteMultipTip": m21,
    "deleteTip": m22,
    "desc": MessageLookupByLibrary.simpleMessage(
      "A multi-platform proxy client based on Mihomo, simple and easy to use, open-source and ad-free.",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Destination"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Destination GeoIP",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "Destination IP ASN",
    ),
    "details": m23,
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Uses a third-party API: ipinfo.io",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer mode"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Developer mode is enabled.",
    ),
    "deviceIdNotSent": MessageLookupByLibrary.simpleMessage(
      "The subscription requires a HWID, but the app did not send one. Turn on sending HWID in the profile settings.",
    ),
    "deviceIdUnsupported": MessageLookupByLibrary.simpleMessage(
      "The subscription requires a HWID, but this platform cannot provide one.",
    ),
    "deviceIdUnsupportedTitle": MessageLookupByLibrary.simpleMessage(
      "HWID not supported",
    ),
    "deviceLimitReached": MessageLookupByLibrary.simpleMessage(
      "Device limit reached",
    ),
    "dialerProxy": MessageLookupByLibrary.simpleMessage("Dialer proxy"),
    "dialerProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Dialer proxy is the outbound used to reach the NTP server.",
    ),
    "dialerProxyLoopStopped": m24,
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage(
      "Disable ICMP forwarding",
    ),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "With ICMP forwarding disabled, TUN answers ping itself, so ping no longer shows the real latency.",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage(
      "Disable TCP keep-alive",
    ),
    "disableUDP": MessageLookupByLibrary.simpleMessage("Disable UDP"),
    "disabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "discardChanges": MessageLookupByLibrary.simpleMessage(
      "Discard the changes?",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Disclaimer"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "FlClashZ is a free, open-source client based on FlClashX, using the Mihomo core and the Zapret2 and Flowseal components. Below is a brief description of what it does, what it does not do and how it handles data. By selecting “I agree”, you accept these terms.",
    ),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "The FlClashZ source code is open and distributed under the GPL-3.0 license. The app is a fork of FlClashX.\n\nThe Mihomo core, Zapret2, Flowseal and other third-party components are distributed under their respective licenses. The authors are not responsible for modified builds or builds distributed by third parties.",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage("License"),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "The app contains no built-in analytics, telemetry, advertising modules or automatic crash reporting to its developers.\n\nSubscription URLs, configuration contents, information about servers, visited sites, connections, traffic and logs are not collected by the app developers.",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "Privacy and data",
    ),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "Whether using the app is legal in your country is for you to judge, and you are responsible for what you do with it.\n\nThe app is provided “as is”, without any warranty. The developers are not liable for damage from using or being unable to use it, nor for third-party subscriptions, configurations and links.",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage(
      "Responsibility",
    ),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "The app manages configurations, routes network traffic according to specified rules and provides tools for bypassing DPI restrictions on your device.\n\nWe sell nothing and provide no proxy servers, nodes, subscriptions or network access. Every server and subscription comes from a third-party provider, and their legality, safety and quality are between you and that provider. The app is not affiliated with such providers and is not responsible for them.",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage(
      "What it is and what it is not",
    ),
    "disconnected": MessageLookupByLibrary.simpleMessage("Disconnected"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "New version found",
    ),
    "dnsCacheAlgorithmDesc": MessageLookupByLibrary.simpleMessage("LRU or RLRU: how expired entries are evicted when the cache is full."),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "DNS cache cleared",
    ),
    "dnsCacheMaxSizeDesc": MessageLookupByLibrary.simpleMessage("Maximum number of cache entries; 0 disables the DNS cache."),
    "dnsDefaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Bootstrapping DNS used to resolve the hostnames of the servers listed below; plain IP addresses only, encrypted protocols allowed.",
    ),
    "dnsDirectNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Servers resolving domains left on the direct exit; when empty they follow the shared Nameserver settings.",
    ),
    "dnsDirectNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Let direct resolution follow Nameserver Policy rules; off by default and effective only when Direct Nameserver is set.",
    ),
    "dnsEnhancedModeDesc": MessageLookupByLibrary.simpleMessage("How domains are mapped to addresses: normal, fake-ip or redir-host."),
    "dnsFakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Turn fake-ip into a pass-through that keeps real answers; only for debugging fake-ip.",
    ),
    "dnsFakeIpFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Domains that keep their real addresses instead of fake-ip ones, e.g. localhost.",
    ),
    "dnsFakeIpRange6Desc": MessageLookupByLibrary.simpleMessage("The IPv6 pool for fake-ip addresses; empty falls back to fd00::/108."),
    "dnsFakeIpRangeDesc": MessageLookupByLibrary.simpleMessage(
      "The IPv4 pool fake-ip draws fake addresses from; the mihomo default is 198.18.0.0/16.",
    ),
    "dnsFakeIpTtlDesc": MessageLookupByLibrary.simpleMessage("Seconds a fake-ip mapping stays cached before it is refreshed."),
    "dnsFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Backup servers queried for trust; configuring them enables the fallback filter with the CN geoip code by default.",
    ),
    "dnsFallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Domains whose fallback answers are accepted even when the fallback filter would reject them.",
    ),
    "dnsFallbackFilterGeoipCodeDesc": MessageLookupByLibrary.simpleMessage("Country code a fallback answer must belong to; the default is CN."),
    "dnsFallbackFilterGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "The GeoIP database used to judge fallback answers; empty disables the check.",
    ),
    "dnsFallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Geosite categories used alongside the GeoIP check when judging fallback answers.",
    ),
    "dnsFallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage("Accepted CIDR ranges for fallback answers; the default is 240.0.0.0/4."),
    "dnsFallbackLazyQueryDesc": MessageLookupByLibrary.simpleMessage(
      "Query Fallback only after a Nameserver answer fails the fallback filter instead of querying both at once.",
    ),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Without this entry, TUN hijacks every DNS query to port 53 (any:53).",
    ),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS hijacking"),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage("Answer AAAA queries; off by default so domains resolve to IPv4 only."),
    "dnsIpv6TimeoutDesc": MessageLookupByLibrary.simpleMessage("How long to wait for an AAAA answer before giving up, in seconds."),
    "dnsListenDesc": MessageLookupByLibrary.simpleMessage(
      "The address and port the embedded DNS server listens on, for example 127.0.0.1:1053.",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS mode"),
    "dnsNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "The primary DNS servers answering ordinary domain queries.",
    ),
    "dnsNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Per-domain server rules (geosite keys allowed); they win over Nameserver and Fallback.",
    ),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Entries added here replace the DNS of every URL and file profile; anything not added keeps the profile\'s own setting. Custom profiles set their DNS in their content.",
    ),
    "dnsPreferH3Desc": MessageLookupByLibrary.simpleMessage("Prefer DNS over HTTP/3 when a server supports it."),
    "dnsProxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Servers resolving proxy node hostnames; when empty they follow Nameserver Policy, Nameserver and Fallback.",
    ),
    "dnsProxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Per-domain rules for proxy node resolution; effective only when Proxy Server Nameserver is set.",
    ),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS queries"),
    "dnsUseHostsDesc": MessageLookupByLibrary.simpleMessage("Resolve names from the hosts records written in the configuration."),
    "dnsUseSystemHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Also read the operating system hosts file together with the configuration records.",
    ),
    "docked": MessageLookupByLibrary.simpleMessage("Docked"),
    "domain": MessageLookupByLibrary.simpleMessage("Domain"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Download bandwidth",
    ),
    "downloadTooLarge": MessageLookupByLibrary.simpleMessage(
      "The file is too large to download",
    ),
    "duration": MessageLookupByLibrary.simpleMessage("Duration"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editDashboard": MessageLookupByLibrary.simpleMessage("Edit dashboard"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Edit global rules",
    ),
    "editProxy": MessageLookupByLibrary.simpleMessage("Edit proxy"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage("Edit proxy group"),
    "editRule": MessageLookupByLibrary.simpleMessage("Edit rule"),
    "editSsid": MessageLookupByLibrary.simpleMessage("Edit SSID"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Editor unavailable",
    ),
    "elapsed": MessageLookupByLibrary.simpleMessage("Took"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage("Empty fallback"),
    "emptyTip": m25,
    "en": MessageLookupByLibrary.simpleMessage("English"),
    "enabled": MessageLookupByLibrary.simpleMessage("Enabled"),
    "error": MessageLookupByLibrary.simpleMessage("Error"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("Error details"),
    "es": MessageLookupByLibrary.simpleMessage("Spanish"),
    "exclude": MessageLookupByLibrary.simpleMessage("Hide from recent tasks"),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage(
      "Excluded destination ports",
    ),
    "excludeDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "Traffic to excluded destination ports skips TUN.",
    ),
    "excludeFilter": MessageLookupByLibrary.simpleMessage("Exclude filter"),
    "excludeInterface": MessageLookupByLibrary.simpleMessage(
      "Excluded interfaces",
    ),
    "excludeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "Traffic arriving on excluded interfaces, such as docker0, skips TUN.",
    ),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage(
      "Excluded source ports",
    ),
    "excludeSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "Traffic from excluded source ports skips TUN.",
    ),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("Exclude SSIDs"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "When connected to Wi-Fi with an excluded SSID, the app\'s running state switches automatically.",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage("Excluded user IDs"),
    "excludeUidDesc": MessageLookupByLibrary.simpleMessage(
      "Traffic from processes of excluded user IDs skips TUN.",
    ),
    "existsTip": m26,
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage("Exit full screen"),
    "exitNodes": MessageLookupByLibrary.simpleMessage("Exit nodes"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("Expected status"),
    "expireTime": MessageLookupByLibrary.simpleMessage("Expiration time"),
    "expiredShort": MessageLookupByLibrary.simpleMessage("expired"),
    "expiresTodayShort": MessageLookupByLibrary.simpleMessage("today"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export file"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Export logs"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export successful"),
    "extend": MessageLookupByLibrary.simpleMessage("Extend"),
    "extendMode": MessageLookupByLibrary.simpleMessage("Extend mode"),
    "extendScript": MessageLookupByLibrary.simpleMessage("Extend script"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "External controller",
    ),
    "externalControllerDesc": m27,
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage(
      "External controller secret",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("External link"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("Extra large"),
    "fade": MessageLookupByLibrary.simpleMessage("Fade"),
    "failedCount": m28,
    "failedItem": m29,
    "fakeipDisableMapping": MessageLookupByLibrary.simpleMessage(
      "Fake-IP Disable Mapping",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fake-IP filter"),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage(
      "Fake-IP filter mode",
    ),
    "fakeipFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "In Fake-IP filter mode, blacklist excludes matches, whitelist fakes only matches, and rule matches as rules.",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fake-IP range"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage(
      "Fake-IP range (IPv6)",
    ),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("Fake-IP TTL"),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback filter"),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "The file has been modified. Save the changes?",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("Filter"),
    "filters": MessageLookupByLibrary.simpleMessage("Filters"),
    "findProcessAlways": MessageLookupByLibrary.simpleMessage("Always"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Find process"),
    "findProcessStrict": MessageLookupByLibrary.simpleMessage(
      "When rules need it",
    ),
    "floating": MessageLookupByLibrary.simpleMessage("Floating"),
    "foldAllGroups": MessageLookupByLibrary.simpleMessage(
      "Collapse all groups",
    ),
    "followProfile": MessageLookupByLibrary.simpleMessage("Follow profile"),
    "followSystem": MessageLookupByLibrary.simpleMessage("Follow system"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Font family"),
    "fontSize": MessageLookupByLibrary.simpleMessage("Size"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Force DNS mapping",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Force DNS mapping also sniffs connections whose domain came from a DNS mapping.",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("Force domains"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Force domains are sniffed too; other connections that already have a domain are left alone.",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to force restart the core?",
    ),
    "forkAccentBlendNote": MessageLookupByLibrary.simpleMessage(
      "Controls how strongly the theme accent color is blended into the material background.",
    ),
    "forkAccentColorIntensity": MessageLookupByLibrary.simpleMessage(
      "Accent color intensity",
    ),
    "forkActiveStrategy": MessageLookupByLibrary.simpleMessage(
      "Active strategy",
    ),
    "forkAdBlock": MessageLookupByLibrary.simpleMessage("Ad blocking"),
    "forkAddCustomProfile": MessageLookupByLibrary.simpleMessage("Add profile"),
    "forkAdditional": MessageLookupByLibrary.simpleMessage("additional"),
    "forkAdditionalCoreSettings": MessageLookupByLibrary.simpleMessage(
      "Additional core parameters",
    ),
    "forkAllApplied": MessageLookupByLibrary.simpleMessage(
      "All entries applied in Mihomo",
    ),
    "forkAllEvents": MessageLookupByLibrary.simpleMessage("All events"),
    "forkAppliedConfiguration": MessageLookupByLibrary.simpleMessage(
      "Applied configuration",
    ),
    "forkAppliedHosts": MessageLookupByLibrary.simpleMessage("Applied Hosts"),
    "forkApplyStrategy": MessageLookupByLibrary.simpleMessage(
      "Apply strategy?",
    ),
    "forkArchiveSaved": MessageLookupByLibrary.simpleMessage("Archive saved"),
    "forkAuthor": MessageLookupByLibrary.simpleMessage("Fork author"),
    "forkAutoCdn": MessageLookupByLibrary.simpleMessage(
      "Automatic CDN speed check",
    ),
    "forkAutoFallback": MessageLookupByLibrary.simpleMessage(
      "Automatic fallback strategy",
    ),
    "forkAutoHostlist": MessageLookupByLibrary.simpleMessage(
      "Auto-hostlist learning",
    ),
    "forkAutoHostlistHint": MessageLookupByLibrary.simpleMessage(
      "Domains the engine detects as blocked are learned into list-auto.txt and get instant desync afterwards. Deleting a learned domain pins it into the user exclusions, so it is never learned again.",
    ),
    "forkAutoTune": MessageLookupByLibrary.simpleMessage(
      "Strategy auto-tuning",
    ),
    "forkAutoTuneHistory": MessageLookupByLibrary.simpleMessage(
      "Auto-tuning history",
    ),
    "forkAutoTuneMode": MessageLookupByLibrary.simpleMessage(
      "Auto-tuning mode",
    ),
    "forkAutoTuneOnFailureWithoutResults": MessageLookupByLibrary.simpleMessage(
      "Auto-tune when no confirmed results exist",
    ),
    "forkAutoUpdate": MessageLookupByLibrary.simpleMessage("Automatic updates"),
    "forkAutomaticFromProfile": MessageLookupByLibrary.simpleMessage(
      "Automatically from the profile",
    ),
    "forkAverage": MessageLookupByLibrary.simpleMessage("average"),
    "forkBackupSource": MessageLookupByLibrary.simpleMessage("Fallback"),
    "forkBindAddress": MessageLookupByLibrary.simpleMessage(
      "Listener bind address",
    ),
    "forkBindAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Address the local listeners bind to",
    ),
    "forkBlur": MessageLookupByLibrary.simpleMessage("Blur"),
    "forkButtonMaterial": MessageLookupByLibrary.simpleMessage(
      "Button material",
    ),
    "forkCancelTest": MessageLookupByLibrary.simpleMessage("Cancel test"),
    "forkCardColumns": MessageLookupByLibrary.simpleMessage("Card columns"),
    "forkCardMaterial": MessageLookupByLibrary.simpleMessage("Card material"),
    "forkCatalogUnavailable": MessageLookupByLibrary.simpleMessage(
      "Strategy catalog unavailable",
    ),
    "forkCdnBudgetExhausted": MessageLookupByLibrary.simpleMessage(
      "Overall check time expired",
    ),
    "forkCdnCheckBusy": MessageLookupByLibrary.simpleMessage(
      "Check already running",
    ),
    "forkCdnFast": MessageLookupByLibrary.simpleMessage("Fast"),
    "forkCdnHint": MessageLookupByLibrary.simpleMessage(
      "Measurements use signed video stream URLs and up to 3 MiB per node. Unknown results do not create blocks. Old measurements expire automatically.",
    ),
    "forkCdnInsufficientSample": MessageLookupByLibrary.simpleMessage(
      "Insufficient measurement sample",
    ),
    "forkCdnLocalMapping": MessageLookupByLibrary.simpleMessage(
      "Node already mapped to a local address",
    ),
    "forkCdnMeasured": MessageLookupByLibrary.simpleMessage("Measured"),
    "forkCdnNoMeasurements": MessageLookupByLibrary.simpleMessage(
      "No reliable measurements; lists unchanged",
    ),
    "forkCdnNoStreamUrls": MessageLookupByLibrary.simpleMessage(
      "YouTube did not return direct video URLs",
    ),
    "forkCdnNotMedia": MessageLookupByLibrary.simpleMessage(
      "CDN did not return media",
    ),
    "forkCdnProbeBusy": MessageLookupByLibrary.simpleMessage(
      "No free probe slot or timed out",
    ),
    "forkCdnProcessChanged": MessageLookupByLibrary.simpleMessage(
      "Strategy changed during the check; result discarded",
    ),
    "forkCdnRedirectRejected": MessageLookupByLibrary.simpleMessage(
      "Rejected CDN redirect",
    ),
    "forkCdnStreamHttp": MessageLookupByLibrary.simpleMessage(
      "CDN response error",
    ),
    "forkCdnStreamUrls": MessageLookupByLibrary.simpleMessage(
      "Video URLs obtained",
    ),
    "forkCdnWatchHttp": MessageLookupByLibrary.simpleMessage(
      "YouTube page error",
    ),
    "forkCheckCdn": MessageLookupByLibrary.simpleMessage("Check CDN speed"),
    "forkCheckFailed": MessageLookupByLibrary.simpleMessage("Check failed"),
    "forkCheckNow": MessageLookupByLibrary.simpleMessage("Check now"),
    "forkChecking": MessageLookupByLibrary.simpleMessage("Checking"),
    "forkChooseStrategy": MessageLookupByLibrary.simpleMessage(
      "Choose Zapret strategy",
    ),
    "forkClear": MessageLookupByLibrary.simpleMessage("Clear"),
    "forkClearCrashHistory": MessageLookupByLibrary.simpleMessage(
      "Clear crash history",
    ),
    "forkClearCrashHistoryTip": MessageLookupByLibrary.simpleMessage(
      "The crash history and its local Mihomo crash files are deleted and cannot be restored.",
    ),
    "forkClearDisplayedLog": MessageLookupByLibrary.simpleMessage(
      "Clear displayed log",
    ),
    "forkClearHistory": MessageLookupByLibrary.simpleMessage("Clear history"),
    "forkClearJournal": MessageLookupByLibrary.simpleMessage("Clear journal"),
    "forkClearJournalTip": MessageLookupByLibrary.simpleMessage(
      "The retained journal is deleted and cannot be restored.",
    ),
    "forkClearJournalUnavailable": MessageLookupByLibrary.simpleMessage(
      "The journal could not be cleared.",
    ),
    "forkClearTrafficHistoryBody": MessageLookupByLibrary.simpleMessage(
      "Stored history will be removed. The current session counter is unchanged.",
    ),
    "forkClearTrafficHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Clear traffic history?",
    ),
    "forkCommunityList": MessageLookupByLibrary.simpleMessage(
      "Use community list",
    ),
    "forkCompletedWithError": MessageLookupByLibrary.simpleMessage(
      "Completed with error",
    ),
    "forkComponentIntegrity": MessageLookupByLibrary.simpleMessage(
      "Component integrity / WinDivert",
    ),
    "forkConcurrentEdit": MessageLookupByLibrary.simpleMessage(
      "File changed during download; update stopped to preserve the concurrent edit",
    ),
    "forkConfirmedResults": MessageLookupByLibrary.simpleMessage(
      "Confirmed results",
    ),
    "forkConflict": MessageLookupByLibrary.simpleMessage("Conflict"),
    "forkConflicts": MessageLookupByLibrary.simpleMessage("Conflicts"),
    "forkControlRun": MessageLookupByLibrary.simpleMessage("Verification run"),
    "forkCopyEntireLog": MessageLookupByLibrary.simpleMessage(
      "Copy entire log",
    ),
    "forkCopyEntireLogFailed": MessageLookupByLibrary.simpleMessage(
      "Could not copy the entire log",
    ),
    "forkCopyReport": MessageLookupByLibrary.simpleMessage("Copy report"),
    "forkCoreBusy": MessageLookupByLibrary.simpleMessage(
      "Wait for the current Mihomo operation to finish",
    ),
    "forkCoreJournal": MessageLookupByLibrary.simpleMessage("Core journal"),
    "forkCoreNotApplied": MessageLookupByLibrary.simpleMessage(
      "Mihomo configuration has not been applied yet",
    ),
    "forkCoreProtectionMissing": MessageLookupByLibrary.simpleMessage(
      "No confirmed Mihomo configuration for Zapret protection",
    ),
    "forkCoreRecoveredZapretStopped": MessageLookupByLibrary.simpleMessage(
      "Mihomo recovered, but Zapret did not start",
    ),
    "forkCoreRecovery": MessageLookupByLibrary.simpleMessage(
      "Recover core after a crash",
    ),
    "forkCoreRecoveryFailed": MessageLookupByLibrary.simpleMessage(
      "Could not restore Mihomo after the Helper check or update",
    ),
    "forkCoreUnavailable": MessageLookupByLibrary.simpleMessage(
      "Mihomo core unavailable",
    ),
    "forkCrashHistory": MessageLookupByLibrary.simpleMessage(
      "Crash and recovery history",
    ),
    "forkCustomHttpsSources": MessageLookupByLibrary.simpleMessage(
      "Custom HTTPS sources",
    ),
    "forkCustomProfileBat": MessageLookupByLibrary.simpleMessage("Command"),
    "forkCustomProfileBatHint": MessageLookupByLibrary.simpleMessage(
      "Paste the winws2 command line from a Flowseal-style .bat file, or import one. It is parsed as data and never run as a script.",
    ),
    "forkCustomProfileBatTooLarge": MessageLookupByLibrary.simpleMessage(
      "The file exceeds the 64 KiB limit.",
    ),
    "forkCustomProfileDescription": MessageLookupByLibrary.simpleMessage(
      "Description (optional)",
    ),
    "forkCustomProfileIncomplete": MessageLookupByLibrary.simpleMessage(
      "The name and the command are required.",
    ),
    "forkCustomProfileName": MessageLookupByLibrary.simpleMessage("Name"),
    "forkCustomProfiles": MessageLookupByLibrary.simpleMessage(
      "Custom profiles",
    ),
    "forkCustomProfilesHint": MessageLookupByLibrary.simpleMessage(
      "Profiles follow the Flowseal .bat format: the winws2 command line is parsed, %BIN%, %LISTS% and the game-filter variables are expanded, and the result passes the same safety checks as the built-in catalog.",
    ),
    "forkCustomSourceValidation": MessageLookupByLibrary.simpleMessage(
      "A unique name and HTTPS URL without credentials are required",
    ),
    "forkDailyHistory": MessageLookupByLibrary.simpleMessage("Daily history"),
    "forkDailyOff": MessageLookupByLibrary.simpleMessage(
      "Daily, disabled by default",
    ),
    "forkDebug": MessageLookupByLibrary.simpleMessage("Debug"),
    "forkDegraded": MessageLookupByLibrary.simpleMessage(
      "Restricted / high latency",
    ),
    "forkDeleteCustomProfile": MessageLookupByLibrary.simpleMessage(
      "Delete profile",
    ),
    "forkDeleteCustomProfileConfirm": MessageLookupByLibrary.simpleMessage(
      "Delete this custom profile? The engine stops using it after the next restart.",
    ),
    "forkDiagnostics": MessageLookupByLibrary.simpleMessage("State"),
    "forkDialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "Convert IP4P addresses",
    ),
    "forkDialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "Convert IP4P addresses when dialling",
    ),
    "forkDirectDifferenceNote": MessageLookupByLibrary.simpleMessage(
      "* DIRECT is the difference between total and proxied core traffic. Only recorded observations are included.",
    ),
    "forkDirectUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "DIRECT route not confirmed",
    ),
    "forkDirectYandex": MessageLookupByLibrary.simpleMessage(
      "DIRECT always uses Yandex Internetometer",
    ),
    "forkDisabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "forkDoctor": MessageLookupByLibrary.simpleMessage("Network doctor"),
    "forkDoctorArpPurge": MessageLookupByLibrary.simpleMessage("ARP cache"),
    "forkDoctorConflicts": MessageLookupByLibrary.simpleMessage(
      "Conflicting software",
    ),
    "forkDoctorConnectivity": MessageLookupByLibrary.simpleMessage(
      "Connectivity",
    ),
    "forkDoctorFlushDns": MessageLookupByLibrary.simpleMessage("DNS cache"),
    "forkDoctorPlatform": MessageLookupByLibrary.simpleMessage("Platform"),
    "forkDoctorProcessCleanup": MessageLookupByLibrary.simpleMessage(
      "Orphaned engine processes",
    ),
    "forkDoctorTcpTimestamps": MessageLookupByLibrary.simpleMessage(
      "TCP timestamps",
    ),
    "forkDoctorWindivert": MessageLookupByLibrary.simpleMessage(
      "WinDivert driver",
    ),
    "forkDriverNotFound": MessageLookupByLibrary.simpleMessage(
      "Driver not found among running services",
    ),
    "forkDriverOwnership": m30,
    "forkEditCustomProfile": MessageLookupByLibrary.simpleMessage(
      "Edit profile",
    ),
    "forkEditList": MessageLookupByLibrary.simpleMessage("Edit list"),
    "forkEffectOpaque": MessageLookupByLibrary.simpleMessage("Opaque"),
    "forkEffectUnavailableOpaque": MessageLookupByLibrary.simpleMessage(
      "Effect unavailable: opaque fallback",
    ),
    "forkEmptyHistory": MessageLookupByLibrary.simpleMessage(
      "History is empty",
    ),
    "forkEmptyResponse": MessageLookupByLibrary.simpleMessage("Empty response"),
    "forkEmptySourceFile": MessageLookupByLibrary.simpleMessage(
      "Source returned an empty or too short file",
    ),
    "forkEnableSmartHosts": MessageLookupByLibrary.simpleMessage(
      "Enable Smart Hosts",
    ),
    "forkEngineChanged": MessageLookupByLibrary.simpleMessage(
      "Engine stopped or changed PID during the check",
    ),
    "forkEngineDebugTip": MessageLookupByLibrary.simpleMessage(
      "Debug shows raw winws/winws2 output.",
    ),
    "forkEngineExited": MessageLookupByLibrary.simpleMessage(
      "Engine exited during the check",
    ),
    "forkEngineProcess": MessageLookupByLibrary.simpleMessage(
      "Engine and process",
    ),
    "forkErrors": MessageLookupByLibrary.simpleMessage("Errors"),
    "forkEtagSupport": MessageLookupByLibrary.simpleMessage(
      "Check remote resources",
    ),
    "forkEtagSupportDesc": MessageLookupByLibrary.simpleMessage(
      "Check whether remote resources changed",
    ),
    "forkEvents": MessageLookupByLibrary.simpleMessage("Events"),
    "forkExcludeAuto": MessageLookupByLibrary.simpleMessage(
      "Do not add automatically",
    ),
    "forkExcludedDomains": MessageLookupByLibrary.simpleMessage(
      "Excluded domains",
    ),
    "forkExcludedIps": MessageLookupByLibrary.simpleMessage(
      "Excluded IPs and subnets",
    ),
    "forkExclusions": MessageLookupByLibrary.simpleMessage("Exclusions"),
    "forkExportCsv": MessageLookupByLibrary.simpleMessage("Export CSV"),
    "forkExportLogsFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to export logs",
    ),
    "forkExportServiceJournal": MessageLookupByLibrary.simpleMessage(
      "Export service journal",
    ),
    "forkExportTodayLogs": MessageLookupByLibrary.simpleMessage(
      "Export today\'s logs (ZIP)",
    ),
    "forkFallbackDownloaded": MessageLookupByLibrary.simpleMessage(
      "Downloaded from fallback source",
    ),
    "forkFallbackHint": MessageLookupByLibrary.simpleMessage(
      "Three failed checks; only confirmed candidates; rollback on failure",
    ),
    "forkFast": MessageLookupByLibrary.simpleMessage("Fast"),
    "forkFastDesc": MessageLookupByLibrary.simpleMessage(
      "YouTube screening, up to 5 finalists, two verification runs",
    ),
    "forkFilesUpdated": MessageLookupByLibrary.simpleMessage("Files updated"),
    "forkFilter": MessageLookupByLibrary.simpleMessage("Filter"),
    "forkFull": MessageLookupByLibrary.simpleMessage("Full"),
    "forkFullDesc": MessageLookupByLibrary.simpleMessage(
      "All strategies, two full runs each",
    ),
    "forkGeoHideHint": MessageLookupByLibrary.simpleMessage(
      "GeoHide Hosts: IPs and proxies for blocked services",
    ),
    "forkGeoPendingRestart": MessageLookupByLibrary.simpleMessage(
      "Applied after core restart",
    ),
    "forkGeositeMatcher": MessageLookupByLibrary.simpleMessage(
      "Domain matching algorithm",
    ),
    "forkGeositeMatcherDesc": MessageLookupByLibrary.simpleMessage(
      "Algorithm used to match domain rules",
    ),
    "forkGlowIntensity": MessageLookupByLibrary.simpleMessage("Glow intensity"),
    "forkGlowNote": MessageLookupByLibrary.simpleMessage(
      "0% disables glow. Keyboard focus remains visible.",
    ),
    "forkGroupColumns": MessageLookupByLibrary.simpleMessage("Group columns"),
    "forkHelperBusy": MessageLookupByLibrary.simpleMessage(
      "Helper unavailable during a Zapret operation; retry after it finishes",
    ),
    "forkHelperCheckedStartCore": MessageLookupByLibrary.simpleMessage(
      "Helper checked. Start Mihomo before starting Zapret",
    ),
    "forkHelperCheckedZapretStopped": MessageLookupByLibrary.simpleMessage(
      "Helper checked, but Zapret did not start",
    ),
    "forkHelperError": MessageLookupByLibrary.simpleMessage("Helper error"),
    "forkHelperJournal": MessageLookupByLibrary.simpleMessage("Helper journal"),
    "forkHelperRecoveries": MessageLookupByLibrary.simpleMessage(
      "Helper / Zapret recoveries",
    ),
    "forkHelperReinstalled": MessageLookupByLibrary.simpleMessage(
      "Helper service reinstalled. Zapret2 catalog loaded.",
    ),
    "forkHelperService": MessageLookupByLibrary.simpleMessage("Helper service"),
    "forkHelperUnavailableReinstall": MessageLookupByLibrary.simpleMessage(
      "Helper unavailable. Restart the client and check service installation.",
    ),
    "forkHelperUpdatedCatalogMissing": MessageLookupByLibrary.simpleMessage(
      "Helper updated, but the Zapret2 catalog is not yet available",
    ),
    "forkHighLatency": MessageLookupByLibrary.simpleMessage("High latency"),
    "forkHistorySaveFailed": MessageLookupByLibrary.simpleMessage(
      "Could not save auto-tuning history",
    ),
    "forkHistoryTopFive": MessageLookupByLibrary.simpleMessage(
      "The top five are highlighted and ranked. History is read-only.",
    ),
    "forkHttpsInterval": MessageLookupByLibrary.simpleMessage(
      "Zapret HTTPS check interval",
    ),
    "forkHttpsLatency": MessageLookupByLibrary.simpleMessage(
      "Network latency · HTTPS",
    ),
    "forkHttpsOnly": MessageLookupByLibrary.simpleMessage(
      "Only HTTPS sources are allowed",
    ),
    "forkImportBat": MessageLookupByLibrary.simpleMessage("Import .bat"),
    "forkInboundTfo": MessageLookupByLibrary.simpleMessage("TCP Fast Open"),
    "forkInboundTfoDesc": MessageLookupByLibrary.simpleMessage(
      "TCP Fast Open for inbound connections",
    ),
    "forkInfo": MessageLookupByLibrary.simpleMessage("Information"),
    "forkInvalidGithubResponse": MessageLookupByLibrary.simpleMessage(
      "Invalid GitHub response",
    ),
    "forkInvalidRedirect": MessageLookupByLibrary.simpleMessage(
      "Invalid redirect",
    ),
    "forkInvalidSourceEntries": MessageLookupByLibrary.simpleMessage(
      "Source contains no valid entries",
    ),
    "forkInvalidValue": MessageLookupByLibrary.simpleMessage("Invalid value"),
    "forkJournalArchiveFooter": m31,
    "forkJournalUnavailable": MessageLookupByLibrary.simpleMessage(
      "Service journal unavailable",
    ),
    "forkJournals": MessageLookupByLibrary.simpleMessage("Journals"),
    "forkKeepEmptyTemplate": MessageLookupByLibrary.simpleMessage(
      "Empty template; local file retained",
    ),
    "forkLanAllowedIps": MessageLookupByLibrary.simpleMessage(
      "Allowed LAN addresses",
    ),
    "forkLanAllowedIpsDesc": MessageLookupByLibrary.simpleMessage(
      "Addresses the local network may reach",
    ),
    "forkLanDisallowedIps": MessageLookupByLibrary.simpleMessage(
      "Blocked LAN addresses",
    ),
    "forkLanDisallowedIpsDesc": MessageLookupByLibrary.simpleMessage(
      "Addresses the local network may not reach",
    ),
    "forkLastDays": m32,
    "forkLastError": MessageLookupByLibrary.simpleMessage("Last error"),
    "forkLastThirtyRuns": MessageLookupByLibrary.simpleMessage(
      "Last 30 completed tests",
    ),
    "forkLatestDirect": MessageLookupByLibrary.simpleMessage(
      "Latest DIRECT results, not proof of WinDivert interception",
    ),
    "forkLaunchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Zapret cannot be started right now",
    ),
    "forkLevel": MessageLookupByLibrary.simpleMessage("Level"),
    "forkListFile": MessageLookupByLibrary.simpleMessage("List file"),
    "forkListSizeLimit": MessageLookupByLibrary.simpleMessage(
      "Updated file exceeds the 2 MiB limit",
    ),
    "forkListsFooter": MessageLookupByLibrary.simpleMessage(
      "Four main lists are updated. User files (*-user.txt) are retained. A .bak is created before writing. Restart Zapret after changes. youtube-bad-nodes.txt and list-auto.txt are not updated.",
    ),
    "forkLiveSpeed": MessageLookupByLibrary.simpleMessage("Live speed"),
    "forkLiveTopFive": MessageLookupByLibrary.simpleMessage(
      "The top five are highlighted and ranked. Confirmed strategies can be applied.",
    ),
    "forkLocalLogs": MessageLookupByLibrary.simpleMessage("Local logs"),
    "forkLogFooter": MessageLookupByLibrary.simpleMessage(
      "Last 500 events. Local archive is collected while the app runs.",
    ),
    "forkLogReadError": MessageLookupByLibrary.simpleMessage(
      "Failed to read journal",
    ),
    "forkMalwHint": MessageLookupByLibrary.simpleMessage(
      "DNS + SNI proxy for services subject to IP blocks (ChatGPT, Spotify, Twitch, etc.)",
    ),
    "forkManagement": MessageLookupByLibrary.simpleMessage("Management"),
    "forkManualHosts": MessageLookupByLibrary.simpleMessage("Manual Hosts"),
    "forkMaterial": MessageLookupByLibrary.simpleMessage("Material"),
    "forkMaterialOpaque": MessageLookupByLibrary.simpleMessage("Opaque"),
    "forkMaterialPreview": MessageLookupByLibrary.simpleMessage(
      "Material preview",
    ),
    "forkMaterialPreviewNote": MessageLookupByLibrary.simpleMessage(
      "Local pane previews are illustrative. Windows renders the actual native window material.",
    ),
    "forkMenuMaterial": MessageLookupByLibrary.simpleMessage("Menu material"),
    "forkMihomoAddParameter": MessageLookupByLibrary.simpleMessage(
      "Add parameter",
    ),
    "forkMihomoInvalidNote": MessageLookupByLibrary.simpleMessage(
      "Saved overrides could not be read. The data has been retained.",
    ),
    "forkMihomoPendingNote": MessageLookupByLibrary.simpleMessage(
      "Subscription settings are not available yet",
    ),
    "forkMihomoProfileNote": MessageLookupByLibrary.simpleMessage(
      "These values are stored in the selected profile only. Application-managed, platform-specific and secret fields are not edited here.",
    ),
    "forkMihomoProtection": MessageLookupByLibrary.simpleMessage(
      "Mihomo connection protection",
    ),
    "forkMihomoRestartNote": MessageLookupByLibrary.simpleMessage(
      "QUIC GSO and ECN: changing a profile does not reset the options already set in the running core process. Restart the core, not only the VPN, to apply them reliably.",
    ),
    "forkMissingDamaged": MessageLookupByLibrary.simpleMessage(
      "Missing or damaged",
    ),
    "forkMode": MessageLookupByLibrary.simpleMessage("Mode"),
    "forkModeRestartHint": MessageLookupByLibrary.simpleMessage(
      "When Zapret is running, the mode is applied immediately by restarting it.",
    ),
    "forkNetworkChecks": MessageLookupByLibrary.simpleMessage("Network checks"),
    "forkNetworkTests": MessageLookupByLibrary.simpleMessage("Network tests"),
    "forkNextZapretStart": MessageLookupByLibrary.simpleMessage(
      "Applies at next Zapret start",
    ),
    "forkNoConnection": MessageLookupByLibrary.simpleMessage("No connection"),
    "forkNoCoreResponse": MessageLookupByLibrary.simpleMessage(
      "No core response",
    ),
    "forkNoEvents": MessageLookupByLibrary.simpleMessage("No events"),
    "forkNoFinalists": MessageLookupByLibrary.simpleMessage(
      "No finalists with a positive score. Preliminary screening is shown separately.",
    ),
    "forkNoRecordedData": MessageLookupByLibrary.simpleMessage(
      "No recorded data",
    ),
    "forkNoReply": MessageLookupByLibrary.simpleMessage("No response"),
    "forkNoResponse": MessageLookupByLibrary.simpleMessage(
      "Server did not respond",
    ),
    "forkNoTodayLogs": MessageLookupByLibrary.simpleMessage(
      "No saved logs for today",
    ),
    "forkNoUpdate": MessageLookupByLibrary.simpleMessage("Not updated yet"),
    "forkNoVerifiedResult": MessageLookupByLibrary.simpleMessage(
      "No verified result",
    ),
    "forkNotMeasuredYet": MessageLookupByLibrary.simpleMessage(
      "Not measured yet",
    ),
    "forkNotSelected": MessageLookupByLibrary.simpleMessage("Not selected"),
    "forkOnlyConflicts": MessageLookupByLibrary.simpleMessage("Conflicts only"),
    "forkOpacity": MessageLookupByLibrary.simpleMessage("Opacity"),
    "forkOrder": MessageLookupByLibrary.simpleMessage("Order"),
    "forkOriginalAppearance": MessageLookupByLibrary.simpleMessage(
      "Original appearance",
    ),
    "forkOriginalGeoResources": MessageLookupByLibrary.simpleMessage(
      "Original geodata files",
    ),
    "forkOtherPingInterval": MessageLookupByLibrary.simpleMessage(
      "Other server check interval",
    ),
    "forkPartialSuccess": MessageLookupByLibrary.simpleMessage(
      "Partially successful",
    ),
    "forkPassed": MessageLookupByLibrary.simpleMessage("Passed"),
    "forkPreparing": MessageLookupByLibrary.simpleMessage("Preparing"),
    "forkPreviewButton": MessageLookupByLibrary.simpleMessage("Button"),
    "forkPreviewCard": MessageLookupByLibrary.simpleMessage("Card"),
    "forkPreviewMenu": MessageLookupByLibrary.simpleMessage("Menu"),
    "forkPreviewRestartCore": MessageLookupByLibrary.simpleMessage(
      "Restart core",
    ),
    "forkPreviewTrafficSample": MessageLookupByLibrary.simpleMessage(
      "15 groups · 7 proxies",
    ),
    "forkPreviewWindow": MessageLookupByLibrary.simpleMessage("Window"),
    "forkPreviousRun": MessageLookupByLibrary.simpleMessage(
      "Previously saved test",
    ),
    "forkPrimarySource": MessageLookupByLibrary.simpleMessage("Primary"),
    "forkProcessingMode": MessageLookupByLibrary.simpleMessage(
      "Processing mode",
    ),
    "forkProfileResourcesUnavailable": MessageLookupByLibrary.simpleMessage(
      "Profile resources are available after the profile is applied",
    ),
    "forkProfileScript": MessageLookupByLibrary.simpleMessage(
      "Profile / script",
    ),
    "forkProtectionHint": MessageLookupByLibrary.simpleMessage(
      "hosts, proxies, DNS, fake-ip and route-exclude-address. Lists are generated separately; profile settings are unchanged.",
    ),
    "forkQuicDisableEcn": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC ECN",
    ),
    "forkQuicDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC ECN; a core restart is required",
    ),
    "forkQuicDisableGso": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC GSO",
    ),
    "forkQuicDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC GSO; a core restart is required",
    ),
    "forkQuicToTcp": MessageLookupByLibrary.simpleMessage(
      "Force TCP instead of QUIC",
    ),
    "forkQuicToTcpHint": MessageLookupByLibrary.simpleMessage(
      "Drops QUIC (UDP/443) so clients fall back to TCP. Applies to the zapret2 Lua presets; a running engine restarts immediately.",
    ),
    "forkReachable": MessageLookupByLibrary.simpleMessage(
      "Connection available",
    ),
    "forkRealDirect": MessageLookupByLibrary.simpleMessage(
      "Actual video stream via DIRECT",
    ),
    "forkReceivedHosts": MessageLookupByLibrary.simpleMessage("Received Hosts"),
    "forkRecordedCoreEventsOnly": MessageLookupByLibrary.simpleMessage(
      "Recorded core events only. Missed events and earlier traffic are not reconstructed.",
    ),
    "forkRefreshExclusions": MessageLookupByLibrary.simpleMessage(
      "Refresh exclusions",
    ),
    "forkRefreshStatus": MessageLookupByLibrary.simpleMessage("Refresh status"),
    "forkReinstallHelper": MessageLookupByLibrary.simpleMessage(
      "Reinstall Helper",
    ),
    "forkReinstallHelperDesc": MessageLookupByLibrary.simpleMessage(
      "Update the shared Mihomo and Zapret service from the current FlClashZ folder",
    ),
    "forkReinstallHelperHint": MessageLookupByLibrary.simpleMessage(
      "The service will be replaced with the version in the current FlClashZ folder. Helper will stop Mihomo Core and Zapret during reinstallation; VPN and bypass will be temporarily interrupted. Start them again after the update. Do not move or delete the FlClashZ folder after reinstalling the service.",
    ),
    "forkReinstallHelperQuestion": MessageLookupByLibrary.simpleMessage(
      "Reinstall Helper service?",
    ),
    "forkReloadLists": MessageLookupByLibrary.simpleMessage("Reload lists"),
    "forkReloadListsHint": MessageLookupByLibrary.simpleMessage(
      "Reload files from disk",
    ),
    "forkReportSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to save report",
    ),
    "forkReportStale": MessageLookupByLibrary.simpleMessage(
      "State changed during checks. Run diagnostics again.",
    ),
    "forkReportValidity": MessageLookupByLibrary.simpleMessage(
      "Report validity",
    ),
    "forkResetMeasurements": MessageLookupByLibrary.simpleMessage(
      "Reset measurements",
    ),
    "forkResetSettings": MessageLookupByLibrary.simpleMessage("Reset settings"),
    "forkRestartAll": MessageLookupByLibrary.simpleMessage("Restart all"),
    "forkRestartAllTip": MessageLookupByLibrary.simpleMessage(
      "Check Helper and restart Mihomo and Zapret? VPN and Zapret will be restored according to their previous state and linked-start setting.",
    ),
    "forkRestartZapret": MessageLookupByLibrary.simpleMessage("Restart Zapret"),
    "forkRestoreStateFailed": MessageLookupByLibrary.simpleMessage(
      "Could not restore original state",
    ),
    "forkResults": MessageLookupByLibrary.simpleMessage("Results"),
    "forkRetention": MessageLookupByLibrary.simpleMessage(
      "Measurement retention",
    ),
    "forkRetryInterval": MessageLookupByLibrary.simpleMessage(
      "Automatic retries every 15 minutes",
    ),
    "forkRetuneOnFailure": MessageLookupByLibrary.simpleMessage(
      "Repeat auto-tuning on failure",
    ),
    "forkRollbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "Concurrent edit detected; automatic rollback skipped to preserve the edit",
    ),
    "forkRollbackRestored": MessageLookupByLibrary.simpleMessage(
      "Update did not finish. Changed files were automatically restored from .bak.",
    ),
    "forkRollbackUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Could not confirm or fully roll back the result",
    ),
    "forkRunDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Run diagnostics",
    ),
    "forkRunning": MessageLookupByLibrary.simpleMessage("Running"),
    "forkSaveDiagnosticReport": MessageLookupByLibrary.simpleMessage(
      "Save diagnostic report",
    ),
    "forkSaveSettingsFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to save settings",
    ),
    "forkScoringHint": MessageLookupByLibrary.simpleMessage(
      "Scoring: working = 2, restricted = 1, no response = 0. Full test: 0–6; screening: YouTube only, 0–2. GoogleVideo is additional. Discord Voice API does not test voice UDP.",
    ),
    "forkScreenFailed": MessageLookupByLibrary.simpleMessage(
      "Screening failed",
    ),
    "forkScreenOnly": MessageLookupByLibrary.simpleMessage("Screening only"),
    "forkScreeningHint": MessageLookupByLibrary.simpleMessage(
      "Discord and GoogleVideo were not tested.",
    ),
    "forkSelectedMode": MessageLookupByLibrary.simpleMessage("Selected mode"),
    "forkSelectedPingInterval": MessageLookupByLibrary.simpleMessage(
      "Selected server check interval",
    ),
    "forkSelectedStrategy": MessageLookupByLibrary.simpleMessage(
      "Selected strategy",
    ),
    "forkServiceJournal": MessageLookupByLibrary.simpleMessage(
      "Service journal",
    ),
    "forkSessionAllCoreTraffic": MessageLookupByLibrary.simpleMessage(
      "Session: all core traffic",
    ),
    "forkSessionProxyOnly": MessageLookupByLibrary.simpleMessage(
      "Session: PROXY only",
    ),
    "forkSettingsJson": MessageLookupByLibrary.simpleMessage("Settings (JSON)"),
    "forkSettingsNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "Current settings not confirmed applied",
    ),
    "forkSevenDays": MessageLookupByLibrary.simpleMessage("7 days"),
    "forkSidebar24Hours": MessageLookupByLibrary.simpleMessage("Last 24 hours"),
    "forkSidebarSession": MessageLookupByLibrary.simpleMessage("Session"),
    "forkSidebarSpeed": MessageLookupByLibrary.simpleMessage("Speed"),
    "forkSlow": MessageLookupByLibrary.simpleMessage("Slow"),
    "forkSlowCdn": MessageLookupByLibrary.simpleMessage(
      "Block measured slow CDNs",
    ),
    "forkSmartHosts": MessageLookupByLibrary.simpleMessage("Smart Hosts"),
    "forkSmartHostsHint": MessageLookupByLibrary.simpleMessage(
      "Uses Mihomo Hosts. Windows hosts and DNS settings are unchanged. Profile and manual entries take priority.",
    ),
    "forkSortServersDesc": MessageLookupByLibrary.simpleMessage(
      "Order of the servers inside every group",
    ),
    "forkSourceMatches": MessageLookupByLibrary.simpleMessage("Matches"),
    "forkSourceNoEntries": MessageLookupByLibrary.simpleMessage(
      "Update rejected: source has no entries",
    ),
    "forkSourceTooLarge": MessageLookupByLibrary.simpleMessage(
      "Source exceeds 10 MiB",
    ),
    "forkSources": MessageLookupByLibrary.simpleMessage("Sources"),
    "forkSpeedDownloadUrl": MessageLookupByLibrary.simpleMessage(
      "Download test URL (GET)",
    ),
    "forkSpeedFailed": MessageLookupByLibrary.simpleMessage("Test failed"),
    "forkSpeedGbps": MessageLookupByLibrary.simpleMessage("GB/s"),
    "forkSpeedKbps": MessageLookupByLibrary.simpleMessage("KB/s"),
    "forkSpeedMbps": MessageLookupByLibrary.simpleMessage("MB/s"),
    "forkSpeedTest": MessageLookupByLibrary.simpleMessage("Test speed"),
    "forkSpeedTestAll": MessageLookupByLibrary.simpleMessage(
      "Test speed of all nodes",
    ),
    "forkSpeedTestUrl": MessageLookupByLibrary.simpleMessage(
      "Speed test service",
    ),
    "forkSpeedThreshold": MessageLookupByLibrary.simpleMessage(
      "Speed threshold",
    ),
    "forkSpeedUploadUrl": MessageLookupByLibrary.simpleMessage(
      "Upload test URL (POST)",
    ),
    "forkStartAutoTune": MessageLookupByLibrary.simpleMessage(
      "Start auto-tuning",
    ),
    "forkStartWithMihomo": MessageLookupByLibrary.simpleMessage(
      "Start Zapret with Mihomo",
    ),
    "forkStartZapret": MessageLookupByLibrary.simpleMessage("Start Zapret"),
    "forkStarted": MessageLookupByLibrary.simpleMessage("Started"),
    "forkState": MessageLookupByLibrary.simpleMessage("Status"),
    "forkStateZapret": MessageLookupByLibrary.simpleMessage("Status"),
    "forkStderr": MessageLookupByLibrary.simpleMessage("stderr output"),
    "forkStillRunning": MessageLookupByLibrary.simpleMessage(
      "Zapret is still running",
    ),
    "forkStopPending": MessageLookupByLibrary.simpleMessage(
      "Zapret operation did not finish after stopping",
    ),
    "forkStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Helper unavailable: Zapret stop is not confirmed",
    ),
    "forkStopWithMihomo": MessageLookupByLibrary.simpleMessage(
      "Zapret also stops when Mihomo stops",
    ),
    "forkStopZapret": MessageLookupByLibrary.simpleMessage("Stop Zapret"),
    "forkStopped": MessageLookupByLibrary.simpleMessage("Stopped"),
    "forkStoreFakeIp": MessageLookupByLibrary.simpleMessage(
      "Keep fake IP mappings",
    ),
    "forkStoreFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "Retain fake IP mappings across restarts",
    ),
    "forkStrategies": MessageLookupByLibrary.simpleMessage("Strategies"),
    "forkStrategy": MessageLookupByLibrary.simpleMessage("Strategy"),
    "forkStrategyLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "Strategy failed to start",
    ),
    "forkSuccess": MessageLookupByLibrary.simpleMessage("Successful"),
    "forkSystemProxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "forkTestFailed": MessageLookupByLibrary.simpleMessage("Test failed"),
    "forkTestResult": MessageLookupByLibrary.simpleMessage("Test result"),
    "forkThirtyDays": MessageLookupByLibrary.simpleMessage("30 days"),
    "forkToday": MessageLookupByLibrary.simpleMessage("Today"),
    "forkTooManyRedirects": MessageLookupByLibrary.simpleMessage(
      "Too many redirects",
    ),
    "forkTrafficApplications": MessageLookupByLibrary.simpleMessage(
      "Applications",
    ),
    "forkTrafficHistoryTab": MessageLookupByLibrary.simpleMessage("History"),
    "forkTrafficLists": MessageLookupByLibrary.simpleMessage(
      "Traffic processing lists",
    ),
    "forkTrafficOverview": MessageLookupByLibrary.simpleMessage("Overview"),
    "forkTrafficStatistics": MessageLookupByLibrary.simpleMessage(
      "Traffic statistics",
    ),
    "forkTrafficVolume": MessageLookupByLibrary.simpleMessage("Traffic volume"),
    "forkTrialError": MessageLookupByLibrary.simpleMessage(
      "Launch or test error",
    ),
    "forkTunDnsModeDesc": MessageLookupByLibrary.simpleMessage(
      "How the TUN listener takes over DNS",
    ),
    "forkTunEndpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "Endpoint-independent NAT",
    ),
    "forkTunEndpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "Endpoint-independent UDP NAT mapping",
    ),
    "forkTunFailure": MessageLookupByLibrary.simpleMessage(
      "Core reports TUN failure",
    ),
    "forkTunIcmpTimeout": MessageLookupByLibrary.simpleMessage("ICMP timeout"),
    "forkTunIcmpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "How long the core waits for an ICMP reply",
    ),
    "forkTunInet6Address": MessageLookupByLibrary.simpleMessage(
      "TUN IPv6 addresses",
    ),
    "forkTunInet6AddressDesc": MessageLookupByLibrary.simpleMessage(
      "IPv6 addresses of the TUN interface",
    ),
    "forkTunLoopbackAddress": MessageLookupByLibrary.simpleMessage(
      "TUN loopback addresses",
    ),
    "forkTunLoopbackAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Loopback addresses of the TUN interface",
    ),
    "forkTunNoFailure": MessageLookupByLibrary.simpleMessage(
      "No TUN failure reported by core (not a traffic test)",
    ),
    "forkTunNotRequested": MessageLookupByLibrary.simpleMessage(
      "Not requested / VPN off",
    ),
    "forkTuneEarlyStop": MessageLookupByLibrary.simpleMessage(
      "Found 6/6; test finished early",
    ),
    "forkTuneInterrupted": MessageLookupByLibrary.simpleMessage(
      "Test interrupted; previous results retained",
    ),
    "forkTuneModesHint": MessageLookupByLibrary.simpleMessage(
      "Very fast, fast or full · Mihomo DIRECT",
    ),
    "forkTuneRequirements": MessageLookupByLibrary.simpleMessage(
      "A connected Mihomo core and strategy catalog are required.",
    ),
    "forkTuneResults": MessageLookupByLibrary.simpleMessage(
      "Auto-tuning results",
    ),
    "forkTuneSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Could not save auto-tuning results",
    ),
    "forkUnavailable": MessageLookupByLibrary.simpleMessage("Unavailable"),
    "forkUnconfirmed": MessageLookupByLibrary.simpleMessage("Not confirmed"),
    "forkUndefined": MessageLookupByLibrary.simpleMessage("Undefined"),
    "forkUnknownOther": MessageLookupByLibrary.simpleMessage("Unknown / other"),
    "forkUnknownSource": MessageLookupByLibrary.simpleMessage(
      "Source not confirmed",
    ),
    "forkUpdateChannel": MessageLookupByLibrary.simpleMessage("Update channel"),
    "forkUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Update interval",
    ),
    "forkUpdateLists": MessageLookupByLibrary.simpleMessage("Update lists"),
    "forkUpdateListsHint": MessageLookupByLibrary.simpleMessage(
      "Download current lists while retaining local entries",
    ),
    "forkUpdateNow": MessageLookupByLibrary.simpleMessage("Update now"),
    "forkUseCache": MessageLookupByLibrary.simpleMessage(
      "Using cached or bundled list",
    ),
    "forkUserFilesKept": MessageLookupByLibrary.simpleMessage(
      "User files (*-user.txt) were not overwritten.",
    ),
    "forkVerboseEngine": MessageLookupByLibrary.simpleMessage("Verbose Zapret journal"),
    "forkVeryFast": MessageLookupByLibrary.simpleMessage("Very fast"),
    "forkVeryFastDesc": MessageLookupByLibrary.simpleMessage(
      "YouTube screening, up to 5 finalists, stop at 6/6",
    ),
    "forkViewAppliedHosts": MessageLookupByLibrary.simpleMessage(
      "View applied Hosts",
    ),
    "forkViewAutoHosts": MessageLookupByLibrary.simpleMessage(
      "View automatic entries",
    ),
    "forkWatchdogHint": MessageLookupByLibrary.simpleMessage(
      "Helper restores the process, up to three attempts",
    ),
    "forkWinDivertFilters": MessageLookupByLibrary.simpleMessage(
      "WinDivert filters",
    ),
    "forkWindowMaterial": MessageLookupByLibrary.simpleMessage(
      "Window material",
    ),
    "forkWindowNativeMaterialNote": MessageLookupByLibrary.simpleMessage(
      "At 0%, only the native material is visible. Windows controls its color, blur and fallback background.",
    ),
    "forkWindowOverlayOpacity": MessageLookupByLibrary.simpleMessage(
      "Window overlay opacity",
    ),
    "forkWindowParameters": MessageLookupByLibrary.simpleMessage(
      "Window parameters",
    ),
    "forkWriteVerificationFailed": MessageLookupByLibrary.simpleMessage(
      "Could not verify the write result",
    ),
    "forkYouTubeOptimization": MessageLookupByLibrary.simpleMessage(
      "YouTube optimization",
    ),
    "forkYoutubeListHint": MessageLookupByLibrary.simpleMessage(
      "Problematic CDNs from the Zapret2 GUI list are redirected to 127.0.0.2",
    ),
    "forkZapretLists": MessageLookupByLibrary.simpleMessage("Zapret lists"),
    "forkZapretLogs": MessageLookupByLibrary.simpleMessage("Zapret logs"),
    "forkZapretStrategies": MessageLookupByLibrary.simpleMessage(
      "Zapret strategies",
    ),
    "fr": MessageLookupByLibrary.simpleMessage("French"),
    "fullSettingsUnlocked": MessageLookupByLibrary.simpleMessage(
      "Full settings are open until the app restarts",
    ),
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m33,
    "geoUpdated": m34,
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Geo low-memory mode",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Go"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Download"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage(
      "Go to added rules configuration",
    ),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Go to script configuration",
    ),
    "grid": MessageLookupByLibrary.simpleMessage("Grid"),
    "groupCount": m35,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("groups"),
    "groupTimeoutCount": m36,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Cache the changes?",
    ),
    "hashByInUser": MessageLookupByLibrary.simpleMessage(
      "Hash by inbound user",
    ),
    "healthCheck": MessageLookupByLibrary.simpleMessage("Health check"),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "Helper service unavailable; TUN mode cannot be enabled. Reinstall FlClashX to restore it.",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("Hex"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("Hide from list"),
    "hideIp": MessageLookupByLibrary.simpleMessage("Hide IP"),
    "hideIpDesc": MessageLookupByLibrary.simpleMessage(
      "Leaves the outbound IP off the dashboard and the service checks.",
    ),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Hide timed-out proxies",
    ),
    "hideTimeoutProxiesDesc": MessageLookupByLibrary.simpleMessage(
      "Leave out proxies whose last delay test timed out",
    ),
    "hopInterval": MessageLookupByLibrary.simpleMessage("Hop interval"),
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hostname": MessageLookupByLibrary.simpleMessage("Hostname"),
    "hotkeyConflictWith": m37,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "Global hotkeys work even while the window is hidden. Tap an action to record its key combination.",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Hotkey management",
    ),
    "hotkeyNeedsModifier": m38,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("Not set"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "Not registered, it may be taken by another app",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("hours"),
    "hoursAgo": m39,
    "hoursAgoShort": m40,
    "hoursShort": MessageLookupByLibrary.simpleMessage("h"),
    "hue": MessageLookupByLibrary.simpleMessage("Hue"),
    "icon": MessageLookupByLibrary.simpleMessage("Icon"),
    "iconSets": MessageLookupByLibrary.simpleMessage("Icon sets"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "No icon sets yet. Add them in Custom profile resources → Icon sets",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Icon style"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("Filled"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("Plain"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("Icon URL"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Ignore battery optimization",
    ),
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "This file is not a config that can be imported",
    ),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "Importing replaces the proxy groups, rules and settings this profile has now",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from file"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "inbound": MessageLookupByLibrary.simpleMessage("Inbound"),
    "includeInterface": MessageLookupByLibrary.simpleMessage(
      "Included interfaces",
    ),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "Only traffic arriving on included interfaces goes through TUN, and excluded interfaces no longer apply.",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage("Included user IDs"),
    "includeUidDesc": MessageLookupByLibrary.simpleMessage(
      "Only traffic from processes of included user IDs goes through TUN.",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Never expires"),
    "init": MessageLookupByLibrary.simpleMessage("Init"),
    "initFailed": MessageLookupByLibrary.simpleMessage("Startup failed"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "FlClashX ran into an error while starting and can\'t continue. Copy the details to report the problem. If it keeps happening, clearing the data usually lets the app start again.",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("Initiator"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("From"),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage(
      "Enter the proxy group name",
    ),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage(
      "Enter the rule content",
    ),
    "installedAppsPermissionDeniedMessage":
        MessageLookupByLibrary.simpleMessage(
          "The app list permission was denied, so installed apps cannot be listed. Please grant it manually in system settings.",
        ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "This system hides the installed app list until the permission is granted. Authorize it to configure the per-app proxy.",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "App list permission required",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage("Installed fonts"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage(
      "Smart selection",
    ),
    "interfaceName": MessageLookupByLibrary.simpleMessage("Interface name"),
    "interfaceNameDesc": MessageLookupByLibrary.simpleMessage(
      "Interface name is the network interface outbound connections use.",
    ),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage(
      "Outbound interface",
    ),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("Clear"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage("Custom"),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage(
      "Follow config",
    ),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Intranet IP"),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "Enter an IP range in CIDR form such as 192.168.0.0/16",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "A DSCP mark cannot exceed 63",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage(
      "Enter a domain or an IP address",
    ),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Not a valid icon set",
    ),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage(
      "Not a subscription link or a proxy share link",
    ),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "Enter an address and port such as 0.0.0.0:1053",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "Only tcp or udp is supported",
    ),
    "invalidPolicy": m41,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "Enter a port or a range such as 443 or 8000-9000",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "This QR code doesn\'t contain a profile link",
    ),
    "invalidProxy": m42,
    "invalidProxyProvider": m43,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "Enter numbers or ranges such as 80 or 8000-9000, separated by /",
    ),
    "invalidRuleSet": m44,
    "invalidSubRule": m45,
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP address"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("Abuse history"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("Flags"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("Organization"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t determine the IP type",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("Good"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("Level"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("Normal"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("Check again"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("Risky"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("Sources"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "Different outbound IP",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("No type"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage("Rate limited"),
    "ipType": MessageLookupByLibrary.simpleMessage("Type"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("Business"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("Data center"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("Mobile network"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("Residential"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("IP version"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "IPv6 traffic is received only while IPv6 is on.",
    ),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "With IPv6 on, the VPN allows IPv6 inbound.",
    ),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage("IPv6 timeout (ms)"),
    "itemsCount": m46,
    "ja": MessageLookupByLibrary.simpleMessage("Japanese"),
    "justNow": MessageLookupByLibrary.simpleMessage("Just now"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage(
      "TCP keep-alive idle",
    ),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP keep-alive interval",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Key"),
    "ko": MessageLookupByLibrary.simpleMessage("Korean"),
    "label": MessageLookupByLibrary.simpleMessage("Label"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "large": MessageLookupByLibrary.simpleMessage("Large"),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("Last updated"),
    "launchInterrupted": MessageLookupByLibrary.simpleMessage(
      "Launch did not finish",
    ),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "The app exited unexpectedly while it was starting up last time. Automatic setup was skipped for this launch; you can start it manually to retry.",
    ),
    "light": MessageLookupByLibrary.simpleMessage("Light"),
    "lineIssueTip": m47,
    "lineWrap": MessageLookupByLibrary.simpleMessage("Word wrap"),
    "link": MessageLookupByLibrary.simpleMessage("Link"),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "listen": MessageLookupByLibrary.simpleMessage("Listen"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage(
      "Listen routing mark",
    ),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "Listen routing mark works only on Linux.",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage("Live connections"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localImage": MessageLookupByLibrary.simpleMessage("Local image"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "Local network permission denied: using the gvisor stack, LAN is unreachable.",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("Local proxies"),
    "locationPermission": MessageLookupByLibrary.simpleMessage(
      "Location permission",
    ),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "Location permission was denied, so the current Wi-Fi name cannot be read. Please enable location permission manually in system settings.",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "The system requires location permission to read the Wi-Fi name. On Android choose \"Allow all the time\", otherwise the Wi-Fi name cannot be read while the app is in the background.",
    ),
    "locationPermissionGuide": m48,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Location permission required",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("Core journal level"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("Turning off the core journal hides the journal entry."),
    "logs": MessageLookupByLibrary.simpleMessage("Logs"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Logs and diagnostics",
    ),
    "logsTest": MessageLookupByLibrary.simpleMessage("Logs test"),
    "loopback": MessageLookupByLibrary.simpleMessage("UWP loopback exemption"),
    "managedByProvider": MessageLookupByLibrary.simpleMessage(
      "Managed by your provider",
    ),
    "managedByProviderTip": MessageLookupByLibrary.simpleMessage(
      "This value comes from your subscription. If you change it yourself, subscription updates will leave it alone. Right-click or long-press the row to hand it back to the provider.",
    ),
    "managedByYou": MessageLookupByLibrary.simpleMessage("Managed by you"),
    "managedSettingsHint": MessageLookupByLibrary.simpleMessage(
      "Dimmed settings with a closed lock are set by your subscription. Tap one to change it yourself.",
    ),
    "managedSettingsOwnedHint": MessageLookupByLibrary.simpleMessage(
      "An open lock marks the settings you took over; right-click or long-press one to hand it back.",
    ),
    "matchCase": MessageLookupByLibrary.simpleMessage("Match case"),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage("Match source IP"),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage("Max failures"),
    "maxLengthTip": m49,
    "maximize": MessageLookupByLibrary.simpleMessage("Maximize"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage(
      "Resident memory",
    ),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage("App & shared"),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage("Heap idle"),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage("Heap in use"),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "Core is not running",
    ),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage(
      "Runtime overhead",
    ),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage("Goroutine stacks"),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "Estimated from process resident memory; it may differ from what the system reports.",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "The Core runs inside the app process. Its share is estimated from runtime stats, and the rest counts as app and shared memory.",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Memory info"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Memory the app and the core use",
    ),
    "memoryReleased": MessageLookupByLibrary.simpleMessage("Memory released"),
    "memoryReleasedSize": m50,
    "menuBarMode": MessageLookupByLibrary.simpleMessage("Pin to menu bar"),
    "menuBarModeDesc": MessageLookupByLibrary.simpleMessage(
      "The app lives in the menu bar: the window opens as a popover from its icon and there is no Dock icon. The zoom button pins it too.",
    ),
    "messageTest": MessageLookupByLibrary.simpleMessage("Message test"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "This is a message.",
    ),
    "minimize": MessageLookupByLibrary.simpleMessage("Minimize"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("Minimize on exit"),
    "minutes": MessageLookupByLibrary.simpleMessage("minutes"),
    "minutesAgo": m51,
    "minutesAgoShort": m52,
    "minutesShort": MessageLookupByLibrary.simpleMessage("m"),
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed port"),
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage("Monochrome icon"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m53,
    "monthsAgoShort": m54,
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage("Bottom bar"),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "networkAccessDeniedError": m55,
    "networkBadResponseError": m56,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage(
      "The request was cancelled",
    ),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t connect to the server. Check your network connection or proxy settings",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t resolve the server address. Check that the URL is correct and DNS is working",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("Network name"),
    "networkNotFoundError": m57,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Too many requests (HTTP 429). Wait a moment and try again",
    ),
    "networkRequestFailed": m58,
    "networkSecret": MessageLookupByLibrary.simpleMessage("Network secret"),
    "networkServerError": m59,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Network speed"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage("Traffic takeover"),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "The request timed out. Check your network or proxy, then try again",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "Secure connection failed. The server\'s certificate may be invalid, or the connection is being intercepted",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Network type"),
    "newProxyChain": MessageLookupByLibrary.simpleMessage("New chain"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("Next match"),
    "no": MessageLookupByLibrary.simpleMessage("No"),
    "noData": MessageLookupByLibrary.simpleMessage("No data"),
    "noInfo": MessageLookupByLibrary.simpleMessage("No info"),
    "noLogsToday": MessageLookupByLibrary.simpleMessage(
      "There are no logs for today",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("No network"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("No-network apps"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage(
      "Don\'t resolve hostname",
    ),
    "noSearchResults": MessageLookupByLibrary.simpleMessage(
      "No matching results",
    ),
    "nodes": MessageLookupByLibrary.simpleMessage("Nodes"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage(
      "This external resource is not a text file",
    ),
    "none": MessageLookupByLibrary.simpleMessage("None"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "The current proxy group cannot be selected",
    ),
    "ntpInterval": MessageLookupByLibrary.simpleMessage(
      "Sync interval (minutes)",
    ),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "NTP takes the time from an NTP server instead of the system clock.",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Add a profile to get started",
    ),
    "nullTip": m60,
    "numberRangeTip": m61,
    "numberTip": m62,
    "obfs": MessageLookupByLibrary.simpleMessage("Obfuscation"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("Obfuscation host"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("Obfuscation mode"),
    "obfsParam": MessageLookupByLibrary.simpleMessage("Obfuscation parameter"),
    "obfsPassword": MessageLookupByLibrary.simpleMessage(
      "Obfuscation password",
    ),
    "onDemand": MessageLookupByLibrary.simpleMessage("On demand"),
    "onDemandDesc": MessageLookupByLibrary.simpleMessage(
      "On demand pauses the proxy on excluded Wi-Fi.",
    ),
    "oneline": MessageLookupByLibrary.simpleMessage("Single line"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Only count proxy traffic",
    ),
    "openLogsFolder": MessageLookupByLibrary.simpleMessage("Open logs folder"),
    "openVpnSettings": MessageLookupByLibrary.simpleMessage(
      "Open VPN settings",
    ),
    "optional": MessageLookupByLibrary.simpleMessage("Optional"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "originalRepository": MessageLookupByLibrary.simpleMessage(
      "Original repository",
    ),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "outbound": MessageLookupByLibrary.simpleMessage("Outbound"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("Exit"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("Outbound IP"),
    "outboundLocation": MessageLookupByLibrary.simpleMessage(
      "Outbound location",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Outbound mode"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Override destination",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "Override destination connects to the sniffed domain instead of the original address.",
    ),
    "overrideEntries": MessageLookupByLibrary.simpleMessage("Override entries"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Parse pure IP"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Parse pure IP sniffs connections that carry only an IP address.",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "paste": MessageLookupByLibrary.simpleMessage("Paste"),
    "peers": MessageLookupByLibrary.simpleMessage("Peers"),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage("Choose from album"),
    "pinWindow": MessageLookupByLibrary.simpleMessage("Pin window"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Please enter a script name",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Please upload a valid QR code",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("Plugin"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage("Plugin cipher"),
    "pluginHost": MessageLookupByLibrary.simpleMessage("Plugin host"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("Plugin mode"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage("Plugin password"),
    "pluginPath": MessageLookupByLibrary.simpleMessage("Plugin path"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage("Plugin username"),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a different port",
    ),
    "portHopping": MessageLookupByLibrary.simpleMessage("Port hopping"),
    "portTip": m63,
    "portValue": m64,
    "ports": MessageLookupByLibrary.simpleMessage("Ports"),
    "preChannelTip": MessageLookupByLibrary.simpleMessage(
      "This pre-release is a separate app. Add your subscriptions again by link or import individual profile files.",
    ),
    "preChannelTipTitle": MessageLookupByLibrary.simpleMessage("FlClashX Pre"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("Pre-shared key"),
    "preferred": MessageLookupByLibrary.simpleMessage("Preferred"),
    "prerequisites": MessageLookupByLibrary.simpleMessage("Prerequisites"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "Press a key combination",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Preview"),
    "previousMatch": MessageLookupByLibrary.simpleMessage("Previous match"),
    "privateKey": MessageLookupByLibrary.simpleMessage("Private key"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage(
      "Private key passphrase",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Process"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileAddedTip": m65,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("Please enter a valid interval"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please enter the auto-update interval",
        ),
    "profileDaysFigure": m66,
    "profileDetails": MessageLookupByLibrary.simpleMessage("Details"),
    "profileExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "The profile has been modified. Turn off auto update?",
    ),
    "profileHoursFigure": m67,
    "profileLeftOfTotal": m68,
    "profileMinutesFigure": m69,
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter the profile name",
    ),
    "profileNoExpiry": MessageLookupByLibrary.simpleMessage("No expiry"),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to this profile only; anything not added uses its default.",
    ),
    "profileTrafficUnlimited": MessageLookupByLibrary.simpleMessage(
      "Unlimited",
    ),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Applies to this profile only and takes precedence over the TUN override entries in the network settings.",
    ),
    "profileTypeCustom": MessageLookupByLibrary.simpleMessage("Custom"),
    "profileTypeFile": MessageLookupByLibrary.simpleMessage("File"),
    "profileTypeSubscription": MessageLookupByLibrary.simpleMessage(
      "Subscription",
    ),
    "profileUntil": m70,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid profile URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter the profile URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Subscriptions"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Sort profiles"),
    "project": MessageLookupByLibrary.simpleMessage("Project"),
    "protocol": MessageLookupByLibrary.simpleMessage("Protocol"),
    "protocolParam": MessageLookupByLibrary.simpleMessage("Protocol parameter"),
    "protocolVersion": MessageLookupByLibrary.simpleMessage("Protocol version"),
    "providerInUse": m71,
    "providerReplacedTip": MessageLookupByLibrary.simpleMessage(
      "This provider was replaced while you edited it. Reopen it to edit the current one.",
    ),
    "providerUrlTip": MessageLookupByLibrary.simpleMessage(
      "Only remote providers are supported",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("External resources"),
    "proxies": MessageLookupByLibrary.simpleMessage("Servers"),
    "proxiesCount": m72,
    "proxiesProfileLabel": m73,
    "proxiesRemovedTip": m74,
    "proxiesReplacedTip": m75,
    "proxyChain": MessageLookupByLibrary.simpleMessage("Chain"),
    "proxyChainDevice": MessageLookupByLibrary.simpleMessage("Device"),
    "proxyChainEntry": MessageLookupByLibrary.simpleMessage("Entry"),
    "proxyChainExit": MessageLookupByLibrary.simpleMessage("Exit"),
    "proxyChainHopsDesc": MessageLookupByLibrary.simpleMessage(
      "The device connects to the entry, and traffic leaves for the internet from the exit.",
    ),
    "proxyChainIncomplete": MessageLookupByLibrary.simpleMessage(
      "Give the chain a name and pick every hop",
    ),
    "proxyChainInternet": MessageLookupByLibrary.simpleMessage("Internet"),
    "proxyChainIsMatchTarget": m76,
    "proxyChainIsRuleTarget": m77,
    "proxyChainMiddle": MessageLookupByLibrary.simpleMessage("Middle"),
    "proxyChainMissingHop": m78,
    "proxyChainNameTaken": m79,
    "proxyChainProviderHop": m80,
    "proxyChainRepeatedHop": MessageLookupByLibrary.simpleMessage(
      "The same hop is picked twice",
    ),
    "proxyChainUnchainableHop": m81,
    "proxyChainUnreadableFilter": m82,
    "proxyChains": MessageLookupByLibrary.simpleMessage("Proxy chain"),
    "proxyChainsDesc": MessageLookupByLibrary.simpleMessage(
      "Traffic passes the hops in order, and sites see only the exit. Chains are kept on this device.",
    ),
    "proxyChainsTitle": MessageLookupByLibrary.simpleMessage("Proxy chains"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Proxy group"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "Proxy group is empty",
    ),
    "proxyGroupInUse": m83,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "Groups show up here once the core starts",
    ),
    "proxyGroupsCount": m84,
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Proxy providers"),
    "proxyType": MessageLookupByLibrary.simpleMessage("Proxy type"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Prune cache"),
    "publicKey": MessageLookupByLibrary.simpleMessage("Public key"),
    "pullToTestDelay": MessageLookupByLibrary.simpleMessage(
      "Pull down to test the delay",
    ),
    "pullToUpdateSubscription": MessageLookupByLibrary.simpleMessage(
      "Pull down to update the subscription",
    ),
    "pureBlack": MessageLookupByLibrary.simpleMessage("Pure black"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Pure black mode"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR code"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scan a QR code to obtain a profile",
    ),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "This link is too long for a QR code. Use Copy link instead.",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("Quick actions"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("Quick edit"),
    "recentRequests": MessageLookupByLibrary.simpleMessage("Recent requests"),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("Suggested"),
    "recordType": MessageLookupByLibrary.simpleMessage("Record type"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir port"),
    "redo": MessageLookupByLibrary.simpleMessage("Redo"),
    "regex": MessageLookupByLibrary.simpleMessage("Regex"),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("Release memory"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to release memory",
    ),
    "releaseToTestDelay": MessageLookupByLibrary.simpleMessage(
      "Release to test the delay",
    ),
    "releaseToUpdateSubscription": MessageLookupByLibrary.simpleMessage(
      "Release to update the subscription",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Remote destination",
    ),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage(
      "Remote DNS resolution",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "rename": MessageLookupByLibrary.simpleMessage("Rename"),
    "renew": MessageLookupByLibrary.simpleMessage("Renew"),
    "replace": MessageLookupByLibrary.simpleMessage("Replace"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Replace all"),
    "request": MessageLookupByLibrary.simpleMessage("Request"),
    "requestHeaders": MessageLookupByLibrary.simpleMessage("Request headers"),
    "requests": MessageLookupByLibrary.simpleMessage("Requests"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage(
      "Requests and updates",
    ),
    "required": MessageLookupByLibrary.simpleMessage("Required"),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetApp": MessageLookupByLibrary.simpleMessage("Reset app"),
    "resetAppTip": MessageLookupByLibrary.simpleMessage(
      "Every profile, setting and the app\'s working folder will be deleted, then the app closes. Continue?",
    ),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "This page has changes. Are you sure you want to reset?",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to reset?",
    ),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto-update interval",
    ),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "The auto-update interval must be greater than 0",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Resources"),
    "respectRules": MessageLookupByLibrary.simpleMessage("Respect rules"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Respect rules routes DNS connections by the rules and needs a Proxy Server Nameserver.",
    ),
    "responseCode": MessageLookupByLibrary.simpleMessage("Response code"),
    "restart": MessageLookupByLibrary.simpleMessage("Restart"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to restart the core?",
    ),
    "result": MessageLookupByLibrary.simpleMessage("Result"),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "returnAllToProvider": MessageLookupByLibrary.simpleMessage(
      "Hand settings back to provider",
    ),
    "returnAllToProviderTip": MessageLookupByLibrary.simpleMessage(
      "Every setting you changed yourself will follow the subscription again.",
    ),
    "returnToProvider": MessageLookupByLibrary.simpleMessage(
      "Hand back to provider",
    ),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Route addresses"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage(
      "Route exclude addresses",
    ),
    "routingMark": MessageLookupByLibrary.simpleMessage("Routing mark"),
    "ru": MessageLookupByLibrary.simpleMessage("Russian"),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage(
      "Logical rule AND",
    ),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Match the full domain",
    ),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "Match a domain keyword",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Match a domain regex",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Match a domain suffix",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Wildcard match; only * and ? are supported",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "Match the DSCP mark (tproxy UDP inbound only)",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "Match the destination port range",
    ),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Match the IP\'s country code",
    ),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Match domains in Geosite",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage(
      "Match the inbound name",
    ),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage(
      "Match the inbound port",
    ),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage(
      "Match the inbound type",
    ),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "Match the inbound username; separate multiple usernames with /",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Match the IP\'s ASN",
    ),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "Match an IP address range; IP-CIDR6 is just an alias",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Match an IP address range",
    ),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Match an IP suffix range",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage(
      "Match all requests, no conditions needed",
    ),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Match TCP or UDP",
    ),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage(
      "Logical rule NOT",
    ),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage("Logical rule OR"),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process name; matches the package name on Android",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process name regex; matches the package name on Android",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process name wildcard; only * and ? are supported",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "Match by the full process path",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process path regex",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Match by process path wildcard; only * and ? are supported",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "Match the rematch name; separate multiple names with /",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "Reference a rule set; requires rule-providers",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Match the source IP\'s country code",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Match the source IP\'s ASN",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Match a source IP address range",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Match a source IP suffix range",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "Match the source port range",
    ),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Match into a sub-rule; mind the parentheses",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "Match the Linux user ID",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("Rule is empty"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "The rules must be a YAML list with one rule per item, such as - DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent direct",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "Block DNS over TLS",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage(
      "Block proxy loopback",
    ),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage("Block QUIC"),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage("Block STUN"),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage("LAN direct"),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple and Microsoft direct",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Rule providers"),
    "ruleSet": MessageLookupByLibrary.simpleMessage("Rule set"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage(
      "The rule set has no usable entries",
    ),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage(
      "This mrs file cannot be read",
    ),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "The rule set mixes domains and IP ranges, so its type cannot be told",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule target"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "The rule must start with a supported type, such as DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("Rules"),
    "rulesCount": m85,
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("Runtime config"),
    "safeModeAppTitle": m86,
    "saturation": MessageLookupByLibrary.simpleMessage("Saturation"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Save the changes?"),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Script mode: rewrites the whole profile with an extension script",
    ),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage(
      "Scroll to selected",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "seconds": MessageLookupByLibrary.simpleMessage("seconds"),
    "secondsCount": m87,
    "secretKey": MessageLookupByLibrary.simpleMessage("Key"),
    "sectionsInEffect": m88,
    "select": MessageLookupByLibrary.simpleMessage("Select"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage(
      "Please select a rule set",
    ),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage(
      "Please select a split strategy",
    ),
    "send": MessageLookupByLibrary.simpleMessage("Send"),
    "sendDeviceHeaders": MessageLookupByLibrary.simpleMessage("Send HWID"),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage("Send from phone"),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Import the link from your phone?",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "This device is not connected to a local network",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "Subscription link or proxy share link",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "Sent. Confirm the import on the other device.",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "Send a link to FlClashX",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Receiving a link from your phone needs the Nearby devices permission, which lets FlClashX reach the local network. Turn it on in the app\'s settings.",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "Scan the code with your phone\'s camera and paste the link on the page that opens. Both devices need to be on the same network. If the page does not open on Android 17 or later, give the phone\'s browser the Nearby devices permission.",
    ),
    "server": MessageLookupByLibrary.simpleMessage("Server"),
    "serviceAbnormalCount": m89,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage(
      "All available",
    ),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("Available"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("Blocked"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("Check all"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage("Coming soon"),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage(
      "Disallowed ISP",
    ),
    "serviceFailed": MessageLookupByLibrary.simpleMessage("Check failed"),
    "serviceManage": MessageLookupByLibrary.simpleMessage("Manage services"),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage(
      "Originals only",
    ),
    "servicePending": MessageLookupByLibrary.simpleMessage("Not checked"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage(
      "Access restricted",
    ),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage(
      "Shown on the dashboard",
    ),
    "serviceStatus": MessageLookupByLibrary.simpleMessage("Service status"),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("Unavailable"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage(
      "Region not supported",
    ),
    "settingEntries": MessageLookupByLibrary.simpleMessage("settings"),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "settingsCount": m90,
    "shareLinkUnreadable": m91,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage(
      "No proxy could be read from the links",
    ),
    "shareLogs": MessageLookupByLibrary.simpleMessage("Share journals"),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "Scan with FlClashX on another device to import this profile.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Show"),
    "showLess": MessageLookupByLibrary.simpleMessage("Collapse"),
    "showMore": MessageLookupByLibrary.simpleMessage("Expand"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "Stop button in notification",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("Show password"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Silent launch"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Silent launch starts without showing the window.",
    ),
    "singleAdd": MessageLookupByLibrary.simpleMessage("Single add"),
    "singleImport": MessageLookupByLibrary.simpleMessage("Single import"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "Enter one link here; edit several from the quick edit of the list",
    ),
    "singleValueTip": m92,
    "size": MessageLookupByLibrary.simpleMessage("Card size"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Skip certificate verification",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Skip domains"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "A sniffed domain on the Skip domains list is not used.",
    ),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Skip destination addresses",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Skip source addresses",
    ),
    "slide": MessageLookupByLibrary.simpleMessage("Slide"),
    "sliders": MessageLookupByLibrary.simpleMessage("Sliders"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("Protocols"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "The sniffer reads the domain from TLS, HTTP and QUIC traffic so rules can match it.",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("SOCKS port"),
    "softStyle": MessageLookupByLibrary.simpleMessage("Soft"),
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Special proxy"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Special rules"),
    "spectrum": MessageLookupByLibrary.simpleMessage("Spectrum"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage("Speed statistics"),
    "splitStrategy": MessageLookupByLibrary.simpleMessage("Split strategy"),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage(
      "Split strategy cannot be empty",
    ),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("SSIDs are empty"),
    "stableImportRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "stableImportSkip": MessageLookupByLibrary.simpleMessage(
      "Continue without them",
    ),
    "stableImportTip": MessageLookupByLibrary.simpleMessage(
      "FlClashX Pre couldn\'t take FlClashX\'s profiles and settings yet. If FlClashX is running, quit it and retry.",
    ),
    "stableImportTitle": MessageLookupByLibrary.simpleMessage(
      "Bring over your FlClashX profiles",
    ),
    "stackMode": MessageLookupByLibrary.simpleMessage("Stack mode"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("Stack trace"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "Standard mode: adds rules on top of the profile",
    ),
    "start": MessageLookupByLibrary.simpleMessage("Start"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage(
      "Start from scratch",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("Starting VPN…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage(
      "Startup and background",
    ),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "With DNS off, the system DNS is used.",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping VPN…"),
    "strategy": MessageLookupByLibrary.simpleMessage("Strategy"),
    "strictRoute": MessageLookupByLibrary.simpleMessage("Strict route"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Strict route keeps traffic such as DNS from bypassing TUN, and with IPv6 off it blocks this device\'s IPv6 connections.",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "submit": MessageLookupByLibrary.simpleMessage("Submit"),
    "subscriptionExpired": MessageLookupByLibrary.simpleMessage(
      "Your subscription has expired",
    ),
    "subscriptionExpiresInDays": m93,
    "subscriptionExpiresSoon": MessageLookupByLibrary.simpleMessage(
      "Subscription expires soon",
    ),
    "subscriptionExpiresToday": MessageLookupByLibrary.simpleMessage(
      "Your subscription expires today",
    ),
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "Subscription info",
    ),
    "subscriptionUpdated": MessageLookupByLibrary.simpleMessage(
      "Subscription updated",
    ),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Enter your password for sudo",
    ),
    "support": MessageLookupByLibrary.simpleMessage("Support"),
    "suspended": MessageLookupByLibrary.simpleMessage("Suspended…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Switch profile"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "system": MessageLookupByLibrary.simpleMessage("System"),
    "systemApp": MessageLookupByLibrary.simpleMessage("System apps"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "tab": MessageLookupByLibrary.simpleMessage("Tab"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("Tab animation"),
    "takeOver": MessageLookupByLibrary.simpleMessage("Change"),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage(
      "Tap the icon to retry",
    ),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage("Tap to authorize"),
    "target": MessageLookupByLibrary.simpleMessage("Target"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP concurrent"),
    "testGroupServers": MessageLookupByLibrary.simpleMessage("Test group members"),
    "testInterval": MessageLookupByLibrary.simpleMessage("Test interval"),
    "testUrl": MessageLookupByLibrary.simpleMessage("Test URL"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage("Test when used"),
    "textScale": MessageLookupByLibrary.simpleMessage("Text scaling"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage(
      "Text in the app will look like this",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Theme"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Theme color"),
    "themeMode": MessageLookupByLibrary.simpleMessage("Appearance"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "timeout": MessageLookupByLibrary.simpleMessage("Timeout"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("Tinted"),
    "tip": MessageLookupByLibrary.simpleMessage("Tip"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tolerance": MessageLookupByLibrary.simpleMessage("Tolerance"),
    "tools": MessageLookupByLibrary.simpleMessage("Settings"),
    "torch": MessageLookupByLibrary.simpleMessage("Flashlight"),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("Downloaded"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Total traffic"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("Uploaded"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("TProxy port"),
    "traffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "trafficPeak": m94,
    "trafficTotal": m95,
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic usage"),
    "transport": MessageLookupByLibrary.simpleMessage("Transport"),
    "transportHeaders": m96,
    "tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "TUN could not be authorized, so it was turned off.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "TUN works only in administrator mode.",
    ),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Entries added here replace the TUN settings of every profile; anything not added keeps the profile\'s own setting. Entries a custom profile adds itself take precedence.",
    ),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "TUN could not start, so it was turned off.",
    ),
    "tunnelRtt": MessageLookupByLibrary.simpleMessage("Tunnel RTT"),
    "tunnelRttDesc": MessageLookupByLibrary.simpleMessage(
      "Measure the delay to the speedtest server through the tunnel instead of the per-node delay test.",
    ),
    "turnOff": MessageLookupByLibrary.simpleMessage("Turn off"),
    "turnOn": MessageLookupByLibrary.simpleMessage("Turn on"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage("UDP relay mode"),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("UDP timeout"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "The UDP timeout is in seconds and works only with the gvisor, system and mixed stacks.",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("Ultra"),
    "undo": MessageLookupByLibrary.simpleMessage("Undo"),
    "unfoldAllGroups": MessageLookupByLibrary.simpleMessage(
      "Expand all groups",
    ),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Unified delay"),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Unknown network error",
    ),
    "unmaximize": MessageLookupByLibrary.simpleMessage("Restore down"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage("Unpin window"),
    "update": MessageLookupByLibrary.simpleMessage("Update"),
    "updateErrorBusy": MessageLookupByLibrary.simpleMessage(
      "Wait until the connection finishes starting or stopping.",
    ),
    "updateErrorChecksum": MessageLookupByLibrary.simpleMessage(
      "The download doesn\'t match the release checksum and was deleted.",
    ),
    "updateErrorIdentity": MessageLookupByLibrary.simpleMessage(
      "The download isn\'t signed like this app and was deleted.",
    ),
    "updateErrorIncomplete": MessageLookupByLibrary.simpleMessage(
      "The download ended early.",
    ),
    "updateErrorInstall": MessageLookupByLibrary.simpleMessage(
      "The update couldn\'t be installed.",
    ),
    "updateErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "The download failed. Check the connection and try again.",
    ),
    "updateErrorNoAsset": MessageLookupByLibrary.simpleMessage(
      "This release has no build for this device.",
    ),
    "updateErrorNoChecksum": MessageLookupByLibrary.simpleMessage(
      "This release publishes no checksum, so the download can\'t be verified.",
    ),
    "updateErrorNotNewer": MessageLookupByLibrary.simpleMessage(
      "The download isn\'t newer than this app.",
    ),
    "updateErrorPermission": MessageLookupByLibrary.simpleMessage(
      "Allow installing apps from this source, then tap Install again.",
    ),
    "updateErrorSafeMode": MessageLookupByLibrary.simpleMessage(
      "Safe mode doesn\'t install updates.",
    ),
    "updateErrorTooLarge": MessageLookupByLibrary.simpleMessage(
      "The download is larger than the release says it is.",
    ),
    "updateErrorUntrustedHost": MessageLookupByLibrary.simpleMessage(
      "The download was redirected to an address that isn\'t GitHub.",
    ),
    "updateExiting": MessageLookupByLibrary.simpleMessage(
      "Closing to finish the update…",
    ),
    "updateHandedOff": MessageLookupByLibrary.simpleMessage(
      "Finish the update in the installer that opened.",
    ),
    "updateHide": MessageLookupByLibrary.simpleMessage("Hide"),
    "updateInstall": MessageLookupByLibrary.simpleMessage("Install"),
    "updateInstalling": MessageLookupByLibrary.simpleMessage(
      "Starting the installer…",
    ),
    "updateOpenedImage": MessageLookupByLibrary.simpleMessage(
      "This copy can\'t be replaced in place. Drag the app from the opened disk image to Applications.",
    ),
    "updatePackageManager": MessageLookupByLibrary.simpleMessage(
      "This copy is managed by your package manager. Update it there.",
    ),
    "updateReady": MessageLookupByLibrary.simpleMessage(
      "Downloaded and verified.",
    ),
    "updateUnsupported": MessageLookupByLibrary.simpleMessage(
      "This copy can\'t update itself. Get the new version on GitHub.",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage(
      "Checking the download…",
    ),
    "updateViewOnGitHub": MessageLookupByLibrary.simpleMessage(
      "View on GitHub",
    ),
    "updatingSubscription": MessageLookupByLibrary.simpleMessage(
      "Updating the subscription…",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("Upload"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage("Upload bandwidth"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlTip": m97,
    "useHosts": MessageLookupByLibrary.simpleMessage("Use hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("Use system hosts"),
    "usedTraffic": MessageLookupByLibrary.simpleMessage("Used traffic"),
    "username": MessageLookupByLibrary.simpleMessage("Username"),
    "value": MessageLookupByLibrary.simpleMessage("Value"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibration"),
    "vibrationDesc": MessageLookupByLibrary.simpleMessage(
      "Touch feedback, the hold-to-toggle buzz and the pulse at launch.",
    ),
    "view": MessageLookupByLibrary.simpleMessage("View"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("Virtual IPv4"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("Vivid"),
    "vpnBlockedByAnotherApp": MessageLookupByLibrary.simpleMessage(
      "VPN blocked by another app",
    ),
    "vpnBlockedByAnotherAppTip": MessageLookupByLibrary.simpleMessage(
      "Another VPN app has Always-on VPN turned on. Turn it off for that app in the VPN settings, then start again.",
    ),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "VPN-related configuration change detected",
    ),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VPN routes all system traffic through VpnService automatically.",
    ),
    "vpnPermissionNotGranted": m98,
    "vpnRestrictedByAdministrator": MessageLookupByLibrary.simpleMessage(
      "VPN is restricted on this device by its administrator",
    ),
    "website": MessageLookupByLibrary.simpleMessage("Website"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Whitelist mode"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("Write to system"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Write to system also sets the system clock; Android ignores it.",
    ),
    "yearsAgo": m99,
    "yearsAgoShort": m100,
    "yes": MessageLookupByLibrary.simpleMessage("Yes"),
    "zhCN": MessageLookupByLibrary.simpleMessage("Simplified Chinese"),
  };
}
