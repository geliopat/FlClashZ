// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class AppLocalizations {
  AppLocalizations();

  static AppLocalizations? _current;

  static AppLocalizations get current {
    assert(
      _current != null,
      'No instance of AppLocalizations was loaded. Try to initialize the AppLocalizations delegate before accessing AppLocalizations.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<AppLocalizations> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = AppLocalizations();
      AppLocalizations._current = instance;

      return instance;
    });
  }

  static AppLocalizations of(BuildContext context) {
    final instance = AppLocalizations.maybeOf(context);
    assert(
      instance != null,
      'No instance of AppLocalizations present in the widget tree. Did you add AppLocalizations.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  /// `Original geodata files`
  String get forkOriginalGeoResources {
    return Intl.message(
      'Original geodata files',
      name: 'forkOriginalGeoResources',
      desc: '',
      args: [],
    );
  }

  /// `Applied after core restart`
  String get forkGeoPendingRestart {
    return Intl.message(
      'Applied after core restart',
      name: 'forkGeoPendingRestart',
      desc: '',
      args: [],
    );
  }

  /// `Profile resources are available after the profile is applied`
  String get forkProfileResourcesUnavailable {
    return Intl.message(
      'Profile resources are available after the profile is applied',
      name: 'forkProfileResourcesUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Rule`
  String get rule {
    return Intl.message('Rule', name: 'rule', desc: '', args: []);
  }

  /// `Rules`
  String get rules {
    return Intl.message('Rules', name: 'rules', desc: '', args: []);
  }

  /// `Global`
  String get global {
    return Intl.message('Global', name: 'global', desc: '', args: []);
  }

  /// `Direct`
  String get direct {
    return Intl.message('Direct', name: 'direct', desc: '', args: []);
  }

  /// `Dashboard`
  String get dashboard {
    return Intl.message('Dashboard', name: 'dashboard', desc: '', args: []);
  }

  /// `Servers`
  String get proxies {
    return Intl.message('Servers', name: 'proxies', desc: '', args: []);
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `Announcement`
  String get announcement {
    return Intl.message(
      'Announcement',
      name: 'announcement',
      desc: '',
      args: [],
    );
  }

  /// `Subscriptions`
  String get profiles {
    return Intl.message('Subscriptions', name: 'profiles', desc: '', args: []);
  }

  /// `Settings`
  String get tools {
    return Intl.message('Settings', name: 'tools', desc: '', args: []);
  }

  /// `Logs`
  String get logs {
    return Intl.message('Logs', name: 'logs', desc: '', args: []);
  }

  /// `Resources`
  String get resources {
    return Intl.message('Resources', name: 'resources', desc: '', args: []);
  }

  /// `Traffic usage`
  String get trafficUsage {
    return Intl.message(
      'Traffic usage',
      name: 'trafficUsage',
      desc: '',
      args: [],
    );
  }

  /// `Network speed`
  String get networkSpeed {
    return Intl.message(
      'Network speed',
      name: 'networkSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Outbound mode`
  String get outboundMode {
    return Intl.message(
      'Outbound mode',
      name: 'outboundMode',
      desc: '',
      args: [],
    );
  }

  /// `Service status`
  String get serviceStatus {
    return Intl.message(
      'Service status',
      name: 'serviceStatus',
      desc: '',
      args: [],
    );
  }

  /// `Access restricted`
  String get serviceRestricted {
    return Intl.message(
      'Access restricted',
      name: 'serviceRestricted',
      desc: '',
      args: [],
    );
  }

  /// `Available`
  String get serviceAvailable {
    return Intl.message(
      'Available',
      name: 'serviceAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Unavailable`
  String get serviceUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'serviceUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Check failed`
  String get serviceFailed {
    return Intl.message(
      'Check failed',
      name: 'serviceFailed',
      desc: '',
      args: [],
    );
  }

  /// `Disallowed ISP`
  String get serviceDisallowedIsp {
    return Intl.message(
      'Disallowed ISP',
      name: 'serviceDisallowedIsp',
      desc: '',
      args: [],
    );
  }

  /// `Blocked`
  String get serviceBlocked {
    return Intl.message('Blocked', name: 'serviceBlocked', desc: '', args: []);
  }

  /// `Region not supported`
  String get serviceUnsupportedRegion {
    return Intl.message(
      'Region not supported',
      name: 'serviceUnsupportedRegion',
      desc: '',
      args: [],
    );
  }

  /// `Originals only`
  String get serviceOriginalsOnly {
    return Intl.message(
      'Originals only',
      name: 'serviceOriginalsOnly',
      desc: '',
      args: [],
    );
  }

  /// `Coming soon`
  String get serviceComingSoon {
    return Intl.message(
      'Coming soon',
      name: 'serviceComingSoon',
      desc: '',
      args: [],
    );
  }

  /// `Not checked`
  String get servicePending {
    return Intl.message(
      'Not checked',
      name: 'servicePending',
      desc: '',
      args: [],
    );
  }

  /// `Manage services`
  String get serviceManage {
    return Intl.message(
      'Manage services',
      name: 'serviceManage',
      desc: '',
      args: [],
    );
  }

  /// `Check all`
  String get serviceCheckAll {
    return Intl.message(
      'Check all',
      name: 'serviceCheckAll',
      desc: '',
      args: [],
    );
  }

  /// `Upload`
  String get upload {
    return Intl.message('Upload', name: 'upload', desc: '', args: []);
  }

  /// `Download`
  String get download {
    return Intl.message('Download', name: 'download', desc: '', args: []);
  }

  /// `Used traffic`
  String get usedTraffic {
    return Intl.message(
      'Used traffic',
      name: 'usedTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Total traffic`
  String get totalTraffic {
    return Intl.message(
      'Total traffic',
      name: 'totalTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Expiration time`
  String get expireTime {
    return Intl.message(
      'Expiration time',
      name: 'expireTime',
      desc: '',
      args: [],
    );
  }

  /// `Add a profile to get started`
  String get nullProfileDesc {
    return Intl.message(
      'Add a profile to get started',
      name: 'nullProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Default`
  String get defaultText {
    return Intl.message('Default', name: 'defaultText', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Other`
  String get other {
    return Intl.message('Other', name: 'other', desc: '', args: []);
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `Core sha256`
  String get aboutCoreSha256 {
    return Intl.message(
      'Core sha256',
      name: 'aboutCoreSha256',
      desc: '',
      args: [],
    );
  }

  /// `English`
  String get en {
    return Intl.message('English', name: 'en', desc: '', args: []);
  }

  /// `Spanish`
  String get es {
    return Intl.message('Spanish', name: 'es', desc: '', args: []);
  }

  /// `French`
  String get fr {
    return Intl.message('French', name: 'fr', desc: '', args: []);
  }

  /// `Japanese`
  String get ja {
    return Intl.message('Japanese', name: 'ja', desc: '', args: []);
  }

  /// `Korean`
  String get ko {
    return Intl.message('Korean', name: 'ko', desc: '', args: []);
  }

  /// `Russian`
  String get ru {
    return Intl.message('Russian', name: 'ru', desc: '', args: []);
  }

  /// `Simplified Chinese`
  String get zhCN {
    return Intl.message('Simplified Chinese', name: 'zhCN', desc: '', args: []);
  }

  /// `Theme`
  String get theme {
    return Intl.message('Theme', name: 'theme', desc: '', args: []);
  }

  /// `Extend`
  String get extend {
    return Intl.message('Extend', name: 'extend', desc: '', args: []);
  }

  /// `Runtime config`
  String get runtimeConfig {
    return Intl.message(
      'Runtime config',
      name: 'runtimeConfig',
      desc: '',
      args: [],
    );
  }

  /// `Allow LAN`
  String get allowLan {
    return Intl.message('Allow LAN', name: 'allowLan', desc: '', args: []);
  }

  /// `TUN`
  String get tun {
    return Intl.message('TUN', name: 'tun', desc: '', args: []);
  }

  /// `TUN works only in administrator mode.`
  String get tunDesc {
    return Intl.message(
      'TUN works only in administrator mode.',
      name: 'tunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Minimize on exit`
  String get minimizeOnExit {
    return Intl.message(
      'Minimize on exit',
      name: 'minimizeOnExit',
      desc: '',
      args: [],
    );
  }

  /// `Auto launch`
  String get autoLaunch {
    return Intl.message('Auto launch', name: 'autoLaunch', desc: '', args: []);
  }

  /// `Silent launch`
  String get silentLaunch {
    return Intl.message(
      'Silent launch',
      name: 'silentLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Silent launch starts without showing the window.`
  String get silentLaunchDesc {
    return Intl.message(
      'Silent launch starts without showing the window.',
      name: 'silentLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Pin to menu bar`
  String get menuBarMode {
    return Intl.message(
      'Pin to menu bar',
      name: 'menuBarMode',
      desc: '',
      args: [],
    );
  }

  /// `The app lives in the menu bar: the window opens as a popover from its icon and there is no Dock icon. The zoom button pins it too.`
  String get menuBarModeDesc {
    return Intl.message(
      'The app lives in the menu bar: the window opens as a popover from its icon and there is no Dock icon. The zoom button pins it too.',
      name: 'menuBarModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto run`
  String get autoRun {
    return Intl.message('Auto run', name: 'autoRun', desc: '', args: []);
  }

  /// `Auto run starts the proxy when the app opens.`
  String get autoRunDesc {
    return Intl.message(
      'Auto run starts the proxy when the app opens.',
      name: 'autoRunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Open logs folder`
  String get openLogsFolder {
    return Intl.message(
      'Open logs folder',
      name: 'openLogsFolder',
      desc: '',
      args: [],
    );
  }

  /// `Reset app`
  String get resetApp {
    return Intl.message('Reset app', name: 'resetApp', desc: '', args: []);
  }

  /// `Every profile, setting and the app's working folder will be deleted, then the app closes. Continue?`
  String get resetAppTip {
    return Intl.message(
      'Every profile, setting and the app\'s working folder will be deleted, then the app closes. Continue?',
      name: 'resetAppTip',
      desc: '',
      args: [],
    );
  }

  /// `Managed by your provider`
  String get managedByProvider {
    return Intl.message(
      'Managed by your provider',
      name: 'managedByProvider',
      desc: '',
      args: [],
    );
  }

  /// `This value comes from your subscription. If you change it yourself, subscription updates will leave it alone. Right-click or long-press the row to hand it back to the provider.`
  String get managedByProviderTip {
    return Intl.message(
      'This value comes from your subscription. If you change it yourself, subscription updates will leave it alone. Right-click or long-press the row to hand it back to the provider.',
      name: 'managedByProviderTip',
      desc: '',
      args: [],
    );
  }

  /// `Change`
  String get takeOver {
    return Intl.message('Change', name: 'takeOver', desc: '', args: []);
  }

  /// `Hand back to provider`
  String get returnToProvider {
    return Intl.message(
      'Hand back to provider',
      name: 'returnToProvider',
      desc: '',
      args: [],
    );
  }

  /// `Hand settings back to provider`
  String get returnAllToProvider {
    return Intl.message(
      'Hand settings back to provider',
      name: 'returnAllToProvider',
      desc: '',
      args: [],
    );
  }

  /// `Every setting you changed yourself will follow the subscription again.`
  String get returnAllToProviderTip {
    return Intl.message(
      'Every setting you changed yourself will follow the subscription again.',
      name: 'returnAllToProviderTip',
      desc: '',
      args: [],
    );
  }

  /// `Dimmed settings with a closed lock are set by your subscription. Tap one to change it yourself.`
  String get managedSettingsHint {
    return Intl.message(
      'Dimmed settings with a closed lock are set by your subscription. Tap one to change it yourself.',
      name: 'managedSettingsHint',
      desc: '',
      args: [],
    );
  }

  /// `An open lock marks the settings you took over; right-click or long-press one to hand it back.`
  String get managedSettingsOwnedHint {
    return Intl.message(
      'An open lock marks the settings you took over; right-click or long-press one to hand it back.',
      name: 'managedSettingsOwnedHint',
      desc: '',
      args: [],
    );
  }

  /// `Managed by you`
  String get managedByYou {
    return Intl.message(
      'Managed by you',
      name: 'managedByYou',
      desc: '',
      args: [],
    );
  }

  /// `Turning off the core journal hides the journal entry.`
  String get logcatDesc {
    return Intl.message(
      'Turning off the core journal hides the journal entry.',
      name: 'logcatDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto check for updates`
  String get autoCheckUpdate {
    return Intl.message(
      'Auto check for updates',
      name: 'autoCheckUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Access control`
  String get accessControl {
    return Intl.message(
      'Access control',
      name: 'accessControl',
      desc: '',
      args: [],
    );
  }

  /// `Access control picks which apps use the proxy.`
  String get accessControlDesc {
    return Intl.message(
      'Access control picks which apps use the proxy.',
      name: 'accessControlDesc',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get edit {
    return Intl.message('Edit', name: 'edit', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Update`
  String get update {
    return Intl.message('Update', name: 'update', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `seconds`
  String get seconds {
    return Intl.message('seconds', name: 'seconds', desc: '', args: []);
  }

  /// `QR code`
  String get qrcode {
    return Intl.message('QR code', name: 'qrcode', desc: '', args: []);
  }

  /// `Scan a QR code to obtain a profile`
  String get qrcodeDesc {
    return Intl.message(
      'Scan a QR code to obtain a profile',
      name: 'qrcodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `URL`
  String get url {
    return Intl.message('URL', name: 'url', desc: '', args: []);
  }

  /// `Link`
  String get link {
    return Intl.message('Link', name: 'link', desc: '', args: []);
  }

  /// `File`
  String get file {
    return Intl.message('File', name: 'file', desc: '', args: []);
  }

  /// `Name`
  String get name {
    return Intl.message('Name', name: 'name', desc: '', args: []);
  }

  /// `Please enter the profile name`
  String get profileNameNullValidationDesc {
    return Intl.message(
      'Please enter the profile name',
      name: 'profileNameNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Rename`
  String get rename {
    return Intl.message('Rename', name: 'rename', desc: '', args: []);
  }

  /// `Please enter the profile URL`
  String get profileUrlNullValidationDesc {
    return Intl.message(
      'Please enter the profile URL',
      name: 'profileUrlNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid profile URL`
  String get profileUrlInvalidValidationDesc {
    return Intl.message(
      'Please enter a valid profile URL',
      name: 'profileUrlInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto update`
  String get autoUpdate {
    return Intl.message('Auto update', name: 'autoUpdate', desc: '', args: []);
  }

  /// `Auto-update interval`
  String get autoUpdateInterval {
    return Intl.message(
      'Auto-update interval',
      name: 'autoUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the auto-update interval`
  String get profileAutoUpdateIntervalNullValidationDesc {
    return Intl.message(
      'Please enter the auto-update interval',
      name: 'profileAutoUpdateIntervalNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid interval`
  String get profileAutoUpdateIntervalInvalidValidationDesc {
    return Intl.message(
      'Please enter a valid interval',
      name: 'profileAutoUpdateIntervalInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Appearance`
  String get themeMode {
    return Intl.message('Appearance', name: 'themeMode', desc: '', args: []);
  }

  /// `Website`
  String get website {
    return Intl.message('Website', name: 'website', desc: '', args: []);
  }

  /// `Support`
  String get support {
    return Intl.message('Support', name: 'support', desc: '', args: []);
  }

  /// `Theme color`
  String get themeColor {
    return Intl.message('Theme color', name: 'themeColor', desc: '', args: []);
  }

  /// `Preview`
  String get preview {
    return Intl.message('Preview', name: 'preview', desc: '', args: []);
  }

  /// `Auto`
  String get auto {
    return Intl.message('Auto', name: 'auto', desc: '', args: []);
  }

  /// `Light`
  String get light {
    return Intl.message('Light', name: 'light', desc: '', args: []);
  }

  /// `Dark`
  String get dark {
    return Intl.message('Dark', name: 'dark', desc: '', args: []);
  }

  /// `Send from phone`
  String get sendFromPhone {
    return Intl.message(
      'Send from phone',
      name: 'sendFromPhone',
      desc: '',
      args: [],
    );
  }

  /// `Scan the code with your phone's camera and paste the link on the page that opens. Both devices need to be on the same network. If the page does not open on Android 17 or later, give the phone's browser the Nearby devices permission.`
  String get sendFromPhoneTip {
    return Intl.message(
      'Scan the code with your phone\'s camera and paste the link on the page that opens. Both devices need to be on the same network. If the page does not open on Android 17 or later, give the phone\'s browser the Nearby devices permission.',
      name: 'sendFromPhoneTip',
      desc: '',
      args: [],
    );
  }

  /// `This device is not connected to a local network`
  String get sendFromPhoneNoNetwork {
    return Intl.message(
      'This device is not connected to a local network',
      name: 'sendFromPhoneNoNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Receiving a link from your phone needs the Nearby devices permission, which lets FlClashX reach the local network. Turn it on in the app's settings.`
  String get sendFromPhonePermissionDenied {
    return Intl.message(
      'Receiving a link from your phone needs the Nearby devices permission, which lets FlClashX reach the local network. Turn it on in the app\'s settings.',
      name: 'sendFromPhonePermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Send a link to FlClashX`
  String get sendFromPhonePageTitle {
    return Intl.message(
      'Send a link to FlClashX',
      name: 'sendFromPhonePageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link or proxy share link`
  String get sendFromPhonePageHint {
    return Intl.message(
      'Subscription link or proxy share link',
      name: 'sendFromPhonePageHint',
      desc: '',
      args: [],
    );
  }

  /// `Send`
  String get send {
    return Intl.message('Send', name: 'send', desc: '', args: []);
  }

  /// `Sent. Confirm the import on the other device.`
  String get sendFromPhonePageSent {
    return Intl.message(
      'Sent. Confirm the import on the other device.',
      name: 'sendFromPhonePageSent',
      desc: '',
      args: [],
    );
  }

  /// `Import the link from your phone?`
  String get sendFromPhoneConfirmTitle {
    return Intl.message(
      'Import the link from your phone?',
      name: 'sendFromPhoneConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Scan with FlClashX on another device to import this profile.`
  String get shareQrcodeTip {
    return Intl.message(
      'Scan with FlClashX on another device to import this profile.',
      name: 'shareQrcodeTip',
      desc: '',
      args: [],
    );
  }

  /// `This link is too long for a QR code. Use Copy link instead.`
  String get qrcodeTooLongTip {
    return Intl.message(
      'This link is too long for a QR code. Use Copy link instead.',
      name: 'qrcodeTooLongTip',
      desc: '',
      args: [],
    );
  }

  /// `Submit`
  String get submit {
    return Intl.message('Submit', name: 'submit', desc: '', args: []);
  }

  /// `Profile {name} added`
  String profileAddedTip(Object name) {
    return Intl.message(
      'Profile $name added',
      name: 'profileAddedTip',
      desc: '',
      args: [name],
    );
  }

  /// `Create`
  String get create {
    return Intl.message('Create', name: 'create', desc: '', args: []);
  }

  /// `Please upload a valid QR code`
  String get pleaseUploadValidQrcode {
    return Intl.message(
      'Please upload a valid QR code',
      name: 'pleaseUploadValidQrcode',
      desc: '',
      args: [],
    );
  }

  /// `Blacklist mode`
  String get blacklistMode {
    return Intl.message(
      'Blacklist mode',
      name: 'blacklistMode',
      desc: '',
      args: [],
    );
  }

  /// `Whitelist mode`
  String get whitelistMode {
    return Intl.message(
      'Whitelist mode',
      name: 'whitelistMode',
      desc: '',
      args: [],
    );
  }

  /// `Select all`
  String get selectAll {
    return Intl.message('Select all', name: 'selectAll', desc: '', args: []);
  }

  /// `Deselect all`
  String get cancelSelectAll {
    return Intl.message(
      'Deselect all',
      name: 'cancelSelectAll',
      desc: '',
      args: [],
    );
  }

  /// `App access control`
  String get appAccessControl {
    return Intl.message(
      'App access control',
      name: 'appAccessControl',
      desc: '',
      args: [],
    );
  }

  /// `Only selected apps go through the VPN`
  String get accessControlAllowDesc {
    return Intl.message(
      'Only selected apps go through the VPN',
      name: 'accessControlAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `Selected apps are excluded from the VPN`
  String get accessControlNotAllowDesc {
    return Intl.message(
      'Selected apps are excluded from the VPN',
      name: 'accessControlNotAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `App access control is disabled`
  String get accessControlDisabledDesc {
    return Intl.message(
      'App access control is disabled',
      name: 'accessControlDisabledDesc',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, other{{count} selected}}`
  String accessControlSelectedCount(num count) {
    return Intl.plural(
      count,
      other: '$count selected',
      name: 'accessControlSelectedCount',
      desc: '',
      args: [count],
    );
  }

  /// `Port`
  String get port {
    return Intl.message('Port', name: 'port', desc: '', args: []);
  }

  /// `Core journal level`
  String get logLevel {
    return Intl.message('Core journal level', name: 'logLevel', desc: '', args: []);
  }

  /// `Show`
  String get show {
    return Intl.message('Show', name: 'show', desc: '', args: []);
  }

  /// `Exit`
  String get exit {
    return Intl.message('Exit', name: 'exit', desc: '', args: []);
  }

  /// `System proxy`
  String get systemProxy {
    return Intl.message(
      'System proxy',
      name: 'systemProxy',
      desc: '',
      args: [],
    );
  }

  /// `{appName} (Safe mode)`
  String safeModeAppTitle(Object appName) {
    return Intl.message(
      '$appName (Safe mode)',
      name: 'safeModeAppTitle',
      desc: '',
      args: [appName],
    );
  }

  /// `Project`
  String get project {
    return Intl.message('Project', name: 'project', desc: '', args: []);
  }

  /// `Core`
  String get core {
    return Intl.message('Core', name: 'core', desc: '', args: []);
  }

  /// `Tab animation`
  String get tabAnimation {
    return Intl.message(
      'Tab animation',
      name: 'tabAnimation',
      desc: '',
      args: [],
    );
  }

  /// `A multi-platform proxy client based on Mihomo, simple and easy to use, open-source and ad-free.`
  String get desc {
    return Intl.message(
      'A multi-platform proxy client based on Mihomo, simple and easy to use, open-source and ad-free.',
      name: 'desc',
      desc: '',
      args: [],
    );
  }

  /// `Starting VPN…`
  String get startVpn {
    return Intl.message('Starting VPN…', name: 'startVpn', desc: '', args: []);
  }

  /// `Stopping VPN…`
  String get stopVpn {
    return Intl.message('Stopping VPN…', name: 'stopVpn', desc: '', args: []);
  }

  /// `Local network permission denied: using the gvisor stack, LAN is unreachable.`
  String get localNetworkDeniedTip {
    return Intl.message(
      'Local network permission denied: using the gvisor stack, LAN is unreachable.',
      name: 'localNetworkDeniedTip',
      desc: '',
      args: [],
    );
  }

  /// `The current proxy group cannot be selected`
  String get notSelectedTip {
    return Intl.message(
      'The current proxy group cannot be selected',
      name: 'notSelectedTip',
      desc: '',
      args: [],
    );
  }

  /// `Failed to switch proxy; the previous selection has been restored`
  String get changeProxyFailedTip {
    return Intl.message(
      'Failed to switch proxy; the previous selection has been restored',
      name: 'changeProxyFailedTip',
      desc: '',
      args: [],
    );
  }

  /// `Failed to save the change; it has been rolled back`
  String get databaseWriteFailedTip {
    return Intl.message(
      'Failed to save the change; it has been rolled back',
      name: 'databaseWriteFailedTip',
      desc: '',
      args: [],
    );
  }

  /// `Tip`
  String get tip {
    return Intl.message('Tip', name: 'tip', desc: '', args: []);
  }

  /// `Account`
  String get account {
    return Intl.message('Account', name: 'account', desc: '', args: []);
  }

  /// `No info`
  String get noInfo {
    return Intl.message('No info', name: 'noInfo', desc: '', args: []);
  }

  /// `Bind`
  String get bind {
    return Intl.message('Bind', name: 'bind', desc: '', args: []);
  }

  /// `Connectivity: `
  String get connectivity {
    return Intl.message(
      'Connectivity: ',
      name: 'connectivity',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Authentication`
  String get authentication {
    return Intl.message(
      'Authentication',
      name: 'authentication',
      desc: '',
      args: [],
    );
  }

  /// `Authentication asks for a username and password on the local proxy port.`
  String get authenticationDesc {
    return Intl.message(
      'Authentication asks for a username and password on the local proxy port.',
      name: 'authenticationDesc',
      desc: '',
      args: [],
    );
  }

  /// `The system proxy is not applied while authentication is on.`
  String get authenticationSystemProxyDesc {
    return Intl.message(
      'The system proxy is not applied while authentication is on.',
      name: 'authenticationSystemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Check for updates`
  String get checkUpdate {
    return Intl.message(
      'Check for updates',
      name: 'checkUpdate',
      desc: '',
      args: [],
    );
  }

  /// `New version found`
  String get discoverNewVersion {
    return Intl.message(
      'New version found',
      name: 'discoverNewVersion',
      desc: '',
      args: [],
    );
  }

  /// `The app is already up to date`
  String get checkUpdateError {
    return Intl.message(
      'The app is already up to date',
      name: 'checkUpdateError',
      desc: '',
      args: [],
    );
  }

  /// `Download`
  String get goDownload {
    return Intl.message('Download', name: 'goDownload', desc: '', args: []);
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `Search`
  String get search {
    return Intl.message('Search', name: 'search', desc: '', args: []);
  }

  /// `Allow apps to bypass VPN`
  String get allowBypass {
    return Intl.message(
      'Allow apps to bypass VPN',
      name: 'allowBypass',
      desc: '',
      args: [],
    );
  }

  /// `External controller`
  String get externalController {
    return Intl.message(
      'External controller',
      name: 'externalController',
      desc: '',
      args: [],
    );
  }

  /// `The external controller lets you control the core at {address}.`
  String externalControllerDesc(Object address) {
    return Intl.message(
      'The external controller lets you control the core at $address.',
      name: 'externalControllerDesc',
      desc: '',
      args: [address],
    );
  }

  /// `External controller secret`
  String get externalControllerSecret {
    return Intl.message(
      'External controller secret',
      name: 'externalControllerSecret',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 traffic is received only while IPv6 is on.`
  String get ipv6Desc {
    return Intl.message(
      'IPv6 traffic is received only while IPv6 is on.',
      name: 'ipv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get app {
    return Intl.message('App', name: 'app', desc: '', args: []);
  }

  /// `General`
  String get general {
    return Intl.message('General', name: 'general', desc: '', args: []);
  }

  /// `Startup and background`
  String get startupAndBackground {
    return Intl.message(
      'Startup and background',
      name: 'startupAndBackground',
      desc: '',
      args: [],
    );
  }

  /// `Requests and updates`
  String get requestsAndUpdates {
    return Intl.message(
      'Requests and updates',
      name: 'requestsAndUpdates',
      desc: '',
      args: [],
    );
  }

  /// `Logs and diagnostics`
  String get logsAndDiagnostics {
    return Intl.message(
      'Logs and diagnostics',
      name: 'logsAndDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `Unified delay`
  String get unifiedDelay {
    return Intl.message(
      'Unified delay',
      name: 'unifiedDelay',
      desc: '',
      args: [],
    );
  }

  /// `TCP concurrent`
  String get tcpConcurrent {
    return Intl.message(
      'TCP concurrent',
      name: 'tcpConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Geo low-memory mode`
  String get geodataLoader {
    return Intl.message(
      'Geo low-memory mode',
      name: 'geodataLoader',
      desc: '',
      args: [],
    );
  }

  /// `Requests`
  String get requests {
    return Intl.message('Requests', name: 'requests', desc: '', args: []);
  }

  /// `Recent requests`
  String get recentRequests {
    return Intl.message(
      'Recent requests',
      name: 'recentRequests',
      desc: '',
      args: [],
    );
  }

  /// `Find process`
  String get findProcessMode {
    return Intl.message(
      'Find process',
      name: 'findProcessMode',
      desc: '',
      args: [],
    );
  }

  /// `Always`
  String get findProcessAlways {
    return Intl.message(
      'Always',
      name: 'findProcessAlways',
      desc: '',
      args: [],
    );
  }

  /// `When rules need it`
  String get findProcessStrict {
    return Intl.message(
      'When rules need it',
      name: 'findProcessStrict',
      desc: '',
      args: [],
    );
  }

  /// `Init`
  String get init {
    return Intl.message('Init', name: 'init', desc: '', args: []);
  }

  /// `Never expires`
  String get infiniteTime {
    return Intl.message(
      'Never expires',
      name: 'infiniteTime',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get connections {
    return Intl.message('Connections', name: 'connections', desc: '', args: []);
  }

  /// `Live connections`
  String get liveConnections {
    return Intl.message(
      'Live connections',
      name: 'liveConnections',
      desc: '',
      args: [],
    );
  }

  /// `Inbound`
  String get inbound {
    return Intl.message('Inbound', name: 'inbound', desc: '', args: []);
  }

  /// `Intranet IP`
  String get intranetIP {
    return Intl.message('Intranet IP', name: 'intranetIP', desc: '', args: []);
  }

  /// `View`
  String get view {
    return Intl.message('View', name: 'view', desc: '', args: []);
  }

  /// `Cut`
  String get cut {
    return Intl.message('Cut', name: 'cut', desc: '', args: []);
  }

  /// `Copy`
  String get copy {
    return Intl.message('Copy', name: 'copy', desc: '', args: []);
  }

  /// `Couldn't copy to the clipboard. The selection may be too large`
  String get clipboardWriteFailed {
    return Intl.message(
      'Couldn\'t copy to the clipboard. The selection may be too large',
      name: 'clipboardWriteFailed',
      desc: '',
      args: [],
    );
  }

  /// `Paste`
  String get paste {
    return Intl.message('Paste', name: 'paste', desc: '', args: []);
  }

  /// `Test URL`
  String get testUrl {
    return Intl.message('Test URL', name: 'testUrl', desc: '', args: []);
  }

  /// `Delay test timeout`
  String get delayTestTimeout {
    return Intl.message(
      'Delay test timeout',
      name: 'delayTestTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Sync`
  String get sync {
    return Intl.message('Sync', name: 'sync', desc: '', args: []);
  }

  /// `Details`
  String get profileDetails {
    return Intl.message('Details', name: 'profileDetails', desc: '', args: []);
  }

  /// `Hide from recent tasks`
  String get exclude {
    return Intl.message(
      'Hide from recent tasks',
      name: 'exclude',
      desc: '',
      args: [],
    );
  }

  /// `Compact`
  String get compact {
    return Intl.message('Compact', name: 'compact', desc: '', args: []);
  }

  /// `Normal`
  String get cardNormal {
    return Intl.message('Normal', name: 'cardNormal', desc: '', args: []);
  }

  /// `Row`
  String get cardRow {
    return Intl.message('Row', name: 'cardRow', desc: '', args: []);
  }

  /// `Single line`
  String get oneline {
    return Intl.message('Single line', name: 'oneline', desc: '', args: []);
  }

  /// `Tab`
  String get tab {
    return Intl.message('Tab', name: 'tab', desc: '', args: []);
  }

  /// `List`
  String get list {
    return Intl.message('List', name: 'list', desc: '', args: []);
  }

  /// `Delay`
  String get delay {
    return Intl.message('Delay', name: 'delay', desc: '', args: []);
  }

  /// `Style`
  String get style {
    return Intl.message('Style', name: 'style', desc: '', args: []);
  }

  /// `Card size`
  String get size {
    return Intl.message('Card size', name: 'size', desc: '', args: []);
  }

  /// `Sort`
  String get sort {
    return Intl.message('Sort', name: 'sort', desc: '', args: []);
  }

  /// `Proxy group`
  String get proxyGroup {
    return Intl.message('Proxy group', name: 'proxyGroup', desc: '', args: []);
  }

  /// `Go`
  String get go {
    return Intl.message('Go', name: 'go', desc: '', args: []);
  }

  /// `External link`
  String get externalLink {
    return Intl.message(
      'External link',
      name: 'externalLink',
      desc: '',
      args: [],
    );
  }

  /// `Fork author`
  String get forkAuthor {
    return Intl.message('Fork author', name: 'forkAuthor', desc: '', args: []);
  }

  /// `Original repository`
  String get originalRepository {
    return Intl.message(
      'Original repository',
      name: 'originalRepository',
      desc: '',
      args: [],
    );
  }

  /// `Auto close connections`
  String get autoCloseConnections {
    return Intl.message(
      'Auto close connections',
      name: 'autoCloseConnections',
      desc: '',
      args: [],
    );
  }

  /// `Auto close connections drops open connections when you switch proxies.`
  String get autoCloseConnectionsDesc {
    return Intl.message(
      'Auto close connections drops open connections when you switch proxies.',
      name: 'autoCloseConnectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Only count proxy traffic`
  String get onlyStatisticsProxy {
    return Intl.message(
      'Only count proxy traffic',
      name: 'onlyStatisticsProxy',
      desc: '',
      args: [],
    );
  }

  /// `Stop button in notification`
  String get showNotificationStopAction {
    return Intl.message(
      'Stop button in notification',
      name: 'showNotificationStopAction',
      desc: '',
      args: [],
    );
  }

  /// `Pure black mode`
  String get pureBlackMode {
    return Intl.message(
      'Pure black mode',
      name: 'pureBlackMode',
      desc: '',
      args: [],
    );
  }

  /// `Vibration`
  String get vibration {
    return Intl.message('Vibration', name: 'vibration', desc: '', args: []);
  }

  /// `Touch feedback, the hold-to-toggle buzz and the pulse at launch.`
  String get vibrationDesc {
    return Intl.message(
      'Touch feedback, the hold-to-toggle buzz and the pulse at launch.',
      name: 'vibrationDesc',
      desc: '',
      args: [],
    );
  }

  /// `TCP keep-alive interval`
  String get keepAliveIntervalDesc {
    return Intl.message(
      'TCP keep-alive interval',
      name: 'keepAliveIntervalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Local`
  String get local {
    return Intl.message('Local', name: 'local', desc: '', args: []);
  }

  /// `Remote`
  String get remote {
    return Intl.message('Remote', name: 'remote', desc: '', args: []);
  }

  /// `Mode`
  String get mode {
    return Intl.message('Mode', name: 'mode', desc: '', args: []);
  }

  /// `Time`
  String get time {
    return Intl.message('Time', name: 'time', desc: '', args: []);
  }

  /// `Source`
  String get source {
    return Intl.message('Source', name: 'source', desc: '', args: []);
  }

  /// `Action`
  String get action {
    return Intl.message('Action', name: 'action', desc: '', args: []);
  }

  /// `Import from clipboard`
  String get clipboardImport {
    return Intl.message(
      'Import from clipboard',
      name: 'clipboardImport',
      desc: '',
      args: [],
    );
  }

  /// `Smart selection`
  String get intelligentSelected {
    return Intl.message(
      'Smart selection',
      name: 'intelligentSelected',
      desc: '',
      args: [],
    );
  }

  /// `Add from clipboard`
  String get addFromClipboard {
    return Intl.message(
      'Add from clipboard',
      name: 'addFromClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Export to clipboard`
  String get clipboardExport {
    return Intl.message(
      'Export to clipboard',
      name: 'clipboardExport',
      desc: '',
      args: [],
    );
  }

  /// `Standard`
  String get standard {
    return Intl.message('Standard', name: 'standard', desc: '', args: []);
  }

  /// `Ultra`
  String get ultra {
    return Intl.message('Ultra', name: 'ultra', desc: '', args: []);
  }

  /// `Group columns`
  String get forkGroupColumns {
    return Intl.message(
      'Group columns',
      name: 'forkGroupColumns',
      desc: '',
      args: [],
    );
  }

  /// `Card columns`
  String get forkCardColumns {
    return Intl.message(
      'Card columns',
      name: 'forkCardColumns',
      desc: '',
      args: [],
    );
  }

  /// `Sort profiles`
  String get profilesSort {
    return Intl.message(
      'Sort profiles',
      name: 'profilesSort',
      desc: '',
      args: [],
    );
  }

  /// `Start`
  String get start {
    return Intl.message('Start', name: 'start', desc: '', args: []);
  }

  /// `Stop`
  String get stop {
    return Intl.message('Stop', name: 'stop', desc: '', args: []);
  }

  /// `Key`
  String get key {
    return Intl.message('Key', name: 'key', desc: '', args: []);
  }

  /// `Value`
  String get value {
    return Intl.message('Value', name: 'value', desc: '', args: []);
  }

  /// `VPN routes all system traffic through VpnService automatically.`
  String get vpnEnableDesc {
    return Intl.message(
      'VPN routes all system traffic through VpnService automatically.',
      name: 'vpnEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Options`
  String get options {
    return Intl.message('Options', name: 'options', desc: '', args: []);
  }

  /// `Enabled`
  String get enabled {
    return Intl.message('Enabled', name: 'enabled', desc: '', args: []);
  }

  /// `Disabled`
  String get disabled {
    return Intl.message('Disabled', name: 'disabled', desc: '', args: []);
  }

  /// `UWP loopback exemption`
  String get loopback {
    return Intl.message(
      'UWP loopback exemption',
      name: 'loopback',
      desc: '',
      args: [],
    );
  }

  /// `External resources`
  String get providers {
    return Intl.message(
      'External resources',
      name: 'providers',
      desc: '',
      args: [],
    );
  }

  /// `Proxy providers`
  String get proxyProviders {
    return Intl.message(
      'Proxy providers',
      name: 'proxyProviders',
      desc: '',
      args: [],
    );
  }

  /// `Rule providers`
  String get ruleProviders {
    return Intl.message(
      'Rule providers',
      name: 'ruleProviders',
      desc: '',
      args: [],
    );
  }

  /// `Only remote providers are supported`
  String get providerUrlTip {
    return Intl.message(
      'Only remote providers are supported',
      name: 'providerUrlTip',
      desc: '',
      args: [],
    );
  }

  /// `This provider was replaced while you edited it. Reopen it to edit the current one.`
  String get providerReplacedTip {
    return Intl.message(
      'This provider was replaced while you edited it. Reopen it to edit the current one.',
      name: 'providerReplacedTip',
      desc: '',
      args: [],
    );
  }

  /// `The rule set has no usable entries`
  String get ruleSetEmptyTip {
    return Intl.message(
      'The rule set has no usable entries',
      name: 'ruleSetEmptyTip',
      desc: '',
      args: [],
    );
  }

  /// `The rule set mixes domains and IP ranges, so its type cannot be told`
  String get ruleSetMixedTip {
    return Intl.message(
      'The rule set mixes domains and IP ranges, so its type cannot be told',
      name: 'ruleSetMixedTip',
      desc: '',
      args: [],
    );
  }

  /// `This mrs file cannot be read`
  String get ruleSetInvalidTip {
    return Intl.message(
      'This mrs file cannot be read',
      name: 'ruleSetInvalidTip',
      desc: '',
      args: [],
    );
  }

  /// `Subscription info`
  String get subscriptionInfo {
    return Intl.message(
      'Subscription info',
      name: 'subscriptionInfo',
      desc: '',
      args: [],
    );
  }

  /// `NTP takes the time from an NTP server instead of the system clock.`
  String get ntpStatusDesc {
    return Intl.message(
      'NTP takes the time from an NTP server instead of the system clock.',
      name: 'ntpStatusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Server`
  String get server {
    return Intl.message('Server', name: 'server', desc: '', args: []);
  }

  /// `Sync interval (minutes)`
  String get ntpInterval {
    return Intl.message(
      'Sync interval (minutes)',
      name: 'ntpInterval',
      desc: '',
      args: [],
    );
  }

  /// `Dialer proxy`
  String get dialerProxy {
    return Intl.message(
      'Dialer proxy',
      name: 'dialerProxy',
      desc: '',
      args: [],
    );
  }

  /// `Dialer proxy is the outbound used to reach the NTP server.`
  String get dialerProxyDesc {
    return Intl.message(
      'Dialer proxy is the outbound used to reach the NTP server.',
      name: 'dialerProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Write to system`
  String get writeToSystem {
    return Intl.message(
      'Write to system',
      name: 'writeToSystem',
      desc: '',
      args: [],
    );
  }

  /// `Write to system also sets the system clock; Android ignores it.`
  String get writeToSystemDesc {
    return Intl.message(
      'Write to system also sets the system clock; Android ignores it.',
      name: 'writeToSystemDesc',
      desc: '',
      args: [],
    );
  }

  /// `Sniffer`
  String get sniffer {
    return Intl.message('Sniffer', name: 'sniffer', desc: '', args: []);
  }

  /// `The sniffer reads the domain from TLS, HTTP and QUIC traffic so rules can match it.`
  String get snifferStatusDesc {
    return Intl.message(
      'The sniffer reads the domain from TLS, HTTP and QUIC traffic so rules can match it.',
      name: 'snifferStatusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override destination`
  String get overrideDestination {
    return Intl.message(
      'Override destination',
      name: 'overrideDestination',
      desc: '',
      args: [],
    );
  }

  /// `Override destination connects to the sniffed domain instead of the original address.`
  String get overrideDestinationDesc {
    return Intl.message(
      'Override destination connects to the sniffed domain instead of the original address.',
      name: 'overrideDestinationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Force DNS mapping`
  String get forceDnsMapping {
    return Intl.message(
      'Force DNS mapping',
      name: 'forceDnsMapping',
      desc: '',
      args: [],
    );
  }

  /// `Force DNS mapping also sniffs connections whose domain came from a DNS mapping.`
  String get forceDnsMappingDesc {
    return Intl.message(
      'Force DNS mapping also sniffs connections whose domain came from a DNS mapping.',
      name: 'forceDnsMappingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Parse pure IP`
  String get parsePureIp {
    return Intl.message(
      'Parse pure IP',
      name: 'parsePureIp',
      desc: '',
      args: [],
    );
  }

  /// `Parse pure IP sniffs connections that carry only an IP address.`
  String get parsePureIpDesc {
    return Intl.message(
      'Parse pure IP sniffs connections that carry only an IP address.',
      name: 'parsePureIpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Force domains`
  String get forceDomain {
    return Intl.message(
      'Force domains',
      name: 'forceDomain',
      desc: '',
      args: [],
    );
  }

  /// `Force domains are sniffed too; other connections that already have a domain are left alone.`
  String get forceDomainDesc {
    return Intl.message(
      'Force domains are sniffed too; other connections that already have a domain are left alone.',
      name: 'forceDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Skip domains`
  String get skipDomain {
    return Intl.message('Skip domains', name: 'skipDomain', desc: '', args: []);
  }

  /// `A sniffed domain on the Skip domains list is not used.`
  String get skipDomainDesc {
    return Intl.message(
      'A sniffed domain on the Skip domains list is not used.',
      name: 'skipDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Skip source addresses`
  String get skipSrcAddress {
    return Intl.message(
      'Skip source addresses',
      name: 'skipSrcAddress',
      desc: '',
      args: [],
    );
  }

  /// `Skip destination addresses`
  String get skipDstAddress {
    return Intl.message(
      'Skip destination addresses',
      name: 'skipDstAddress',
      desc: '',
      args: [],
    );
  }

  /// `Protocols`
  String get sniffProtocols {
    return Intl.message(
      'Protocols',
      name: 'sniffProtocols',
      desc: '',
      args: [],
    );
  }

  /// `Ports`
  String get ports {
    return Intl.message('Ports', name: 'ports', desc: '', args: []);
  }

  /// `Override entries`
  String get overrideEntries {
    return Intl.message(
      'Override entries',
      name: 'overrideEntries',
      desc: '',
      args: [],
    );
  }

  /// `Add override entry`
  String get addOverrideEntry {
    return Intl.message(
      'Add override entry',
      name: 'addOverrideEntry',
      desc: '',
      args: [],
    );
  }

  /// `Entries added here replace the DNS of every URL and file profile; anything not added keeps the profile's own setting. Custom profiles set their DNS in their content.`
  String get dnsOverrideDesc {
    return Intl.message(
      'Entries added here replace the DNS of every URL and file profile; anything not added keeps the profile\'s own setting. Custom profiles set their DNS in their content.',
      name: 'dnsOverrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `settings`
  String get settingEntries {
    return Intl.message('settings', name: 'settingEntries', desc: '', args: []);
  }

  /// `Add setting`
  String get addSettingEntry {
    return Intl.message(
      'Add setting',
      name: 'addSettingEntry',
      desc: '',
      args: [],
    );
  }

  /// `Applies to this profile only; anything not added uses its default.`
  String get profileSettingsDesc {
    return Intl.message(
      'Applies to this profile only; anything not added uses its default.',
      name: 'profileSettingsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Health check`
  String get healthCheck {
    return Intl.message(
      'Health check',
      name: 'healthCheck',
      desc: '',
      args: [],
    );
  }

  /// `Discard the changes?`
  String get discardChanges {
    return Intl.message(
      'Discard the changes?',
      name: 'discardChanges',
      desc: '',
      args: [],
    );
  }

  /// `Quick edit`
  String get quickEdit {
    return Intl.message('Quick edit', name: 'quickEdit', desc: '', args: []);
  }

  /// `Status`
  String get status {
    return Intl.message('Status', name: 'status', desc: '', args: []);
  }

  /// `With DNS off, the system DNS is used.`
  String get statusDesc {
    return Intl.message(
      'With DNS off, the system DNS is used.',
      name: 'statusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Respect rules`
  String get respectRules {
    return Intl.message(
      'Respect rules',
      name: 'respectRules',
      desc: '',
      args: [],
    );
  }

  /// `Respect rules routes DNS connections by the rules and needs a Proxy Server Nameserver.`
  String get respectRulesDesc {
    return Intl.message(
      'Respect rules routes DNS connections by the rules and needs a Proxy Server Nameserver.',
      name: 'respectRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS mode`
  String get dnsMode {
    return Intl.message('DNS mode', name: 'dnsMode', desc: '', args: []);
  }

  /// `Fake-IP range`
  String get fakeipRange {
    return Intl.message(
      'Fake-IP range',
      name: 'fakeipRange',
      desc: '',
      args: [],
    );
  }

  /// `Fake-IP filter`
  String get fakeipFilter {
    return Intl.message(
      'Fake-IP filter',
      name: 'fakeipFilter',
      desc: '',
      args: [],
    );
  }

  /// `Use hosts`
  String get useHosts {
    return Intl.message('Use hosts', name: 'useHosts', desc: '', args: []);
  }

  /// `Use system hosts`
  String get useSystemHosts {
    return Intl.message(
      'Use system hosts',
      name: 'useSystemHosts',
      desc: '',
      args: [],
    );
  }

  /// `Fallback filter`
  String get fallbackFilter {
    return Intl.message(
      'Fallback filter',
      name: 'fallbackFilter',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get domain {
    return Intl.message('Domain', name: 'domain', desc: '', args: []);
  }

  /// `Listen routing mark`
  String get listenRoutingMark {
    return Intl.message(
      'Listen routing mark',
      name: 'listenRoutingMark',
      desc: '',
      args: [],
    );
  }

  /// `Listen routing mark works only on Linux.`
  String get listenRoutingMarkDesc {
    return Intl.message(
      'Listen routing mark works only on Linux.',
      name: 'listenRoutingMarkDesc',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 timeout (ms)`
  String get ipv6Timeout {
    return Intl.message(
      'IPv6 timeout (ms)',
      name: 'ipv6Timeout',
      desc: '',
      args: [],
    );
  }

  /// `Cache algorithm`
  String get cacheAlgorithm {
    return Intl.message(
      'Cache algorithm',
      name: 'cacheAlgorithm',
      desc: '',
      args: [],
    );
  }

  /// `Cache size`
  String get cacheMaxSize {
    return Intl.message('Cache size', name: 'cacheMaxSize', desc: '', args: []);
  }

  /// `Fake-IP range (IPv6)`
  String get fakeipRange6 {
    return Intl.message(
      'Fake-IP range (IPv6)',
      name: 'fakeipRange6',
      desc: '',
      args: [],
    );
  }

  /// `Fake-IP filter mode`
  String get fakeipFilterMode {
    return Intl.message(
      'Fake-IP filter mode',
      name: 'fakeipFilterMode',
      desc: '',
      args: [],
    );
  }

  /// `In Fake-IP filter mode, blacklist excludes matches, whitelist fakes only matches, and rule matches as rules.`
  String get fakeipFilterModeDesc {
    return Intl.message(
      'In Fake-IP filter mode, blacklist excludes matches, whitelist fakes only matches, and rule matches as rules.',
      name: 'fakeipFilterModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Fake-IP TTL`
  String get fakeipTtl {
    return Intl.message('Fake-IP TTL', name: 'fakeipTtl', desc: '', args: []);
  }

  /// `Fake-IP Disable Mapping`
  String get fakeipDisableMapping {
    return Intl.message(
      'Fake-IP Disable Mapping',
      name: 'fakeipDisableMapping',
      desc: '',
      args: [],
    );
  }

  /// `Reset`
  String get reset {
    return Intl.message('Reset', name: 'reset', desc: '', args: []);
  }

  /// `Show/Hide`
  String get actionView {
    return Intl.message('Show/Hide', name: 'actionView', desc: '', args: []);
  }

  /// `Start/Stop`
  String get actionStart {
    return Intl.message('Start/Stop', name: 'actionStart', desc: '', args: []);
  }

  /// `Switch mode`
  String get actionMode {
    return Intl.message('Switch mode', name: 'actionMode', desc: '', args: []);
  }

  /// `System proxy`
  String get actionProxy {
    return Intl.message(
      'System proxy',
      name: 'actionProxy',
      desc: '',
      args: [],
    );
  }

  /// `TUN`
  String get actionTun {
    return Intl.message('TUN', name: 'actionTun', desc: '', args: []);
  }

  /// `Rule mode`
  String get actionRuleMode {
    return Intl.message(
      'Rule mode',
      name: 'actionRuleMode',
      desc: '',
      args: [],
    );
  }

  /// `Global mode`
  String get actionGlobalMode {
    return Intl.message(
      'Global mode',
      name: 'actionGlobalMode',
      desc: '',
      args: [],
    );
  }

  /// `Direct mode`
  String get actionDirectMode {
    return Intl.message(
      'Direct mode',
      name: 'actionDirectMode',
      desc: '',
      args: [],
    );
  }

  /// `Test all delays`
  String get actionDelayTest {
    return Intl.message(
      'Test all delays',
      name: 'actionDelayTest',
      desc: '',
      args: [],
    );
  }

  /// `Update profiles`
  String get actionUpdateProfiles {
    return Intl.message(
      'Update profiles',
      name: 'actionUpdateProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Disclaimer`
  String get disclaimer {
    return Intl.message('Disclaimer', name: 'disclaimer', desc: '', args: []);
  }

  /// `FlClashZ is a free, open-source client based on FlClashX, using the Mihomo core and the Zapret2 and Flowseal components. Below is a brief description of what it does, what it does not do and how it handles data. By selecting “I agree”, you accept these terms.`
  String get disclaimerDesc {
    return Intl.message(
      'FlClashZ is a free, open-source client based on FlClashX, using the Mihomo core and the Zapret2 and Flowseal components. Below is a brief description of what it does, what it does not do and how it handles data. By selecting “I agree”, you accept these terms.',
      name: 'disclaimerDesc',
      desc: '',
      args: [],
    );
  }

  /// `What it is and what it is not`
  String get disclaimerSoftwareTitle {
    return Intl.message(
      'What it is and what it is not',
      name: 'disclaimerSoftwareTitle',
      desc: '',
      args: [],
    );
  }

  /// `The app manages configurations, routes network traffic according to specified rules and provides tools for bypassing DPI restrictions on your device.\n\nWe sell nothing and provide no proxy servers, nodes, subscriptions or network access. Every server and subscription comes from a third-party provider, and their legality, safety and quality are between you and that provider. The app is not affiliated with such providers and is not responsible for them.`
  String get disclaimerSoftwareContent {
    return Intl.message(
      'The app manages configurations, routes network traffic according to specified rules and provides tools for bypassing DPI restrictions on your device.\n\nWe sell nothing and provide no proxy servers, nodes, subscriptions or network access. Every server and subscription comes from a third-party provider, and their legality, safety and quality are between you and that provider. The app is not affiliated with such providers and is not responsible for them.',
      name: 'disclaimerSoftwareContent',
      desc: '',
      args: [],
    );
  }

  /// `Responsibility`
  String get disclaimerResponsibilityTitle {
    return Intl.message(
      'Responsibility',
      name: 'disclaimerResponsibilityTitle',
      desc: '',
      args: [],
    );
  }

  /// `Whether using the app is legal in your country is for you to judge, and you are responsible for what you do with it.\n\nThe app is provided “as is”, without any warranty. The developers are not liable for damage from using or being unable to use it, nor for third-party subscriptions, configurations and links.`
  String get disclaimerResponsibilityContent {
    return Intl.message(
      'Whether using the app is legal in your country is for you to judge, and you are responsible for what you do with it.\n\nThe app is provided “as is”, without any warranty. The developers are not liable for damage from using or being unable to use it, nor for third-party subscriptions, configurations and links.',
      name: 'disclaimerResponsibilityContent',
      desc: '',
      args: [],
    );
  }

  /// `Privacy and data`
  String get disclaimerPrivacyTitle {
    return Intl.message(
      'Privacy and data',
      name: 'disclaimerPrivacyTitle',
      desc: '',
      args: [],
    );
  }

  /// `The app contains no built-in analytics, telemetry, advertising modules or automatic crash reporting to its developers.\n\nSubscription URLs, configuration contents, information about servers, visited sites, connections, traffic and logs are not collected by the app developers.`
  String get disclaimerPrivacyContent {
    return Intl.message(
      'The app contains no built-in analytics, telemetry, advertising modules or automatic crash reporting to its developers.\n\nSubscription URLs, configuration contents, information about servers, visited sites, connections, traffic and logs are not collected by the app developers.',
      name: 'disclaimerPrivacyContent',
      desc: '',
      args: [],
    );
  }

  /// `License`
  String get disclaimerLicenseTitle {
    return Intl.message(
      'License',
      name: 'disclaimerLicenseTitle',
      desc: '',
      args: [],
    );
  }

  /// `The FlClashZ source code is open and distributed under the GPL-3.0 license. The app is a fork of FlClashX.\n\nThe Mihomo core, Zapret2, Flowseal and other third-party components are distributed under their respective licenses. The authors are not responsible for modified builds or builds distributed by third parties.`
  String get disclaimerLicenseContent {
    return Intl.message(
      'The FlClashZ source code is open and distributed under the GPL-3.0 license. The app is a fork of FlClashX.\n\nThe Mihomo core, Zapret2, Flowseal and other third-party components are distributed under their respective licenses. The authors are not responsible for modified builds or builds distributed by third parties.',
      name: 'disclaimerLicenseContent',
      desc: '',
      args: [],
    );
  }

  /// `I agree`
  String get agree {
    return Intl.message('I agree', name: 'agree', desc: '', args: []);
  }

  /// `Hotkey management`
  String get hotkeyManagement {
    return Intl.message(
      'Hotkey management',
      name: 'hotkeyManagement',
      desc: '',
      args: [],
    );
  }

  /// `Global hotkeys work even while the window is hidden. Tap an action to record its key combination.`
  String get hotkeyDesc {
    return Intl.message(
      'Global hotkeys work even while the window is hidden. Tap an action to record its key combination.',
      name: 'hotkeyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Not set`
  String get hotkeyNotSet {
    return Intl.message('Not set', name: 'hotkeyNotSet', desc: '', args: []);
  }

  /// `Press a key combination`
  String get pressKeyboard {
    return Intl.message(
      'Press a key combination',
      name: 'pressKeyboard',
      desc: '',
      args: [],
    );
  }

  /// `Include at least one of {modifiers}`
  String hotkeyNeedsModifier(Object modifiers) {
    return Intl.message(
      'Include at least one of $modifiers',
      name: 'hotkeyNeedsModifier',
      desc: '',
      args: [modifiers],
    );
  }

  /// `Already used by “{action}”. Saving moves it here.`
  String hotkeyConflictWith(Object action) {
    return Intl.message(
      'Already used by “$action”. Saving moves it here.',
      name: 'hotkeyConflictWith',
      desc: '',
      args: [action],
    );
  }

  /// `Not registered, it may be taken by another app`
  String get hotkeyUnavailable {
    return Intl.message(
      'Not registered, it may be taken by another app',
      name: 'hotkeyUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Remove`
  String get remove {
    return Intl.message('Remove', name: 'remove', desc: '', args: []);
  }

  /// `No network`
  String get noNetwork {
    return Intl.message('No network', name: 'noNetwork', desc: '', args: []);
  }

  /// `With IPv6 on, the VPN allows IPv6 inbound.`
  String get ipv6InboundDesc {
    return Intl.message(
      'With IPv6 on, the VPN allows IPv6 inbound.',
      name: 'ipv6InboundDesc',
      desc: '',
      args: [],
    );
  }

  /// `Export logs`
  String get exportLogs {
    return Intl.message('Export logs', name: 'exportLogs', desc: '', args: []);
  }

  /// `Export successful`
  String get exportSuccess {
    return Intl.message(
      'Export successful',
      name: 'exportSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Icon style`
  String get iconStyle {
    return Intl.message('Icon style', name: 'iconStyle', desc: '', args: []);
  }

  /// `Filled`
  String get iconStyleFilled {
    return Intl.message('Filled', name: 'iconStyleFilled', desc: '', args: []);
  }

  /// `Plain`
  String get iconStylePlain {
    return Intl.message('Plain', name: 'iconStylePlain', desc: '', args: []);
  }

  /// `Hidden`
  String get iconStyleHidden {
    return Intl.message('Hidden', name: 'iconStyleHidden', desc: '', args: []);
  }

  /// `Filter`
  String get filter {
    return Intl.message('Filter', name: 'filter', desc: '', args: []);
  }

  /// `Hide timed-out proxies`
  String get hideTimeoutProxies {
    return Intl.message(
      'Hide timed-out proxies',
      name: 'hideTimeoutProxies',
      desc: '',
      args: [],
    );
  }

  /// `Leave out proxies whose last delay test timed out`
  String get hideTimeoutProxiesDesc {
    return Intl.message(
      'Leave out proxies whose last delay test timed out',
      name: 'hideTimeoutProxiesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Stack mode`
  String get stackMode {
    return Intl.message('Stack mode', name: 'stackMode', desc: '', args: []);
  }

  /// `Network`
  String get network {
    return Intl.message('Network', name: 'network', desc: '', args: []);
  }

  /// `Bypass domains`
  String get bypassDomain {
    return Intl.message(
      'Bypass domains',
      name: 'bypassDomain',
      desc: '',
      args: [],
    );
  }

  /// `Bypass domains apply only while the system proxy is on.`
  String get bypassDomainDesc {
    return Intl.message(
      'Bypass domains apply only while the system proxy is on.',
      name: 'bypassDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to reset?`
  String get resetTip {
    return Intl.message(
      'Are you sure you want to reset?',
      name: 'resetTip',
      desc: '',
      args: [],
    );
  }

  /// `Icon`
  String get icon {
    return Intl.message('Icon', name: 'icon', desc: '', args: []);
  }

  /// `No data`
  String get noData {
    return Intl.message('No data', name: 'noData', desc: '', args: []);
  }

  /// `Font family`
  String get fontFamily {
    return Intl.message('Font family', name: 'fontFamily', desc: '', args: []);
  }

  /// `Installed fonts`
  String get installedFonts {
    return Intl.message(
      'Installed fonts',
      name: 'installedFonts',
      desc: '',
      args: [],
    );
  }

  /// `Toggle`
  String get toggle {
    return Intl.message('Toggle', name: 'toggle', desc: '', args: []);
  }

  /// `System`
  String get system {
    return Intl.message('System', name: 'system', desc: '', args: []);
  }

  /// `Route addresses`
  String get routeAddress {
    return Intl.message(
      'Route addresses',
      name: 'routeAddress',
      desc: '',
      args: [],
    );
  }

  /// `Outbound interface`
  String get interfaceNameMode {
    return Intl.message(
      'Outbound interface',
      name: 'interfaceNameMode',
      desc: '',
      args: [],
    );
  }

  /// `Clear`
  String get interfaceNameModeClear {
    return Intl.message(
      'Clear',
      name: 'interfaceNameModeClear',
      desc: '',
      args: [],
    );
  }

  /// `Follow config`
  String get interfaceNameModeFollow {
    return Intl.message(
      'Follow config',
      name: 'interfaceNameModeFollow',
      desc: '',
      args: [],
    );
  }

  /// `Custom`
  String get interfaceNameModeCustom {
    return Intl.message(
      'Custom',
      name: 'interfaceNameModeCustom',
      desc: '',
      args: [],
    );
  }

  /// `Interface name`
  String get interfaceName {
    return Intl.message(
      'Interface name',
      name: 'interfaceName',
      desc: '',
      args: [],
    );
  }

  /// `Interface name is the network interface outbound connections use.`
  String get interfaceNameDesc {
    return Intl.message(
      'Interface name is the network interface outbound connections use.',
      name: 'interfaceNameDesc',
      desc: '',
      args: [],
    );
  }

  /// `Copy environment variables`
  String get copyEnvVar {
    return Intl.message(
      'Copy environment variables',
      name: 'copyEnvVar',
      desc: '',
      args: [],
    );
  }

  /// `Memory info`
  String get memoryInfo {
    return Intl.message('Memory info', name: 'memoryInfo', desc: '', args: []);
  }

  /// `Total`
  String get total {
    return Intl.message('Total', name: 'total', desc: '', args: []);
  }

  /// `Release memory`
  String get releaseMemory {
    return Intl.message(
      'Release memory',
      name: 'releaseMemory',
      desc: '',
      args: [],
    );
  }

  /// `Heap in use`
  String get memoryCoreHeapInuse {
    return Intl.message(
      'Heap in use',
      name: 'memoryCoreHeapInuse',
      desc: '',
      args: [],
    );
  }

  /// `Heap idle`
  String get memoryCoreHeapIdle {
    return Intl.message(
      'Heap idle',
      name: 'memoryCoreHeapIdle',
      desc: '',
      args: [],
    );
  }

  /// `Goroutine stacks`
  String get memoryCoreStack {
    return Intl.message(
      'Goroutine stacks',
      name: 'memoryCoreStack',
      desc: '',
      args: [],
    );
  }

  /// `Runtime overhead`
  String get memoryCoreRuntime {
    return Intl.message(
      'Runtime overhead',
      name: 'memoryCoreRuntime',
      desc: '',
      args: [],
    );
  }

  /// `Core is not running`
  String get memoryCoreNotRunning {
    return Intl.message(
      'Core is not running',
      name: 'memoryCoreNotRunning',
      desc: '',
      args: [],
    );
  }

  /// `Resident memory`
  String get memoryAppResident {
    return Intl.message(
      'Resident memory',
      name: 'memoryAppResident',
      desc: '',
      args: [],
    );
  }

  /// `App & shared`
  String get memoryAppShared {
    return Intl.message(
      'App & shared',
      name: 'memoryAppShared',
      desc: '',
      args: [],
    );
  }

  /// `Estimated from process resident memory; it may differ from what the system reports.`
  String get memoryEstimateDesc {
    return Intl.message(
      'Estimated from process resident memory; it may differ from what the system reports.',
      name: 'memoryEstimateDesc',
      desc: '',
      args: [],
    );
  }

  /// `The Core runs inside the app process. Its share is estimated from runtime stats, and the rest counts as app and shared memory.`
  String get memoryEstimateSharedDesc {
    return Intl.message(
      'The Core runs inside the app process. Its share is estimated from runtime stats, and the rest counts as app and shared memory.',
      name: 'memoryEstimateSharedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Memory released`
  String get memoryReleased {
    return Intl.message(
      'Memory released',
      name: 'memoryReleased',
      desc: '',
      args: [],
    );
  }

  /// `Released {size}`
  String memoryReleasedSize(Object size) {
    return Intl.message(
      'Released $size',
      name: 'memoryReleasedSize',
      desc: '',
      args: [size],
    );
  }

  /// `Failed to release memory`
  String get releaseMemoryFailed {
    return Intl.message(
      'Failed to release memory',
      name: 'releaseMemoryFailed',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `The file has been modified. Save the changes?`
  String get fileIsUpdate {
    return Intl.message(
      'The file has been modified. Save the changes?',
      name: 'fileIsUpdate',
      desc: '',
      args: [],
    );
  }

  /// `The profile has been modified. Turn off auto update?`
  String get profileHasUpdate {
    return Intl.message(
      'The profile has been modified. Turn off auto update?',
      name: 'profileHasUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Cache the changes?`
  String get hasCacheChange {
    return Intl.message(
      'Cache the changes?',
      name: 'hasCacheChange',
      desc: '',
      args: [],
    );
  }

  /// `Copied successfully`
  String get copySuccess {
    return Intl.message(
      'Copied successfully',
      name: 'copySuccess',
      desc: '',
      args: [],
    );
  }

  /// `Copy link`
  String get copyLink {
    return Intl.message('Copy link', name: 'copyLink', desc: '', args: []);
  }

  /// `Export file`
  String get exportFile {
    return Intl.message('Export file', name: 'exportFile', desc: '', args: []);
  }

  /// `The cache is corrupted. Clear it?`
  String get cacheCorrupt {
    return Intl.message(
      'The cache is corrupted. Clear it?',
      name: 'cacheCorrupt',
      desc: '',
      args: [],
    );
  }

  /// `Uses a third-party API: ipinfo.io`
  String get detectionTip {
    return Intl.message(
      'Uses a third-party API: ipinfo.io',
      name: 'detectionTip',
      desc: '',
      args: [],
    );
  }

  /// `Listen`
  String get listen {
    return Intl.message('Listen', name: 'listen', desc: '', args: []);
  }

  /// `Undo`
  String get undo {
    return Intl.message('Undo', name: 'undo', desc: '', args: []);
  }

  /// `Redo`
  String get redo {
    return Intl.message('Redo', name: 'redo', desc: '', args: []);
  }

  /// `Word wrap`
  String get lineWrap {
    return Intl.message('Word wrap', name: 'lineWrap', desc: '', args: []);
  }

  /// `None`
  String get none {
    return Intl.message('None', name: 'none', desc: '', args: []);
  }

  /// `Advanced configuration`
  String get advancedConfig {
    return Intl.message(
      'Advanced configuration',
      name: 'advancedConfig',
      desc: '',
      args: [],
    );
  }

  /// `Advanced configuration holds network, DNS, added rules, and scripts.`
  String get advancedConfigDesc {
    return Intl.message(
      'Advanced configuration holds network, DNS, added rules, and scripts.',
      name: 'advancedConfigDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add rule`
  String get addRule {
    return Intl.message('Add rule', name: 'addRule', desc: '', args: []);
  }

  /// `Content`
  String get content {
    return Intl.message('Content', name: 'content', desc: '', args: []);
  }

  /// `Rule target`
  String get ruleTarget {
    return Intl.message('Rule target', name: 'ruleTarget', desc: '', args: []);
  }

  /// `MATCH-TARGET`
  String get matchTarget {
    return Intl.message(
      'MATCH-TARGET',
      name: 'matchTarget',
      desc: '',
      args: [],
    );
  }

  /// `Follow profile`
  String get followProfile {
    return Intl.message(
      'Follow profile',
      name: 'followProfile',
      desc: '',
      args: [],
    );
  }

  /// `Save the changes?`
  String get saveChanges {
    return Intl.message(
      'Save the changes?',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `Apply now`
  String get applyNow {
    return Intl.message('Apply now', name: 'applyNow', desc: '', args: []);
  }

  /// `Applied`
  String get applied {
    return Intl.message('Applied', name: 'applied', desc: '', args: []);
  }

  /// `Can't save`
  String get cannotSave {
    return Intl.message('Can\'t save', name: 'cannotSave', desc: '', args: []);
  }

  /// `Bottom bar`
  String get navigationBarStyle {
    return Intl.message(
      'Bottom bar',
      name: 'navigationBarStyle',
      desc: '',
      args: [],
    );
  }

  /// `Floating`
  String get floating {
    return Intl.message('Floating', name: 'floating', desc: '', args: []);
  }

  /// `Docked`
  String get docked {
    return Intl.message('Docked', name: 'docked', desc: '', args: []);
  }

  /// `Slide`
  String get slide {
    return Intl.message('Slide', name: 'slide', desc: '', args: []);
  }

  /// `Fade`
  String get fade {
    return Intl.message('Fade', name: 'fade', desc: '', args: []);
  }

  /// `Pure black`
  String get pureBlack {
    return Intl.message('Pure black', name: 'pureBlack', desc: '', args: []);
  }

  /// `Custom color`
  String get customColor {
    return Intl.message(
      'Custom color',
      name: 'customColor',
      desc: '',
      args: [],
    );
  }

  /// `Color style`
  String get colorStyle {
    return Intl.message('Color style', name: 'colorStyle', desc: '', args: []);
  }

  /// `Grid`
  String get grid {
    return Intl.message('Grid', name: 'grid', desc: '', args: []);
  }

  /// `Spectrum`
  String get spectrum {
    return Intl.message('Spectrum', name: 'spectrum', desc: '', args: []);
  }

  /// `Sliders`
  String get sliders {
    return Intl.message('Sliders', name: 'sliders', desc: '', args: []);
  }

  /// `Hue`
  String get hue {
    return Intl.message('Hue', name: 'hue', desc: '', args: []);
  }

  /// `Saturation`
  String get saturation {
    return Intl.message('Saturation', name: 'saturation', desc: '', args: []);
  }

  /// `Brightness`
  String get brightness {
    return Intl.message('Brightness', name: 'brightness', desc: '', args: []);
  }

  /// `Hex`
  String get hex {
    return Intl.message('Hex', name: 'hex', desc: '', args: []);
  }

  /// `Monochrome`
  String get monochromeScheme {
    return Intl.message(
      'Monochrome',
      name: 'monochromeScheme',
      desc: '',
      args: [],
    );
  }

  /// `Vivid`
  String get vividStyle {
    return Intl.message('Vivid', name: 'vividStyle', desc: '', args: []);
  }

  /// `Tinted`
  String get tintedStyle {
    return Intl.message('Tinted', name: 'tintedStyle', desc: '', args: []);
  }

  /// `Soft`
  String get softStyle {
    return Intl.message('Soft', name: 'softStyle', desc: '', args: []);
  }

  /// `Developer mode`
  String get developerMode {
    return Intl.message(
      'Developer mode',
      name: 'developerMode',
      desc: '',
      args: [],
    );
  }

  /// `Developer mode is enabled.`
  String get developerModeEnableTip {
    return Intl.message(
      'Developer mode is enabled.',
      name: 'developerModeEnableTip',
      desc: '',
      args: [],
    );
  }

  /// `Message test`
  String get messageTest {
    return Intl.message(
      'Message test',
      name: 'messageTest',
      desc: '',
      args: [],
    );
  }

  /// `This is a message.`
  String get messageTestTip {
    return Intl.message(
      'This is a message.',
      name: 'messageTestTip',
      desc: '',
      args: [],
    );
  }

  /// `Crash test`
  String get crashTest {
    return Intl.message('Crash test', name: 'crashTest', desc: '', args: []);
  }

  /// `Crash detected`
  String get crashDetected {
    return Intl.message(
      'Crash detected',
      name: 'crashDetected',
      desc: '',
      args: [],
    );
  }

  /// `The app failed to finish launching twice in a row. To break the loop, the profile {name} has been deselected and automatic setup was skipped. You can select it again at any time.`
  String crashDetectedTip(Object name) {
    return Intl.message(
      'The app failed to finish launching twice in a row. To break the loop, the profile $name has been deselected and automatic setup was skipped. You can select it again at any time.',
      name: 'crashDetectedTip',
      desc: '',
      args: [name],
    );
  }

  /// `Launch did not finish`
  String get launchInterrupted {
    return Intl.message(
      'Launch did not finish',
      name: 'launchInterrupted',
      desc: '',
      args: [],
    );
  }

  /// `The app exited unexpectedly while it was starting up last time. Automatic setup was skipped for this launch; you can start it manually to retry.`
  String get launchInterruptedTip {
    return Intl.message(
      'The app exited unexpectedly while it was starting up last time. Automatic setup was skipped for this launch; you can start it manually to retry.',
      name: 'launchInterruptedTip',
      desc: '',
      args: [],
    );
  }

  /// `Clear data`
  String get clearData {
    return Intl.message('Clear data', name: 'clearData', desc: '', args: []);
  }

  /// `Text scaling`
  String get textScale {
    return Intl.message('Text scaling', name: 'textScale', desc: '', args: []);
  }

  /// `Text in the app will look like this`
  String get textScalePreview {
    return Intl.message(
      'Text in the app will look like this',
      name: 'textScalePreview',
      desc: '',
      args: [],
    );
  }

  /// `Follow system`
  String get followSystem {
    return Intl.message(
      'Follow system',
      name: 'followSystem',
      desc: '',
      args: [],
    );
  }

  /// `System apps`
  String get systemApp {
    return Intl.message('System apps', name: 'systemApp', desc: '', args: []);
  }

  /// `No-network apps`
  String get noNetworkApp {
    return Intl.message(
      'No-network apps',
      name: 'noNetworkApp',
      desc: '',
      args: [],
    );
  }

  /// `Logs test`
  String get logsTest {
    return Intl.message('Logs test', name: 'logsTest', desc: '', args: []);
  }

  /// `{label} cannot be empty`
  String emptyTip(Object label) {
    return Intl.message(
      '$label cannot be empty',
      name: 'emptyTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a URL`
  String urlTip(Object label) {
    return Intl.message(
      '$label must be a URL',
      name: 'urlTip',
      desc: '',
      args: [label],
    );
  }

  /// `Not a subscription link or a proxy share link`
  String get invalidLinkTip {
    return Intl.message(
      'Not a subscription link or a proxy share link',
      name: 'invalidLinkTip',
      desc: '',
      args: [],
    );
  }

  /// `{label} must be a number`
  String numberTip(Object label) {
    return Intl.message(
      '$label must be a number',
      name: 'numberTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be between {min} and {max}`
  String numberRangeTip(Object label, Object min, Object max) {
    return Intl.message(
      '$label must be between $min and $max',
      name: 'numberRangeTip',
      desc: '',
      args: [label, min, max],
    );
  }

  /// `{label} already exists`
  String existsTip(Object label) {
    return Intl.message(
      '$label already exists',
      name: 'existsTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be at most {max} characters`
  String maxLengthTip(Object label, Object max) {
    return Intl.message(
      '$label must be at most $max characters',
      name: 'maxLengthTip',
      desc: '',
      args: [label, max],
    );
  }

  /// `Single add`
  String get singleAdd {
    return Intl.message('Single add', name: 'singleAdd', desc: '', args: []);
  }

  /// `Batch add`
  String get batchAdd {
    return Intl.message('Batch add', name: 'batchAdd', desc: '', args: []);
  }

  /// `One item per line, or separated by commas`
  String get batchListInputTip {
    return Intl.message(
      'One item per line, or separated by commas',
      name: 'batchListInputTip',
      desc: '',
      args: [],
    );
  }

  /// `One entry per line: key, a space, then value`
  String get batchMapInputTip {
    return Intl.message(
      'One entry per line: key, a space, then value',
      name: 'batchMapInputTip',
      desc: '',
      args: [],
    );
  }

  /// `Single import`
  String get singleImport {
    return Intl.message(
      'Single import',
      name: 'singleImport',
      desc: '',
      args: [],
    );
  }

  /// `Batch import`
  String get batchImport {
    return Intl.message(
      'Batch import',
      name: 'batchImport',
      desc: '',
      args: [],
    );
  }

  /// `One URL per line`
  String get batchUrlInputTip {
    return Intl.message(
      'One URL per line',
      name: 'batchUrlInputTip',
      desc: '',
      args: [],
    );
  }

  /// `{count} to add, {skipped} skipped as existing`
  String batchPreviewTip(Object count, Object skipped) {
    return Intl.message(
      '$count to add, $skipped skipped as existing',
      name: 'batchPreviewTip',
      desc: '',
      args: [count, skipped],
    );
  }

  /// `Line {line}: {message}`
  String lineIssueTip(Object line, Object message) {
    return Intl.message(
      'Line $line: $message',
      name: 'lineIssueTip',
      desc: '',
      args: [line, message],
    );
  }

  /// `{label} must be a single item`
  String singleValueTip(Object label) {
    return Intl.message(
      '$label must be a single item',
      name: 'singleValueTip',
      desc: '',
      args: [label],
    );
  }

  /// `Are you sure you want to delete this {label}?`
  String deleteTip(Object label) {
    return Intl.message(
      'Are you sure you want to delete this $label?',
      name: 'deleteTip',
      desc: '',
      args: [label],
    );
  }

  /// `Are you sure you want to delete the selected {label}?`
  String deleteMultipTip(Object label) {
    return Intl.message(
      'Are you sure you want to delete the selected $label?',
      name: 'deleteMultipTip',
      desc: '',
      args: [label],
    );
  }

  /// `No {label} yet`
  String nullTip(Object label) {
    return Intl.message(
      'No $label yet',
      name: 'nullTip',
      desc: '',
      args: [label],
    );
  }

  /// `Script`
  String get script {
    return Intl.message('Script', name: 'script', desc: '', args: []);
  }

  /// `Color`
  String get color {
    return Intl.message('Color', name: 'color', desc: '', args: []);
  }

  /// `Unnamed`
  String get unnamed {
    return Intl.message('Unnamed', name: 'unnamed', desc: '', args: []);
  }

  /// `Please enter a script name`
  String get pleaseEnterScriptName {
    return Intl.message(
      'Please enter a script name',
      name: 'pleaseEnterScriptName',
      desc: '',
      args: [],
    );
  }

  /// `Mixed port`
  String get mixedPort {
    return Intl.message('Mixed port', name: 'mixedPort', desc: '', args: []);
  }

  /// `SOCKS port`
  String get socksPort {
    return Intl.message('SOCKS port', name: 'socksPort', desc: '', args: []);
  }

  /// `Redir port`
  String get redirPort {
    return Intl.message('Redir port', name: 'redirPort', desc: '', args: []);
  }

  /// `TProxy port`
  String get tproxyPort {
    return Intl.message('TProxy port', name: 'tproxyPort', desc: '', args: []);
  }

  /// `{label} must be between 1024 and 49151`
  String portTip(Object label) {
    return Intl.message(
      '$label must be between 1024 and 49151',
      name: 'portTip',
      desc: '',
      args: [label],
    );
  }

  /// `Please enter a different port`
  String get portConflictTip {
    return Intl.message(
      'Please enter a different port',
      name: 'portConflictTip',
      desc: '',
      args: [],
    );
  }

  /// `Import`
  String get import {
    return Intl.message('Import', name: 'import', desc: '', args: []);
  }

  /// `Import from file`
  String get importFile {
    return Intl.message(
      'Import from file',
      name: 'importFile',
      desc: '',
      args: [],
    );
  }

  /// `Import from URL`
  String get importUrl {
    return Intl.message(
      'Import from URL',
      name: 'importUrl',
      desc: '',
      args: [],
    );
  }

  /// `Start from scratch`
  String get startFromScratch {
    return Intl.message(
      'Start from scratch',
      name: 'startFromScratch',
      desc: '',
      args: [],
    );
  }

  /// `Auto-set system DNS`
  String get autoSetSystemDns {
    return Intl.message(
      'Auto-set system DNS',
      name: 'autoSetSystemDns',
      desc: '',
      args: [],
    );
  }

  /// `{label} details`
  String details(Object label) {
    return Intl.message(
      '$label details',
      name: 'details',
      desc: '',
      args: [label],
    );
  }

  /// `Creation time`
  String get creationTime {
    return Intl.message(
      'Creation time',
      name: 'creationTime',
      desc: '',
      args: [],
    );
  }

  /// `Process`
  String get process {
    return Intl.message('Process', name: 'process', desc: '', args: []);
  }

  /// `Host`
  String get host {
    return Intl.message('Host', name: 'host', desc: '', args: []);
  }

  /// `Destination`
  String get destination {
    return Intl.message('Destination', name: 'destination', desc: '', args: []);
  }

  /// `Destination GeoIP`
  String get destinationGeoIP {
    return Intl.message(
      'Destination GeoIP',
      name: 'destinationGeoIP',
      desc: '',
      args: [],
    );
  }

  /// `Destination IP ASN`
  String get destinationIPASN {
    return Intl.message(
      'Destination IP ASN',
      name: 'destinationIPASN',
      desc: '',
      args: [],
    );
  }

  /// `Special proxy`
  String get specialProxy {
    return Intl.message(
      'Special proxy',
      name: 'specialProxy',
      desc: '',
      args: [],
    );
  }

  /// `Special rules`
  String get specialRules {
    return Intl.message(
      'Special rules',
      name: 'specialRules',
      desc: '',
      args: [],
    );
  }

  /// `Remote destination`
  String get remoteDestination {
    return Intl.message(
      'Remote destination',
      name: 'remoteDestination',
      desc: '',
      args: [],
    );
  }

  /// `Network type`
  String get networkType {
    return Intl.message(
      'Network type',
      name: 'networkType',
      desc: '',
      args: [],
    );
  }

  /// `Proxy chain`
  String get proxyChains {
    return Intl.message('Proxy chain', name: 'proxyChains', desc: '', args: []);
  }

  /// `Connection`
  String get connection {
    return Intl.message('Connection', name: 'connection', desc: '', args: []);
  }

  /// `Request`
  String get request {
    return Intl.message('Request', name: 'request', desc: '', args: []);
  }

  /// `Connected`
  String get connected {
    return Intl.message('Connected', name: 'connected', desc: '', args: []);
  }

  /// `Disconnected`
  String get disconnected {
    return Intl.message(
      'Disconnected',
      name: 'disconnected',
      desc: '',
      args: [],
    );
  }

  /// `Connecting…`
  String get connecting {
    return Intl.message('Connecting…', name: 'connecting', desc: '', args: []);
  }

  /// `Are you sure you want to restart the core?`
  String get restartCoreTip {
    return Intl.message(
      'Are you sure you want to restart the core?',
      name: 'restartCoreTip',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to force restart the core?`
  String get forceRestartCoreTip {
    return Intl.message(
      'Are you sure you want to force restart the core?',
      name: 'forceRestartCoreTip',
      desc: '',
      args: [],
    );
  }

  /// `DNS hijacking`
  String get dnsHijacking {
    return Intl.message(
      'DNS hijacking',
      name: 'dnsHijacking',
      desc: '',
      args: [],
    );
  }

  /// `Core status`
  String get coreStatus {
    return Intl.message('Core status', name: 'coreStatus', desc: '', args: []);
  }

  /// `Append system DNS`
  String get appendSystemDns {
    return Intl.message(
      'Append system DNS',
      name: 'appendSystemDns',
      desc: '',
      args: [],
    );
  }

  /// `Edit rule`
  String get editRule {
    return Intl.message('Edit rule', name: 'editRule', desc: '', args: []);
  }

  /// `Extend mode`
  String get extendMode {
    return Intl.message('Extend mode', name: 'extendMode', desc: '', args: []);
  }

  /// `Standard mode: adds rules on top of the profile`
  String get standardModeDesc {
    return Intl.message(
      'Standard mode: adds rules on top of the profile',
      name: 'standardModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Script mode: rewrites the whole profile with an extension script`
  String get scriptModeDesc {
    return Intl.message(
      'Script mode: rewrites the whole profile with an extension script',
      name: 'scriptModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Added rules`
  String get addedRules {
    return Intl.message('Added rules', name: 'addedRules', desc: '', args: []);
  }

  /// `Control global added rules`
  String get controlGlobalAddedRules {
    return Intl.message(
      'Control global added rules',
      name: 'controlGlobalAddedRules',
      desc: '',
      args: [],
    );
  }

  /// `Quick actions`
  String get quickActions {
    return Intl.message(
      'Quick actions',
      name: 'quickActions',
      desc: '',
      args: [],
    );
  }

  /// `Block QUIC`
  String get rulePresetBlockQuic {
    return Intl.message(
      'Block QUIC',
      name: 'rulePresetBlockQuic',
      desc: '',
      args: [],
    );
  }

  /// `Block STUN`
  String get rulePresetBlockStun {
    return Intl.message(
      'Block STUN',
      name: 'rulePresetBlockStun',
      desc: '',
      args: [],
    );
  }

  /// `Block DNS over TLS`
  String get rulePresetBlockDot {
    return Intl.message(
      'Block DNS over TLS',
      name: 'rulePresetBlockDot',
      desc: '',
      args: [],
    );
  }

  /// `Block proxy loopback`
  String get rulePresetBlockLoopback {
    return Intl.message(
      'Block proxy loopback',
      name: 'rulePresetBlockLoopback',
      desc: '',
      args: [],
    );
  }

  /// `Apple and Microsoft direct`
  String get rulePresetSystemServicesDirect {
    return Intl.message(
      'Apple and Microsoft direct',
      name: 'rulePresetSystemServicesDirect',
      desc: '',
      args: [],
    );
  }

  /// `BitTorrent direct`
  String get rulePresetBittorrentDirect {
    return Intl.message(
      'BitTorrent direct',
      name: 'rulePresetBittorrentDirect',
      desc: '',
      args: [],
    );
  }

  /// `LAN direct`
  String get rulePresetLanDirect {
    return Intl.message(
      'LAN direct',
      name: 'rulePresetLanDirect',
      desc: '',
      args: [],
    );
  }

  /// `Extend script`
  String get extendScript {
    return Intl.message(
      'Extend script',
      name: 'extendScript',
      desc: '',
      args: [],
    );
  }

  /// `Go to script configuration`
  String get goToConfigureScript {
    return Intl.message(
      'Go to script configuration',
      name: 'goToConfigureScript',
      desc: '',
      args: [],
    );
  }

  /// `Go to added rules configuration`
  String get goToConfigureAddedRules {
    return Intl.message(
      'Go to added rules configuration',
      name: 'goToConfigureAddedRules',
      desc: '',
      args: [],
    );
  }

  /// `Edit global rules`
  String get editGlobalRules {
    return Intl.message(
      'Edit global rules',
      name: 'editGlobalRules',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to force crash the core?`
  String get confirmForceCrashCore {
    return Intl.message(
      'Are you sure you want to force crash the core?',
      name: 'confirmForceCrashCore',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to clear all data?`
  String get confirmClearAllData {
    return Intl.message(
      'Are you sure you want to clear all data?',
      name: 'confirmClearAllData',
      desc: '',
      args: [],
    );
  }

  /// `Loading…`
  String get loading {
    return Intl.message('Loading…', name: 'loading', desc: '', args: []);
  }

  /// `{count, plural, =1{1 year ago} other{{count} years ago}}`
  String yearsAgo(num count) {
    return Intl.plural(
      count,
      one: '1 year ago',
      other: '$count years ago',
      name: 'yearsAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 month ago} other{{count} months ago}}`
  String monthsAgo(num count) {
    return Intl.plural(
      count,
      one: '1 month ago',
      other: '$count months ago',
      name: 'monthsAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 day ago} other{{count} days ago}}`
  String daysAgo(num count) {
    return Intl.plural(
      count,
      one: '1 day ago',
      other: '$count days ago',
      name: 'daysAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 hour ago} other{{count} hours ago}}`
  String hoursAgo(num count) {
    return Intl.plural(
      count,
      one: '1 hour ago',
      other: '$count hours ago',
      name: 'hoursAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 minute ago} other{{count} minutes ago}}`
  String minutesAgo(num count) {
    return Intl.plural(
      count,
      one: '1 minute ago',
      other: '$count minutes ago',
      name: 'minutesAgo',
      desc: '',
      args: [count],
    );
  }

  /// `Just now`
  String get justNow {
    return Intl.message('Just now', name: 'justNow', desc: '', args: []);
  }

  /// `{count, plural, other{{count}y ago}}`
  String yearsAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}y ago',
      name: 'yearsAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, other{{count}mo ago}}`
  String monthsAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}mo ago',
      name: 'monthsAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, other{{count}d ago}}`
  String daysAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}d ago',
      name: 'daysAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, other{{count}h ago}}`
  String hoursAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}h ago',
      name: 'hoursAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, other{{count}m ago}}`
  String minutesAgoShort(num count) {
    return Intl.plural(
      count,
      other: '${count}m ago',
      name: 'minutesAgoShort',
      desc: '',
      args: [count],
    );
  }

  /// `Access control settings`
  String get accessControlSettings {
    return Intl.message(
      'Access control settings',
      name: 'accessControlSettings',
      desc: '',
      args: [],
    );
  }

  /// `Turn on`
  String get turnOn {
    return Intl.message('Turn on', name: 'turnOn', desc: '', args: []);
  }

  /// `Turn off`
  String get turnOff {
    return Intl.message('Turn off', name: 'turnOff', desc: '', args: []);
  }

  /// `VPN-related configuration change detected`
  String get vpnConfigChangeDetected {
    return Intl.message(
      'VPN-related configuration change detected',
      name: 'vpnConfigChangeDetected',
      desc: '',
      args: [],
    );
  }

  /// `Restart`
  String get restart {
    return Intl.message('Restart', name: 'restart', desc: '', args: []);
  }

  /// `Speed statistics`
  String get speedStatistics {
    return Intl.message(
      'Speed statistics',
      name: 'speedStatistics',
      desc: '',
      args: [],
    );
  }

  /// `This page has changes. Are you sure you want to reset?`
  String get resetPageChangesTip {
    return Intl.message(
      'This page has changes. Are you sure you want to reset?',
      name: 'resetPageChangesTip',
      desc: '',
      args: [],
    );
  }

  /// `Subscription`
  String get profileTypeSubscription {
    return Intl.message(
      'Subscription',
      name: 'profileTypeSubscription',
      desc: '',
      args: [],
    );
  }

  /// `File`
  String get profileTypeFile {
    return Intl.message('File', name: 'profileTypeFile', desc: '', args: []);
  }

  /// `Custom`
  String get profileTypeCustom {
    return Intl.message(
      'Custom',
      name: 'profileTypeCustom',
      desc: '',
      args: [],
    );
  }

  /// `Custom`
  String get customProfile {
    return Intl.message('Custom', name: 'customProfile', desc: '', args: []);
  }

  /// `Custom profile resources`
  String get customProfileResources {
    return Intl.message(
      'Custom profile resources',
      name: 'customProfileResources',
      desc: '',
      args: [],
    );
  }

  /// `Custom profile resources are the proxies, rule providers, filters, and icon sets you add yourself for custom profiles to use.`
  String get customProfileResourcesDesc {
    return Intl.message(
      'Custom profile resources are the proxies, rule providers, filters, and icon sets you add yourself for custom profiles to use.',
      name: 'customProfileResourcesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Unknown network error`
  String get unknownNetworkError {
    return Intl.message(
      'Unknown network error',
      name: 'unknownNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `The request timed out. Check your network or proxy, then try again`
  String get networkTimeoutError {
    return Intl.message(
      'The request timed out. Check your network or proxy, then try again',
      name: 'networkTimeoutError',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't resolve the server address. Check that the URL is correct and DNS is working`
  String get networkHostLookupError {
    return Intl.message(
      'Couldn\'t resolve the server address. Check that the URL is correct and DNS is working',
      name: 'networkHostLookupError',
      desc: '',
      args: [],
    );
  }

  /// `Monochrome icon`
  String get monochromeIcon {
    return Intl.message(
      'Monochrome icon',
      name: 'monochromeIcon',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't connect to the server. Check your network connection or proxy settings`
  String get networkConnectionError {
    return Intl.message(
      'Couldn\'t connect to the server. Check your network connection or proxy settings',
      name: 'networkConnectionError',
      desc: '',
      args: [],
    );
  }

  /// `Secure connection failed. The server's certificate may be invalid, or the connection is being intercepted`
  String get networkTlsError {
    return Intl.message(
      'Secure connection failed. The server\'s certificate may be invalid, or the connection is being intercepted',
      name: 'networkTlsError',
      desc: '',
      args: [],
    );
  }

  /// `The request was cancelled`
  String get networkCancelledError {
    return Intl.message(
      'The request was cancelled',
      name: 'networkCancelledError',
      desc: '',
      args: [],
    );
  }

  /// `The server denied access (HTTP {code}). The link may have expired, or the credentials are wrong`
  String networkAccessDeniedError(Object code) {
    return Intl.message(
      'The server denied access (HTTP $code). The link may have expired, or the credentials are wrong',
      name: 'networkAccessDeniedError',
      desc: '',
      args: [code],
    );
  }

  /// `Nothing was found at this address (HTTP {code}). Check that the URL is correct`
  String networkNotFoundError(Object code) {
    return Intl.message(
      'Nothing was found at this address (HTTP $code). Check that the URL is correct',
      name: 'networkNotFoundError',
      desc: '',
      args: [code],
    );
  }

  /// `Too many requests (HTTP 429). Wait a moment and try again`
  String get networkRateLimitedError {
    return Intl.message(
      'Too many requests (HTTP 429). Wait a moment and try again',
      name: 'networkRateLimitedError',
      desc: '',
      args: [],
    );
  }

  /// `The server ran into a problem (HTTP {code}). Try again later`
  String networkServerError(Object code) {
    return Intl.message(
      'The server ran into a problem (HTTP $code). Try again later',
      name: 'networkServerError',
      desc: '',
      args: [code],
    );
  }

  /// `The server rejected the request (HTTP {code})`
  String networkBadResponseError(Object code) {
    return Intl.message(
      'The server rejected the request (HTTP $code)',
      name: 'networkBadResponseError',
      desc: '',
      args: [code],
    );
  }

  /// `Network request failed: {detail}`
  String networkRequestFailed(Object detail) {
    return Intl.message(
      'Network request failed: $detail',
      name: 'networkRequestFailed',
      desc: '',
      args: [detail],
    );
  }

  /// `Prune cache`
  String get pruneCache {
    return Intl.message('Prune cache', name: 'pruneCache', desc: '', args: []);
  }

  /// `Add profile`
  String get addProfile {
    return Intl.message('Add profile', name: 'addProfile', desc: '', args: []);
  }

  /// `Delay test`
  String get delayTest {
    return Intl.message('Delay test', name: 'delayTest', desc: '', args: []);
  }

  /// `Test every delay`
  String get delayTestAll {
    return Intl.message(
      'Test every delay',
      name: 'delayTestAll',
      desc: '',
      args: [],
    );
  }

  /// `Proxy group is empty`
  String get proxyGroupEmpty {
    return Intl.message(
      'Proxy group is empty',
      name: 'proxyGroupEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to exit the current window?`
  String get confirmExitWindow {
    return Intl.message(
      'Are you sure you want to exit the current window?',
      name: 'confirmExitWindow',
      desc: '',
      args: [],
    );
  }

  /// `Optional`
  String get optional {
    return Intl.message('Optional', name: 'optional', desc: '', args: []);
  }

  /// `Max failures`
  String get maxFailedTimes {
    return Intl.message(
      'Max failures',
      name: 'maxFailedTimes',
      desc: '',
      args: [],
    );
  }

  /// `Test interval`
  String get testInterval {
    return Intl.message(
      'Test interval',
      name: 'testInterval',
      desc: '',
      args: [],
    );
  }

  /// `Exclude filter`
  String get excludeFilter {
    return Intl.message(
      'Exclude filter',
      name: 'excludeFilter',
      desc: '',
      args: [],
    );
  }

  /// `Expected status`
  String get expectedStatus {
    return Intl.message(
      'Expected status',
      name: 'expectedStatus',
      desc: '',
      args: [],
    );
  }

  /// `Strategy`
  String get strategy {
    return Intl.message('Strategy', name: 'strategy', desc: '', args: []);
  }

  /// `Tolerance`
  String get tolerance {
    return Intl.message('Tolerance', name: 'tolerance', desc: '', args: []);
  }

  /// `Enter the proxy group name`
  String get inputProxyGroupName {
    return Intl.message(
      'Enter the proxy group name',
      name: 'inputProxyGroupName',
      desc: '',
      args: [],
    );
  }

  /// `Helper service unavailable; TUN mode cannot be enabled. Reinstall FlClashX to restore it.`
  String get helperCorruptTip {
    return Intl.message(
      'Helper service unavailable; TUN mode cannot be enabled. Reinstall FlClashX to restore it.',
      name: 'helperCorruptTip',
      desc: '',
      args: [],
    );
  }

  /// `TUN could not be authorized, so it was turned off.`
  String get tunAuthorizationFailed {
    return Intl.message(
      'TUN could not be authorized, so it was turned off.',
      name: 'tunAuthorizationFailed',
      desc: '',
      args: [],
    );
  }

  /// `TUN could not start, so it was turned off.`
  String get tunStartFailed {
    return Intl.message(
      'TUN could not start, so it was turned off.',
      name: 'tunStartFailed',
      desc: '',
      args: [],
    );
  }

  /// `Enter your password for sudo`
  String get sudoPasswordTitle {
    return Intl.message(
      'Enter your password for sudo',
      name: 'sudoPasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Windows refused to run FlClashCore.exe (error {code}). An app control policy such as Smart App Control or AppLocker blocks unsigned programs; allow FlClashX in that policy or turn it off, then try again.`
  String coreBlockedByPolicyTip(Object code) {
    return Intl.message(
      'Windows refused to run FlClashCore.exe (error $code). An app control policy such as Smart App Control or AppLocker blocks unsigned programs; allow FlClashX in that policy or turn it off, then try again.',
      name: 'coreBlockedByPolicyTip',
      desc: '',
      args: [code],
    );
  }

  /// `Windows Smart App Control blocked FlClashCore.exe because it is not signed. Open Windows Security → App & browser control → Smart App Control settings, choose Off, then start FlClashX again. Smart App Control cannot be turned back on without reinstalling Windows.`
  String get coreBlockedBySmartAppControlTip {
    return Intl.message(
      'Windows Smart App Control blocked FlClashCore.exe because it is not signed. Open Windows Security → App & browser control → Smart App Control settings, choose Off, then start FlClashX again. Smart App Control cannot be turned back on without reinstalling Windows.',
      name: 'coreBlockedBySmartAppControlTip',
      desc: '',
      args: [],
    );
  }

  /// `Hide from list`
  String get hideFromList {
    return Intl.message(
      'Hide from list',
      name: 'hideFromList',
      desc: '',
      args: [],
    );
  }

  /// `Test when used`
  String get testWhenUsed {
    return Intl.message(
      'Test when used',
      name: 'testWhenUsed',
      desc: '',
      args: [],
    );
  }

  /// `Disable UDP`
  String get disableUDP {
    return Intl.message('Disable UDP', name: 'disableUDP', desc: '', args: []);
  }

  /// `Are you sure you want to delete this proxy group?`
  String get confirmDeleteProxyGroup {
    return Intl.message(
      'Are you sure you want to delete this proxy group?',
      name: 'confirmDeleteProxyGroup',
      desc: '',
      args: [],
    );
  }

  /// `Rule is empty`
  String get ruleEmpty {
    return Intl.message('Rule is empty', name: 'ruleEmpty', desc: '', args: []);
  }

  /// `Enter the rule content`
  String get inputRuleContent {
    return Intl.message(
      'Enter the rule content',
      name: 'inputRuleContent',
      desc: '',
      args: [],
    );
  }

  /// `Rule set`
  String get ruleSet {
    return Intl.message('Rule set', name: 'ruleSet', desc: '', args: []);
  }

  /// `Please select a rule set`
  String get selectRuleSet {
    return Intl.message(
      'Please select a rule set',
      name: 'selectRuleSet',
      desc: '',
      args: [],
    );
  }

  /// `Split strategy`
  String get splitStrategy {
    return Intl.message(
      'Split strategy',
      name: 'splitStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Please select a split strategy`
  String get selectSplitStrategy {
    return Intl.message(
      'Please select a split strategy',
      name: 'selectSplitStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Don't resolve hostname`
  String get noResolveHostname {
    return Intl.message(
      'Don\'t resolve hostname',
      name: 'noResolveHostname',
      desc: '',
      args: [],
    );
  }

  /// `Match source IP`
  String get matchSourceIp {
    return Intl.message(
      'Match source IP',
      name: 'matchSourceIp',
      desc: '',
      args: [],
    );
  }

  /// `Basic info`
  String get basicInfo {
    return Intl.message('Basic info', name: 'basicInfo', desc: '', args: []);
  }

  /// `Additional parameters`
  String get additionalParameters {
    return Intl.message(
      'Additional parameters',
      name: 'additionalParameters',
      desc: '',
      args: [],
    );
  }

  /// `Proxy type`
  String get proxyType {
    return Intl.message('Proxy type', name: 'proxyType', desc: '', args: []);
  }

  /// `Basic strategies`
  String get basicStrategy {
    return Intl.message(
      'Basic strategies',
      name: 'basicStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Edit proxy`
  String get editProxy {
    return Intl.message('Edit proxy', name: 'editProxy', desc: '', args: []);
  }

  /// `Add nodes`
  String get addNodes {
    return Intl.message('Add nodes', name: 'addNodes', desc: '', args: []);
  }

  /// `Add proxy group`
  String get addProxyGroup {
    return Intl.message(
      'Add proxy group',
      name: 'addProxyGroup',
      desc: '',
      args: [],
    );
  }

  /// `Edit proxy group`
  String get editProxyGroup {
    return Intl.message(
      'Edit proxy group',
      name: 'editProxyGroup',
      desc: '',
      args: [],
    );
  }

  /// `Icon URL`
  String get iconUrl {
    return Intl.message('Icon URL', name: 'iconUrl', desc: '', args: []);
  }

  /// `Custom`
  String get custom {
    return Intl.message('Custom', name: 'custom', desc: '', args: []);
  }

  /// `Match the full domain`
  String get ruleActionDomainDesc {
    return Intl.message(
      'Match the full domain',
      name: 'ruleActionDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a domain suffix`
  String get ruleActionDomainSuffixDesc {
    return Intl.message(
      'Match a domain suffix',
      name: 'ruleActionDomainSuffixDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a domain keyword`
  String get ruleActionDomainKeywordDesc {
    return Intl.message(
      'Match a domain keyword',
      name: 'ruleActionDomainKeywordDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a domain regex`
  String get ruleActionDomainRegexDesc {
    return Intl.message(
      'Match a domain regex',
      name: 'ruleActionDomainRegexDesc',
      desc: '',
      args: [],
    );
  }

  /// `Wildcard match; only * and ? are supported`
  String get ruleActionDomainWildcardDesc {
    return Intl.message(
      'Wildcard match; only * and ? are supported',
      name: 'ruleActionDomainWildcardDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match domains in Geosite`
  String get ruleActionGeositeDesc {
    return Intl.message(
      'Match domains in Geosite',
      name: 'ruleActionGeositeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match an IP address range`
  String get ruleActionIpCidrDesc {
    return Intl.message(
      'Match an IP address range',
      name: 'ruleActionIpCidrDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match an IP address range; IP-CIDR6 is just an alias`
  String get ruleActionIpCidr6Desc {
    return Intl.message(
      'Match an IP address range; IP-CIDR6 is just an alias',
      name: 'ruleActionIpCidr6Desc',
      desc: '',
      args: [],
    );
  }

  /// `Match an IP suffix range`
  String get ruleActionIpSuffixDesc {
    return Intl.message(
      'Match an IP suffix range',
      name: 'ruleActionIpSuffixDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the IP's ASN`
  String get ruleActionIpAsnDesc {
    return Intl.message(
      'Match the IP\'s ASN',
      name: 'ruleActionIpAsnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the IP's country code`
  String get ruleActionGeoipDesc {
    return Intl.message(
      'Match the IP\'s country code',
      name: 'ruleActionGeoipDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the source IP's country code`
  String get ruleActionSrcGeoipDesc {
    return Intl.message(
      'Match the source IP\'s country code',
      name: 'ruleActionSrcGeoipDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the source IP's ASN`
  String get ruleActionSrcIpAsnDesc {
    return Intl.message(
      'Match the source IP\'s ASN',
      name: 'ruleActionSrcIpAsnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a source IP address range`
  String get ruleActionSrcIpCidrDesc {
    return Intl.message(
      'Match a source IP address range',
      name: 'ruleActionSrcIpCidrDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match a source IP suffix range`
  String get ruleActionSrcIpSuffixDesc {
    return Intl.message(
      'Match a source IP suffix range',
      name: 'ruleActionSrcIpSuffixDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the destination port range`
  String get ruleActionDstPortDesc {
    return Intl.message(
      'Match the destination port range',
      name: 'ruleActionDstPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the source port range`
  String get ruleActionSrcPortDesc {
    return Intl.message(
      'Match the source port range',
      name: 'ruleActionSrcPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the inbound port`
  String get ruleActionInPortDesc {
    return Intl.message(
      'Match the inbound port',
      name: 'ruleActionInPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the inbound type`
  String get ruleActionInTypeDesc {
    return Intl.message(
      'Match the inbound type',
      name: 'ruleActionInTypeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the inbound username; separate multiple usernames with /`
  String get ruleActionInUserDesc {
    return Intl.message(
      'Match the inbound username; separate multiple usernames with /',
      name: 'ruleActionInUserDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the inbound name`
  String get ruleActionInNameDesc {
    return Intl.message(
      'Match the inbound name',
      name: 'ruleActionInNameDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the rematch name; separate multiple names with /`
  String get ruleActionRematchNameDesc {
    return Intl.message(
      'Match the rematch name; separate multiple names with /',
      name: 'ruleActionRematchNameDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by the full process path`
  String get ruleActionProcessPathDesc {
    return Intl.message(
      'Match by the full process path',
      name: 'ruleActionProcessPathDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process path regex`
  String get ruleActionProcessPathRegexDesc {
    return Intl.message(
      'Match by process path regex',
      name: 'ruleActionProcessPathRegexDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process path wildcard; only * and ? are supported`
  String get ruleActionProcessPathWildcardDesc {
    return Intl.message(
      'Match by process path wildcard; only * and ? are supported',
      name: 'ruleActionProcessPathWildcardDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process name; matches the package name on Android`
  String get ruleActionProcessNameDesc {
    return Intl.message(
      'Match by process name; matches the package name on Android',
      name: 'ruleActionProcessNameDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process name regex; matches the package name on Android`
  String get ruleActionProcessNameRegexDesc {
    return Intl.message(
      'Match by process name regex; matches the package name on Android',
      name: 'ruleActionProcessNameRegexDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match by process name wildcard; only * and ? are supported`
  String get ruleActionProcessNameWildcardDesc {
    return Intl.message(
      'Match by process name wildcard; only * and ? are supported',
      name: 'ruleActionProcessNameWildcardDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the Linux user ID`
  String get ruleActionUidDesc {
    return Intl.message(
      'Match the Linux user ID',
      name: 'ruleActionUidDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match TCP or UDP`
  String get ruleActionNetworkDesc {
    return Intl.message(
      'Match TCP or UDP',
      name: 'ruleActionNetworkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match the DSCP mark (tproxy UDP inbound only)`
  String get ruleActionDscpDesc {
    return Intl.message(
      'Match the DSCP mark (tproxy UDP inbound only)',
      name: 'ruleActionDscpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Reference a rule set; requires rule-providers`
  String get ruleActionRuleSetDesc {
    return Intl.message(
      'Reference a rule set; requires rule-providers',
      name: 'ruleActionRuleSetDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logical rule AND`
  String get ruleActionAndDesc {
    return Intl.message(
      'Logical rule AND',
      name: 'ruleActionAndDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logical rule OR`
  String get ruleActionOrDesc {
    return Intl.message(
      'Logical rule OR',
      name: 'ruleActionOrDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logical rule NOT`
  String get ruleActionNotDesc {
    return Intl.message(
      'Logical rule NOT',
      name: 'ruleActionNotDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match into a sub-rule; mind the parentheses`
  String get ruleActionSubRuleDesc {
    return Intl.message(
      'Match into a sub-rule; mind the parentheses',
      name: 'ruleActionSubRuleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match all requests, no conditions needed`
  String get ruleActionMatchDesc {
    return Intl.message(
      'Match all requests, no conditions needed',
      name: 'ruleActionMatchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Content cannot be empty`
  String get contentNotEmpty {
    return Intl.message(
      'Content cannot be empty',
      name: 'contentNotEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Split strategy cannot be empty`
  String get splitStrategyNotEmpty {
    return Intl.message(
      'Split strategy cannot be empty',
      name: 'splitStrategyNotEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get timeout {
    return Intl.message('Timeout', name: 'timeout', desc: '', args: []);
  }

  /// `Failed`
  String get delayFailed {
    return Intl.message('Failed', name: 'delayFailed', desc: '', args: []);
  }

  /// `{subRule} is an invalid SUB_RULE`
  String invalidSubRule(Object subRule) {
    return Intl.message(
      '$subRule is an invalid SUB_RULE',
      name: 'invalidSubRule',
      desc: '',
      args: [subRule],
    );
  }

  /// `{target} is an invalid policy`
  String invalidPolicy(Object target) {
    return Intl.message(
      '$target is an invalid policy',
      name: 'invalidPolicy',
      desc: '',
      args: [target],
    );
  }

  /// `{providerName} is an invalid proxy provider`
  String invalidProxyProvider(Object providerName) {
    return Intl.message(
      '$providerName is an invalid proxy provider',
      name: 'invalidProxyProvider',
      desc: '',
      args: [providerName],
    );
  }

  /// `{ruleSet} is an invalid rule set`
  String invalidRuleSet(Object ruleSet) {
    return Intl.message(
      '$ruleSet is an invalid rule set',
      name: 'invalidRuleSet',
      desc: '',
      args: [ruleSet],
    );
  }

  /// `Only tcp or udp is supported`
  String get invalidNetworkContent {
    return Intl.message(
      'Only tcp or udp is supported',
      name: 'invalidNetworkContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter numbers or ranges such as 80 or 8000-9000, separated by /`
  String get invalidRangeContent {
    return Intl.message(
      'Enter numbers or ranges such as 80 or 8000-9000, separated by /',
      name: 'invalidRangeContent',
      desc: '',
      args: [],
    );
  }

  /// `A DSCP mark cannot exceed 63`
  String get invalidDscpContent {
    return Intl.message(
      'A DSCP mark cannot exceed 63',
      name: 'invalidDscpContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter an IP range in CIDR form such as 192.168.0.0/16`
  String get invalidCidrContent {
    return Intl.message(
      'Enter an IP range in CIDR form such as 192.168.0.0/16',
      name: 'invalidCidrContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter a port or a range such as 443 or 8000-9000`
  String get invalidPortRangeContent {
    return Intl.message(
      'Enter a port or a range such as 443 or 8000-9000',
      name: 'invalidPortRangeContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter a domain or an IP address`
  String get invalidHostContent {
    return Intl.message(
      'Enter a domain or an IP address',
      name: 'invalidHostContent',
      desc: '',
      args: [],
    );
  }

  /// `Enter an address and port such as 0.0.0.0:1053`
  String get invalidListenContent {
    return Intl.message(
      'Enter an address and port such as 0.0.0.0:1053',
      name: 'invalidListenContent',
      desc: '',
      args: [],
    );
  }

  /// `{proxyName} is an invalid proxy`
  String invalidProxy(Object proxyName) {
    return Intl.message(
      '$proxyName is an invalid proxy',
      name: 'invalidProxy',
      desc: '',
      args: [proxyName],
    );
  }

  /// `Location permission required`
  String get locationPermissionRequired {
    return Intl.message(
      'Location permission required',
      name: 'locationPermissionRequired',
      desc: '',
      args: [],
    );
  }

  /// `1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check {appName} in the list\n\nWhen you are done, return to the app to continue. Thank you for your cooperation.`
  String locationPermissionGuide(Object appName) {
    return Intl.message(
      '1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check $appName in the list\n\nWhen you are done, return to the app to continue. Thank you for your cooperation.',
      name: 'locationPermissionGuide',
      desc: '',
      args: [appName],
    );
  }

  /// `Prerequisites`
  String get prerequisites {
    return Intl.message(
      'Prerequisites',
      name: 'prerequisites',
      desc: '',
      args: [],
    );
  }

  /// `Ignore battery optimization`
  String get ignoreBatteryOptimization {
    return Intl.message(
      'Ignore battery optimization',
      name: 'ignoreBatteryOptimization',
      desc: '',
      args: [],
    );
  }

  /// `Ignore battery optimization keeps the app running in the background.`
  String get batteryOptimizationDesc {
    return Intl.message(
      'Ignore battery optimization keeps the app running in the background.',
      name: 'batteryOptimizationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Location permission`
  String get locationPermission {
    return Intl.message(
      'Location permission',
      name: 'locationPermission',
      desc: '',
      args: [],
    );
  }

  /// `The system requires location permission to read the Wi-Fi name. On Android choose "Allow all the time", otherwise the Wi-Fi name cannot be read while the app is in the background.`
  String get locationPermissionDesc {
    return Intl.message(
      'The system requires location permission to read the Wi-Fi name. On Android choose "Allow all the time", otherwise the Wi-Fi name cannot be read while the app is in the background.',
      name: 'locationPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exclude SSIDs`
  String get excludeSsids {
    return Intl.message(
      'Exclude SSIDs',
      name: 'excludeSsids',
      desc: '',
      args: [],
    );
  }

  /// `When connected to Wi-Fi with an excluded SSID, the app's running state switches automatically.`
  String get excludeSsidsDesc {
    return Intl.message(
      'When connected to Wi-Fi with an excluded SSID, the app\'s running state switches automatically.',
      name: 'excludeSsidsDesc',
      desc: '',
      args: [],
    );
  }

  /// `SSIDs are empty`
  String get ssidsEmpty {
    return Intl.message(
      'SSIDs are empty',
      name: 'ssidsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `On demand`
  String get onDemand {
    return Intl.message('On demand', name: 'onDemand', desc: '', args: []);
  }

  /// `On demand pauses the proxy on excluded Wi-Fi.`
  String get onDemandDesc {
    return Intl.message(
      'On demand pauses the proxy on excluded Wi-Fi.',
      name: 'onDemandDesc',
      desc: '',
      args: [],
    );
  }

  /// `Location permission was denied, so the current Wi-Fi name cannot be read. Please enable location permission manually in system settings.`
  String get locationPermissionDeniedMessage {
    return Intl.message(
      'Location permission was denied, so the current Wi-Fi name cannot be read. Please enable location permission manually in system settings.',
      name: 'locationPermissionDeniedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Add SSID`
  String get addSsid {
    return Intl.message('Add SSID', name: 'addSsid', desc: '', args: []);
  }

  /// `Edit SSID`
  String get editSsid {
    return Intl.message('Edit SSID', name: 'editSsid', desc: '', args: []);
  }

  /// `Authorized`
  String get authorized {
    return Intl.message('Authorized', name: 'authorized', desc: '', args: []);
  }

  /// `Tap to authorize`
  String get tapToAuthorize {
    return Intl.message(
      'Tap to authorize',
      name: 'tapToAuthorize',
      desc: '',
      args: [],
    );
  }

  /// `Suspended…`
  String get suspended {
    return Intl.message('Suspended…', name: 'suspended', desc: '', args: []);
  }

  /// `Auto-update interval`
  String get resourceUpdateInterval {
    return Intl.message(
      'Auto-update interval',
      name: 'resourceUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `The auto-update interval must be greater than 0`
  String get resourceUpdateIntervalTip {
    return Intl.message(
      'The auto-update interval must be greater than 0',
      name: 'resourceUpdateIntervalTip',
      desc: '',
      args: [],
    );
  }

  /// `hours`
  String get hours {
    return Intl.message('hours', name: 'hours', desc: '', args: []);
  }

  /// `minutes`
  String get minutes {
    return Intl.message('minutes', name: 'minutes', desc: '', args: []);
  }

  /// `Geo`
  String get geoResources {
    return Intl.message('Geo', name: 'geoResources', desc: '', args: []);
  }

  /// `{name} is already up to date`
  String geoSkipped(Object name) {
    return Intl.message(
      '$name is already up to date',
      name: 'geoSkipped',
      desc: '',
      args: [name],
    );
  }

  /// `{name} updated`
  String geoUpdated(Object name) {
    return Intl.message(
      '$name updated',
      name: 'geoUpdated',
      desc: '',
      args: [name],
    );
  }

  /// `{count, plural, =1{1 second} other{{count} seconds}}`
  String secondsCount(num count) {
    return Intl.plural(
      count,
      one: '1 second',
      other: '$count seconds',
      name: 'secondsCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 proxy} other{{label} proxies}}`
  String proxiesCount(num count, Object label) {
    return Intl.plural(
      count,
      one: '1 proxy',
      other: '$label proxies',
      name: 'proxiesCount',
      desc: '',
      args: [count, label],
    );
  }

  /// `{count, plural, =1{1 rule} other{{label} rules}}`
  String rulesCount(num count, Object label) {
    return Intl.plural(
      count,
      one: '1 rule',
      other: '$label rules',
      name: 'rulesCount',
      desc: '',
      args: [count, label],
    );
  }

  /// `{count, plural, =1{1 proxy group} other{{label} proxy groups}}`
  String proxyGroupsCount(num count, Object label) {
    return Intl.plural(
      count,
      one: '1 proxy group',
      other: '$label proxy groups',
      name: 'proxyGroupsCount',
      desc: '',
      args: [count, label],
    );
  }

  /// `Breaking changes`
  String get changelogBreaking {
    return Intl.message(
      'Breaking changes',
      name: 'changelogBreaking',
      desc: '',
      args: [],
    );
  }

  /// `New features`
  String get changelogFeatures {
    return Intl.message(
      'New features',
      name: 'changelogFeatures',
      desc: '',
      args: [],
    );
  }

  /// `Bug fixes`
  String get changelogFixes {
    return Intl.message(
      'Bug fixes',
      name: 'changelogFixes',
      desc: '',
      args: [],
    );
  }

  /// `Performance`
  String get changelogPerformance {
    return Intl.message(
      'Performance',
      name: 'changelogPerformance',
      desc: '',
      args: [],
    );
  }

  /// `Reverts`
  String get changelogReverts {
    return Intl.message(
      'Reverts',
      name: 'changelogReverts',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Back`
  String get back {
    return Intl.message('Back', name: 'back', desc: '', args: []);
  }

  /// `Minimize`
  String get minimize {
    return Intl.message('Minimize', name: 'minimize', desc: '', args: []);
  }

  /// `Maximize`
  String get maximize {
    return Intl.message('Maximize', name: 'maximize', desc: '', args: []);
  }

  /// `Restore down`
  String get unmaximize {
    return Intl.message('Restore down', name: 'unmaximize', desc: '', args: []);
  }

  /// `Pin window`
  String get pinWindow {
    return Intl.message('Pin window', name: 'pinWindow', desc: '', args: []);
  }

  /// `Unpin window`
  String get unpinWindow {
    return Intl.message(
      'Unpin window',
      name: 'unpinWindow',
      desc: '',
      args: [],
    );
  }

  /// `Exit full screen`
  String get exitFullScreen {
    return Intl.message(
      'Exit full screen',
      name: 'exitFullScreen',
      desc: '',
      args: [],
    );
  }

  /// `Flashlight`
  String get torch {
    return Intl.message('Flashlight', name: 'torch', desc: '', args: []);
  }

  /// `Choose from album`
  String get pickFromAlbum {
    return Intl.message(
      'Choose from album',
      name: 'pickFromAlbum',
      desc: '',
      args: [],
    );
  }

  /// `Block connection`
  String get blockConnection {
    return Intl.message(
      'Block connection',
      name: 'blockConnection',
      desc: '',
      args: [],
    );
  }

  /// `Close connections`
  String get closeConnections {
    return Intl.message(
      'Close connections',
      name: 'closeConnections',
      desc: '',
      args: [],
    );
  }

  /// `Scroll to selected`
  String get scrollToSelected {
    return Intl.message(
      'Scroll to selected',
      name: 'scrollToSelected',
      desc: '',
      args: [],
    );
  }

  /// `Expand all groups`
  String get unfoldAllGroups {
    return Intl.message(
      'Expand all groups',
      name: 'unfoldAllGroups',
      desc: '',
      args: [],
    );
  }

  /// `Collapse all groups`
  String get foldAllGroups {
    return Intl.message(
      'Collapse all groups',
      name: 'foldAllGroups',
      desc: '',
      args: [],
    );
  }

  /// `Expand`
  String get showMore {
    return Intl.message('Expand', name: 'showMore', desc: '', args: []);
  }

  /// `Collapse`
  String get showLess {
    return Intl.message('Collapse', name: 'showLess', desc: '', args: []);
  }

  /// `Previous match`
  String get previousMatch {
    return Intl.message(
      'Previous match',
      name: 'previousMatch',
      desc: '',
      args: [],
    );
  }

  /// `Next match`
  String get nextMatch {
    return Intl.message('Next match', name: 'nextMatch', desc: '', args: []);
  }

  /// `Clear search`
  String get clearSearch {
    return Intl.message(
      'Clear search',
      name: 'clearSearch',
      desc: '',
      args: [],
    );
  }

  /// `No matching results`
  String get noSearchResults {
    return Intl.message(
      'No matching results',
      name: 'noSearchResults',
      desc: '',
      args: [],
    );
  }

  /// `Show password`
  String get showPassword {
    return Intl.message(
      'Show password',
      name: 'showPassword',
      desc: '',
      args: [],
    );
  }

  /// `Hide password`
  String get hidePassword {
    return Intl.message(
      'Hide password',
      name: 'hidePassword',
      desc: '',
      args: [],
    );
  }

  /// `Authorize`
  String get authorize {
    return Intl.message('Authorize', name: 'authorize', desc: '', args: []);
  }

  /// `App list permission required`
  String get installedAppsPermissionRequired {
    return Intl.message(
      'App list permission required',
      name: 'installedAppsPermissionRequired',
      desc: '',
      args: [],
    );
  }

  /// `This system hides the installed app list until the permission is granted. Authorize it to configure the per-app proxy.`
  String get installedAppsPermissionDesc {
    return Intl.message(
      'This system hides the installed app list until the permission is granted. Authorize it to configure the per-app proxy.',
      name: 'installedAppsPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `The app list permission was denied, so installed apps cannot be listed. Please grant it manually in system settings.`
  String get installedAppsPermissionDeniedMessage {
    return Intl.message(
      'The app list permission was denied, so installed apps cannot be listed. Please grant it manually in system settings.',
      name: 'installedAppsPermissionDeniedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Outbound IP`
  String get outboundIp {
    return Intl.message('Outbound IP', name: 'outboundIp', desc: '', args: []);
  }

  /// `IP address`
  String get ipAddress {
    return Intl.message('IP address', name: 'ipAddress', desc: '', args: []);
  }

  /// `Level`
  String get ipQualityLevel {
    return Intl.message('Level', name: 'ipQualityLevel', desc: '', args: []);
  }

  /// `Good`
  String get ipQualityGood {
    return Intl.message('Good', name: 'ipQualityGood', desc: '', args: []);
  }

  /// `Normal`
  String get ipQualityNormal {
    return Intl.message('Normal', name: 'ipQualityNormal', desc: '', args: []);
  }

  /// `Risky`
  String get ipQualityRisky {
    return Intl.message('Risky', name: 'ipQualityRisky', desc: '', args: []);
  }

  /// `Type`
  String get ipType {
    return Intl.message('Type', name: 'ipType', desc: '', args: []);
  }

  /// `Residential`
  String get ipTypeResidential {
    return Intl.message(
      'Residential',
      name: 'ipTypeResidential',
      desc: '',
      args: [],
    );
  }

  /// `Mobile network`
  String get ipTypeMobile {
    return Intl.message(
      'Mobile network',
      name: 'ipTypeMobile',
      desc: '',
      args: [],
    );
  }

  /// `Business`
  String get ipTypeBusiness {
    return Intl.message('Business', name: 'ipTypeBusiness', desc: '', args: []);
  }

  /// `Data center`
  String get ipTypeHosting {
    return Intl.message(
      'Data center',
      name: 'ipTypeHosting',
      desc: '',
      args: [],
    );
  }

  /// `Flags`
  String get ipFlags {
    return Intl.message('Flags', name: 'ipFlags', desc: '', args: []);
  }

  /// `Proxy`
  String get ipFlagProxy {
    return Intl.message('Proxy', name: 'ipFlagProxy', desc: '', args: []);
  }

  /// `VPN`
  String get ipFlagVpn {
    return Intl.message('VPN', name: 'ipFlagVpn', desc: '', args: []);
  }

  /// `Tor`
  String get ipFlagTor {
    return Intl.message('Tor', name: 'ipFlagTor', desc: '', args: []);
  }

  /// `Abuse history`
  String get ipFlagAbuser {
    return Intl.message(
      'Abuse history',
      name: 'ipFlagAbuser',
      desc: '',
      args: [],
    );
  }

  /// `Organization`
  String get ipOrganization {
    return Intl.message(
      'Organization',
      name: 'ipOrganization',
      desc: '',
      args: [],
    );
  }

  /// `ASN`
  String get ipAsn {
    return Intl.message('ASN', name: 'ipAsn', desc: '', args: []);
  }

  /// `Sources`
  String get ipQualitySources {
    return Intl.message(
      'Sources',
      name: 'ipQualitySources',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't determine the IP type`
  String get ipQualityFailed {
    return Intl.message(
      'Couldn\'t determine the IP type',
      name: 'ipQualityFailed',
      desc: '',
      args: [],
    );
  }

  /// `Check again`
  String get ipQualityRetry {
    return Intl.message(
      'Check again',
      name: 'ipQualityRetry',
      desc: '',
      args: [],
    );
  }

  /// `No type`
  String get ipSourceNoType {
    return Intl.message('No type', name: 'ipSourceNoType', desc: '', args: []);
  }

  /// `Rate limited`
  String get ipSourceRateLimited {
    return Intl.message(
      'Rate limited',
      name: 'ipSourceRateLimited',
      desc: '',
      args: [],
    );
  }

  /// `Different outbound IP`
  String get ipSourceIpMismatch {
    return Intl.message(
      'Different outbound IP',
      name: 'ipSourceIpMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Hide IP`
  String get hideIp {
    return Intl.message('Hide IP', name: 'hideIp', desc: '', args: []);
  }

  /// `Leaves the outbound IP off the dashboard and the service checks.`
  String get hideIpDesc {
    return Intl.message(
      'Leaves the outbound IP off the dashboard and the service checks.',
      name: 'hideIpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Editor unavailable`
  String get editorUnavailable {
    return Intl.message(
      'Editor unavailable',
      name: 'editorUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Replace`
  String get replace {
    return Intl.message('Replace', name: 'replace', desc: '', args: []);
  }

  /// `Replace all`
  String get replaceAll {
    return Intl.message('Replace all', name: 'replaceAll', desc: '', args: []);
  }

  /// `Camera permission required`
  String get cameraPermissionRequired {
    return Intl.message(
      'Camera permission required',
      name: 'cameraPermissionRequired',
      desc: '',
      args: [],
    );
  }

  /// `Allow camera access in system settings to scan QR codes, or choose a QR code image from the album.`
  String get cameraPermissionDesc {
    return Intl.message(
      'Allow camera access in system settings to scan QR codes, or choose a QR code image from the album.',
      name: 'cameraPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Camera unavailable`
  String get cameraUnavailable {
    return Intl.message(
      'Camera unavailable',
      name: 'cameraUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `This QR code doesn't contain a profile link`
  String get invalidProfileQrcode {
    return Intl.message(
      'This QR code doesn\'t contain a profile link',
      name: 'invalidProfileQrcode',
      desc: '',
      args: [],
    );
  }

  /// `DNS queries`
  String get dnsQueries {
    return Intl.message('DNS queries', name: 'dnsQueries', desc: '', args: []);
  }

  /// `Record type`
  String get recordType {
    return Intl.message('Record type', name: 'recordType', desc: '', args: []);
  }

  /// `Answers`
  String get answers {
    return Intl.message('Answers', name: 'answers', desc: '', args: []);
  }

  /// `Response code`
  String get responseCode {
    return Intl.message(
      'Response code',
      name: 'responseCode',
      desc: '',
      args: [],
    );
  }

  /// `Error`
  String get error {
    return Intl.message('Error', name: 'error', desc: '', args: []);
  }

  /// `Initiator`
  String get initiator {
    return Intl.message('Initiator', name: 'initiator', desc: '', args: []);
  }

  /// `Cache`
  String get cache {
    return Intl.message('Cache', name: 'cache', desc: '', args: []);
  }

  /// `Yes`
  String get yes {
    return Intl.message('Yes', name: 'yes', desc: '', args: []);
  }

  /// `No`
  String get no {
    return Intl.message('No', name: 'no', desc: '', args: []);
  }

  /// `This external resource is not a text file`
  String get nonTextProviderFile {
    return Intl.message(
      'This external resource is not a text file',
      name: 'nonTextProviderFile',
      desc: '',
      args: [],
    );
  }

  /// `Add proxy`
  String get addCustomProxy {
    return Intl.message(
      'Add proxy',
      name: 'addCustomProxy',
      desc: '',
      args: [],
    );
  }

  /// `The configuration must be a YAML mapping with a name and a type`
  String get definitionNotMap {
    return Intl.message(
      'The configuration must be a YAML mapping with a name and a type',
      name: 'definitionNotMap',
      desc: '',
      args: [],
    );
  }

  /// `The rule must start with a supported type, such as DOMAIN,example.com,DIRECT`
  String get ruleTextInvalid {
    return Intl.message(
      'The rule must start with a supported type, such as DOMAIN,example.com,DIRECT',
      name: 'ruleTextInvalid',
      desc: '',
      args: [],
    );
  }

  /// `The rules must be a YAML list with one rule per item, such as - DOMAIN,example.com,DIRECT`
  String get ruleListInvalid {
    return Intl.message(
      'The rules must be a YAML list with one rule per item, such as - DOMAIN,example.com,DIRECT',
      name: 'ruleListInvalid',
      desc: '',
      args: [],
    );
  }

  /// `No proxy could be read from the links`
  String get shareLinksInvalid {
    return Intl.message(
      'No proxy could be read from the links',
      name: 'shareLinksInvalid',
      desc: '',
      args: [],
    );
  }

  /// `No proxy could be read from {link}`
  String shareLinkUnreadable(Object link) {
    return Intl.message(
      'No proxy could be read from $link',
      name: 'shareLinkUnreadable',
      desc: '',
      args: [link],
    );
  }

  /// `{name} and others ({count} proxies)`
  String proxiesProfileLabel(Object name, Object count) {
    return Intl.message(
      '$name and others ($count proxies)',
      name: 'proxiesProfileLabel',
      desc: '',
      args: [name, count],
    );
  }

  /// `Enter one link here; edit several from the quick edit of the list`
  String get singleShareLinkOnly {
    return Intl.message(
      'Enter one link here; edit several from the quick edit of the list',
      name: 'singleShareLinkOnly',
      desc: '',
      args: [],
    );
  }

  /// `Username`
  String get username {
    return Intl.message('Username', name: 'username', desc: '', args: []);
  }

  /// `Empty fallback`
  String get emptyFallback {
    return Intl.message(
      'Empty fallback',
      name: 'emptyFallback',
      desc: '',
      args: [],
    );
  }

  /// `Default selection`
  String get defaultSelected {
    return Intl.message(
      'Default selection',
      name: 'defaultSelected',
      desc: '',
      args: [],
    );
  }

  /// `Hash by inbound user`
  String get hashByInUser {
    return Intl.message(
      'Hash by inbound user',
      name: 'hashByInUser',
      desc: '',
      args: [],
    );
  }

  /// `No local proxies`
  String get appProxiesEmpty {
    return Intl.message(
      'No local proxies',
      name: 'appProxiesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Nodes`
  String get nodes {
    return Intl.message('Nodes', name: 'nodes', desc: '', args: []);
  }

  /// `Local proxies`
  String get localProxies {
    return Intl.message(
      'Local proxies',
      name: 'localProxies',
      desc: '',
      args: [],
    );
  }

  /// `The name is empty`
  String get customIssueEmptyName {
    return Intl.message(
      'The name is empty',
      name: 'customIssueEmptyName',
      desc: '',
      args: [],
    );
  }

  /// `{name} is a built-in policy name and cannot be used here`
  String customIssueReservedName(Object name) {
    return Intl.message(
      '$name is a built-in policy name and cannot be used here',
      name: 'customIssueReservedName',
      desc: '',
      args: [name],
    );
  }

  /// `The name {name} is already used by another proxy or proxy group`
  String customIssueDuplicateName(Object name) {
    return Intl.message(
      'The name $name is already used by another proxy or proxy group',
      name: 'customIssueDuplicateName',
      desc: '',
      args: [name],
    );
  }

  /// `The core cannot parse this proxy: {message}`
  String customIssueCoreRejected(Object message) {
    return Intl.message(
      'The core cannot parse this proxy: $message',
      name: 'customIssueCoreRejected',
      desc: '',
      args: [message],
    );
  }

  /// `These proxies or policies do not exist: {names}`
  String customIssueMissingProxies(Object names) {
    return Intl.message(
      'These proxies or policies do not exist: $names',
      name: 'customIssueMissingProxies',
      desc: '',
      args: [names],
    );
  }

  /// `These proxy providers do not exist: {names}`
  String customIssueMissingProviders(Object names) {
    return Intl.message(
      'These proxy providers do not exist: $names',
      name: 'customIssueMissingProviders',
      desc: '',
      args: [names],
    );
  }

  /// `No proxies or proxy providers are selected, so the core rejects this group`
  String get customIssueNoProxySource {
    return Intl.message(
      'No proxies or proxy providers are selected, so the core rejects this group',
      name: 'customIssueNoProxySource',
      desc: '',
      args: [],
    );
  }

  /// `Proxy groups reference each other in a loop: {path}`
  String customIssueGroupLoop(Object path) {
    return Intl.message(
      'Proxy groups reference each other in a loop: $path',
      name: 'customIssueGroupLoop',
      desc: '',
      args: [path],
    );
  }

  /// `The empty fallback must be a proxy, but {name} does not exist or is a proxy group`
  String customIssueInvalidEmptyFallback(Object name) {
    return Intl.message(
      'The empty fallback must be a proxy, but $name does not exist or is a proxy group',
      name: 'customIssueInvalidEmptyFallback',
      desc: '',
      args: [name],
    );
  }

  /// `{name} is not a valid regex: {message}`
  String customIssueInvalidFilter(Object name, Object message) {
    return Intl.message(
      '$name is not a valid regex: $message',
      name: 'customIssueInvalidFilter',
      desc: '',
      args: [name, message],
    );
  }

  /// `The dialer proxy {name} does not exist`
  String customIssueMissingDialer(Object name) {
    return Intl.message(
      'The dialer proxy $name does not exist',
      name: 'customIssueMissingDialer',
      desc: '',
      args: [name],
    );
  }

  /// `{proxy} dials through {target}, which leads back to {proxy}, so the dial loops`
  String customIssueDialerLoop(Object proxy, Object target) {
    return Intl.message(
      '$proxy dials through $target, which leads back to $proxy, so the dial loops',
      name: 'customIssueDialerLoop',
      desc: '',
      args: [proxy, target],
    );
  }

  /// `Dialing through {name} leads back to the proxy that uses it, so the connection was stopped`
  String dialerProxyLoopStopped(Object name) {
    return Intl.message(
      'Dialing through $name leads back to the proxy that uses it, so the connection was stopped',
      name: 'dialerProxyLoopStopped',
      desc: '',
      args: [name],
    );
  }

  /// `{count} items have problems, and applying this profile may fail`
  String customIssuesSummary(Object count) {
    return Intl.message(
      '$count items have problems, and applying this profile may fail',
      name: 'customIssuesSummary',
      desc: '',
      args: [count],
    );
  }

  /// `{label} is still used by {profiles}, which will not work properly once it is deleted. Are you sure you want to delete it?`
  String providerInUse(Object label, Object profiles) {
    return Intl.message(
      '$label is still used by $profiles, which will not work properly once it is deleted. Are you sure you want to delete it?',
      name: 'providerInUse',
      desc: '',
      args: [label, profiles],
    );
  }

  /// `{label} is still named by rules, proxy groups, dialer proxies, DNS or NTP in this profile, which stop working once it is deleted. Are you sure you want to delete it?`
  String proxyGroupInUse(Object label) {
    return Intl.message(
      '$label is still named by rules, proxy groups, dialer proxies, DNS or NTP in this profile, which stop working once it is deleted. Are you sure you want to delete it?',
      name: 'proxyGroupInUse',
      desc: '',
      args: [label],
    );
  }

  /// `These proxies will be deleted: {removed}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?`
  String proxiesRemovedTip(Object removed) {
    return Intl.message(
      'These proxies will be deleted: $removed. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?',
      name: 'proxiesRemovedTip',
      desc: '',
      args: [removed],
    );
  }

  /// `These proxies will be deleted: {removed}. These will be added: {added}. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?`
  String proxiesReplacedTip(Object removed, Object added) {
    return Intl.message(
      'These proxies will be deleted: $removed. These will be added: $added. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?',
      name: 'proxiesReplacedTip',
      desc: '',
      args: [removed, added],
    );
  }

  /// `Size`
  String get fontSize {
    return Intl.message('Size', name: 'fontSize', desc: '', args: []);
  }

  /// `Large`
  String get large {
    return Intl.message('Large', name: 'large', desc: '', args: []);
  }

  /// `Extra large`
  String get extraLarge {
    return Intl.message('Extra large', name: 'extraLarge', desc: '', args: []);
  }

  /// `Switch profile`
  String get switchProfile {
    return Intl.message(
      'Switch profile',
      name: 'switchProfile',
      desc: '',
      args: [],
    );
  }

  /// `Change server`
  String get changeServer {
    return Intl.message(
      'Change server',
      name: 'changeServer',
      desc: '',
      args: [],
    );
  }

  /// `Last updated`
  String get lastUpdated {
    return Intl.message(
      'Last updated',
      name: 'lastUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Filters`
  String get filters {
    return Intl.message('Filters', name: 'filters', desc: '', args: []);
  }

  /// `Label`
  String get label {
    return Intl.message('Label', name: 'label', desc: '', args: []);
  }

  /// `Regex`
  String get regex {
    return Intl.message('Regex', name: 'regex', desc: '', args: []);
  }

  /// `Match case`
  String get matchCase {
    return Intl.message('Match case', name: 'matchCase', desc: '', args: []);
  }

  /// `Icon sets`
  String get iconSets {
    return Intl.message('Icon sets', name: 'iconSets', desc: '', args: []);
  }

  /// `Not a valid icon set`
  String get invalidIconSet {
    return Intl.message(
      'Not a valid icon set',
      name: 'invalidIconSet',
      desc: '',
      args: [],
    );
  }

  /// `Suggested`
  String get recommendedIcons {
    return Intl.message(
      'Suggested',
      name: 'recommendedIcons',
      desc: '',
      args: [],
    );
  }

  /// `Local image`
  String get localImage {
    return Intl.message('Local image', name: 'localImage', desc: '', args: []);
  }

  /// `No icon sets yet. Add them in Custom profile resources → Icon sets`
  String get iconSetsEmptyTip {
    return Intl.message(
      'No icon sets yet. Add them in Custom profile resources → Icon sets',
      name: 'iconSetsEmptyTip',
      desc: '',
      args: [],
    );
  }

  /// `Outbound`
  String get outbound {
    return Intl.message('Outbound', name: 'outbound', desc: '', args: []);
  }

  /// `Strict route`
  String get strictRoute {
    return Intl.message(
      'Strict route',
      name: 'strictRoute',
      desc: '',
      args: [],
    );
  }

  /// `TCP congestion control`
  String get congestionController {
    return Intl.message(
      'TCP congestion control',
      name: 'congestionController',
      desc: '',
      args: [],
    );
  }

  /// `TCP congestion control works only with the mips stack.`
  String get congestionControllerDesc {
    return Intl.message(
      'TCP congestion control works only with the mips stack.',
      name: 'congestionControllerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Route exclude addresses`
  String get routeExcludeAddress {
    return Intl.message(
      'Route exclude addresses',
      name: 'routeExcludeAddress',
      desc: '',
      args: [],
    );
  }

  /// `TCP keep-alive idle`
  String get keepAliveIdle {
    return Intl.message(
      'TCP keep-alive idle',
      name: 'keepAliveIdle',
      desc: '',
      args: [],
    );
  }

  /// `Disable TCP keep-alive`
  String get disableKeepAlive {
    return Intl.message(
      'Disable TCP keep-alive',
      name: 'disableKeepAlive',
      desc: '',
      args: [],
    );
  }

  /// `Routing mark`
  String get routingMark {
    return Intl.message(
      'Routing mark',
      name: 'routingMark',
      desc: '',
      args: [],
    );
  }

  /// `Strict route keeps traffic such as DNS from bypassing TUN, and with IPv6 off it blocks this device's IPv6 connections.`
  String get strictRouteDesc {
    return Intl.message(
      'Strict route keeps traffic such as DNS from bypassing TUN, and with IPv6 off it blocks this device\'s IPv6 connections.',
      name: 'strictRouteDesc',
      desc: '',
      args: [],
    );
  }

  /// `Startup failed`
  String get initFailed {
    return Intl.message(
      'Startup failed',
      name: 'initFailed',
      desc: '',
      args: [],
    );
  }

  /// `FlClashX ran into an error while starting and can't continue. Copy the details to report the problem. If it keeps happening, clearing the data usually lets the app start again.`
  String get initFailedTip {
    return Intl.message(
      'FlClashX ran into an error while starting and can\'t continue. Copy the details to report the problem. If it keeps happening, clearing the data usually lets the app start again.',
      name: 'initFailedTip',
      desc: '',
      args: [],
    );
  }

  /// `Error details`
  String get errorDetails {
    return Intl.message(
      'Error details',
      name: 'errorDetails',
      desc: '',
      args: [],
    );
  }

  /// `Stack trace`
  String get stackTrace {
    return Intl.message('Stack trace', name: 'stackTrace', desc: '', args: []);
  }

  /// `This deletes all profiles, settings, and local data, then closes the app. Open it again to start fresh.`
  String get clearDataAndExitTip {
    return Intl.message(
      'This deletes all profiles, settings, and local data, then closes the app. Open it again to start fresh.',
      name: 'clearDataAndExitTip',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't clear the data: {detail}`
  String clearDataFailed(Object detail) {
    return Intl.message(
      'Couldn\'t clear the data: $detail',
      name: 'clearDataFailed',
      desc: '',
      args: [detail],
    );
  }

  /// `Bypass private addresses`
  String get bypassPrivateRoute {
    return Intl.message(
      'Bypass private addresses',
      name: 'bypassPrivateRoute',
      desc: '',
      args: [],
    );
  }

  /// `With Bypass private addresses on, LAN, loopback and multicast addresses skip TUN.`
  String get bypassPrivateRouteDesc {
    return Intl.message(
      'With Bypass private addresses on, LAN, loopback and multicast addresses skip TUN.',
      name: 'bypassPrivateRouteDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable ICMP forwarding`
  String get disableIcmpForwarding {
    return Intl.message(
      'Disable ICMP forwarding',
      name: 'disableIcmpForwarding',
      desc: '',
      args: [],
    );
  }

  /// `With ICMP forwarding disabled, TUN answers ping itself, so ping no longer shows the real latency.`
  String get disableIcmpForwardingDesc {
    return Intl.message(
      'With ICMP forwarding disabled, TUN answers ping itself, so ping no longer shows the real latency.',
      name: 'disableIcmpForwardingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Excluded interfaces`
  String get excludeInterface {
    return Intl.message(
      'Excluded interfaces',
      name: 'excludeInterface',
      desc: '',
      args: [],
    );
  }

  /// `Traffic arriving on excluded interfaces, such as docker0, skips TUN.`
  String get excludeInterfaceDesc {
    return Intl.message(
      'Traffic arriving on excluded interfaces, such as docker0, skips TUN.',
      name: 'excludeInterfaceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Included interfaces`
  String get includeInterface {
    return Intl.message(
      'Included interfaces',
      name: 'includeInterface',
      desc: '',
      args: [],
    );
  }

  /// `Only traffic arriving on included interfaces goes through TUN, and excluded interfaces no longer apply.`
  String get includeInterfaceDesc {
    return Intl.message(
      'Only traffic arriving on included interfaces goes through TUN, and excluded interfaces no longer apply.',
      name: 'includeInterfaceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Included user IDs`
  String get includeUid {
    return Intl.message(
      'Included user IDs',
      name: 'includeUid',
      desc: '',
      args: [],
    );
  }

  /// `Only traffic from processes of included user IDs goes through TUN.`
  String get includeUidDesc {
    return Intl.message(
      'Only traffic from processes of included user IDs goes through TUN.',
      name: 'includeUidDesc',
      desc: '',
      args: [],
    );
  }

  /// `Excluded user IDs`
  String get excludeUid {
    return Intl.message(
      'Excluded user IDs',
      name: 'excludeUid',
      desc: '',
      args: [],
    );
  }

  /// `Traffic from processes of excluded user IDs skips TUN.`
  String get excludeUidDesc {
    return Intl.message(
      'Traffic from processes of excluded user IDs skips TUN.',
      name: 'excludeUidDesc',
      desc: '',
      args: [],
    );
  }

  /// `Excluded source ports`
  String get excludeSrcPort {
    return Intl.message(
      'Excluded source ports',
      name: 'excludeSrcPort',
      desc: '',
      args: [],
    );
  }

  /// `Traffic from excluded source ports skips TUN.`
  String get excludeSrcPortDesc {
    return Intl.message(
      'Traffic from excluded source ports skips TUN.',
      name: 'excludeSrcPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Excluded destination ports`
  String get excludeDstPort {
    return Intl.message(
      'Excluded destination ports',
      name: 'excludeDstPort',
      desc: '',
      args: [],
    );
  }

  /// `Traffic to excluded destination ports skips TUN.`
  String get excludeDstPortDesc {
    return Intl.message(
      'Traffic to excluded destination ports skips TUN.',
      name: 'excludeDstPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `UDP timeout`
  String get udpTimeout {
    return Intl.message('UDP timeout', name: 'udpTimeout', desc: '', args: []);
  }

  /// `The UDP timeout is in seconds and works only with the gvisor, system and mixed stacks.`
  String get udpTimeoutDesc {
    return Intl.message(
      'The UDP timeout is in seconds and works only with the gvisor, system and mixed stacks.',
      name: 'udpTimeoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `Without this entry, TUN hijacks every DNS query to port 53 (any:53).`
  String get dnsHijackDesc {
    return Intl.message(
      'Without this entry, TUN hijacks every DNS query to port 53 (any:53).',
      name: 'dnsHijackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Entries added here replace the TUN settings of every profile; anything not added keeps the profile's own setting. Entries a custom profile adds itself take precedence.`
  String get tunOverrideDesc {
    return Intl.message(
      'Entries added here replace the TUN settings of every profile; anything not added keeps the profile\'s own setting. Entries a custom profile adds itself take precedence.',
      name: 'tunOverrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `Applies to this profile only and takes precedence over the TUN override entries in the network settings.`
  String get profileTunSettingsDesc {
    return Intl.message(
      'Applies to this profile only and takes precedence over the TUN override entries in the network settings.',
      name: 'profileTunSettingsDesc',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 setting} other{{count} settings}}`
  String settingsCount(num count) {
    return Intl.plural(
      count,
      one: '1 setting',
      other: '$count settings',
      name: 'settingsCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} in effect`
  String sectionsInEffect(Object count) {
    return Intl.message(
      '$count in effect',
      name: 'sectionsInEffect',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 item} other{{count} items}}`
  String itemsCount(num count) {
    return Intl.plural(
      count,
      one: '1 item',
      other: '$count items',
      name: 'itemsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Name prefix`
  String get additionalPrefix {
    return Intl.message(
      'Name prefix',
      name: 'additionalPrefix',
      desc: '',
      args: [],
    );
  }

  /// `Name suffix`
  String get additionalSuffix {
    return Intl.message(
      'Name suffix',
      name: 'additionalSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Skip certificate verification`
  String get skipCertVerify {
    return Intl.message(
      'Skip certificate verification',
      name: 'skipCertVerify',
      desc: '',
      args: [],
    );
  }

  /// `IP version`
  String get ipVersion {
    return Intl.message('IP version', name: 'ipVersion', desc: '', args: []);
  }

  /// `Add filters`
  String get addFilters {
    return Intl.message('Add filters', name: 'addFilters', desc: '', args: []);
  }

  /// `{label}: {message}`
  String failedItem(Object label, Object message) {
    return Intl.message(
      '$label: $message',
      name: 'failedItem',
      desc: '',
      args: [label, message],
    );
  }

  /// `{count} items failed`
  String failedCount(Object count) {
    return Intl.message(
      '$count items failed',
      name: 'failedCount',
      desc: '',
      args: [count],
    );
  }

  /// `This file is not a config that can be imported`
  String get importConfigInvalid {
    return Intl.message(
      'This file is not a config that can be imported',
      name: 'importConfigInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Importing replaces the proxy groups, rules and settings this profile has now`
  String get importConfigReplaceTip {
    return Intl.message(
      'Importing replaces the proxy groups, rules and settings this profile has now',
      name: 'importConfigReplaceTip',
      desc: '',
      args: [],
    );
  }

  /// `Network name`
  String get networkName {
    return Intl.message(
      'Network name',
      name: 'networkName',
      desc: '',
      args: [],
    );
  }

  /// `Network secret`
  String get networkSecret {
    return Intl.message(
      'Network secret',
      name: 'networkSecret',
      desc: '',
      args: [],
    );
  }

  /// `Peers`
  String get peers {
    return Intl.message('Peers', name: 'peers', desc: '', args: []);
  }

  /// `Virtual IPv4`
  String get virtualIpv4 {
    return Intl.message(
      'Virtual IPv4',
      name: 'virtualIpv4',
      desc: '',
      args: [],
    );
  }

  /// `Hostname`
  String get hostname {
    return Intl.message('Hostname', name: 'hostname', desc: '', args: []);
  }

  /// `Exit nodes`
  String get exitNodes {
    return Intl.message('Exit nodes', name: 'exitNodes', desc: '', args: []);
  }

  /// `Cipher`
  String get cipher {
    return Intl.message('Cipher', name: 'cipher', desc: '', args: []);
  }

  /// `Protocol`
  String get protocol {
    return Intl.message('Protocol', name: 'protocol', desc: '', args: []);
  }

  /// `Protocol parameter`
  String get protocolParam {
    return Intl.message(
      'Protocol parameter',
      name: 'protocolParam',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation`
  String get obfs {
    return Intl.message('Obfuscation', name: 'obfs', desc: '', args: []);
  }

  /// `Obfuscation parameter`
  String get obfsParam {
    return Intl.message(
      'Obfuscation parameter',
      name: 'obfsParam',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation password`
  String get obfsPassword {
    return Intl.message(
      'Obfuscation password',
      name: 'obfsPassword',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation mode`
  String get obfsMode {
    return Intl.message(
      'Obfuscation mode',
      name: 'obfsMode',
      desc: '',
      args: [],
    );
  }

  /// `Obfuscation host`
  String get obfsHost {
    return Intl.message(
      'Obfuscation host',
      name: 'obfsHost',
      desc: '',
      args: [],
    );
  }

  /// `Plugin`
  String get plugin {
    return Intl.message('Plugin', name: 'plugin', desc: '', args: []);
  }

  /// `Plugin mode`
  String get pluginMode {
    return Intl.message('Plugin mode', name: 'pluginMode', desc: '', args: []);
  }

  /// `Plugin host`
  String get pluginHost {
    return Intl.message('Plugin host', name: 'pluginHost', desc: '', args: []);
  }

  /// `Plugin path`
  String get pluginPath {
    return Intl.message('Plugin path', name: 'pluginPath', desc: '', args: []);
  }

  /// `Plugin username`
  String get pluginUsername {
    return Intl.message(
      'Plugin username',
      name: 'pluginUsername',
      desc: '',
      args: [],
    );
  }

  /// `Plugin password`
  String get pluginPassword {
    return Intl.message(
      'Plugin password',
      name: 'pluginPassword',
      desc: '',
      args: [],
    );
  }

  /// `Plugin cipher`
  String get pluginCipher {
    return Intl.message(
      'Plugin cipher',
      name: 'pluginCipher',
      desc: '',
      args: [],
    );
  }

  /// `Private key`
  String get privateKey {
    return Intl.message('Private key', name: 'privateKey', desc: '', args: []);
  }

  /// `Public key`
  String get publicKey {
    return Intl.message('Public key', name: 'publicKey', desc: '', args: []);
  }

  /// `Private key passphrase`
  String get privateKeyPassphrase {
    return Intl.message(
      'Private key passphrase',
      name: 'privateKeyPassphrase',
      desc: '',
      args: [],
    );
  }

  /// `Pre-shared key`
  String get preSharedKey {
    return Intl.message(
      'Pre-shared key',
      name: 'preSharedKey',
      desc: '',
      args: [],
    );
  }

  /// `Key`
  String get secretKey {
    return Intl.message('Key', name: 'secretKey', desc: '', args: []);
  }

  /// `Transport`
  String get transport {
    return Intl.message('Transport', name: 'transport', desc: '', args: []);
  }

  /// `Upload bandwidth`
  String get uploadBandwidth {
    return Intl.message(
      'Upload bandwidth',
      name: 'uploadBandwidth',
      desc: '',
      args: [],
    );
  }

  /// `Download bandwidth`
  String get downloadBandwidth {
    return Intl.message(
      'Download bandwidth',
      name: 'downloadBandwidth',
      desc: '',
      args: [],
    );
  }

  /// `Protocol version`
  String get protocolVersion {
    return Intl.message(
      'Protocol version',
      name: 'protocolVersion',
      desc: '',
      args: [],
    );
  }

  /// `Port hopping`
  String get portHopping {
    return Intl.message(
      'Port hopping',
      name: 'portHopping',
      desc: '',
      args: [],
    );
  }

  /// `Hop interval`
  String get hopInterval {
    return Intl.message(
      'Hop interval',
      name: 'hopInterval',
      desc: '',
      args: [],
    );
  }

  /// `Congestion control`
  String get congestionControl {
    return Intl.message(
      'Congestion control',
      name: 'congestionControl',
      desc: '',
      args: [],
    );
  }

  /// `UDP relay mode`
  String get udpRelayMode {
    return Intl.message(
      'UDP relay mode',
      name: 'udpRelayMode',
      desc: '',
      args: [],
    );
  }

  /// `Allowed IPs`
  String get allowedIps {
    return Intl.message('Allowed IPs', name: 'allowedIps', desc: '', args: []);
  }

  /// `Remote DNS resolution`
  String get remoteDnsResolve {
    return Intl.message(
      'Remote DNS resolution',
      name: 'remoteDnsResolve',
      desc: '',
      args: [],
    );
  }

  /// `Client fingerprint`
  String get clientFingerprint {
    return Intl.message(
      'Client fingerprint',
      name: 'clientFingerprint',
      desc: '',
      args: [],
    );
  }

  /// `Request headers`
  String get requestHeaders {
    return Intl.message(
      'Request headers',
      name: 'requestHeaders',
      desc: '',
      args: [],
    );
  }

  /// `{transport} Headers`
  String transportHeaders(Object transport) {
    return Intl.message(
      '$transport Headers',
      name: 'transportHeaders',
      desc: '',
      args: [transport],
    );
  }

  /// `Required`
  String get required {
    return Intl.message('Required', name: 'required', desc: '', args: []);
  }

  /// `Age secret key`
  String get ageSecretKey {
    return Intl.message(
      'Age secret key',
      name: 'ageSecretKey',
      desc: '',
      args: [],
    );
  }

  /// `Send HWID`
  String get sendDeviceHeaders {
    return Intl.message(
      'Send HWID',
      name: 'sendDeviceHeaders',
      desc: '',
      args: [],
    );
  }

  /// `Device limit reached`
  String get deviceLimitReached {
    return Intl.message(
      'Device limit reached',
      name: 'deviceLimitReached',
      desc: '',
      args: [],
    );
  }

  /// `The subscription requires a HWID, but this platform cannot provide one.`
  String get deviceIdUnsupported {
    return Intl.message(
      'The subscription requires a HWID, but this platform cannot provide one.',
      name: 'deviceIdUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `HWID not supported`
  String get deviceIdUnsupportedTitle {
    return Intl.message(
      'HWID not supported',
      name: 'deviceIdUnsupportedTitle',
      desc: '',
      args: [],
    );
  }

  /// `The subscription requires a HWID, but the app did not send one. Turn on sending HWID in the profile settings.`
  String get deviceIdNotSent {
    return Intl.message(
      'The subscription requires a HWID, but the app did not send one. Turn on sending HWID in the profile settings.',
      name: 'deviceIdNotSent',
      desc: '',
      args: [],
    );
  }

  /// `Encrypted profile`
  String get ageEncryptedProfile {
    return Intl.message(
      'Encrypted profile',
      name: 'ageEncryptedProfile',
      desc: '',
      args: [],
    );
  }

  /// `This profile is encrypted with age and needs an age secret key to decrypt`
  String get ageSecretKeyRequiredTip {
    return Intl.message(
      'This profile is encrypted with age and needs an age secret key to decrypt',
      name: 'ageSecretKeyRequiredTip',
      desc: '',
      args: [],
    );
  }

  /// `Holds the start button and can't be removed`
  String get currentOutboundDesc {
    return Intl.message(
      'Holds the start button and can\'t be removed',
      name: 'currentOutboundDesc',
      desc: '',
      args: [],
    );
  }

  /// `Peak {value}`
  String trafficPeak(Object value) {
    return Intl.message(
      'Peak $value',
      name: 'trafficPeak',
      desc: '',
      args: [value],
    );
  }

  /// `Total {value}`
  String trafficTotal(Object value) {
    return Intl.message(
      'Total $value',
      name: 'trafficTotal',
      desc: '',
      args: [value],
    );
  }

  /// `Tap the icon to retry`
  String get tapIconToRetry {
    return Intl.message(
      'Tap the icon to retry',
      name: 'tapIconToRetry',
      desc: '',
      args: [],
    );
  }

  /// `Traffic takeover`
  String get networkTakeover {
    return Intl.message(
      'Traffic takeover',
      name: 'networkTakeover',
      desc: '',
      args: [],
    );
  }

  /// `Port {port}`
  String portValue(Object port) {
    return Intl.message(
      'Port $port',
      name: 'portValue',
      desc: '',
      args: [port],
    );
  }

  /// `{count, plural, =1{1 issue} other{{count} issues}}`
  String serviceAbnormalCount(num count) {
    return Intl.plural(
      count,
      one: '1 issue',
      other: '$count issues',
      name: 'serviceAbnormalCount',
      desc: '',
      args: [count],
    );
  }

  /// `All available`
  String get serviceAllAvailable {
    return Intl.message(
      'All available',
      name: 'serviceAllAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Shown on the dashboard`
  String get serviceShownOnDashboard {
    return Intl.message(
      'Shown on the dashboard',
      name: 'serviceShownOnDashboard',
      desc: '',
      args: [],
    );
  }

  /// `{count} timed out`
  String groupTimeoutCount(Object count) {
    return Intl.message(
      '$count timed out',
      name: 'groupTimeoutCount',
      desc: '',
      args: [count],
    );
  }

  /// `groups`
  String get groupCountUnit {
    return Intl.message('groups', name: 'groupCountUnit', desc: '', args: []);
  }

  /// `{count, plural, =1{1 group} other{{count} groups}}`
  String groupCount(num count) {
    return Intl.plural(
      count,
      one: '1 group',
      other: '$count groups',
      name: 'groupCount',
      desc: '',
      args: [count],
    );
  }

  /// `Groups show up here once the core starts`
  String get proxyGroupsAfterStart {
    return Intl.message(
      'Groups show up here once the core starts',
      name: 'proxyGroupsAfterStart',
      desc: '',
      args: [],
    );
  }

  /// `{days, plural, =1{1 day} other{{days} days}}`
  String profileDaysFigure(num days) {
    return Intl.plural(
      days,
      one: '1 day',
      other: '$days days',
      name: 'profileDaysFigure',
      desc: '',
      args: [days],
    );
  }

  /// `{hours, plural, =1{1 hour} other{{hours} hours}}`
  String profileHoursFigure(num hours) {
    return Intl.plural(
      hours,
      one: '1 hour',
      other: '$hours hours',
      name: 'profileHoursFigure',
      desc: '',
      args: [hours],
    );
  }

  /// `{minutes, plural, =1{1 minute} other{{minutes} minutes}}`
  String profileMinutesFigure(num minutes) {
    return Intl.plural(
      minutes,
      one: '1 minute',
      other: '$minutes minutes',
      name: 'profileMinutesFigure',
      desc: '',
      args: [minutes],
    );
  }

  /// `Subscription expires soon`
  String get subscriptionExpiresSoon {
    return Intl.message(
      'Subscription expires soon',
      name: 'subscriptionExpiresSoon',
      desc: '',
      args: [],
    );
  }

  /// `Your subscription expires in {days, plural, =1{1 day} other{{days} days}}`
  String subscriptionExpiresInDays(num days) {
    return Intl.message(
      'Your subscription expires in ${Intl.plural(days, one: '1 day', other: '$days days')}',
      name: 'subscriptionExpiresInDays',
      desc: '',
      args: [days],
    );
  }

  /// `Your subscription expires today`
  String get subscriptionExpiresToday {
    return Intl.message(
      'Your subscription expires today',
      name: 'subscriptionExpiresToday',
      desc: '',
      args: [],
    );
  }

  /// `Your subscription has expired`
  String get subscriptionExpired {
    return Intl.message(
      'Your subscription has expired',
      name: 'subscriptionExpired',
      desc: '',
      args: [],
    );
  }
  /// `today`
  String get expiresTodayShort {
    return Intl.message(
      'today',
      name: 'expiresTodayShort',
      desc: '',
      args: [],
    );
  }

  /// `expired`
  String get expiredShort {
    return Intl.message(
      'expired',
      name: 'expiredShort',
      desc: '',
      args: [],
    );
  }

  /// `d`
  String get daysShort {
    return Intl.message(
      'd',
      name: 'daysShort',
      desc: '',
      args: [],
    );
  }

  /// `h`
  String get hoursShort {
    return Intl.message(
      'h',
      name: 'hoursShort',
      desc: '',
      args: [],
    );
  }

  /// `m`
  String get minutesShort {
    return Intl.message(
      'm',
      name: 'minutesShort',
      desc: '',
      args: [],
    );
  }


  /// `Renew`
  String get renew {
    return Intl.message('Renew', name: 'renew', desc: '', args: []);
  }

  /// `Expired`
  String get profileExpired {
    return Intl.message('Expired', name: 'profileExpired', desc: '', args: []);
  }

  /// `No expiry`
  String get profileNoExpiry {
    return Intl.message(
      'No expiry',
      name: 'profileNoExpiry',
      desc: '',
      args: [],
    );
  }

  /// `until {date}`
  String profileUntil(Object date) {
    return Intl.message(
      'until $date',
      name: 'profileUntil',
      desc: '',
      args: [date],
    );
  }

  /// `Unlimited`
  String get profileTrafficUnlimited {
    return Intl.message(
      'Unlimited',
      name: 'profileTrafficUnlimited',
      desc: '',
      args: [],
    );
  }

  /// `left of {total}`
  String profileLeftOfTotal(Object total) {
    return Intl.message(
      'left of $total',
      name: 'profileLeftOfTotal',
      desc: '',
      args: [total],
    );
  }

  /// `Renew subscription`
  String get buyPlan {
    return Intl.message(
      'Renew subscription',
      name: 'buyPlan',
      desc: '',
      args: [],
    );
  }

  /// `Buy traffic`
  String get buyTraffic {
    return Intl.message('Buy traffic', name: 'buyTraffic', desc: '', args: []);
  }

  /// `Target`
  String get target {
    return Intl.message('Target', name: 'target', desc: '', args: []);
  }

  /// `Exit`
  String get outboundExit {
    return Intl.message('Exit', name: 'outboundExit', desc: '', args: []);
  }

  /// `Duration`
  String get duration {
    return Intl.message('Duration', name: 'duration', desc: '', args: []);
  }

  /// `Traffic`
  String get traffic {
    return Intl.message('Traffic', name: 'traffic', desc: '', args: []);
  }

  /// `Downloaded`
  String get totalDownload {
    return Intl.message(
      'Downloaded',
      name: 'totalDownload',
      desc: '',
      args: [],
    );
  }

  /// `Uploaded`
  String get totalUpload {
    return Intl.message('Uploaded', name: 'totalUpload', desc: '', args: []);
  }

  /// `From`
  String get initiatorShort {
    return Intl.message('From', name: 'initiatorShort', desc: '', args: []);
  }

  /// `Result`
  String get result {
    return Intl.message('Result', name: 'result', desc: '', args: []);
  }

  /// `Took`
  String get elapsed {
    return Intl.message('Took', name: 'elapsed', desc: '', args: []);
  }

  /// `Connection stats`
  String get connectionStats {
    return Intl.message(
      'Connection stats',
      name: 'connectionStats',
      desc: '',
      args: [],
    );
  }

  /// `Live connections, recent requests and DNS queries`
  String get connectionStatsDesc {
    return Intl.message(
      'Live connections, recent requests and DNS queries',
      name: 'connectionStatsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Memory the app and the core use`
  String get memoryInfoDesc {
    return Intl.message(
      'Memory the app and the core use',
      name: 'memoryInfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Edit dashboard`
  String get editDashboard {
    return Intl.message(
      'Edit dashboard',
      name: 'editDashboard',
      desc: '',
      args: [],
    );
  }

  /// `Done`
  String get done {
    return Intl.message('Done', name: 'done', desc: '', args: []);
  }

  /// `Available to add`
  String get dashboardAddableSection {
    return Intl.message(
      'Available to add',
      name: 'dashboardAddableSection',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 SUB-RULE rule was dropped, since custom profiles do not support sub-rules} other{{label} SUB-RULE rules were dropped, since custom profiles do not support sub-rules}}`
  String customImportDroppedSubRules(num count, Object label) {
    return Intl.plural(
      count,
      one: '1 SUB-RULE rule was dropped, since custom profiles do not support sub-rules',
      other:
          '$label SUB-RULE rules were dropped, since custom profiles do not support sub-rules',
      name: 'customImportDroppedSubRules',
      desc: '',
      args: [count, label],
    );
  }

  /// `Auto-include`
  String get autoInclude {
    return Intl.message(
      'Auto-include',
      name: 'autoInclude',
      desc: '',
      args: [],
    );
  }

  /// `All referenced proxies`
  String get allReferencedProxies {
    return Intl.message(
      'All referenced proxies',
      name: 'allReferencedProxies',
      desc: '',
      args: [],
    );
  }

  /// `All referenced proxy providers`
  String get allReferencedProxyProviders {
    return Intl.message(
      'All referenced proxy providers',
      name: 'allReferencedProxyProviders',
      desc: '',
      args: [],
    );
  }

  /// `Clear DNS cache`
  String get clearDnsCache {
    return Intl.message(
      'Clear DNS cache',
      name: 'clearDnsCache',
      desc: '',
      args: [],
    );
  }

  /// `DNS cache cleared`
  String get dnsCacheCleared {
    return Intl.message(
      'DNS cache cleared',
      name: 'dnsCacheCleared',
      desc: '',
      args: [],
    );
  }

  /// `Failed to clear DNS cache`
  String get clearDnsCacheFailed {
    return Intl.message(
      'Failed to clear DNS cache',
      name: 'clearDnsCacheFailed',
      desc: '',
      args: [],
    );
  }

  /// `Select`
  String get select {
    return Intl.message('Select', name: 'select', desc: '', args: []);
  }

  /// `Preferred`
  String get preferred {
    return Intl.message('Preferred', name: 'preferred', desc: '', args: []);
  }

  /// `Add to local proxies`
  String get addToLocalProxies {
    return Intl.message(
      'Add to local proxies',
      name: 'addToLocalProxies',
      desc: '',
      args: [],
    );
  }

  /// `Added {name} to local proxies`
  String addedToLocalProxies(Object name) {
    return Intl.message(
      'Added $name to local proxies',
      name: 'addedToLocalProxies',
      desc: '',
      args: [name],
    );
  }

  /// `{name} is already in local proxies`
  String alreadyInLocalProxies(Object name) {
    return Intl.message(
      '$name is already in local proxies',
      name: 'alreadyInLocalProxies',
      desc: '',
      args: [name],
    );
  }

  /// `You did not allow {appName} to connect as a VPN`
  String vpnPermissionNotGranted(Object appName) {
    return Intl.message(
      'You did not allow $appName to connect as a VPN',
      name: 'vpnPermissionNotGranted',
      desc: '',
      args: [appName],
    );
  }

  /// `VPN blocked by another app`
  String get vpnBlockedByAnotherApp {
    return Intl.message(
      'VPN blocked by another app',
      name: 'vpnBlockedByAnotherApp',
      desc: '',
      args: [],
    );
  }

  /// `Another VPN app has Always-on VPN turned on. Turn it off for that app in the VPN settings, then start again.`
  String get vpnBlockedByAnotherAppTip {
    return Intl.message(
      'Another VPN app has Always-on VPN turned on. Turn it off for that app in the VPN settings, then start again.',
      name: 'vpnBlockedByAnotherAppTip',
      desc: '',
      args: [],
    );
  }

  /// `Open VPN settings`
  String get openVpnSettings {
    return Intl.message(
      'Open VPN settings',
      name: 'openVpnSettings',
      desc: '',
      args: [],
    );
  }

  /// `VPN is restricted on this device by its administrator`
  String get vpnRestrictedByAdministrator {
    return Intl.message(
      'VPN is restricted on this device by its administrator',
      name: 'vpnRestrictedByAdministrator',
      desc: '',
      args: [],
    );
  }

  /// `Share journals`
  String get shareLogs {
    return Intl.message('Share journals', name: 'shareLogs', desc: '', args: []);
  }

  /// `There are no logs for today`
  String get noLogsToday {
    return Intl.message(
      'There are no logs for today',
      name: 'noLogsToday',
      desc: '',
      args: [],
    );
  }

  /// `The file is too large to download`
  String get downloadTooLarge {
    return Intl.message(
      'The file is too large to download',
      name: 'downloadTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `FlClashX Pre`
  String get preChannelTipTitle {
    return Intl.message(
      'FlClashX Pre',
      name: 'preChannelTipTitle',
      desc: '',
      args: [],
    );
  }

  /// `This pre-release is a separate app. Add your subscriptions again by link or import individual profile files.`
  String get preChannelTip {
    return Intl.message(
      'This pre-release is a separate app. Add your subscriptions again by link or import individual profile files.',
      name: 'preChannelTip',
      desc: '',
      args: [],
    );
  }

  /// `Proxy chains`
  String get proxyChainsTitle {
    return Intl.message(
      'Proxy chains',
      name: 'proxyChainsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Beta`
  String get beta {
    return Intl.message('Beta', name: 'beta', desc: '', args: []);
  }

  /// `Add a chain`
  String get addProxyChain {
    return Intl.message(
      'Add a chain',
      name: 'addProxyChain',
      desc: '',
      args: [],
    );
  }

  /// `New chain`
  String get newProxyChain {
    return Intl.message('New chain', name: 'newProxyChain', desc: '', args: []);
  }

  /// `Chain`
  String get proxyChain {
    return Intl.message('Chain', name: 'proxyChain', desc: '', args: []);
  }

  /// `Traffic passes the hops in order, and sites see only the exit. Chains are kept on this device.`
  String get proxyChainsDesc {
    return Intl.message(
      'Traffic passes the hops in order, and sites see only the exit. Chains are kept on this device.',
      name: 'proxyChainsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Entry`
  String get proxyChainEntry {
    return Intl.message('Entry', name: 'proxyChainEntry', desc: '', args: []);
  }

  /// `Middle`
  String get proxyChainMiddle {
    return Intl.message('Middle', name: 'proxyChainMiddle', desc: '', args: []);
  }

  /// `Exit`
  String get proxyChainExit {
    return Intl.message('Exit', name: 'proxyChainExit', desc: '', args: []);
  }

  /// `Device`
  String get proxyChainDevice {
    return Intl.message('Device', name: 'proxyChainDevice', desc: '', args: []);
  }

  /// `Internet`
  String get proxyChainInternet {
    return Intl.message(
      'Internet',
      name: 'proxyChainInternet',
      desc: '',
      args: [],
    );
  }

  /// `Add a hop`
  String get addProxyChainHop {
    return Intl.message(
      'Add a hop',
      name: 'addProxyChainHop',
      desc: '',
      args: [],
    );
  }

  /// `The device connects to the entry, and traffic leaves for the internet from the exit.`
  String get proxyChainHopsDesc {
    return Intl.message(
      'The device connects to the entry, and traffic leaves for the internet from the exit.',
      name: 'proxyChainHopsDesc',
      desc: '',
      args: [],
    );
  }

  /// `{name} is not in this profile`
  String proxyChainMissingHop(Object name) {
    return Intl.message(
      '$name is not in this profile',
      name: 'proxyChainMissingHop',
      desc: '',
      args: [name],
    );
  }

  /// `{name} takes its nodes from a provider, which chains do not support yet`
  String proxyChainProviderHop(Object name) {
    return Intl.message(
      '$name takes its nodes from a provider, which chains do not support yet',
      name: 'proxyChainProviderHop',
      desc: '',
      args: [name],
    );
  }

  /// `The same hop is picked twice`
  String get proxyChainRepeatedHop {
    return Intl.message(
      'The same hop is picked twice',
      name: 'proxyChainRepeatedHop',
      desc: '',
      args: [],
    );
  }

  /// `{name} is already a name in this profile`
  String proxyChainNameTaken(Object name) {
    return Intl.message(
      '$name is already a name in this profile',
      name: 'proxyChainNameTaken',
      desc: '',
      args: [name],
    );
  }

  /// `Give the chain a name and pick every hop`
  String get proxyChainIncomplete {
    return Intl.message(
      'Give the chain a name and pick every hop',
      name: 'proxyChainIncomplete',
      desc: '',
      args: [],
    );
  }

  /// `{name} has proxies that cannot dial through another hop, such as direct`
  String proxyChainUnchainableHop(Object name) {
    return Intl.message(
      '$name has proxies that cannot dial through another hop, such as direct',
      name: 'proxyChainUnchainableHop',
      desc: '',
      args: [name],
    );
  }

  /// `The filter of {name} uses syntax this app cannot read yet`
  String proxyChainUnreadableFilter(Object name) {
    return Intl.message(
      'The filter of $name uses syntax this app cannot read yet',
      name: 'proxyChainUnreadableFilter',
      desc: '',
      args: [name],
    );
  }

  /// `{name} is the MATCH target. Pick another target before turning it off or deleting it`
  String proxyChainIsMatchTarget(Object name) {
    return Intl.message(
      '$name is the MATCH target. Pick another target before turning it off or deleting it',
      name: 'proxyChainIsMatchTarget',
      desc: '',
      args: [name],
    );
  }

  /// `{name} is the target of added rules. Point them elsewhere before turning it off or deleting it`
  String proxyChainIsRuleTarget(Object name) {
    return Intl.message(
      '$name is the target of added rules. Point them elsewhere before turning it off or deleting it',
      name: 'proxyChainIsRuleTarget',
      desc: '',
      args: [name],
    );
  }

  /// `Bring over your FlClashX profiles`
  String get stableImportTitle {
    return Intl.message(
      'Bring over your FlClashX profiles',
      name: 'stableImportTitle',
      desc: '',
      args: [],
    );
  }

  /// `FlClashX Pre couldn't take FlClashX's profiles and settings yet. If FlClashX is running, quit it and retry.`
  String get stableImportTip {
    return Intl.message(
      'FlClashX Pre couldn\'t take FlClashX\'s profiles and settings yet. If FlClashX is running, quit it and retry.',
      name: 'stableImportTip',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get stableImportRetry {
    return Intl.message('Retry', name: 'stableImportRetry', desc: '', args: []);
  }

  /// `Continue without them`
  String get stableImportSkip {
    return Intl.message(
      'Continue without them',
      name: 'stableImportSkip',
      desc: '',
      args: [],
    );
  }

  /// `View on GitHub`
  String get updateViewOnGitHub {
    return Intl.message(
      'View on GitHub',
      name: 'updateViewOnGitHub',
      desc: '',
      args: [],
    );
  }

  /// `Install`
  String get updateInstall {
    return Intl.message('Install', name: 'updateInstall', desc: '', args: []);
  }

  /// `Hide`
  String get updateHide {
    return Intl.message('Hide', name: 'updateHide', desc: '', args: []);
  }

  /// `Checking the download…`
  String get updateVerifying {
    return Intl.message(
      'Checking the download…',
      name: 'updateVerifying',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded and verified.`
  String get updateReady {
    return Intl.message(
      'Downloaded and verified.',
      name: 'updateReady',
      desc: '',
      args: [],
    );
  }

  /// `Starting the installer…`
  String get updateInstalling {
    return Intl.message(
      'Starting the installer…',
      name: 'updateInstalling',
      desc: '',
      args: [],
    );
  }

  /// `Finish the update in the installer that opened.`
  String get updateHandedOff {
    return Intl.message(
      'Finish the update in the installer that opened.',
      name: 'updateHandedOff',
      desc: '',
      args: [],
    );
  }

  /// `This copy can't be replaced in place. Drag the app from the opened disk image to Applications.`
  String get updateOpenedImage {
    return Intl.message(
      'This copy can\'t be replaced in place. Drag the app from the opened disk image to Applications.',
      name: 'updateOpenedImage',
      desc: '',
      args: [],
    );
  }

  /// `Closing to finish the update…`
  String get updateExiting {
    return Intl.message(
      'Closing to finish the update…',
      name: 'updateExiting',
      desc: '',
      args: [],
    );
  }

  /// `This copy is managed by your package manager. Update it there.`
  String get updatePackageManager {
    return Intl.message(
      'This copy is managed by your package manager. Update it there.',
      name: 'updatePackageManager',
      desc: '',
      args: [],
    );
  }

  /// `This copy can't update itself. Get the new version on GitHub.`
  String get updateUnsupported {
    return Intl.message(
      'This copy can\'t update itself. Get the new version on GitHub.',
      name: 'updateUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `This release has no build for this device.`
  String get updateErrorNoAsset {
    return Intl.message(
      'This release has no build for this device.',
      name: 'updateErrorNoAsset',
      desc: '',
      args: [],
    );
  }

  /// `This release publishes no checksum, so the download can't be verified.`
  String get updateErrorNoChecksum {
    return Intl.message(
      'This release publishes no checksum, so the download can\'t be verified.',
      name: 'updateErrorNoChecksum',
      desc: '',
      args: [],
    );
  }

  /// `The download was redirected to an address that isn't GitHub.`
  String get updateErrorUntrustedHost {
    return Intl.message(
      'The download was redirected to an address that isn\'t GitHub.',
      name: 'updateErrorUntrustedHost',
      desc: '',
      args: [],
    );
  }

  /// `The download is larger than the release says it is.`
  String get updateErrorTooLarge {
    return Intl.message(
      'The download is larger than the release says it is.',
      name: 'updateErrorTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `The download ended early.`
  String get updateErrorIncomplete {
    return Intl.message(
      'The download ended early.',
      name: 'updateErrorIncomplete',
      desc: '',
      args: [],
    );
  }

  /// `The download failed. Check the connection and try again.`
  String get updateErrorNetwork {
    return Intl.message(
      'The download failed. Check the connection and try again.',
      name: 'updateErrorNetwork',
      desc: '',
      args: [],
    );
  }

  /// `The download doesn't match the release checksum and was deleted.`
  String get updateErrorChecksum {
    return Intl.message(
      'The download doesn\'t match the release checksum and was deleted.',
      name: 'updateErrorChecksum',
      desc: '',
      args: [],
    );
  }

  /// `The download isn't signed like this app and was deleted.`
  String get updateErrorIdentity {
    return Intl.message(
      'The download isn\'t signed like this app and was deleted.',
      name: 'updateErrorIdentity',
      desc: '',
      args: [],
    );
  }

  /// `The download isn't newer than this app.`
  String get updateErrorNotNewer {
    return Intl.message(
      'The download isn\'t newer than this app.',
      name: 'updateErrorNotNewer',
      desc: '',
      args: [],
    );
  }

  /// `Wait until the connection finishes starting or stopping.`
  String get updateErrorBusy {
    return Intl.message(
      'Wait until the connection finishes starting or stopping.',
      name: 'updateErrorBusy',
      desc: '',
      args: [],
    );
  }

  /// `Safe mode doesn't install updates.`
  String get updateErrorSafeMode {
    return Intl.message(
      'Safe mode doesn\'t install updates.',
      name: 'updateErrorSafeMode',
      desc: '',
      args: [],
    );
  }

  /// `Allow installing apps from this source, then tap Install again.`
  String get updateErrorPermission {
    return Intl.message(
      'Allow installing apps from this source, then tap Install again.',
      name: 'updateErrorPermission',
      desc: '',
      args: [],
    );
  }

  /// `The update couldn't be installed.`
  String get updateErrorInstall {
    return Intl.message(
      'The update couldn\'t be installed.',
      name: 'updateErrorInstall',
      desc: '',
      args: [],
    );
  }

  /// `Core restarted by a command`
  String get coreRestartedByCommand {
    return Intl.message(
      'Core restarted by a command',
      name: 'coreRestartedByCommand',
      desc: '',
      args: [],
    );
  }

  /// `The command could not restart the core`
  String get coreRestartByCommandFailed {
    return Intl.message(
      'The command could not restart the core',
      name: 'coreRestartByCommandFailed',
      desc: '',
      args: [],
    );
  }

  /// `Outbound location`
  String get outboundLocation {
    return Intl.message(
      'Outbound location',
      name: 'outboundLocation',
      desc: '',
      args: [],
    );
  }

  /// `Pull down to update the subscription`
  String get pullToUpdateSubscription {
    return Intl.message(
      'Pull down to update the subscription',
      name: 'pullToUpdateSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Release to update the subscription`
  String get releaseToUpdateSubscription {
    return Intl.message(
      'Release to update the subscription',
      name: 'releaseToUpdateSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Updating the subscription…`
  String get updatingSubscription {
    return Intl.message(
      'Updating the subscription…',
      name: 'updatingSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Subscription updated`
  String get subscriptionUpdated {
    return Intl.message(
      'Subscription updated',
      name: 'subscriptionUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Pull down to test the delay`
  String get pullToTestDelay {
    return Intl.message(
      'Pull down to test the delay',
      name: 'pullToTestDelay',
      desc: '',
      args: [],
    );
  }

  /// `Release to test the delay`
  String get releaseToTestDelay {
    return Intl.message(
      'Release to test the delay',
      name: 'releaseToTestDelay',
      desc: '',
      args: [],
    );
  }

  /// `Full settings are open until the app restarts`
  String get fullSettingsUnlocked {
    return Intl.message(
      'Full settings are open until the app restarts',
      name: 'fullSettingsUnlocked',
      desc: '',
      args: [],
    );
  }

  /// `Export service journal`
  String get forkExportServiceJournal {
    return Intl.message(
      'Export service journal',
      name: 'forkExportServiceJournal',
      desc: '',
      args: [],
    );
  }

  /// `Service journal unavailable`
  String get forkJournalUnavailable {
    return Intl.message(
      'Service journal unavailable',
      name: 'forkJournalUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Save diagnostic report`
  String get forkSaveDiagnosticReport {
    return Intl.message(
      'Save diagnostic report',
      name: 'forkSaveDiagnosticReport',
      desc: '',
      args: [],
    );
  }

  /// `Failed to save report`
  String get forkReportSaveFailed {
    return Intl.message(
      'Failed to save report',
      name: 'forkReportSaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Restart all`
  String get forkRestartAll {
    return Intl.message(
      'Restart all',
      name: 'forkRestartAll',
      desc: '',
      args: [],
    );
  }

  /// `Check Helper and restart Mihomo and Zapret? VPN and Zapret will be restored according to their previous state and linked-start setting.`
  String get forkRestartAllTip {
    return Intl.message(
      'Check Helper and restart Mihomo and Zapret? VPN and Zapret will be restored according to their previous state and linked-start setting.',
      name: 'forkRestartAllTip',
      desc: '',
      args: [],
    );
  }

  /// `State`
  String get forkDiagnostics {
    return Intl.message('State', name: 'forkDiagnostics', desc: '', args: []);
  }

  /// `Run diagnostics`
  String get forkRunDiagnostics {
    return Intl.message(
      'Run diagnostics',
      name: 'forkRunDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `Copy report`
  String get forkCopyReport {
    return Intl.message(
      'Copy report',
      name: 'forkCopyReport',
      desc: '',
      args: [],
    );
  }

  /// `Results`
  String get forkResults {
    return Intl.message('Results', name: 'forkResults', desc: '', args: []);
  }

  /// `Check failed`
  String get forkCheckFailed {
    return Intl.message(
      'Check failed',
      name: 'forkCheckFailed',
      desc: '',
      args: [],
    );
  }

  /// `Passed`
  String get forkPassed {
    return Intl.message('Passed', name: 'forkPassed', desc: '', args: []);
  }

  /// `Unavailable`
  String get forkUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'forkUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Running`
  String get forkRunning {
    return Intl.message('Running', name: 'forkRunning', desc: '', args: []);
  }

  /// `Stopped`
  String get forkStopped {
    return Intl.message('Stopped', name: 'forkStopped', desc: '', args: []);
  }

  /// `Strategies`
  String get forkStrategies {
    return Intl.message(
      'Strategies',
      name: 'forkStrategies',
      desc: '',
      args: [],
    );
  }

  /// `Component integrity / WinDivert`
  String get forkComponentIntegrity {
    return Intl.message(
      'Component integrity / WinDivert',
      name: 'forkComponentIntegrity',
      desc: '',
      args: [],
    );
  }

  /// `Network doctor`
  String get forkDoctor {
    return Intl.message(
      'Network doctor',
      name: 'forkDoctor',
      desc: '',
      args: [],
    );
  }

  /// `Conflicting software`
  String get forkDoctorConflicts {
    return Intl.message(
      'Conflicting software',
      name: 'forkDoctorConflicts',
      desc: '',
      args: [],
    );
  }

  /// `Orphaned engine processes`
  String get forkDoctorProcessCleanup {
    return Intl.message(
      'Orphaned engine processes',
      name: 'forkDoctorProcessCleanup',
      desc: '',
      args: [],
    );
  }

  /// `WinDivert driver`
  String get forkDoctorWindivert {
    return Intl.message(
      'WinDivert driver',
      name: 'forkDoctorWindivert',
      desc: '',
      args: [],
    );
  }

  /// `DNS cache`
  String get forkDoctorFlushDns {
    return Intl.message(
      'DNS cache',
      name: 'forkDoctorFlushDns',
      desc: '',
      args: [],
    );
  }

  /// `ARP cache`
  String get forkDoctorArpPurge {
    return Intl.message(
      'ARP cache',
      name: 'forkDoctorArpPurge',
      desc: '',
      args: [],
    );
  }

  /// `TCP timestamps`
  String get forkDoctorTcpTimestamps {
    return Intl.message(
      'TCP timestamps',
      name: 'forkDoctorTcpTimestamps',
      desc: '',
      args: [],
    );
  }

  /// `Connectivity`
  String get forkDoctorConnectivity {
    return Intl.message(
      'Connectivity',
      name: 'forkDoctorConnectivity',
      desc: '',
      args: [],
    );
  }

  /// `Platform`
  String get forkDoctorPlatform {
    return Intl.message(
      'Platform',
      name: 'forkDoctorPlatform',
      desc: '',
      args: [],
    );
  }

  /// `Order`
  String get forkOrder {
    return Intl.message('Order', name: 'forkOrder', desc: '', args: []);
  }

  /// `Bootstrapping DNS used to resolve the hostnames of the servers listed below; plain IP addresses only, encrypted protocols allowed.`
  String get dnsDefaultNameserverDesc {
    return Intl.message(
      'Bootstrapping DNS used to resolve the hostnames of the servers listed below; plain IP addresses only, encrypted protocols allowed.',
      name: 'dnsDefaultNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `The primary DNS servers answering ordinary domain queries.`
  String get dnsNameserverDesc {
    return Intl.message(
      'The primary DNS servers answering ordinary domain queries.',
      name: 'dnsNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Per-domain server rules (geosite keys allowed); they win over Nameserver and Fallback.`
  String get dnsNameserverPolicyDesc {
    return Intl.message(
      'Per-domain server rules (geosite keys allowed); they win over Nameserver and Fallback.',
      name: 'dnsNameserverPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Backup servers queried for trust; configuring them enables the fallback filter with the CN geoip code by default.`
  String get dnsFallbackDesc {
    return Intl.message(
      'Backup servers queried for trust; configuring them enables the fallback filter with the CN geoip code by default.',
      name: 'dnsFallbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Query Fallback only after a Nameserver answer fails the fallback filter instead of querying both at once.`
  String get dnsFallbackLazyQueryDesc {
    return Intl.message(
      'Query Fallback only after a Nameserver answer fails the fallback filter instead of querying both at once.',
      name: 'dnsFallbackLazyQueryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Servers resolving proxy node hostnames; when empty they follow Nameserver Policy, Nameserver and Fallback.`
  String get dnsProxyServerNameserverDesc {
    return Intl.message(
      'Servers resolving proxy node hostnames; when empty they follow Nameserver Policy, Nameserver and Fallback.',
      name: 'dnsProxyServerNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Per-domain rules for proxy node resolution; effective only when Proxy Server Nameserver is set.`
  String get dnsProxyServerNameserverPolicyDesc {
    return Intl.message(
      'Per-domain rules for proxy node resolution; effective only when Proxy Server Nameserver is set.',
      name: 'dnsProxyServerNameserverPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Servers resolving domains left on the direct exit; when empty they follow the shared Nameserver settings.`
  String get dnsDirectNameserverDesc {
    return Intl.message(
      'Servers resolving domains left on the direct exit; when empty they follow the shared Nameserver settings.',
      name: 'dnsDirectNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Let direct resolution follow Nameserver Policy rules; off by default and effective only when Direct Nameserver is set.`
  String get dnsDirectNameserverFollowPolicyDesc {
    return Intl.message(
      'Let direct resolution follow Nameserver Policy rules; off by default and effective only when Direct Nameserver is set.',
      name: 'dnsDirectNameserverFollowPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `LRU or RLRU: how expired entries are evicted when the cache is full.`
  String get dnsCacheAlgorithmDesc {
    return Intl.message(
      'LRU or RLRU: how expired entries are evicted when the cache is full.',
      name: 'dnsCacheAlgorithmDesc',
      desc: '',
      args: [],
    );
  }

  /// `Maximum number of cache entries; 0 disables the DNS cache.`
  String get dnsCacheMaxSizeDesc {
    return Intl.message(
      'Maximum number of cache entries; 0 disables the DNS cache.',
      name: 'dnsCacheMaxSizeDesc',
      desc: '',
      args: [],
    );
  }

  /// `How domains are mapped to addresses: normal, fake-ip or redir-host.`
  String get dnsEnhancedModeDesc {
    return Intl.message(
      'How domains are mapped to addresses: normal, fake-ip or redir-host.',
      name: 'dnsEnhancedModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Turn fake-ip into a pass-through that keeps real answers; only for debugging fake-ip.`
  String get dnsFakeIpDisableMappingDesc {
    return Intl.message(
      'Turn fake-ip into a pass-through that keeps real answers; only for debugging fake-ip.',
      name: 'dnsFakeIpDisableMappingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Domains that keep their real addresses instead of fake-ip ones, e.g. localhost.`
  String get dnsFakeIpFilterDesc {
    return Intl.message(
      'Domains that keep their real addresses instead of fake-ip ones, e.g. localhost.',
      name: 'dnsFakeIpFilterDesc',
      desc: '',
      args: [],
    );
  }

  /// `The IPv6 pool for fake-ip addresses; empty falls back to fd00::/108.`
  String get dnsFakeIpRange6Desc {
    return Intl.message(
      'The IPv6 pool for fake-ip addresses; empty falls back to fd00::/108.',
      name: 'dnsFakeIpRange6Desc',
      desc: '',
      args: [],
    );
  }

  /// `The IPv4 pool fake-ip draws fake addresses from; the mihomo default is 198.18.0.0/16.`
  String get dnsFakeIpRangeDesc {
    return Intl.message(
      'The IPv4 pool fake-ip draws fake addresses from; the mihomo default is 198.18.0.0/16.',
      name: 'dnsFakeIpRangeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Seconds a fake-ip mapping stays cached before it is refreshed.`
  String get dnsFakeIpTtlDesc {
    return Intl.message(
      'Seconds a fake-ip mapping stays cached before it is refreshed.',
      name: 'dnsFakeIpTtlDesc',
      desc: '',
      args: [],
    );
  }

  /// `Domains whose fallback answers are accepted even when the fallback filter would reject them.`
  String get dnsFallbackFilterDomainDesc {
    return Intl.message(
      'Domains whose fallback answers are accepted even when the fallback filter would reject them.',
      name: 'dnsFallbackFilterDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Country code a fallback answer must belong to; the default is CN.`
  String get dnsFallbackFilterGeoipCodeDesc {
    return Intl.message(
      'Country code a fallback answer must belong to; the default is CN.',
      name: 'dnsFallbackFilterGeoipCodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `The GeoIP database used to judge fallback answers; empty disables the check.`
  String get dnsFallbackFilterGeoipDesc {
    return Intl.message(
      'The GeoIP database used to judge fallback answers; empty disables the check.',
      name: 'dnsFallbackFilterGeoipDesc',
      desc: '',
      args: [],
    );
  }

  /// `Geosite categories used alongside the GeoIP check when judging fallback answers.`
  String get dnsFallbackFilterGeositeDesc {
    return Intl.message(
      'Geosite categories used alongside the GeoIP check when judging fallback answers.',
      name: 'dnsFallbackFilterGeositeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Accepted CIDR ranges for fallback answers; the default is 240.0.0.0/4.`
  String get dnsFallbackFilterIpcidrDesc {
    return Intl.message(
      'Accepted CIDR ranges for fallback answers; the default is 240.0.0.0/4.',
      name: 'dnsFallbackFilterIpcidrDesc',
      desc: '',
      args: [],
    );
  }

  /// `Answer AAAA queries; off by default so domains resolve to IPv4 only.`
  String get dnsIpv6Desc {
    return Intl.message(
      'Answer AAAA queries; off by default so domains resolve to IPv4 only.',
      name: 'dnsIpv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `How long to wait for an AAAA answer before giving up, in seconds.`
  String get dnsIpv6TimeoutDesc {
    return Intl.message(
      'How long to wait for an AAAA answer before giving up, in seconds.',
      name: 'dnsIpv6TimeoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `The address and port the embedded DNS server listens on, for example 127.0.0.1:1053.`
  String get dnsListenDesc {
    return Intl.message(
      'The address and port the embedded DNS server listens on, for example 127.0.0.1:1053.',
      name: 'dnsListenDesc',
      desc: '',
      args: [],
    );
  }

  /// `Prefer DNS over HTTP/3 when a server supports it.`
  String get dnsPreferH3Desc {
    return Intl.message(
      'Prefer DNS over HTTP/3 when a server supports it.',
      name: 'dnsPreferH3Desc',
      desc: '',
      args: [],
    );
  }

  /// `Resolve names from the hosts records written in the configuration.`
  String get dnsUseHostsDesc {
    return Intl.message(
      'Resolve names from the hosts records written in the configuration.',
      name: 'dnsUseHostsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Also read the operating system hosts file together with the configuration records.`
  String get dnsUseSystemHostsDesc {
    return Intl.message(
      'Also read the operating system hosts file together with the configuration records.',
      name: 'dnsUseSystemHostsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Missing or damaged`
  String get forkMissingDamaged {
    return Intl.message(
      'Missing or damaged',
      name: 'forkMissingDamaged',
      desc: '',
      args: [],
    );
  }

  /// `Settings (JSON)`
  String get forkSettingsJson {
    return Intl.message(
      'Settings (JSON)',
      name: 'forkSettingsJson',
      desc: '',
      args: [],
    );
  }

  /// `System proxy`
  String get forkSystemProxy {
    return Intl.message(
      'System proxy',
      name: 'forkSystemProxy',
      desc: '',
      args: [],
    );
  }

  /// `Service journal`
  String get forkServiceJournal {
    return Intl.message(
      'Service journal',
      name: 'forkServiceJournal',
      desc: '',
      args: [],
    );
  }

  /// `Network checks`
  String get forkNetworkChecks {
    return Intl.message(
      'Network checks',
      name: 'forkNetworkChecks',
      desc: '',
      args: [],
    );
  }

  /// `Zapret logs`
  String get forkZapretLogs {
    return Intl.message(
      'Zapret logs',
      name: 'forkZapretLogs',
      desc: '',
      args: [],
    );
  }

  /// `Helper journal`
  String get forkHelperJournal {
    return Intl.message(
      'Helper journal',
      name: 'forkHelperJournal',
      desc: '',
      args: [],
    );
  }

  /// `Filter`
  String get forkFilter {
    return Intl.message('Filter', name: 'forkFilter', desc: '', args: []);
  }

  /// `All events`
  String get forkAllEvents {
    return Intl.message(
      'All events',
      name: 'forkAllEvents',
      desc: '',
      args: [],
    );
  }

  /// `Information`
  String get forkInfo {
    return Intl.message('Information', name: 'forkInfo', desc: '', args: []);
  }

  /// `Errors`
  String get forkErrors {
    return Intl.message('Errors', name: 'forkErrors', desc: '', args: []);
  }

  /// `stderr output`
  String get forkStderr {
    return Intl.message(
      'stderr output',
      name: 'forkStderr',
      desc: '',
      args: [],
    );
  }

  /// `Debug`
  String get forkDebug {
    return Intl.message('Debug', name: 'forkDebug', desc: '', args: []);
  }

  /// `Failed to read journal`
  String get forkLogReadError {
    return Intl.message(
      'Failed to read journal',
      name: 'forkLogReadError',
      desc: '',
      args: [],
    );
  }

  /// `Local logs`
  String get forkLocalLogs {
    return Intl.message(
      'Local logs',
      name: 'forkLocalLogs',
      desc: '',
      args: [],
    );
  }

  /// `Export today's logs (ZIP)`
  String get forkExportTodayLogs {
    return Intl.message(
      'Export today\'s logs (ZIP)',
      name: 'forkExportTodayLogs',
      desc: '',
      args: [],
    );
  }

  /// `Speed`
  String get forkSidebarSpeed {
    return Intl.message('Speed', name: 'forkSidebarSpeed', desc: '', args: []);
  }

  /// `Session`
  String get forkSidebarSession {
    return Intl.message(
      'Session',
      name: 'forkSidebarSession',
      desc: '',
      args: [],
    );
  }

  /// `Last 24 hours`
  String get forkSidebar24Hours {
    return Intl.message(
      'Last 24 hours',
      name: 'forkSidebar24Hours',
      desc: '',
      args: [],
    );
  }

  /// `Crash and recovery history`
  String get forkCrashHistory {
    return Intl.message(
      'Crash and recovery history',
      name: 'forkCrashHistory',
      desc: '',
      args: [],
    );
  }

  /// `Events`
  String get forkEvents {
    return Intl.message('Events', name: 'forkEvents', desc: '', args: []);
  }

  /// `No events`
  String get forkNoEvents {
    return Intl.message('No events', name: 'forkNoEvents', desc: '', args: []);
  }

  /// `Auto-tune when no confirmed results exist`
  String get forkAutoTuneOnFailureWithoutResults {
    return Intl.message(
      'Auto-tune when no confirmed results exist',
      name: 'forkAutoTuneOnFailureWithoutResults',
      desc: '',
      args: [],
    );
  }

  /// `Repeat auto-tuning on failure`
  String get forkRetuneOnFailure {
    return Intl.message(
      'Repeat auto-tuning on failure',
      name: 'forkRetuneOnFailure',
      desc: '',
      args: [],
    );
  }

  /// `Auto-tuning mode`
  String get forkAutoTuneMode {
    return Intl.message(
      'Auto-tuning mode',
      name: 'forkAutoTuneMode',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get forkState {
    return Intl.message('Status', name: 'forkState', desc: '', args: []);
  }

  /// `Status`
  String get forkStateZapret {
    return Intl.message('Status', name: 'forkStateZapret', desc: '', args: []);
  }

  /// `Started`
  String get forkStarted {
    return Intl.message('Started', name: 'forkStarted', desc: '', args: []);
  }

  /// `Stop Zapret`
  String get forkStopZapret {
    return Intl.message(
      'Stop Zapret',
      name: 'forkStopZapret',
      desc: '',
      args: [],
    );
  }

  /// `Start Zapret`
  String get forkStartZapret {
    return Intl.message(
      'Start Zapret',
      name: 'forkStartZapret',
      desc: '',
      args: [],
    );
  }

  /// `Restart Zapret`
  String get forkRestartZapret {
    return Intl.message(
      'Restart Zapret',
      name: 'forkRestartZapret',
      desc: '',
      args: [],
    );
  }

  /// `Strategy`
  String get forkStrategy {
    return Intl.message('Strategy', name: 'forkStrategy', desc: '', args: []);
  }

  /// `Selected mode`
  String get forkSelectedMode {
    return Intl.message(
      'Selected mode',
      name: 'forkSelectedMode',
      desc: '',
      args: [],
    );
  }

  /// `Engine and process`
  String get forkEngineProcess {
    return Intl.message(
      'Engine and process',
      name: 'forkEngineProcess',
      desc: '',
      args: [],
    );
  }

  /// `Helper error`
  String get forkHelperError {
    return Intl.message(
      'Helper error',
      name: 'forkHelperError',
      desc: '',
      args: [],
    );
  }

  /// `Refresh status`
  String get forkRefreshStatus {
    return Intl.message(
      'Refresh status',
      name: 'forkRefreshStatus',
      desc: '',
      args: [],
    );
  }

  /// `Strategy auto-tuning`
  String get forkAutoTune {
    return Intl.message(
      'Strategy auto-tuning',
      name: 'forkAutoTune',
      desc: '',
      args: [],
    );
  }

  /// `Start auto-tuning`
  String get forkStartAutoTune {
    return Intl.message(
      'Start auto-tuning',
      name: 'forkStartAutoTune',
      desc: '',
      args: [],
    );
  }

  /// `Cancel test`
  String get forkCancelTest {
    return Intl.message(
      'Cancel test',
      name: 'forkCancelTest',
      desc: '',
      args: [],
    );
  }

  /// `Test result`
  String get forkTestResult {
    return Intl.message(
      'Test result',
      name: 'forkTestResult',
      desc: '',
      args: [],
    );
  }

  /// `Auto-tuning history`
  String get forkAutoTuneHistory {
    return Intl.message(
      'Auto-tuning history',
      name: 'forkAutoTuneHistory',
      desc: '',
      args: [],
    );
  }

  /// `Last 30 completed tests`
  String get forkLastThirtyRuns {
    return Intl.message(
      'Last 30 completed tests',
      name: 'forkLastThirtyRuns',
      desc: '',
      args: [],
    );
  }

  /// `Automatic fallback strategy`
  String get forkAutoFallback {
    return Intl.message(
      'Automatic fallback strategy',
      name: 'forkAutoFallback',
      desc: '',
      args: [],
    );
  }

  /// `Check now`
  String get forkCheckNow {
    return Intl.message('Check now', name: 'forkCheckNow', desc: '', args: []);
  }

  /// `History is empty`
  String get forkEmptyHistory {
    return Intl.message(
      'History is empty',
      name: 'forkEmptyHistory',
      desc: '',
      args: [],
    );
  }

  /// `Previously saved test`
  String get forkPreviousRun {
    return Intl.message(
      'Previously saved test',
      name: 'forkPreviousRun',
      desc: '',
      args: [],
    );
  }

  /// `Completed with error`
  String get forkCompletedWithError {
    return Intl.message(
      'Completed with error',
      name: 'forkCompletedWithError',
      desc: '',
      args: [],
    );
  }

  /// `Apply strategy?`
  String get forkApplyStrategy {
    return Intl.message(
      'Apply strategy?',
      name: 'forkApplyStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Auto-tuning results`
  String get forkTuneResults {
    return Intl.message(
      'Auto-tuning results',
      name: 'forkTuneResults',
      desc: '',
      args: [],
    );
  }

  /// `Smart Hosts`
  String get forkSmartHosts {
    return Intl.message(
      'Smart Hosts',
      name: 'forkSmartHosts',
      desc: '',
      args: [],
    );
  }

  /// `Management`
  String get forkManagement {
    return Intl.message(
      'Management',
      name: 'forkManagement',
      desc: '',
      args: [],
    );
  }

  /// `Enable Smart Hosts`
  String get forkEnableSmartHosts {
    return Intl.message(
      'Enable Smart Hosts',
      name: 'forkEnableSmartHosts',
      desc: '',
      args: [],
    );
  }

  /// `Automatic updates`
  String get forkAutoUpdate {
    return Intl.message(
      'Automatic updates',
      name: 'forkAutoUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Update interval`
  String get forkUpdateInterval {
    return Intl.message(
      'Update interval',
      name: 'forkUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `Update now`
  String get forkUpdateNow {
    return Intl.message(
      'Update now',
      name: 'forkUpdateNow',
      desc: '',
      args: [],
    );
  }

  /// `Sources`
  String get forkSources {
    return Intl.message('Sources', name: 'forkSources', desc: '', args: []);
  }

  /// `Ad blocking`
  String get forkAdBlock {
    return Intl.message('Ad blocking', name: 'forkAdBlock', desc: '', args: []);
  }

  /// `Custom HTTPS sources`
  String get forkCustomHttpsSources {
    return Intl.message(
      'Custom HTTPS sources',
      name: 'forkCustomHttpsSources',
      desc: '',
      args: [],
    );
  }

  /// `YouTube optimization`
  String get forkYouTubeOptimization {
    return Intl.message(
      'YouTube optimization',
      name: 'forkYouTubeOptimization',
      desc: '',
      args: [],
    );
  }

  /// `Use community list`
  String get forkCommunityList {
    return Intl.message(
      'Use community list',
      name: 'forkCommunityList',
      desc: '',
      args: [],
    );
  }

  /// `Block measured slow CDNs`
  String get forkSlowCdn {
    return Intl.message(
      'Block measured slow CDNs',
      name: 'forkSlowCdn',
      desc: '',
      args: [],
    );
  }

  /// `Automatic CDN speed check`
  String get forkAutoCdn {
    return Intl.message(
      'Automatic CDN speed check',
      name: 'forkAutoCdn',
      desc: '',
      args: [],
    );
  }

  /// `Speed threshold`
  String get forkSpeedThreshold {
    return Intl.message(
      'Speed threshold',
      name: 'forkSpeedThreshold',
      desc: '',
      args: [],
    );
  }

  /// `Measurement retention`
  String get forkRetention {
    return Intl.message(
      'Measurement retention',
      name: 'forkRetention',
      desc: '',
      args: [],
    );
  }

  /// `Check CDN speed`
  String get forkCheckCdn {
    return Intl.message(
      'Check CDN speed',
      name: 'forkCheckCdn',
      desc: '',
      args: [],
    );
  }

  /// `Reset measurements`
  String get forkResetMeasurements {
    return Intl.message(
      'Reset measurements',
      name: 'forkResetMeasurements',
      desc: '',
      args: [],
    );
  }

  /// `Received Hosts`
  String get forkReceivedHosts {
    return Intl.message(
      'Received Hosts',
      name: 'forkReceivedHosts',
      desc: '',
      args: [],
    );
  }

  /// `Exclusions`
  String get forkExclusions {
    return Intl.message(
      'Exclusions',
      name: 'forkExclusions',
      desc: '',
      args: [],
    );
  }

  /// `View automatic entries`
  String get forkViewAutoHosts {
    return Intl.message(
      'View automatic entries',
      name: 'forkViewAutoHosts',
      desc: '',
      args: [],
    );
  }

  /// `View applied Hosts`
  String get forkViewAppliedHosts {
    return Intl.message(
      'View applied Hosts',
      name: 'forkViewAppliedHosts',
      desc: '',
      args: [],
    );
  }

  /// `Applied Hosts`
  String get forkAppliedHosts {
    return Intl.message(
      'Applied Hosts',
      name: 'forkAppliedHosts',
      desc: '',
      args: [],
    );
  }

  /// `Conflicts only`
  String get forkOnlyConflicts {
    return Intl.message(
      'Conflicts only',
      name: 'forkOnlyConflicts',
      desc: '',
      args: [],
    );
  }

  /// `Source not confirmed`
  String get forkUnknownSource {
    return Intl.message(
      'Source not confirmed',
      name: 'forkUnknownSource',
      desc: '',
      args: [],
    );
  }

  /// `Manual Hosts`
  String get forkManualHosts {
    return Intl.message(
      'Manual Hosts',
      name: 'forkManualHosts',
      desc: '',
      args: [],
    );
  }

  /// `Profile / script`
  String get forkProfileScript {
    return Intl.message(
      'Profile / script',
      name: 'forkProfileScript',
      desc: '',
      args: [],
    );
  }

  /// `Helper service`
  String get forkHelperService {
    return Intl.message(
      'Helper service',
      name: 'forkHelperService',
      desc: '',
      args: [],
    );
  }

  /// `Reinstall Helper`
  String get forkReinstallHelper {
    return Intl.message(
      'Reinstall Helper',
      name: 'forkReinstallHelper',
      desc: '',
      args: [],
    );
  }

  /// `Mihomo connection protection`
  String get forkMihomoProtection {
    return Intl.message(
      'Mihomo connection protection',
      name: 'forkMihomoProtection',
      desc: '',
      args: [],
    );
  }

  /// `Excluded IPs and subnets`
  String get forkExcludedIps {
    return Intl.message(
      'Excluded IPs and subnets',
      name: 'forkExcludedIps',
      desc: '',
      args: [],
    );
  }

  /// `Excluded domains`
  String get forkExcludedDomains {
    return Intl.message(
      'Excluded domains',
      name: 'forkExcludedDomains',
      desc: '',
      args: [],
    );
  }

  /// `Refresh exclusions`
  String get forkRefreshExclusions {
    return Intl.message(
      'Refresh exclusions',
      name: 'forkRefreshExclusions',
      desc: '',
      args: [],
    );
  }

  /// `Zapret lists`
  String get forkZapretLists {
    return Intl.message(
      'Zapret lists',
      name: 'forkZapretLists',
      desc: '',
      args: [],
    );
  }

  /// `List file`
  String get forkListFile {
    return Intl.message('List file', name: 'forkListFile', desc: '', args: []);
  }

  /// `Edit list`
  String get forkEditList {
    return Intl.message('Edit list', name: 'forkEditList', desc: '', args: []);
  }

  /// `Update lists`
  String get forkUpdateLists {
    return Intl.message(
      'Update lists',
      name: 'forkUpdateLists',
      desc: '',
      args: [],
    );
  }

  /// `Reload lists`
  String get forkReloadLists {
    return Intl.message(
      'Reload lists',
      name: 'forkReloadLists',
      desc: '',
      args: [],
    );
  }

  /// `Verbose Zapret journal`
  String get forkVerboseEngine {
    return Intl.message(
      'Verbose Zapret journal',
      name: 'forkVerboseEngine',
      desc: '',
      args: [],
    );
  }

  /// `Reset settings`
  String get forkResetSettings {
    return Intl.message(
      'Reset settings',
      name: 'forkResetSettings',
      desc: '',
      args: [],
    );
  }

  /// `Mode`
  String get forkMode {
    return Intl.message('Mode', name: 'forkMode', desc: '', args: []);
  }

  /// `Processing mode`
  String get forkProcessingMode {
    return Intl.message(
      'Processing mode',
      name: 'forkProcessingMode',
      desc: '',
      args: [],
    );
  }

  /// `Zapret strategies`
  String get forkZapretStrategies {
    return Intl.message(
      'Zapret strategies',
      name: 'forkZapretStrategies',
      desc: '',
      args: [],
    );
  }

  /// `Strategy catalog unavailable`
  String get forkCatalogUnavailable {
    return Intl.message(
      'Strategy catalog unavailable',
      name: 'forkCatalogUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Failed to save settings`
  String get forkSaveSettingsFailed {
    return Intl.message(
      'Failed to save settings',
      name: 'forkSaveSettingsFailed',
      desc: '',
      args: [],
    );
  }

  /// `Very fast`
  String get forkVeryFast {
    return Intl.message('Very fast', name: 'forkVeryFast', desc: '', args: []);
  }

  /// `Fast`
  String get forkFast {
    return Intl.message('Fast', name: 'forkFast', desc: '', args: []);
  }

  /// `Full`
  String get forkFull {
    return Intl.message('Full', name: 'forkFull', desc: '', args: []);
  }

  /// `YouTube screening, up to 5 finalists, stop at 6/6`
  String get forkVeryFastDesc {
    return Intl.message(
      'YouTube screening, up to 5 finalists, stop at 6/6',
      name: 'forkVeryFastDesc',
      desc: '',
      args: [],
    );
  }

  /// `YouTube screening, up to 5 finalists, two verification runs`
  String get forkFastDesc {
    return Intl.message(
      'YouTube screening, up to 5 finalists, two verification runs',
      name: 'forkFastDesc',
      desc: '',
      args: [],
    );
  }

  /// `All strategies, two full runs each`
  String get forkFullDesc {
    return Intl.message(
      'All strategies, two full runs each',
      name: 'forkFullDesc',
      desc: '',
      args: [],
    );
  }

  /// `Launch or test error`
  String get forkTrialError {
    return Intl.message(
      'Launch or test error',
      name: 'forkTrialError',
      desc: '',
      args: [],
    );
  }

  /// `Successful`
  String get forkSuccess {
    return Intl.message('Successful', name: 'forkSuccess', desc: '', args: []);
  }

  /// `Screening failed`
  String get forkScreenFailed {
    return Intl.message(
      'Screening failed',
      name: 'forkScreenFailed',
      desc: '',
      args: [],
    );
  }

  /// `Screening only`
  String get forkScreenOnly {
    return Intl.message(
      'Screening only',
      name: 'forkScreenOnly',
      desc: '',
      args: [],
    );
  }

  /// `Partially successful`
  String get forkPartialSuccess {
    return Intl.message(
      'Partially successful',
      name: 'forkPartialSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Test failed`
  String get forkTestFailed {
    return Intl.message(
      'Test failed',
      name: 'forkTestFailed',
      desc: '',
      args: [],
    );
  }

  /// `Restricted / high latency`
  String get forkDegraded {
    return Intl.message(
      'Restricted / high latency',
      name: 'forkDegraded',
      desc: '',
      args: [],
    );
  }

  /// `No connection`
  String get forkNoConnection {
    return Intl.message(
      'No connection',
      name: 'forkNoConnection',
      desc: '',
      args: [],
    );
  }

  /// `Not confirmed`
  String get forkUnconfirmed {
    return Intl.message(
      'Not confirmed',
      name: 'forkUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Server did not respond`
  String get forkNoResponse {
    return Intl.message(
      'Server did not respond',
      name: 'forkNoResponse',
      desc: '',
      args: [],
    );
  }

  /// `High latency`
  String get forkHighLatency {
    return Intl.message(
      'High latency',
      name: 'forkHighLatency',
      desc: '',
      args: [],
    );
  }

  /// `Connection available`
  String get forkReachable {
    return Intl.message(
      'Connection available',
      name: 'forkReachable',
      desc: '',
      args: [],
    );
  }

  /// `Mihomo core unavailable`
  String get forkCoreUnavailable {
    return Intl.message(
      'Mihomo core unavailable',
      name: 'forkCoreUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `No core response`
  String get forkNoCoreResponse {
    return Intl.message(
      'No core response',
      name: 'forkNoCoreResponse',
      desc: '',
      args: [],
    );
  }

  /// `No verified result`
  String get forkNoVerifiedResult {
    return Intl.message(
      'No verified result',
      name: 'forkNoVerifiedResult',
      desc: '',
      args: [],
    );
  }

  /// `Active strategy`
  String get forkActiveStrategy {
    return Intl.message(
      'Active strategy',
      name: 'forkActiveStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Selected strategy`
  String get forkSelectedStrategy {
    return Intl.message(
      'Selected strategy',
      name: 'forkSelectedStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Undefined`
  String get forkUndefined {
    return Intl.message('Undefined', name: 'forkUndefined', desc: '', args: []);
  }

  /// `Not selected`
  String get forkNotSelected {
    return Intl.message(
      'Not selected',
      name: 'forkNotSelected',
      desc: '',
      args: [],
    );
  }

  /// `Network latency · HTTPS`
  String get forkHttpsLatency {
    return Intl.message(
      'Network latency · HTTPS',
      name: 'forkHttpsLatency',
      desc: '',
      args: [],
    );
  }

  /// `Choose Zapret strategy`
  String get forkChooseStrategy {
    return Intl.message(
      'Choose Zapret strategy',
      name: 'forkChooseStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Checking`
  String get forkChecking {
    return Intl.message('Checking', name: 'forkChecking', desc: '', args: []);
  }

  /// `Slow`
  String get forkSlow {
    return Intl.message('Slow', name: 'forkSlow', desc: '', args: []);
  }

  /// `No response`
  String get forkNoReply {
    return Intl.message('No response', name: 'forkNoReply', desc: '', args: []);
  }

  /// `Using cached or bundled list`
  String get forkUseCache {
    return Intl.message(
      'Using cached or bundled list',
      name: 'forkUseCache',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded from fallback source`
  String get forkFallbackDownloaded {
    return Intl.message(
      'Downloaded from fallback source',
      name: 'forkFallbackDownloaded',
      desc: '',
      args: [],
    );
  }

  /// `Automatic retries every 15 minutes`
  String get forkRetryInterval {
    return Intl.message(
      'Automatic retries every 15 minutes',
      name: 'forkRetryInterval',
      desc: '',
      args: [],
    );
  }

  /// `Not updated yet`
  String get forkNoUpdate {
    return Intl.message(
      'Not updated yet',
      name: 'forkNoUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Daily, disabled by default`
  String get forkDailyOff {
    return Intl.message(
      'Daily, disabled by default',
      name: 'forkDailyOff',
      desc: '',
      args: [],
    );
  }

  /// `Actual video stream via DIRECT`
  String get forkRealDirect {
    return Intl.message(
      'Actual video stream via DIRECT',
      name: 'forkRealDirect',
      desc: '',
      args: [],
    );
  }

  /// `Do not add automatically`
  String get forkExcludeAuto {
    return Intl.message(
      'Do not add automatically',
      name: 'forkExcludeAuto',
      desc: '',
      args: [],
    );
  }

  /// `All entries applied in Mihomo`
  String get forkAllApplied {
    return Intl.message(
      'All entries applied in Mihomo',
      name: 'forkAllApplied',
      desc: '',
      args: [],
    );
  }

  /// `Conflict`
  String get forkConflict {
    return Intl.message('Conflict', name: 'forkConflict', desc: '', args: []);
  }

  /// `Conflicts`
  String get forkConflicts {
    return Intl.message('Conflicts', name: 'forkConflicts', desc: '', args: []);
  }

  /// `Matches`
  String get forkSourceMatches {
    return Intl.message(
      'Matches',
      name: 'forkSourceMatches',
      desc: '',
      args: [],
    );
  }

  /// `Applies at next Zapret start`
  String get forkNextZapretStart {
    return Intl.message(
      'Applies at next Zapret start',
      name: 'forkNextZapretStart',
      desc: '',
      args: [],
    );
  }

  /// `Debug shows raw winws/winws2 output.`
  String get forkEngineDebugTip {
    return Intl.message(
      'Debug shows raw winws/winws2 output.',
      name: 'forkEngineDebugTip',
      desc: '',
      args: [],
    );
  }

  /// `Zapret HTTPS check interval`
  String get forkHttpsInterval {
    return Intl.message(
      'Zapret HTTPS check interval',
      name: 'forkHttpsInterval',
      desc: '',
      args: [],
    );
  }

  /// `Recover core after a crash`
  String get forkCoreRecovery {
    return Intl.message(
      'Recover core after a crash',
      name: 'forkCoreRecovery',
      desc: '',
      args: [],
    );
  }

  /// `Selected server check interval`
  String get forkSelectedPingInterval {
    return Intl.message(
      'Selected server check interval',
      name: 'forkSelectedPingInterval',
      desc: '',
      args: [],
    );
  }

  /// `Other server check interval`
  String get forkOtherPingInterval {
    return Intl.message(
      'Other server check interval',
      name: 'forkOtherPingInterval',
      desc: '',
      args: [],
    );
  }

  /// `Disabled`
  String get forkDisabled {
    return Intl.message('Disabled', name: 'forkDisabled', desc: '', args: []);
  }

  /// `Last 500 events. Local archive is collected while the app runs.`
  String get forkLogFooter {
    return Intl.message(
      'Last 500 events. Local archive is collected while the app runs.',
      name: 'forkLogFooter',
      desc: '',
      args: [],
    );
  }

  /// `No saved logs for today`
  String get forkNoTodayLogs {
    return Intl.message(
      'No saved logs for today',
      name: 'forkNoTodayLogs',
      desc: '',
      args: [],
    );
  }

  /// `Failed to export logs`
  String get forkExportLogsFailed {
    return Intl.message(
      'Failed to export logs',
      name: 'forkExportLogsFailed',
      desc: '',
      args: [],
    );
  }

  /// `Not requested / VPN off`
  String get forkTunNotRequested {
    return Intl.message(
      'Not requested / VPN off',
      name: 'forkTunNotRequested',
      desc: '',
      args: [],
    );
  }

  /// `Core reports TUN failure`
  String get forkTunFailure {
    return Intl.message(
      'Core reports TUN failure',
      name: 'forkTunFailure',
      desc: '',
      args: [],
    );
  }

  /// `No TUN failure reported by core (not a traffic test)`
  String get forkTunNoFailure {
    return Intl.message(
      'No TUN failure reported by core (not a traffic test)',
      name: 'forkTunNoFailure',
      desc: '',
      args: [],
    );
  }

  /// `Driver not found among running services`
  String get forkDriverNotFound {
    return Intl.message(
      'Driver not found among running services',
      name: 'forkDriverNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Latest DIRECT results, not proof of WinDivert interception`
  String get forkLatestDirect {
    return Intl.message(
      'Latest DIRECT results, not proof of WinDivert interception',
      name: 'forkLatestDirect',
      desc: '',
      args: [],
    );
  }

  /// `Archive saved`
  String get forkArchiveSaved {
    return Intl.message(
      'Archive saved',
      name: 'forkArchiveSaved',
      desc: '',
      args: [],
    );
  }

  /// `WinDivert filters`
  String get forkWinDivertFilters {
    return Intl.message(
      'WinDivert filters',
      name: 'forkWinDivertFilters',
      desc: '',
      args: [],
    );
  }

  /// `Traffic processing lists`
  String get forkTrafficLists {
    return Intl.message(
      'Traffic processing lists',
      name: 'forkTrafficLists',
      desc: '',
      args: [],
    );
  }

  /// `Very fast, fast or full · Mihomo DIRECT`
  String get forkTuneModesHint {
    return Intl.message(
      'Very fast, fast or full · Mihomo DIRECT',
      name: 'forkTuneModesHint',
      desc: '',
      args: [],
    );
  }

  /// `Three failed checks; only confirmed candidates; rollback on failure`
  String get forkFallbackHint {
    return Intl.message(
      'Three failed checks; only confirmed candidates; rollback on failure',
      name: 'forkFallbackHint',
      desc: '',
      args: [],
    );
  }

  /// `No finalists with a positive score. Preliminary screening is shown separately.`
  String get forkNoFinalists {
    return Intl.message(
      'No finalists with a positive score. Preliminary screening is shown separately.',
      name: 'forkNoFinalists',
      desc: '',
      args: [],
    );
  }

  /// `The top five are highlighted and ranked. Confirmed strategies can be applied.`
  String get forkLiveTopFive {
    return Intl.message(
      'The top five are highlighted and ranked. Confirmed strategies can be applied.',
      name: 'forkLiveTopFive',
      desc: '',
      args: [],
    );
  }

  /// `The top five are highlighted and ranked. History is read-only.`
  String get forkHistoryTopFive {
    return Intl.message(
      'The top five are highlighted and ranked. History is read-only.',
      name: 'forkHistoryTopFive',
      desc: '',
      args: [],
    );
  }

  /// `Scoring: working = 2, restricted = 1, no response = 0. Full test: 0–6; screening: YouTube only, 0–2. GoogleVideo is additional. Discord Voice API does not test voice UDP.`
  String get forkScoringHint {
    return Intl.message(
      'Scoring: working = 2, restricted = 1, no response = 0. Full test: 0–6; screening: YouTube only, 0–2. GoogleVideo is additional. Discord Voice API does not test voice UDP.',
      name: 'forkScoringHint',
      desc: '',
      args: [],
    );
  }

  /// `Discord and GoogleVideo were not tested.`
  String get forkScreeningHint {
    return Intl.message(
      'Discord and GoogleVideo were not tested.',
      name: 'forkScreeningHint',
      desc: '',
      args: [],
    );
  }

  /// `When Zapret is running, the mode is applied immediately by restarting it.`
  String get forkModeRestartHint {
    return Intl.message(
      'When Zapret is running, the mode is applied immediately by restarting it.',
      name: 'forkModeRestartHint',
      desc: '',
      args: [],
    );
  }

  /// `average`
  String get forkAverage {
    return Intl.message('average', name: 'forkAverage', desc: '', args: []);
  }

  /// `Source returned an empty or too short file`
  String get forkEmptySourceFile {
    return Intl.message(
      'Source returned an empty or too short file',
      name: 'forkEmptySourceFile',
      desc: '',
      args: [],
    );
  }

  /// `Update rejected: source has no entries`
  String get forkSourceNoEntries {
    return Intl.message(
      'Update rejected: source has no entries',
      name: 'forkSourceNoEntries',
      desc: '',
      args: [],
    );
  }

  /// `Empty template; local file retained`
  String get forkKeepEmptyTemplate {
    return Intl.message(
      'Empty template; local file retained',
      name: 'forkKeepEmptyTemplate',
      desc: '',
      args: [],
    );
  }

  /// `Updated file exceeds the 2 MiB limit`
  String get forkListSizeLimit {
    return Intl.message(
      'Updated file exceeds the 2 MiB limit',
      name: 'forkListSizeLimit',
      desc: '',
      args: [],
    );
  }

  /// `File changed during download; update stopped to preserve the concurrent edit`
  String get forkConcurrentEdit {
    return Intl.message(
      'File changed during download; update stopped to preserve the concurrent edit',
      name: 'forkConcurrentEdit',
      desc: '',
      args: [],
    );
  }

  /// `Files updated`
  String get forkFilesUpdated {
    return Intl.message(
      'Files updated',
      name: 'forkFilesUpdated',
      desc: '',
      args: [],
    );
  }

  /// `User files (*-user.txt) were not overwritten.`
  String get forkUserFilesKept {
    return Intl.message(
      'User files (*-user.txt) were not overwritten.',
      name: 'forkUserFilesKept',
      desc: '',
      args: [],
    );
  }

  /// `Concurrent edit detected; automatic rollback skipped to preserve the edit`
  String get forkRollbackConcurrent {
    return Intl.message(
      'Concurrent edit detected; automatic rollback skipped to preserve the edit',
      name: 'forkRollbackConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Could not verify the write result`
  String get forkWriteVerificationFailed {
    return Intl.message(
      'Could not verify the write result',
      name: 'forkWriteVerificationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not confirm or fully roll back the result`
  String get forkRollbackUnconfirmed {
    return Intl.message(
      'Could not confirm or fully roll back the result',
      name: 'forkRollbackUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Update did not finish. Changed files were automatically restored from .bak.`
  String get forkRollbackRestored {
    return Intl.message(
      'Update did not finish. Changed files were automatically restored from .bak.',
      name: 'forkRollbackRestored',
      desc: '',
      args: [],
    );
  }

  /// `Reinstall Helper service?`
  String get forkReinstallHelperQuestion {
    return Intl.message(
      'Reinstall Helper service?',
      name: 'forkReinstallHelperQuestion',
      desc: '',
      args: [],
    );
  }

  /// `The service will be replaced with the version in the current FlClashZ folder. Helper will stop Mihomo Core and Zapret during reinstallation; VPN and bypass will be temporarily interrupted. Start them again after the update. Do not move or delete the FlClashZ folder after reinstalling the service.`
  String get forkReinstallHelperHint {
    return Intl.message(
      'The service will be replaced with the version in the current FlClashZ folder. Helper will stop Mihomo Core and Zapret during reinstallation; VPN and bypass will be temporarily interrupted. Start them again after the update. Do not move or delete the FlClashZ folder after reinstalling the service.',
      name: 'forkReinstallHelperHint',
      desc: '',
      args: [],
    );
  }

  /// `Helper service reinstalled. Zapret2 catalog loaded.`
  String get forkHelperReinstalled {
    return Intl.message(
      'Helper service reinstalled. Zapret2 catalog loaded.',
      name: 'forkHelperReinstalled',
      desc: '',
      args: [],
    );
  }

  /// `Helper restores the process, up to three attempts`
  String get forkWatchdogHint {
    return Intl.message(
      'Helper restores the process, up to three attempts',
      name: 'forkWatchdogHint',
      desc: '',
      args: [],
    );
  }

  /// `Auto-restart Mihomo`
  String get autoRestartMihomo {
    return Intl.message(
      'Auto-restart Mihomo',
      name: 'autoRestartMihomo',
      desc: '',
      args: [],
    );
  }

  /// `Auto-restart Zapret`
  String get autoRestartZapret {
    return Intl.message(
      'Auto-restart Zapret',
      name: 'autoRestartZapret',
      desc: '',
      args: [],
    );
  }

  /// `Start Zapret with Mihomo`
  String get forkStartWithMihomo {
    return Intl.message(
      'Start Zapret with Mihomo',
      name: 'forkStartWithMihomo',
      desc: '',
      args: [],
    );
  }

  /// `Zapret also stops when Mihomo stops`
  String get forkStopWithMihomo {
    return Intl.message(
      'Zapret also stops when Mihomo stops',
      name: 'forkStopWithMihomo',
      desc: '',
      args: [],
    );
  }

  /// `Update the shared Mihomo and Zapret service from the current FlClashZ folder`
  String get forkReinstallHelperDesc {
    return Intl.message(
      'Update the shared Mihomo and Zapret service from the current FlClashZ folder',
      name: 'forkReinstallHelperDesc',
      desc: '',
      args: [],
    );
  }

  /// `Automatically from the profile`
  String get forkAutomaticFromProfile {
    return Intl.message(
      'Automatically from the profile',
      name: 'forkAutomaticFromProfile',
      desc: '',
      args: [],
    );
  }

  /// `hosts, proxies, DNS, fake-ip and route-exclude-address. Lists are generated separately; profile settings are unchanged.`
  String get forkProtectionHint {
    return Intl.message(
      'hosts, proxies, DNS, fake-ip and route-exclude-address. Lists are generated separately; profile settings are unchanged.',
      name: 'forkProtectionHint',
      desc: '',
      args: [],
    );
  }

  /// `Download current lists while retaining local entries`
  String get forkUpdateListsHint {
    return Intl.message(
      'Download current lists while retaining local entries',
      name: 'forkUpdateListsHint',
      desc: '',
      args: [],
    );
  }

  /// `Reload files from disk`
  String get forkReloadListsHint {
    return Intl.message(
      'Reload files from disk',
      name: 'forkReloadListsHint',
      desc: '',
      args: [],
    );
  }

  /// `Four main lists are updated. User files (*-user.txt) are retained. A .bak is created before writing. Restart Zapret after changes. youtube-bad-nodes.txt and list-auto.txt are not updated.`
  String get forkListsFooter {
    return Intl.message(
      'Four main lists are updated. User files (*-user.txt) are retained. A .bak is created before writing. Restart Zapret after changes. youtube-bad-nodes.txt and list-auto.txt are not updated.',
      name: 'forkListsFooter',
      desc: '',
      args: [],
    );
  }

  /// `Uses Mihomo Hosts. Windows hosts and DNS settings are unchanged. Profile and manual entries take priority.`
  String get forkSmartHostsHint {
    return Intl.message(
      'Uses Mihomo Hosts. Windows hosts and DNS settings are unchanged. Profile and manual entries take priority.',
      name: 'forkSmartHostsHint',
      desc: '',
      args: [],
    );
  }

  /// `DNS + SNI proxy for services subject to IP blocks (ChatGPT, Spotify, Twitch, etc.)`
  String get forkMalwHint {
    return Intl.message(
      'DNS + SNI proxy for services subject to IP blocks (ChatGPT, Spotify, Twitch, etc.)',
      name: 'forkMalwHint',
      desc: '',
      args: [],
    );
  }

  /// `GeoHide Hosts: IPs and proxies for blocked services`
  String get forkGeoHideHint {
    return Intl.message(
      'GeoHide Hosts: IPs and proxies for blocked services',
      name: 'forkGeoHideHint',
      desc: '',
      args: [],
    );
  }

  /// `Problematic CDNs from the Zapret2 GUI list are redirected to 127.0.0.2`
  String get forkYoutubeListHint {
    return Intl.message(
      'Problematic CDNs from the Zapret2 GUI list are redirected to 127.0.0.2',
      name: 'forkYoutubeListHint',
      desc: '',
      args: [],
    );
  }

  /// `Fast`
  String get forkCdnFast {
    return Intl.message('Fast', name: 'forkCdnFast', desc: '', args: []);
  }

  /// `Measurements use signed video stream URLs and up to 3 MiB per node. Unknown results do not create blocks. Old measurements expire automatically.`
  String get forkCdnHint {
    return Intl.message(
      'Measurements use signed video stream URLs and up to 3 MiB per node. Unknown results do not create blocks. Old measurements expire automatically.',
      name: 'forkCdnHint',
      desc: '',
      args: [],
    );
  }

  /// `Strategy changed during the check; result discarded`
  String get forkCdnProcessChanged {
    return Intl.message(
      'Strategy changed during the check; result discarded',
      name: 'forkCdnProcessChanged',
      desc: '',
      args: [],
    );
  }

  /// `Check already running`
  String get forkCdnCheckBusy {
    return Intl.message(
      'Check already running',
      name: 'forkCdnCheckBusy',
      desc: '',
      args: [],
    );
  }

  /// `No free probe slot or timed out`
  String get forkCdnProbeBusy {
    return Intl.message(
      'No free probe slot or timed out',
      name: 'forkCdnProbeBusy',
      desc: '',
      args: [],
    );
  }

  /// `DIRECT route not confirmed`
  String get forkDirectUnconfirmed {
    return Intl.message(
      'DIRECT route not confirmed',
      name: 'forkDirectUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `YouTube page error`
  String get forkCdnWatchHttp {
    return Intl.message(
      'YouTube page error',
      name: 'forkCdnWatchHttp',
      desc: '',
      args: [],
    );
  }

  /// `YouTube did not return direct video URLs`
  String get forkCdnNoStreamUrls {
    return Intl.message(
      'YouTube did not return direct video URLs',
      name: 'forkCdnNoStreamUrls',
      desc: '',
      args: [],
    );
  }

  /// `Video URLs obtained`
  String get forkCdnStreamUrls {
    return Intl.message(
      'Video URLs obtained',
      name: 'forkCdnStreamUrls',
      desc: '',
      args: [],
    );
  }

  /// `Node already mapped to a local address`
  String get forkCdnLocalMapping {
    return Intl.message(
      'Node already mapped to a local address',
      name: 'forkCdnLocalMapping',
      desc: '',
      args: [],
    );
  }

  /// `Rejected CDN redirect`
  String get forkCdnRedirectRejected {
    return Intl.message(
      'Rejected CDN redirect',
      name: 'forkCdnRedirectRejected',
      desc: '',
      args: [],
    );
  }

  /// `CDN response error`
  String get forkCdnStreamHttp {
    return Intl.message(
      'CDN response error',
      name: 'forkCdnStreamHttp',
      desc: '',
      args: [],
    );
  }

  /// `CDN did not return media`
  String get forkCdnNotMedia {
    return Intl.message(
      'CDN did not return media',
      name: 'forkCdnNotMedia',
      desc: '',
      args: [],
    );
  }

  /// `Insufficient measurement sample`
  String get forkCdnInsufficientSample {
    return Intl.message(
      'Insufficient measurement sample',
      name: 'forkCdnInsufficientSample',
      desc: '',
      args: [],
    );
  }

  /// `Overall check time expired`
  String get forkCdnBudgetExhausted {
    return Intl.message(
      'Overall check time expired',
      name: 'forkCdnBudgetExhausted',
      desc: '',
      args: [],
    );
  }

  /// `No reliable measurements; lists unchanged`
  String get forkCdnNoMeasurements {
    return Intl.message(
      'No reliable measurements; lists unchanged',
      name: 'forkCdnNoMeasurements',
      desc: '',
      args: [],
    );
  }

  /// `Measured`
  String get forkCdnMeasured {
    return Intl.message(
      'Measured',
      name: 'forkCdnMeasured',
      desc: '',
      args: [],
    );
  }

  /// `Verification run`
  String get forkControlRun {
    return Intl.message(
      'Verification run',
      name: 'forkControlRun',
      desc: '',
      args: [],
    );
  }

  /// `A connected Mihomo core and strategy catalog are required.`
  String get forkTuneRequirements {
    return Intl.message(
      'A connected Mihomo core and strategy catalog are required.',
      name: 'forkTuneRequirements',
      desc: '',
      args: [],
    );
  }

  /// `Preparing`
  String get forkPreparing {
    return Intl.message('Preparing', name: 'forkPreparing', desc: '', args: []);
  }

  /// `Engine stopped or changed PID during the check`
  String get forkEngineChanged {
    return Intl.message(
      'Engine stopped or changed PID during the check',
      name: 'forkEngineChanged',
      desc: '',
      args: [],
    );
  }

  /// `Engine exited during the check`
  String get forkEngineExited {
    return Intl.message(
      'Engine exited during the check',
      name: 'forkEngineExited',
      desc: '',
      args: [],
    );
  }

  /// `Test interrupted; previous results retained`
  String get forkTuneInterrupted {
    return Intl.message(
      'Test interrupted; previous results retained',
      name: 'forkTuneInterrupted',
      desc: '',
      args: [],
    );
  }

  /// `Found 6/6; test finished early`
  String get forkTuneEarlyStop {
    return Intl.message(
      'Found 6/6; test finished early',
      name: 'forkTuneEarlyStop',
      desc: '',
      args: [],
    );
  }

  /// `Could not save auto-tuning history`
  String get forkHistorySaveFailed {
    return Intl.message(
      'Could not save auto-tuning history',
      name: 'forkHistorySaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not save auto-tuning results`
  String get forkTuneSaveFailed {
    return Intl.message(
      'Could not save auto-tuning results',
      name: 'forkTuneSaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not restore original state`
  String get forkRestoreStateFailed {
    return Intl.message(
      'Could not restore original state',
      name: 'forkRestoreStateFailed',
      desc: '',
      args: [],
    );
  }

  /// `additional`
  String get forkAdditional {
    return Intl.message(
      'additional',
      name: 'forkAdditional',
      desc: '',
      args: [],
    );
  }

  /// `Last error`
  String get forkLastError {
    return Intl.message(
      'Last error',
      name: 'forkLastError',
      desc: '',
      args: [],
    );
  }

  /// `Strategy failed to start`
  String get forkStrategyLaunchFailed {
    return Intl.message(
      'Strategy failed to start',
      name: 'forkStrategyLaunchFailed',
      desc: '',
      args: [],
    );
  }

  /// `Helper unavailable during a Zapret operation; retry after it finishes`
  String get forkHelperBusy {
    return Intl.message(
      'Helper unavailable during a Zapret operation; retry after it finishes',
      name: 'forkHelperBusy',
      desc: '',
      args: [],
    );
  }

  /// `Mihomo configuration has not been applied yet`
  String get forkCoreNotApplied {
    return Intl.message(
      'Mihomo configuration has not been applied yet',
      name: 'forkCoreNotApplied',
      desc: '',
      args: [],
    );
  }

  /// `No confirmed Mihomo configuration for Zapret protection`
  String get forkCoreProtectionMissing {
    return Intl.message(
      'No confirmed Mihomo configuration for Zapret protection',
      name: 'forkCoreProtectionMissing',
      desc: '',
      args: [],
    );
  }

  /// `Helper unavailable: Zapret stop is not confirmed`
  String get forkStopUnconfirmed {
    return Intl.message(
      'Helper unavailable: Zapret stop is not confirmed',
      name: 'forkStopUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Zapret operation did not finish after stopping`
  String get forkStopPending {
    return Intl.message(
      'Zapret operation did not finish after stopping',
      name: 'forkStopPending',
      desc: '',
      args: [],
    );
  }

  /// `Zapret is still running`
  String get forkStillRunning {
    return Intl.message(
      'Zapret is still running',
      name: 'forkStillRunning',
      desc: '',
      args: [],
    );
  }

  /// `Wait for the current Mihomo operation to finish`
  String get forkCoreBusy {
    return Intl.message(
      'Wait for the current Mihomo operation to finish',
      name: 'forkCoreBusy',
      desc: '',
      args: [],
    );
  }

  /// `Core journal`
  String get forkCoreJournal {
    return Intl.message(
      'Core journal',
      name: 'forkCoreJournal',
      desc: '',
      args: [],
    );
  }

  /// `Journals`
  String get forkJournals {
    return Intl.message(
      'Journals',
      name: 'forkJournals',
      desc: '',
      args: [],
    );
  }

  /// `Update channel`
  String get forkUpdateChannel {
    return Intl.message(
      'Update channel',
      name: 'forkUpdateChannel',
      desc: '',
      args: [],
    );
  }

  /// `Could not restore Mihomo after the Helper check or update`
  String get forkCoreRecoveryFailed {
    return Intl.message(
      'Could not restore Mihomo after the Helper check or update',
      name: 'forkCoreRecoveryFailed',
      desc: '',
      args: [],
    );
  }

  /// `Mihomo recovered, but Zapret did not start`
  String get forkCoreRecoveredZapretStopped {
    return Intl.message(
      'Mihomo recovered, but Zapret did not start',
      name: 'forkCoreRecoveredZapretStopped',
      desc: '',
      args: [],
    );
  }

  /// `Helper checked, but Zapret did not start`
  String get forkHelperCheckedZapretStopped {
    return Intl.message(
      'Helper checked, but Zapret did not start',
      name: 'forkHelperCheckedZapretStopped',
      desc: '',
      args: [],
    );
  }

  /// `Helper checked. Start Mihomo before starting Zapret`
  String get forkHelperCheckedStartCore {
    return Intl.message(
      'Helper checked. Start Mihomo before starting Zapret',
      name: 'forkHelperCheckedStartCore',
      desc: '',
      args: [],
    );
  }

  /// `Zapret cannot be started right now`
  String get forkLaunchUnavailable {
    return Intl.message(
      'Zapret cannot be started right now',
      name: 'forkLaunchUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Helper updated, but the Zapret2 catalog is not yet available`
  String get forkHelperUpdatedCatalogMissing {
    return Intl.message(
      'Helper updated, but the Zapret2 catalog is not yet available',
      name: 'forkHelperUpdatedCatalogMissing',
      desc: '',
      args: [],
    );
  }

  /// `Helper unavailable. Restart the client and check service installation.`
  String get forkHelperUnavailableReinstall {
    return Intl.message(
      'Helper unavailable. Restart the client and check service installation.',
      name: 'forkHelperUnavailableReinstall',
      desc: '',
      args: [],
    );
  }

  /// `Invalid GitHub response`
  String get forkInvalidGithubResponse {
    return Intl.message(
      'Invalid GitHub response',
      name: 'forkInvalidGithubResponse',
      desc: '',
      args: [],
    );
  }

  /// `Source contains no valid entries`
  String get forkInvalidSourceEntries {
    return Intl.message(
      'Source contains no valid entries',
      name: 'forkInvalidSourceEntries',
      desc: '',
      args: [],
    );
  }

  /// `Primary`
  String get forkPrimarySource {
    return Intl.message(
      'Primary',
      name: 'forkPrimarySource',
      desc: '',
      args: [],
    );
  }

  /// `Fallback`
  String get forkBackupSource {
    return Intl.message(
      'Fallback',
      name: 'forkBackupSource',
      desc: '',
      args: [],
    );
  }

  /// `A unique name and HTTPS URL without credentials are required`
  String get forkCustomSourceValidation {
    return Intl.message(
      'A unique name and HTTPS URL without credentials are required',
      name: 'forkCustomSourceValidation',
      desc: '',
      args: [],
    );
  }

  /// `Only HTTPS sources are allowed`
  String get forkHttpsOnly {
    return Intl.message(
      'Only HTTPS sources are allowed',
      name: 'forkHttpsOnly',
      desc: '',
      args: [],
    );
  }

  /// `Empty response`
  String get forkEmptyResponse {
    return Intl.message(
      'Empty response',
      name: 'forkEmptyResponse',
      desc: '',
      args: [],
    );
  }

  /// `Invalid redirect`
  String get forkInvalidRedirect {
    return Intl.message(
      'Invalid redirect',
      name: 'forkInvalidRedirect',
      desc: '',
      args: [],
    );
  }

  /// `Source exceeds 10 MiB`
  String get forkSourceTooLarge {
    return Intl.message(
      'Source exceeds 10 MiB',
      name: 'forkSourceTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `Too many redirects`
  String get forkTooManyRedirects {
    return Intl.message(
      'Too many redirects',
      name: 'forkTooManyRedirects',
      desc: '',
      args: [],
    );
  }

  /// `Test speed`
  String get forkSpeedTest {
    return Intl.message(
      'Test speed',
      name: 'forkSpeedTest',
      desc: '',
      args: [],
    );
  }

  /// `Test speed of all nodes`
  String get forkSpeedTestAll {
    return Intl.message(
      'Test speed of all nodes',
      name: 'forkSpeedTestAll',
      desc: '',
      args: [],
    );
  }

  /// `Speed test service`
  String get forkSpeedTestUrl {
    return Intl.message(
      'Speed test service',
      name: 'forkSpeedTestUrl',
      desc: '',
      args: [],
    );
  }

  /// `DIRECT always uses Yandex Internetometer`
  String get forkDirectYandex {
    return Intl.message(
      'DIRECT always uses Yandex Internetometer',
      name: 'forkDirectYandex',
      desc: '',
      args: [],
    );
  }

  /// `Download test URL (GET)`
  String get forkSpeedDownloadUrl {
    return Intl.message(
      'Download test URL (GET)',
      name: 'forkSpeedDownloadUrl',
      desc: '',
      args: [],
    );
  }

  /// `Upload test URL (POST)`
  String get forkSpeedUploadUrl {
    return Intl.message(
      'Upload test URL (POST)',
      name: 'forkSpeedUploadUrl',
      desc: '',
      args: [],
    );
  }

  /// `MB/s`
  String get forkSpeedMbps {
    return Intl.message('MB/s', name: 'forkSpeedMbps', desc: '', args: []);
  }
  /// `KB/s`
  String get forkSpeedKbps {
    return Intl.message(
      'KB/s',
      name: 'forkSpeedKbps',
      desc: '',
      args: [],
    );
  }

  /// `GB/s`
  String get forkSpeedGbps {
    return Intl.message(
      'GB/s',
      name: 'forkSpeedGbps',
      desc: '',
      args: [],
    );
  }
  /// `Test group members`
  String get testGroupServers {
    return Intl.message(
      'Test group members',
      name: 'testGroupServers',
      desc: '',
      args: [],
    );
  }



  /// `Test failed`
  String get forkSpeedFailed {
    return Intl.message(
      'Test failed',
      name: 'forkSpeedFailed',
      desc: '',
      args: [],
    );
  }

  /// `Additional core parameters`
  String get forkAdditionalCoreSettings {
    return Intl.message(
      'Additional core parameters',
      name: 'forkAdditionalCoreSettings',
      desc: '',
      args: [],
    );
  }

  /// `TCP Fast Open`
  String get forkInboundTfo {
    return Intl.message(
      'TCP Fast Open',
      name: 'forkInboundTfo',
      desc: '',
      args: [],
    );
  }

  /// `TCP Fast Open for inbound connections`
  String get forkInboundTfoDesc {
    return Intl.message(
      'TCP Fast Open for inbound connections',
      name: 'forkInboundTfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Allowed LAN addresses`
  String get forkLanAllowedIps {
    return Intl.message(
      'Allowed LAN addresses',
      name: 'forkLanAllowedIps',
      desc: '',
      args: [],
    );
  }

  /// `Addresses the local network may reach`
  String get forkLanAllowedIpsDesc {
    return Intl.message(
      'Addresses the local network may reach',
      name: 'forkLanAllowedIpsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Blocked LAN addresses`
  String get forkLanDisallowedIps {
    return Intl.message(
      'Blocked LAN addresses',
      name: 'forkLanDisallowedIps',
      desc: '',
      args: [],
    );
  }

  /// `Addresses the local network may not reach`
  String get forkLanDisallowedIpsDesc {
    return Intl.message(
      'Addresses the local network may not reach',
      name: 'forkLanDisallowedIpsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Listener bind address`
  String get forkBindAddress {
    return Intl.message(
      'Listener bind address',
      name: 'forkBindAddress',
      desc: '',
      args: [],
    );
  }

  /// `Address the local listeners bind to`
  String get forkBindAddressDesc {
    return Intl.message(
      'Address the local listeners bind to',
      name: 'forkBindAddressDesc',
      desc: '',
      args: [],
    );
  }

  /// `Domain matching algorithm`
  String get forkGeositeMatcher {
    return Intl.message(
      'Domain matching algorithm',
      name: 'forkGeositeMatcher',
      desc: '',
      args: [],
    );
  }

  /// `Algorithm used to match domain rules`
  String get forkGeositeMatcherDesc {
    return Intl.message(
      'Algorithm used to match domain rules',
      name: 'forkGeositeMatcherDesc',
      desc: '',
      args: [],
    );
  }

  /// `Keep fake IP mappings`
  String get forkStoreFakeIp {
    return Intl.message(
      'Keep fake IP mappings',
      name: 'forkStoreFakeIp',
      desc: '',
      args: [],
    );
  }

  /// `Retain fake IP mappings across restarts`
  String get forkStoreFakeIpDesc {
    return Intl.message(
      'Retain fake IP mappings across restarts',
      name: 'forkStoreFakeIpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Check remote resources`
  String get forkEtagSupport {
    return Intl.message(
      'Check remote resources',
      name: 'forkEtagSupport',
      desc: '',
      args: [],
    );
  }

  /// `Check whether remote resources changed`
  String get forkEtagSupportDesc {
    return Intl.message(
      'Check whether remote resources changed',
      name: 'forkEtagSupportDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC GSO`
  String get forkQuicDisableGso {
    return Intl.message(
      'Disable QUIC GSO',
      name: 'forkQuicDisableGso',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC GSO; a core restart is required`
  String get forkQuicDisableGsoDesc {
    return Intl.message(
      'Disable QUIC GSO; a core restart is required',
      name: 'forkQuicDisableGsoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC ECN`
  String get forkQuicDisableEcn {
    return Intl.message(
      'Disable QUIC ECN',
      name: 'forkQuicDisableEcn',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC ECN; a core restart is required`
  String get forkQuicDisableEcnDesc {
    return Intl.message(
      'Disable QUIC ECN; a core restart is required',
      name: 'forkQuicDisableEcnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Convert IP4P addresses`
  String get forkDialerIp4pConvert {
    return Intl.message(
      'Convert IP4P addresses',
      name: 'forkDialerIp4pConvert',
      desc: '',
      args: [],
    );
  }

  /// `Convert IP4P addresses when dialling`
  String get forkDialerIp4pConvertDesc {
    return Intl.message(
      'Convert IP4P addresses when dialling',
      name: 'forkDialerIp4pConvertDesc',
      desc: '',
      args: [],
    );
  }

  /// `TUN IPv6 addresses`
  String get forkTunInet6Address {
    return Intl.message(
      'TUN IPv6 addresses',
      name: 'forkTunInet6Address',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 addresses of the TUN interface`
  String get forkTunInet6AddressDesc {
    return Intl.message(
      'IPv6 addresses of the TUN interface',
      name: 'forkTunInet6AddressDesc',
      desc: '',
      args: [],
    );
  }

  /// `TUN loopback addresses`
  String get forkTunLoopbackAddress {
    return Intl.message(
      'TUN loopback addresses',
      name: 'forkTunLoopbackAddress',
      desc: '',
      args: [],
    );
  }

  /// `Loopback addresses of the TUN interface`
  String get forkTunLoopbackAddressDesc {
    return Intl.message(
      'Loopback addresses of the TUN interface',
      name: 'forkTunLoopbackAddressDesc',
      desc: '',
      args: [],
    );
  }

  /// `Endpoint-independent NAT`
  String get forkTunEndpointIndependentNat {
    return Intl.message(
      'Endpoint-independent NAT',
      name: 'forkTunEndpointIndependentNat',
      desc: '',
      args: [],
    );
  }

  /// `Endpoint-independent UDP NAT mapping`
  String get forkTunEndpointIndependentNatDesc {
    return Intl.message(
      'Endpoint-independent UDP NAT mapping',
      name: 'forkTunEndpointIndependentNatDesc',
      desc: '',
      args: [],
    );
  }

  /// `ICMP timeout`
  String get forkTunIcmpTimeout {
    return Intl.message(
      'ICMP timeout',
      name: 'forkTunIcmpTimeout',
      desc: '',
      args: [],
    );
  }

  /// `How long the core waits for an ICMP reply`
  String get forkTunIcmpTimeoutDesc {
    return Intl.message(
      'How long the core waits for an ICMP reply',
      name: 'forkTunIcmpTimeoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `How the TUN listener takes over DNS`
  String get forkTunDnsModeDesc {
    return Intl.message(
      'How the TUN listener takes over DNS',
      name: 'forkTunDnsModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `QUIC GSO and ECN: changing a profile does not reset the options already set in the running core process. Restart the core, not only the VPN, to apply them reliably.`
  String get forkMihomoRestartNote {
    return Intl.message(
      'QUIC GSO and ECN: changing a profile does not reset the options already set in the running core process. Restart the core, not only the VPN, to apply them reliably.',
      name: 'forkMihomoRestartNote',
      desc: '',
      args: [],
    );
  }

  /// `These values are stored in the selected profile only. Application-managed, platform-specific and secret fields are not edited here.`
  String get forkMihomoProfileNote {
    return Intl.message(
      'These values are stored in the selected profile only. Application-managed, platform-specific and secret fields are not edited here.',
      name: 'forkMihomoProfileNote',
      desc: '',
      args: [],
    );
  }

  /// `Subscription settings are not available yet`
  String get forkMihomoPendingNote {
    return Intl.message(
      'Subscription settings are not available yet',
      name: 'forkMihomoPendingNote',
      desc: '',
      args: [],
    );
  }

  /// `Saved overrides could not be read. The data has been retained.`
  String get forkMihomoInvalidNote {
    return Intl.message(
      'Saved overrides could not be read. The data has been retained.',
      name: 'forkMihomoInvalidNote',
      desc: '',
      args: [],
    );
  }

  /// `Add parameter`
  String get forkMihomoAddParameter {
    return Intl.message(
      'Add parameter',
      name: 'forkMihomoAddParameter',
      desc: '',
      args: [],
    );
  }

  /// `Invalid value`
  String get forkInvalidValue {
    return Intl.message(
      'Invalid value',
      name: 'forkInvalidValue',
      desc: '',
      args: [],
    );
  }

  /// `Accent color intensity`
  String get forkAccentColorIntensity {
    return Intl.message(
      'Accent color intensity',
      name: 'forkAccentColorIntensity',
      desc: '',
      args: [],
    );
  }

  /// `Applied configuration`
  String get forkAppliedConfiguration {
    return Intl.message(
      'Applied configuration',
      name: 'forkAppliedConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `Blur`
  String get forkBlur {
    return Intl.message('Blur', name: 'forkBlur', desc: '', args: []);
  }

  /// `Button material`
  String get forkButtonMaterial {
    return Intl.message(
      'Button material',
      name: 'forkButtonMaterial',
      desc: '',
      args: [],
    );
  }

  /// `Card material`
  String get forkCardMaterial {
    return Intl.message(
      'Card material',
      name: 'forkCardMaterial',
      desc: '',
      args: [],
    );
  }

  /// `Clear`
  String get forkClear {
    return Intl.message('Clear', name: 'forkClear', desc: '', args: []);
  }

  /// `Clear crash history`
  String get forkClearCrashHistory {
    return Intl.message(
      'Clear crash history',
      name: 'forkClearCrashHistory',
      desc: '',
      args: [],
    );
  }

  /// `The crash history and its local Mihomo crash files are deleted and cannot be restored.`
  String get forkClearCrashHistoryTip {
    return Intl.message(
      'The crash history and its local Mihomo crash files are deleted and cannot be restored.',
      name: 'forkClearCrashHistoryTip',
      desc: '',
      args: [],
    );
  }

  /// `Clear displayed log`
  String get forkClearDisplayedLog {
    return Intl.message(
      'Clear displayed log',
      name: 'forkClearDisplayedLog',
      desc: '',
      args: [],
    );
  }

  /// `Clear history`
  String get forkClearHistory {
    return Intl.message(
      'Clear history',
      name: 'forkClearHistory',
      desc: '',
      args: [],
    );
  }

  /// `Clear journal`
  String get forkClearJournal {
    return Intl.message(
      'Clear journal',
      name: 'forkClearJournal',
      desc: '',
      args: [],
    );
  }

  /// `The retained journal is deleted and cannot be restored.`
  String get forkClearJournalTip {
    return Intl.message(
      'The retained journal is deleted and cannot be restored.',
      name: 'forkClearJournalTip',
      desc: '',
      args: [],
    );
  }

  /// `The journal could not be cleared.`
  String get forkClearJournalUnavailable {
    return Intl.message(
      'The journal could not be cleared.',
      name: 'forkClearJournalUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Stored history will be removed. The current session counter is unchanged.`
  String get forkClearTrafficHistoryBody {
    return Intl.message(
      'Stored history will be removed. The current session counter is unchanged.',
      name: 'forkClearTrafficHistoryBody',
      desc: '',
      args: [],
    );
  }

  /// `Clear traffic history?`
  String get forkClearTrafficHistoryTitle {
    return Intl.message(
      'Clear traffic history?',
      name: 'forkClearTrafficHistoryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Confirmed results`
  String get forkConfirmedResults {
    return Intl.message(
      'Confirmed results',
      name: 'forkConfirmedResults',
      desc: '',
      args: [],
    );
  }

  /// `Copy entire log`
  String get forkCopyEntireLog {
    return Intl.message(
      'Copy entire log',
      name: 'forkCopyEntireLog',
      desc: '',
      args: [],
    );
  }

  /// `Could not copy the entire log`
  String get forkCopyEntireLogFailed {
    return Intl.message(
      'Could not copy the entire log',
      name: 'forkCopyEntireLogFailed',
      desc: '',
      args: [],
    );
  }

  /// `Daily history`
  String get forkDailyHistory {
    return Intl.message(
      'Daily history',
      name: 'forkDailyHistory',
      desc: '',
      args: [],
    );
  }

  /// `* DIRECT is the difference between total and proxied core traffic. Only recorded observations are included.`
  String get forkDirectDifferenceNote {
    return Intl.message(
      '* DIRECT is the difference between total and proxied core traffic. Only recorded observations are included.',
      name: 'forkDirectDifferenceNote',
      desc: '',
      args: [],
    );
  }

  /// `Opaque`
  String get forkEffectOpaque {
    return Intl.message('Opaque', name: 'forkEffectOpaque', desc: '', args: []);
  }

  /// `Effect unavailable: opaque fallback`
  String get forkEffectUnavailableOpaque {
    return Intl.message(
      'Effect unavailable: opaque fallback',
      name: 'forkEffectUnavailableOpaque',
      desc: '',
      args: [],
    );
  }

  /// `Export CSV`
  String get forkExportCsv {
    return Intl.message(
      'Export CSV',
      name: 'forkExportCsv',
      desc: '',
      args: [],
    );
  }

  /// `Glow intensity`
  String get forkGlowIntensity {
    return Intl.message(
      'Glow intensity',
      name: 'forkGlowIntensity',
      desc: '',
      args: [],
    );
  }

  /// `0% disables glow. Keyboard focus remains visible.`
  String get forkGlowNote {
    return Intl.message(
      '0% disables glow. Keyboard focus remains visible.',
      name: 'forkGlowNote',
      desc: '',
      args: [],
    );
  }

  /// `Helper / Zapret recoveries`
  String get forkHelperRecoveries {
    return Intl.message(
      'Helper / Zapret recoveries',
      name: 'forkHelperRecoveries',
      desc: '',
      args: [],
    );
  }

  /// `Up to {count} recent entries. Disk archives are unchanged.`
  String forkJournalArchiveFooter(Object count) {
    return Intl.message(
      'Up to $count recent entries. Disk archives are unchanged.',
      name: 'forkJournalArchiveFooter',
      desc: '',
      args: [count],
    );
  }

  /// `Last {count} days`
  String forkLastDays(Object count) {
    return Intl.message(
      'Last $count days',
      name: 'forkLastDays',
      desc: '',
      args: [count],
    );
  }

  /// `Level`
  String get forkLevel {
    return Intl.message('Level', name: 'forkLevel', desc: '', args: []);
  }

  /// `Live speed`
  String get forkLiveSpeed {
    return Intl.message(
      'Live speed',
      name: 'forkLiveSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Material`
  String get forkMaterial {
    return Intl.message('Material', name: 'forkMaterial', desc: '', args: []);
  }

  /// `Opaque`
  String get forkMaterialOpaque {
    return Intl.message(
      'Opaque',
      name: 'forkMaterialOpaque',
      desc: '',
      args: [],
    );
  }

  /// `Material preview`
  String get forkMaterialPreview {
    return Intl.message(
      'Material preview',
      name: 'forkMaterialPreview',
      desc: '',
      args: [],
    );
  }

  /// `Local pane previews are illustrative. Windows renders the actual native window material.`
  String get forkMaterialPreviewNote {
    return Intl.message(
      'Local pane previews are illustrative. Windows renders the actual native window material.',
      name: 'forkMaterialPreviewNote',
      desc: '',
      args: [],
    );
  }

  /// `Menu material`
  String get forkMenuMaterial {
    return Intl.message(
      'Menu material',
      name: 'forkMenuMaterial',
      desc: '',
      args: [],
    );
  }

  /// `Network tests`
  String get forkNetworkTests {
    return Intl.message(
      'Network tests',
      name: 'forkNetworkTests',
      desc: '',
      args: [],
    );
  }

  /// `No recorded data`
  String get forkNoRecordedData {
    return Intl.message(
      'No recorded data',
      name: 'forkNoRecordedData',
      desc: '',
      args: [],
    );
  }

  /// `Not measured yet`
  String get forkNotMeasuredYet {
    return Intl.message(
      'Not measured yet',
      name: 'forkNotMeasuredYet',
      desc: '',
      args: [],
    );
  }

  /// `Opacity`
  String get forkOpacity {
    return Intl.message('Opacity', name: 'forkOpacity', desc: '', args: []);
  }

  /// `Original appearance`
  String get forkOriginalAppearance {
    return Intl.message(
      'Original appearance',
      name: 'forkOriginalAppearance',
      desc: '',
      args: [],
    );
  }

  /// `Button`
  String get forkPreviewButton {
    return Intl.message(
      'Button',
      name: 'forkPreviewButton',
      desc: '',
      args: [],
    );
  }

  /// `Card`
  String get forkPreviewCard {
    return Intl.message('Card', name: 'forkPreviewCard', desc: '', args: []);
  }

  /// `Menu`
  String get forkPreviewMenu {
    return Intl.message('Menu', name: 'forkPreviewMenu', desc: '', args: []);
  }

  /// `Restart core`
  String get forkPreviewRestartCore {
    return Intl.message(
      'Restart core',
      name: 'forkPreviewRestartCore',
      desc: '',
      args: [],
    );
  }

  /// `15 groups · 7 proxies`
  String get forkPreviewTrafficSample {
    return Intl.message(
      '15 groups · 7 proxies',
      name: 'forkPreviewTrafficSample',
      desc: '',
      args: [],
    );
  }

  /// `Window`
  String get forkPreviewWindow {
    return Intl.message(
      'Window',
      name: 'forkPreviewWindow',
      desc: '',
      args: [],
    );
  }

  /// `State changed during checks. Run diagnostics again.`
  String get forkReportStale {
    return Intl.message(
      'State changed during checks. Run diagnostics again.',
      name: 'forkReportStale',
      desc: '',
      args: [],
    );
  }

  /// `Report validity`
  String get forkReportValidity {
    return Intl.message(
      'Report validity',
      name: 'forkReportValidity',
      desc: '',
      args: [],
    );
  }

  /// `Session: all core traffic`
  String get forkSessionAllCoreTraffic {
    return Intl.message(
      'Session: all core traffic',
      name: 'forkSessionAllCoreTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Session: PROXY only`
  String get forkSessionProxyOnly {
    return Intl.message(
      'Session: PROXY only',
      name: 'forkSessionProxyOnly',
      desc: '',
      args: [],
    );
  }

  /// `7 days`
  String get forkSevenDays {
    return Intl.message('7 days', name: 'forkSevenDays', desc: '', args: []);
  }

  /// `30 days`
  String get forkThirtyDays {
    return Intl.message('30 days', name: 'forkThirtyDays', desc: '', args: []);
  }

  /// `Today`
  String get forkToday {
    return Intl.message('Today', name: 'forkToday', desc: '', args: []);
  }

  /// `Applications`
  String get forkTrafficApplications {
    return Intl.message(
      'Applications',
      name: 'forkTrafficApplications',
      desc: '',
      args: [],
    );
  }

  /// `History`
  String get forkTrafficHistoryTab {
    return Intl.message(
      'History',
      name: 'forkTrafficHistoryTab',
      desc: '',
      args: [],
    );
  }

  /// `Overview`
  String get forkTrafficOverview {
    return Intl.message(
      'Overview',
      name: 'forkTrafficOverview',
      desc: '',
      args: [],
    );
  }

  /// `Traffic statistics`
  String get forkTrafficStatistics {
    return Intl.message(
      'Traffic statistics',
      name: 'forkTrafficStatistics',
      desc: '',
      args: [],
    );
  }

  /// `Traffic volume`
  String get forkTrafficVolume {
    return Intl.message(
      'Traffic volume',
      name: 'forkTrafficVolume',
      desc: '',
      args: [],
    );
  }

  /// `Unknown / other`
  String get forkUnknownOther {
    return Intl.message(
      'Unknown / other',
      name: 'forkUnknownOther',
      desc: '',
      args: [],
    );
  }

  /// `Window material`
  String get forkWindowMaterial {
    return Intl.message(
      'Window material',
      name: 'forkWindowMaterial',
      desc: '',
      args: [],
    );
  }

  /// `At 0%, only the native material is visible. Windows controls its color, blur and fallback background.`
  String get forkWindowNativeMaterialNote {
    return Intl.message(
      'At 0%, only the native material is visible. Windows controls its color, blur and fallback background.',
      name: 'forkWindowNativeMaterialNote',
      desc: '',
      args: [],
    );
  }

  /// `Window overlay opacity`
  String get forkWindowOverlayOpacity {
    return Intl.message(
      'Window overlay opacity',
      name: 'forkWindowOverlayOpacity',
      desc: '',
      args: [],
    );
  }

  /// `Window parameters`
  String get forkWindowParameters {
    return Intl.message(
      'Window parameters',
      name: 'forkWindowParameters',
      desc: '',
      args: [],
    );
  }

  /// `Active drivers: {count} · FlClashZ ownership unconfirmed`
  String forkDriverOwnership(Object count) {
    return Intl.message(
      'Active drivers: $count · FlClashZ ownership unconfirmed',
      name: 'forkDriverOwnership',
      desc: '',
      args: [count],
    );
  }

  /// `Current settings not confirmed applied`
  String get forkSettingsNotConfirmed {
    return Intl.message(
      'Current settings not confirmed applied',
      name: 'forkSettingsNotConfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Recorded core events only. Missed events and earlier traffic are not reconstructed.`
  String get forkRecordedCoreEventsOnly {
    return Intl.message(
      'Recorded core events only. Missed events and earlier traffic are not reconstructed.',
      name: 'forkRecordedCoreEventsOnly',
      desc: '',
      args: [],
    );
  }

  /// `Controls how strongly the theme accent color is blended into the material background.`
  String get forkAccentBlendNote {
    return Intl.message(
      'Controls how strongly the theme accent color is blended into the material background.',
      name: 'forkAccentBlendNote',
      desc: '',
      args: [],
    );
  }

  /// `Order of the servers inside every group`
  String get forkSortServersDesc {
    return Intl.message(
      'Order of the servers inside every group',
      name: 'forkSortServersDesc',
      desc: '',
      args: [],
    );
  }

  /// `Force TCP instead of QUIC`
  String get forkQuicToTcp {
    return Intl.message(
      'Force TCP instead of QUIC',
      name: 'forkQuicToTcp',
      desc: '',
      args: [],
    );
  }

  /// `Drops QUIC (UDP/443) so clients fall back to TCP. Applies to the zapret2 Lua presets; a running engine restarts immediately.`
  String get forkQuicToTcpHint {
    return Intl.message(
      'Drops QUIC (UDP/443) so clients fall back to TCP. Applies to the zapret2 Lua presets; a running engine restarts immediately.',
      name: 'forkQuicToTcpHint',
      desc: '',
      args: [],
    );
  }

  /// `Auto-hostlist learning`
  String get forkAutoHostlist {
    return Intl.message(
      'Auto-hostlist learning',
      name: 'forkAutoHostlist',
      desc: '',
      args: [],
    );
  }

  /// `Domains the engine detects as blocked are learned into list-auto.txt and get instant desync afterwards. Deleting a learned domain pins it into the user exclusions, so it is never learned again.`
  String get forkAutoHostlistHint {
    return Intl.message(
      'Domains the engine detects as blocked are learned into list-auto.txt and get instant desync afterwards. Deleting a learned domain pins it into the user exclusions, so it is never learned again.',
      name: 'forkAutoHostlistHint',
      desc: '',
      args: [],
    );
  }

  /// `Custom profiles`
  String get forkCustomProfiles {
    return Intl.message(
      'Custom profiles',
      name: 'forkCustomProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Add profile`
  String get forkAddCustomProfile {
    return Intl.message(
      'Add profile',
      name: 'forkAddCustomProfile',
      desc: '',
      args: [],
    );
  }

  /// `Edit profile`
  String get forkEditCustomProfile {
    return Intl.message(
      'Edit profile',
      name: 'forkEditCustomProfile',
      desc: '',
      args: [],
    );
  }

  /// `Delete profile`
  String get forkDeleteCustomProfile {
    return Intl.message(
      'Delete profile',
      name: 'forkDeleteCustomProfile',
      desc: '',
      args: [],
    );
  }

  /// `Delete this custom profile? The engine stops using it after the next restart.`
  String get forkDeleteCustomProfileConfirm {
    return Intl.message(
      'Delete this custom profile? The engine stops using it after the next restart.',
      name: 'forkDeleteCustomProfileConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get forkCustomProfileName {
    return Intl.message(
      'Name',
      name: 'forkCustomProfileName',
      desc: '',
      args: [],
    );
  }

  /// `Description (optional)`
  String get forkCustomProfileDescription {
    return Intl.message(
      'Description (optional)',
      name: 'forkCustomProfileDescription',
      desc: '',
      args: [],
    );
  }

  /// `Command`
  String get forkCustomProfileBat {
    return Intl.message(
      'Command',
      name: 'forkCustomProfileBat',
      desc: '',
      args: [],
    );
  }

  /// `Paste the winws2 command line from a Flowseal-style .bat file, or import one. It is parsed as data and never run as a script.`
  String get forkCustomProfileBatHint {
    return Intl.message(
      'Paste the winws2 command line from a Flowseal-style .bat file, or import one. It is parsed as data and never run as a script.',
      name: 'forkCustomProfileBatHint',
      desc: '',
      args: [],
    );
  }

  /// `The file exceeds the 64 KiB limit.`
  String get forkCustomProfileBatTooLarge {
    return Intl.message(
      'The file exceeds the 64 KiB limit.',
      name: 'forkCustomProfileBatTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `The name and the command are required.`
  String get forkCustomProfileIncomplete {
    return Intl.message(
      'The name and the command are required.',
      name: 'forkCustomProfileIncomplete',
      desc: '',
      args: [],
    );
  }

  /// `Profiles follow the Flowseal .bat format: the winws2 command line is parsed, %BIN%, %LISTS% and the game-filter variables are expanded, and the result passes the same safety checks as the built-in catalog.`
  String get forkCustomProfilesHint {
    return Intl.message(
      'Profiles follow the Flowseal .bat format: the winws2 command line is parsed, %BIN%, %LISTS% and the game-filter variables are expanded, and the result passes the same safety checks as the built-in catalog.',
      name: 'forkCustomProfilesHint',
      desc: '',
      args: [],
    );
  }

  /// `Import .bat`
  String get forkImportBat {
    return Intl.message(
      'Import .bat',
      name: 'forkImportBat',
      desc: '',
      args: [],
    );
  }
  /// `Tunnel RTT`
  String get tunnelRtt {
    return Intl.message(
      'Tunnel RTT',
      name: 'tunnelRtt',
      desc: '',
      args: [],
    );
  }

  /// `Measure the delay to the speedtest server through the tunnel instead of the per-node delay test.`
  String get tunnelRttDesc {
    return Intl.message(
      'Measure the delay to the speedtest server through the tunnel instead of the per-node delay test.',
      name: 'tunnelRttDesc',
      desc: '',
      args: [],
    );
  }

}

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'es'),
      Locale.fromSubtags(languageCode: 'fr'),
      Locale.fromSubtags(languageCode: 'ja'),
      Locale.fromSubtags(languageCode: 'ko'),
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
