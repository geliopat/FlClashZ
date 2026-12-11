// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ja locale. All the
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
  String get localeName => 'ja';

  static String m0(count) => "${count} 件選択済み";

  static String m1(name) => "${name} をローカルプロキシに追加しました";

  static String m2(name) => "${name} はすでにローカルプロキシにあります";

  static String m3(count, skipped) => "${count}件を追加、${skipped}件は既存のためスキップ";

  static String m4(detail) => "データを消去できませんでした：${detail}";

  static String m5(code) =>
      "Windows が FlClashCore.exe の実行を拒否しました（エラー ${code}）。スマート アプリ コントロールや AppLocker などのアプリ制御ポリシーは未署名のプログラムをブロックします。ポリシーで FlClashX を許可するか、ポリシーを無効にしてから再試行してください。";

  static String m6(name) =>
      "アプリの起動が2回連続で完了しませんでした。クラッシュループを断ち切るため、プロファイル ${name} の選択を解除し、今回の自動セットアップをスキップしました。いつでも選択し直せます。";

  static String m7(count, label) =>
      "${Intl.plural(count, other: 'カスタム設定はサブルールに対応していないため、SUB-RULE ルール ${label} 件を破棄しました')}";

  static String m8(message) => "コアがこのプロキシを解析できません：${message}";

  static String m9(proxy, target) =>
      "${proxy} は ${target} 経由で接続しますが、${target} から再び ${proxy} に戻るため、ループになります";

  static String m10(name) => "名前 ${name} は他のプロキシまたはプロキシグループで使用されています";

  static String m11(path) => "プロキシグループが循環参照しています：${path}";

  static String m12(name) =>
      "空グループのフォールバックはプロキシである必要がありますが、${name} は存在しないかプロキシグループです";

  static String m13(name, message) => "${name}は有効な正規表現ではありません：${message}";

  static String m14(name) => "ダイヤラープロキシ ${name} が存在しません";

  static String m15(names) => "次のプロキシプロバイダーは存在しません：${names}";

  static String m16(names) => "次のプロキシまたはポリシーは存在しません：${names}";

  static String m17(name) => "${name} は組み込みポリシー名のため使用できません";

  static String m18(count) => "${count} 件に問題があり、プロファイルの適用に失敗する可能性があります";

  static String m19(count) => "${count} 日前";

  static String m20(count) => "${count} 日前";

  static String m21(label) => "選択した${label}を削除してもよろしいですか？";

  static String m22(label) => "この${label}を削除してもよろしいですか？";

  static String m23(label) => "${label}の詳細";

  static String m24(name) => "${name} 経由の接続が使用元のプロキシに戻るため、接続を中止しました";

  static String m25(label) => "${label}は空にできません";

  static String m26(label) => "${label}はすでに存在します";

  static String m27(address) => "外部コントローラーを有効にすると、${address} でコアを制御できます。";

  static String m28(count) => "${count} 件が失敗しました";

  static String m29(label, message) => "${label}：${message}";

  static String m30(count) => "アクティブなドライバ: ${count} ・ FlClashZ の所属は未確認";

  static String m31(count) => "最新 ${count} 件まで。ディスクのアーカイブは変わりません。";

  static String m32(count) => "過去 ${count} 日間";

  static String m33(name) => "${name} はすでに最新です";

  static String m34(name) => "${name} を更新しました";

  static String m35(count) => "${count} 個";

  static String m36(count) => "${count} 件タイムアウト";

  static String m37(action) => "「${action}」で使用中です。保存するとこちらに移動します。";

  static String m38(modifiers) => "${modifiers} のいずれかを含めてください";

  static String m39(count) => "${count} 時間前";

  static String m40(count) => "${count} 時間前";

  static String m41(target) => "${target} は無効なポリシーです";

  static String m42(proxyName) => "${proxyName} は無効なプロキシです";

  static String m43(providerName) => "${providerName} は無効なプロキシプロバイダーです";

  static String m44(ruleSet) => "${ruleSet} は無効なルールセットです";

  static String m45(subRule) => "${subRule} は無効な SUB_RULE です";

  static String m46(count) => "${count} 件";

  static String m47(line, message) => "${line}行目：${message}";

  static String m48(appName) =>
      "1. システム設定 > プライバシーとセキュリティ を開く\n2. 位置情報サービス を選択\n3. リストで ${appName} を見つけてチェックを入れる\n\n設定が完了したらアプリに戻ると、通常どおり使用できます。ご協力ありがとうございます。";

  static String m49(label, max) => "${label}は最大${max}文字です";

  static String m50(size) => "${size} を解放しました";

  static String m51(count) => "${count} 分前";

  static String m52(count) => "${count} 分前";

  static String m53(count) => "${count} か月前";

  static String m54(count) => "${count} か月前";

  static String m55(code) =>
      "サーバーがアクセスを拒否しました（HTTP ${code}）。リンクの期限切れか、認証情報が誤っている可能性があります";

  static String m56(code) => "サーバーがリクエストを拒否しました（HTTP ${code}）";

  static String m57(code) =>
      "このアドレスには何も見つかりませんでした（HTTP ${code}）。URL が正しいか確認してください";

  static String m58(detail) => "ネットワークリクエストに失敗しました：${detail}";

  static String m59(code) => "サーバーで問題が発生しました（HTTP ${code}）。しばらくしてから再試行してください";

  static String m60(label) => "${label}はまだありません";

  static String m61(label, min, max) => "${label}は${min}から${max}の範囲で指定してください";

  static String m62(label) => "${label}は数値である必要があります";

  static String m63(label) => "${label} は 1024〜49151 の範囲で指定してください";

  static String m64(port) => "ポート ${port}";

  static String m65(name) => "プロファイル ${name} を追加しました";

  static String m66(days) => "${days} 日";

  static String m67(hours) => "${hours} 時間";

  static String m68(total) => "残り / ${total}";

  static String m69(minutes) => "${minutes} 分";

  static String m70(date) => "${date} まで";

  static String m71(label, profiles) =>
      "${label} は ${profiles} でまだ使用されており、削除するとそれらが正常に動作しなくなります。削除してもよろしいですか？";

  static String m72(count, label) =>
      "${Intl.plural(count, other: 'プロキシ ${label} 件')}";

  static String m73(name, count) => "${name} など${count}件のプロキシ";

  static String m74(removed) =>
      "次のプロキシが削除されます：${removed}。名前を変えた行は新しいプロキシとして扱われ、削除されたプロキシを参照するカスタムプロファイルでは見つからないと表示されます。適用しますか？";

  static String m75(removed, added) =>
      "次のプロキシが削除されます：${removed}。次のプロキシが追加されます：${added}。名前を変えた行は新しいプロキシとして扱われ、削除されたプロキシを参照するカスタムプロファイルでは見つからないと表示されます。適用しますか？";

  static String m76(name) => "${name} は MATCH の宛先です。オフや削除の前に別の宛先を選んでください";

  static String m77(name) => "${name} は追加したルールの宛先です。オフや削除の前にルールの宛先を変えてください";

  static String m78(name) => "このプロファイルに ${name} がありません";

  static String m79(name) => "${name} はこのプロファイルで既に使われている名前です";

  static String m80(name) => "${name} はプロバイダーからノードを取得しており、チェーンはまだ対応していません";

  static String m81(name) => "${name} には direct など、他のホップ経由で接続できないプロキシがあります";

  static String m82(name) => "${name} のフィルターには、このアプリがまだ読めない構文が使われています";

  static String m83(label) =>
      "${label} はこのプロファイルのルール、プロキシグループ、ダイヤラープロキシ、DNS または NTP からまだ参照されており、削除するとそれらの参照は無効になります。削除してもよろしいですか？";

  static String m84(count, label) =>
      "${Intl.plural(count, other: 'プロキシグループ ${label} 件')}";

  static String m85(count, label) =>
      "${Intl.plural(count, other: 'ルール ${label} 件')}";

  static String m86(appName) => "${appName}（セーフモード）";

  static String m87(count) => "${count} 秒";

  static String m88(count) => "${count} 件が有効";

  static String m89(count) => "${count} 件に問題";

  static String m90(count) => "設定 ${count} 件";

  static String m91(link) => "${link} からプロキシを読み取れませんでした";

  static String m92(label) => "${label}は1項目のみ指定できます";

  static String m93(days) => "サブスクリプションはあと ${days} 日で終了します";

  static String m94(value) => "ピーク ${value}";

  static String m95(value) => "累計 ${value}";

  static String m96(transport) => "${transport} リクエストヘッダー";

  static String m97(label) => "${label}はURLである必要があります";

  static String m98(appName) => "${appName} の VPN 接続が許可されませんでした";

  static String m99(count) => "${count} 年前";

  static String m100(count) => "${count} 年前";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("アプリについて"),
    "aboutCoreSha256": MessageLookupByLibrary.simpleMessage("コアの SHA256"),
    "accessControl": MessageLookupByLibrary.simpleMessage("アクセス制御"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリのみVPNを経由します",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "アクセス制御では、プロキシを利用するアプリを選びます。",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "アプリアクセス制御は無効です",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリはVPNから除外されます",
    ),
    "accessControlSelectedCount": m0,
    "accessControlSettings": MessageLookupByLibrary.simpleMessage("アクセス制御の設定"),
    "account": MessageLookupByLibrary.simpleMessage("アカウント"),
    "action": MessageLookupByLibrary.simpleMessage("アクション"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage("すべての遅延をテスト"),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("ダイレクトモード"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage("グローバルモード"),
    "actionMode": MessageLookupByLibrary.simpleMessage("モード切替"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("ルールモード"),
    "actionStart": MessageLookupByLibrary.simpleMessage("開始/停止"),
    "actionTun": MessageLookupByLibrary.simpleMessage("TUN"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage("プロファイルを更新"),
    "actionView": MessageLookupByLibrary.simpleMessage("表示/非表示"),
    "add": MessageLookupByLibrary.simpleMessage("追加"),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("プロキシを追加"),
    "addFilters": MessageLookupByLibrary.simpleMessage("フィルターを追加"),
    "addFromClipboard": MessageLookupByLibrary.simpleMessage("クリップボードから追加"),
    "addNodes": MessageLookupByLibrary.simpleMessage("ノードを追加"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage("上書き項目を追加"),
    "addProfile": MessageLookupByLibrary.simpleMessage("プロファイルを追加"),
    "addProxyChain": MessageLookupByLibrary.simpleMessage("チェーンを追加"),
    "addProxyChainHop": MessageLookupByLibrary.simpleMessage("中継を追加"),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループを追加"),
    "addRule": MessageLookupByLibrary.simpleMessage("ルールを追加"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage("設定項目を追加"),
    "addSsid": MessageLookupByLibrary.simpleMessage("SSIDを追加"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage("ローカルプロキシに追加"),
    "addedRules": MessageLookupByLibrary.simpleMessage("追加ルール"),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage("追加パラメータ"),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage("名前のプレフィックス"),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage("名前のサフィックス"),
    "address": MessageLookupByLibrary.simpleMessage("アドレス"),
    "advancedConfig": MessageLookupByLibrary.simpleMessage("詳細設定"),
    "advancedConfigDesc": MessageLookupByLibrary.simpleMessage(
      "詳細設定には、ネットワーク、DNS、追加ルール、スクリプトがあります。",
    ),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage("暗号化されたプロファイル"),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage("age 秘密鍵"),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "このプロファイルは age で暗号化されており、復号には age 秘密鍵が必要です",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("同意する"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage(
      "参照されているすべてのプロキシ",
    ),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "参照されているすべてのプロキシプロバイダー",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage("アプリによるVPNバイパスを許可"),
    "allowLan": MessageLookupByLibrary.simpleMessage("LANプロキシ"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("許可する IP"),
    "alreadyInLocalProxies": m2,
    "announcement": MessageLookupByLibrary.simpleMessage("お知らせ"),
    "answers": MessageLookupByLibrary.simpleMessage("応答"),
    "app": MessageLookupByLibrary.simpleMessage("アプリ"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("アプリアクセス制御"),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage("ローカルプロキシがありません"),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage("システムDNSを追加"),
    "applied": MessageLookupByLibrary.simpleMessage("適用しました"),
    "applyNow": MessageLookupByLibrary.simpleMessage("今すぐ適用"),
    "authentication": MessageLookupByLibrary.simpleMessage("認証"),
    "authenticationDesc": MessageLookupByLibrary.simpleMessage(
      "認証を有効にすると、ローカルプロキシポートの利用にユーザー名とパスワードが必要になります。",
    ),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "認証が有効な間、システムプロキシは適用されません。",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("許可"),
    "authorized": MessageLookupByLibrary.simpleMessage("許可済み"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("更新の自動チェック"),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("接続を自動的に閉じる"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシを切り替えると、既存の接続を自動的に閉じます。",
    ),
    "autoInclude": MessageLookupByLibrary.simpleMessage("自動で含める"),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("自動起動"),
    "autoRestartMihomo": MessageLookupByLibrary.simpleMessage("Mihomo の自動再起動"),
    "autoRestartZapret": MessageLookupByLibrary.simpleMessage("Zapret の自動再起動"),
    "autoRun": MessageLookupByLibrary.simpleMessage("自動実行"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "自動実行はアプリを開いたときにプロキシを開始します。",
    ),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("システムDNSを自動設定"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔"),
    "back": MessageLookupByLibrary.simpleMessage("戻る"),
    "basicInfo": MessageLookupByLibrary.simpleMessage("基本情報"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage("基本ポリシー"),
    "batchAdd": MessageLookupByLibrary.simpleMessage("一括追加"),
    "batchImport": MessageLookupByLibrary.simpleMessage("一括インポート"),
    "batchListInputTip": MessageLookupByLibrary.simpleMessage(
      "1行に1項目、またはカンマ区切りで入力してください",
    ),
    "batchMapInputTip": MessageLookupByLibrary.simpleMessage(
      "1行に1件、キーと値はスペースで区切ってください",
    ),
    "batchPreviewTip": m3,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage(
      "1行に1つのURLを入力してください",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "電池の最適化を無視すると、アプリがバックグラウンドで動作し続けます。",
    ),
    "beta": MessageLookupByLibrary.simpleMessage("ベータ"),
    "bind": MessageLookupByLibrary.simpleMessage("連携"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("ブラックリストモード"),
    "blockConnection": MessageLookupByLibrary.simpleMessage("接続をブロック"),
    "brightness": MessageLookupByLibrary.simpleMessage("明度"),
    "buyPlan": MessageLookupByLibrary.simpleMessage("サブスクリプションを更新"),
    "buyTraffic": MessageLookupByLibrary.simpleMessage("通信量を購入"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("除外ドメイン"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "除外ドメインはシステムプロキシが有効な場合のみ適用されます。",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "プライベートアドレスをバイパス",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "プライベートアドレスをバイパスすると、LAN・ループバック・マルチキャストのアドレスは TUN を通りません。",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("キャッシュ"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("キャッシュアルゴリズム"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "キャッシュが破損しています。クリアしますか？",
    ),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("キャッシュサイズ"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "QRコードをスキャンするには、システム設定でカメラへのアクセスを許可するか、アルバムからQRコード画像を選択してください。",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "カメラの権限が必要です",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage("カメラを使用できません"),
    "cancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("すべて選択解除"),
    "cannotSave": MessageLookupByLibrary.simpleMessage("保存できません"),
    "cardNormal": MessageLookupByLibrary.simpleMessage("標準"),
    "cardRow": MessageLookupByLibrary.simpleMessage("1行"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "プロキシの切り替えに失敗したため、前回の選択に戻しました",
    ),
    "changeServer": MessageLookupByLibrary.simpleMessage("サーバーを変更"),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage("破壊的変更"),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("新機能"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage("不具合修正"),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage("パフォーマンス"),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("取り消し"),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("更新を確認"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("すでに最新バージョンです"),
    "cipher": MessageLookupByLibrary.simpleMessage("暗号方式"),
    "clearData": MessageLookupByLibrary.simpleMessage("データを消去"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "すべてのプロファイル、設定、ローカルデータを削除してアプリを終了します。もう一度開くと最初から始められます。",
    ),
    "clearDataFailed": m4,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage("DNSキャッシュをクリア"),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage(
      "DNSキャッシュのクリアに失敗しました",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("検索をクリア"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage(
      "クライアントフィンガープリント",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("クリップボードへエクスポート"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("クリップボードからインポート"),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "クリップボードにコピーできませんでした。選択範囲が大きすぎる可能性があります",
    ),
    "close": MessageLookupByLibrary.simpleMessage("閉じる"),
    "closeConnections": MessageLookupByLibrary.simpleMessage("接続を閉じる"),
    "color": MessageLookupByLibrary.simpleMessage("カラー"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("配色スタイル"),
    "compact": MessageLookupByLibrary.simpleMessage("コンパクト"),
    "confirm": MessageLookupByLibrary.simpleMessage("OK"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "すべてのデータを消去してもよろしいですか？",
    ),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "このプロキシグループを削除してもよろしいですか？",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage(
      "現在のウィンドウを閉じてもよろしいですか？",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "コアを強制クラッシュさせてもよろしいですか？",
    ),
    "congestionControl": MessageLookupByLibrary.simpleMessage("輻輳制御"),
    "congestionController": MessageLookupByLibrary.simpleMessage("TCP 輻輳制御"),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "TCP 輻輳制御は mips スタックでのみ有効です。",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "connecting": MessageLookupByLibrary.simpleMessage("接続中…"),
    "connection": MessageLookupByLibrary.simpleMessage("接続"),
    "connectionStats": MessageLookupByLibrary.simpleMessage("接続統計"),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "ライブ接続、最近のリクエスト、DNS クエリ",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("接続"),
    "connectivity": MessageLookupByLibrary.simpleMessage("接続状態："),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage("内容は空にできません"),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "グローバル追加ルールを管理",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("コピー"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("環境変数をコピー"),
    "copyLink": MessageLookupByLibrary.simpleMessage("リンクをコピー"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("コピーしました"),
    "core": MessageLookupByLibrary.simpleMessage("コア"),
    "coreBlockedByPolicyTip": m5,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Windows のスマート アプリ コントロールが、署名されていない FlClashCore.exe をブロックしました。Windows セキュリティ → アプリとブラウザーの制御 → スマート アプリ コントロールの設定で「オフ」を選び、FlClashX を再起動してください。一度オフにすると、Windows を再インストールしない限り再度オンにはできません。",
    ),
    "coreRestartByCommandFailed": MessageLookupByLibrary.simpleMessage(
      "コマンドでコアを再起動できませんでした",
    ),
    "coreRestartedByCommand": MessageLookupByLibrary.simpleMessage(
      "コマンドでコアを再起動しました",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("コアの状態"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("クラッシュを検出しました"),
    "crashDetectedTip": m6,
    "crashTest": MessageLookupByLibrary.simpleMessage("クラッシュテスト"),
    "create": MessageLookupByLibrary.simpleMessage("作成"),
    "creationTime": MessageLookupByLibrary.simpleMessage("作成日時"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "起動ボタンがあるため削除できません",
    ),
    "custom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "customColor": MessageLookupByLibrary.simpleMessage("カスタムカラー"),
    "customImportDroppedSubRules": m7,
    "customIssueCoreRejected": m8,
    "customIssueDialerLoop": m9,
    "customIssueDuplicateName": m10,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage("名前が空です"),
    "customIssueGroupLoop": m11,
    "customIssueInvalidEmptyFallback": m12,
    "customIssueInvalidFilter": m13,
    "customIssueMissingDialer": m14,
    "customIssueMissingProviders": m15,
    "customIssueMissingProxies": m16,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "プロキシもプロキシプロバイダーも選択されていないため、コアはこのグループを拒否します",
    ),
    "customIssueReservedName": m17,
    "customIssuesSummary": m18,
    "customProfile": MessageLookupByLibrary.simpleMessage("カスタム"),
    "customProfileResources": MessageLookupByLibrary.simpleMessage(
      "カスタムプロファイルのリソース",
    ),
    "customProfileResourcesDesc": MessageLookupByLibrary.simpleMessage(
      "カスタムプロファイルのリソースは、自分で追加してカスタムプロファイルから使うプロキシ、ルールプロバイダー、フィルター、アイコンセットです。",
    ),
    "cut": MessageLookupByLibrary.simpleMessage("切り取り"),
    "dark": MessageLookupByLibrary.simpleMessage("ダーク"),
    "dashboard": MessageLookupByLibrary.simpleMessage("ダッシュボード"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage("追加できるカード"),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "変更の保存に失敗したため、元に戻しました",
    ),
    "daysAgo": m19,
    "daysAgoShort": m20,
    "daysShort": MessageLookupByLibrary.simpleMessage("日"),
    "defaultSelected": MessageLookupByLibrary.simpleMessage("デフォルトの選択"),
    "defaultText": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "設定は name と type を含む YAML マッピングである必要があります",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("遅延"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "delayTest": MessageLookupByLibrary.simpleMessage("遅延テスト"),
    "delayTestAll": MessageLookupByLibrary.simpleMessage("すべての遅延をテスト"),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage("遅延テストのタイムアウト"),
    "delete": MessageLookupByLibrary.simpleMessage("削除"),
    "deleteMultipTip": m21,
    "deleteTip": m22,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Mihomoベースのマルチプラットフォーム対応プロキシクライアント。シンプルで使いやすく、オープンソースで広告もありません。",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("宛先"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("宛先GeoIP"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("宛先IP ASN"),
    "details": m23,
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "サードパーティ API（ipinfo.io）を使用します",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("開発者モード"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "開発者モードが有効になりました。",
    ),
    "deviceIdNotSent": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションは HWID を必要としますが、アプリは送信していません。プロファイル設定で HWID の送信を有効にしてください。",
    ),
    "deviceIdUnsupported": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションは HWID を必要としますが、このプラットフォームでは提供できません。",
    ),
    "deviceIdUnsupportedTitle": MessageLookupByLibrary.simpleMessage(
      "HWID は非対応",
    ),
    "deviceLimitReached": MessageLookupByLibrary.simpleMessage(
      "デバイス数の上限に達しました",
    ),
    "dialerProxy": MessageLookupByLibrary.simpleMessage("ダイヤラープロキシ"),
    "dialerProxyDesc": MessageLookupByLibrary.simpleMessage(
      "ダイヤラープロキシは NTP サーバーへの接続に使用するアウトバウンドです。",
    ),
    "dialerProxyLoopStopped": m24,
    "direct": MessageLookupByLibrary.simpleMessage("ダイレクト"),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage(
      "ICMP 転送を無効化",
    ),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "ICMP 転送を無効にすると TUN が ping に直接応答するため、ping に実際の遅延が表示されなくなります。",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage("TCP キープアライブを無効化"),
    "disableUDP": MessageLookupByLibrary.simpleMessage("UDPを無効化"),
    "disabled": MessageLookupByLibrary.simpleMessage("無効"),
    "discardChanges": MessageLookupByLibrary.simpleMessage("変更を破棄しますか？"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免責事項"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "FlClashZ は FlClashX をベースとし、Mihomo コアと Zapret2、Flowseal を使用する無料のオープンソースクライアントです。以下では、機能、提供しないもの、データの取り扱いについて簡潔に説明します。「同意する」を選択すると、これらの条件に同意したことになります。",
    ),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "FlClashZ のソースコードは公開されており、GPL-3.0 ライセンスに基づいて配布されます。本アプリは FlClashX のフォークです。\n\nMihomo コア、Zapret2、Flowseal およびその他の第三者コンポーネントは、それぞれのライセンスに従って配布されます。改変されたビルドや第三者が配布するビルドについて、作者は責任を負いません。",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage("ライセンス"),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "本アプリには、組み込みの分析システム、テレメトリ、広告モジュール、開発者へのクラッシュレポートの自動送信機能は含まれていません。\n\nサブスクリプション URL、設定の内容、サーバー、閲覧サイト、接続、通信量に関する情報およびログは、本アプリの開発者によって収集されません。",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "プライバシーとデータ",
    ),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "お住まいの国で本アプリの利用が合法かどうかはご自身で判断し、その利用についてはご自身が責任を負います。\n\n本アプリは「現状のまま」提供され、いかなる保証もありません。開発者は、利用または利用不能による損害、ならびに第三者のサブスクリプション、設定、リンクについて責任を負いません。",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage("責任"),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "本アプリは設定を管理し、指定されたルールに従ってネットワーク通信をルーティングし、お使いの端末で DPI による制限を回避するためのツールを提供します。\n\n当方は何も販売せず、プロキシサーバー、ノード、サブスクリプション、ネットワークアクセスも提供しません。すべてのサーバーとサブスクリプションは第三者の提供元から取得するものであり、その合法性、安全性、品質については利用者と提供元の間で解決してください。本アプリはこれらの提供元と提携しておらず、責任を負いません。",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage(
      "できること、含まれないもの",
    ),
    "disconnected": MessageLookupByLibrary.simpleMessage("切断済み"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "新しいバージョンが見つかりました",
    ),
    "dnsCacheAlgorithmDesc": MessageLookupByLibrary.simpleMessage("LRU または RLRU：キャッシュがいっぱいのとき期限切れエントリをどう追い出すか。"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage("DNSキャッシュをクリアしました"),
    "dnsCacheMaxSizeDesc": MessageLookupByLibrary.simpleMessage("キャッシュエントリの最大数。0 はDNSキャッシュを無効化。"),
    "dnsDefaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "以下に列出したサーバーのホスト名を解決するためのブートストラップ DNS。IP アドレスのみ、暗号化プロトコルは使用可能。",
    ),
    "dnsDirectNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "直接出口に残されたドメインを解決するサーバー。空の場合は共通の Nameserver 設定に従います。",
    ),
    "dnsDirectNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "直接出口の解決が Nameserver Policy の規則に従うようにします。デフォルトではオフで、Direct Nameserver が設定されている場合のみ有効です。",
    ),
    "dnsEnhancedModeDesc": MessageLookupByLibrary.simpleMessage("ドメインをアドレスにどう映射するか：normal、fake-ip、redir-host。"),
    "dnsFakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage("fake-ipを素通しモードに変えて実際の応答を保持する。fake-ipのデバッグ専用。"),
    "dnsFakeIpFilterDesc": MessageLookupByLibrary.simpleMessage("fake-ip の代わりに実際のアドレスを保持するドメイン（例: localhost）。"),
    "dnsFakeIpRange6Desc": MessageLookupByLibrary.simpleMessage("fake-ip アドレス用のIPv6プール。空ならfd00::/108を使用。"),
    "dnsFakeIpRangeDesc": MessageLookupByLibrary.simpleMessage("fake-ip が偽アドレスを取得するIPv4プール。mihomoのデフォルトは198.18.0.0/16。"),
    "dnsFakeIpTtlDesc": MessageLookupByLibrary.simpleMessage("fake-ipマッピングが更新前にキャッシュに留まる秒数。"),
    "dnsFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "応答の検証に用いるバックアップサーバー。設定するとデフォルトで geoip code CN の fallback フィルターが有効になります。",
    ),
    "dnsFallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage("fallbackフィルタが拒否してもfallbackの応答を受け入れるドメイン。"),
    "dnsFallbackFilterGeoipCodeDesc": MessageLookupByLibrary.simpleMessage("fallbackの応答が属する国のコード。デフォルトはCN。"),
    "dnsFallbackFilterGeoipDesc": MessageLookupByLibrary.simpleMessage("fallbackの応答を判定ためのGeoIPデータベース。空ならチェックを無効化。"),
    "dnsFallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage("fallbackの応答を判定する際にGeoIPチェックと併用されるgeositeカテゴリ。"),
    "dnsFallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage("fallbackの応答に許可されるCIDR範囲。デフォルトは240.0.0.0/4。"),
    "dnsFallbackLazyQueryDesc": MessageLookupByLibrary.simpleMessage(
      "Nameserver の応答が fallback フィルターを通過しなかった場合にのみ Fallback を照会します。両方に同時には照会しません。",
    ),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "追加しない場合、ポート 53 宛てのすべての DNS 問い合わせをハイジャックします（any:53）。",
    ),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNSハイジャック"),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage("AAAAクエリに回答する。デフォルトではオフで、ドメインはIPv4にのみ解決される。"),
    "dnsIpv6TimeoutDesc": MessageLookupByLibrary.simpleMessage("AAAA応答を諦めるまで待つ時間（秒）。"),
    "dnsListenDesc": MessageLookupByLibrary.simpleMessage("組み込みDNSサーバーがリクエストをリッスンするアドレスとポート（例: 127.0.0.1:1053）。"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNSモード"),
    "dnsNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "通常のドメインクエリに応答する主要な DNS サーバー。",
    ),
    "dnsNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインごとのサーバー規則（geosite キー可）。Nameserver と Fallback より優先されます。",
    ),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "ここで追加した項目は、すべての URL・ファイルプロファイルの DNS を上書きします。追加していない項目はプロファイル自身の設定のままです。カスタムプロファイルの DNS はその内容で設定します。",
    ),
    "dnsPreferH3Desc": MessageLookupByLibrary.simpleMessage("サーバーが対応する場合、HTTP/3 上のDNSを優先する。"),
    "dnsProxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシノードのホスト名を解決するサーバー。空の場合は Nameserver Policy、Nameserver、Fallback に従います。",
    ),
    "dnsProxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシノード解決用のドメインごとの規則。Proxy Server Nameserver が設定されている場合のみ有効です。",
    ),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNSクエリ"),
    "dnsUseHostsDesc": MessageLookupByLibrary.simpleMessage("設定に記述された hosts レコードから名前を解決する。"),
    "dnsUseSystemHostsDesc": MessageLookupByLibrary.simpleMessage("OS の hosts ファイルを設定レコードと一緒に読む。"),
    "docked": MessageLookupByLibrary.simpleMessage("固定"),
    "domain": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "done": MessageLookupByLibrary.simpleMessage("完了"),
    "download": MessageLookupByLibrary.simpleMessage("ダウンロード"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage("ダウンロード帯域幅"),
    "downloadTooLarge": MessageLookupByLibrary.simpleMessage(
      "ファイルが大きすぎてダウンロードできません",
    ),
    "duration": MessageLookupByLibrary.simpleMessage("経過時間"),
    "edit": MessageLookupByLibrary.simpleMessage("編集"),
    "editDashboard": MessageLookupByLibrary.simpleMessage("ダッシュボードを編集"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage("グローバルルールを編集"),
    "editProxy": MessageLookupByLibrary.simpleMessage("プロキシを編集"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループを編集"),
    "editRule": MessageLookupByLibrary.simpleMessage("ルールを編集"),
    "editSsid": MessageLookupByLibrary.simpleMessage("SSIDを編集"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage("エディターを利用できません"),
    "elapsed": MessageLookupByLibrary.simpleMessage("所要時間"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage("空グループのフォールバック"),
    "emptyTip": m25,
    "en": MessageLookupByLibrary.simpleMessage("英語"),
    "enabled": MessageLookupByLibrary.simpleMessage("有効"),
    "error": MessageLookupByLibrary.simpleMessage("エラー"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("エラーの詳細"),
    "es": MessageLookupByLibrary.simpleMessage("スペイン語"),
    "exclude": MessageLookupByLibrary.simpleMessage("最近のタスクから隠す"),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage("除外宛先ポート"),
    "excludeDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "除外宛先ポートへの通信は TUN を通りません。",
    ),
    "excludeFilter": MessageLookupByLibrary.simpleMessage("除外フィルター"),
    "excludeInterface": MessageLookupByLibrary.simpleMessage("除外インターフェース"),
    "excludeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "docker0 などの除外インターフェースから入る通信は TUN を通りません。",
    ),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage("除外送信元ポート"),
    "excludeSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "除外送信元ポートからの通信は TUN を通りません。",
    ),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("除外SSID"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "除外した SSID の Wi-Fi に接続すると、アプリの実行状態が自動的に切り替わります。",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage("除外ユーザー ID"),
    "excludeUidDesc": MessageLookupByLibrary.simpleMessage(
      "除外ユーザー ID のプロセスの通信は TUN を通りません。",
    ),
    "existsTip": m26,
    "exit": MessageLookupByLibrary.simpleMessage("終了"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage("全画面表示を終了"),
    "exitNodes": MessageLookupByLibrary.simpleMessage("出口ノード"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("期待するステータス"),
    "expireTime": MessageLookupByLibrary.simpleMessage("有効期限"),
    "expiredShort": MessageLookupByLibrary.simpleMessage("期限切れ"),
    "expiresTodayShort": MessageLookupByLibrary.simpleMessage("今日"),
    "exportFile": MessageLookupByLibrary.simpleMessage("ファイルをエクスポート"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("ログをエクスポート"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("エクスポートが完了しました"),
    "extend": MessageLookupByLibrary.simpleMessage("拡張"),
    "extendMode": MessageLookupByLibrary.simpleMessage("拡張モード"),
    "extendScript": MessageLookupByLibrary.simpleMessage("拡張スクリプト"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部コントローラー"),
    "externalControllerDesc": m27,
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage(
      "外部コントローラーのシークレット",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部リンク"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("特大"),
    "fade": MessageLookupByLibrary.simpleMessage("フェード"),
    "failedCount": m28,
    "failedItem": m29,
    "fakeipDisableMapping": MessageLookupByLibrary.simpleMessage(
      "Fake-IP マッピングの無効化",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fake-IPフィルター"),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage("Fake-IPフィルターモード"),
    "fakeipFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "Fake-IP フィルターモードでは、blacklist は一致を除外、whitelist は一致のみ、rule はルールで判定します。",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fake-IP範囲"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage("Fake-IP範囲（IPv6）"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("Fake-IP TTL"),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("フォールバックフィルター"),
    "file": MessageLookupByLibrary.simpleMessage("ファイル"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "ファイルが変更されています。変更を保存しますか？",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("フィルター"),
    "filters": MessageLookupByLibrary.simpleMessage("フィルター"),
    "findProcessAlways": MessageLookupByLibrary.simpleMessage("常に"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("プロセス検出"),
    "findProcessStrict": MessageLookupByLibrary.simpleMessage("ルールで必要なとき"),
    "floating": MessageLookupByLibrary.simpleMessage("フローティング"),
    "foldAllGroups": MessageLookupByLibrary.simpleMessage("すべてのグループを折りたたむ"),
    "followProfile": MessageLookupByLibrary.simpleMessage("プロファイルに従う"),
    "followSystem": MessageLookupByLibrary.simpleMessage("システムに従う"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("フォント"),
    "fontSize": MessageLookupByLibrary.simpleMessage("サイズ"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("DNSマッピングを強制"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "DNS マッピングを強制すると、DNS マッピングでドメインを得た接続もスニッフィングします。",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("強制するドメイン"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "強制するドメインもスニッフィングします。ドメインを持つその他の接続は対象外です。",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "コアを強制再起動してもよろしいですか？",
    ),
    "forkAccentBlendNote": MessageLookupByLibrary.simpleMessage(
      "テーマのアクセント色がマテリアルの背景にどれだけ混ざるかを制御します。",
    ),
    "forkAccentColorIntensity": MessageLookupByLibrary.simpleMessage(
      "アクセント色の強度",
    ),
    "forkActiveStrategy": MessageLookupByLibrary.simpleMessage("実行中のストラテジー"),
    "forkAdBlock": MessageLookupByLibrary.simpleMessage("広告ブロック"),
    "forkAddCustomProfile": MessageLookupByLibrary.simpleMessage("プロファイルを追加"),
    "forkAdditional": MessageLookupByLibrary.simpleMessage("追加"),
    "forkAdditionalCoreSettings": MessageLookupByLibrary.simpleMessage(
      "コア追加パラメータ",
    ),
    "forkAllApplied": MessageLookupByLibrary.simpleMessage(
      "Mihomo に適用された全エントリ",
    ),
    "forkAllEvents": MessageLookupByLibrary.simpleMessage("すべてのイベント"),
    "forkAppliedConfiguration": MessageLookupByLibrary.simpleMessage("適用済みの設定"),
    "forkAppliedHosts": MessageLookupByLibrary.simpleMessage("適用済み Hosts"),
    "forkApplyStrategy": MessageLookupByLibrary.simpleMessage("ストラテジーを適用しますか？"),
    "forkArchiveSaved": MessageLookupByLibrary.simpleMessage("アーカイブを保存しました"),
    "forkAuthor": MessageLookupByLibrary.simpleMessage("フォーク作者"),
    "forkAutoCdn": MessageLookupByLibrary.simpleMessage("CDN 速度の自動確認"),
    "forkAutoFallback": MessageLookupByLibrary.simpleMessage(
      "予備ストラテジーへの自動切り替え",
    ),
    "forkAutoHostlist": MessageLookupByLibrary.simpleMessage("自動ホストリストの学習"),
    "forkAutoHostlistHint": MessageLookupByLibrary.simpleMessage(
      "エンジンがブロックと検出したドメインは list-auto.txt に学習され、以降即座に desync 処理されます。学習済みドメインを削除するとユーザー除外リストに固定され、二度と学習されません。",
    ),
    "forkAutoTune": MessageLookupByLibrary.simpleMessage("ストラテジーの自動調整"),
    "forkAutoTuneHistory": MessageLookupByLibrary.simpleMessage("自動調整の履歴"),
    "forkAutoTuneMode": MessageLookupByLibrary.simpleMessage("自動調整モード"),
    "forkAutoTuneOnFailureWithoutResults": MessageLookupByLibrary.simpleMessage(
      "確認済みの結果がない場合に自動調整",
    ),
    "forkAutoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "forkAutomaticFromProfile": MessageLookupByLibrary.simpleMessage(
      "プロファイルから自動取得",
    ),
    "forkAverage": MessageLookupByLibrary.simpleMessage("平均"),
    "forkBackupSource": MessageLookupByLibrary.simpleMessage("予備"),
    "forkBindAddress": MessageLookupByLibrary.simpleMessage("リッスンアドレス"),
    "forkBindAddressDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルリッスンがバインドするアドレス",
    ),
    "forkBlur": MessageLookupByLibrary.simpleMessage("ぼかし"),
    "forkButtonMaterial": MessageLookupByLibrary.simpleMessage("ボタンのマテリアル"),
    "forkCancelTest": MessageLookupByLibrary.simpleMessage("テストを中止"),
    "forkCardColumns": MessageLookupByLibrary.simpleMessage("グループ内の列数"),
    "forkCardMaterial": MessageLookupByLibrary.simpleMessage("カードのマテリアル"),
    "forkCatalogUnavailable": MessageLookupByLibrary.simpleMessage(
      "ストラテジーカタログを利用できません",
    ),
    "forkCdnBudgetExhausted": MessageLookupByLibrary.simpleMessage(
      "全体の確認時間が終了しました",
    ),
    "forkCdnCheckBusy": MessageLookupByLibrary.simpleMessage("確認は既に実行中です"),
    "forkCdnFast": MessageLookupByLibrary.simpleMessage("高速"),
    "forkCdnHint": MessageLookupByLibrary.simpleMessage(
      "測定には署名付き動画 URL とノードあたり最大 3 MiB を使用します。不明な結果ではブロックしません。古い測定は自動的に期限切れになります。",
    ),
    "forkCdnInsufficientSample": MessageLookupByLibrary.simpleMessage(
      "測定データが不足しています",
    ),
    "forkCdnLocalMapping": MessageLookupByLibrary.simpleMessage(
      "ノードは既にローカルアドレスに割り当てられています",
    ),
    "forkCdnMeasured": MessageLookupByLibrary.simpleMessage("測定済み"),
    "forkCdnNoMeasurements": MessageLookupByLibrary.simpleMessage(
      "信頼できる測定結果がありません。リストは変更されていません",
    ),
    "forkCdnNoStreamUrls": MessageLookupByLibrary.simpleMessage(
      "YouTube が直接動画 URL を返しませんでした",
    ),
    "forkCdnNotMedia": MessageLookupByLibrary.simpleMessage(
      "CDN がメディアを返しませんでした",
    ),
    "forkCdnProbeBusy": MessageLookupByLibrary.simpleMessage(
      "空きスロットがないか、タイムアウトしました",
    ),
    "forkCdnProcessChanged": MessageLookupByLibrary.simpleMessage(
      "確認中に戦略が変更されたため、結果を破棄しました",
    ),
    "forkCdnRedirectRejected": MessageLookupByLibrary.simpleMessage(
      "CDN リダイレクトを拒否しました",
    ),
    "forkCdnStreamHttp": MessageLookupByLibrary.simpleMessage("CDN 応答エラー"),
    "forkCdnStreamUrls": MessageLookupByLibrary.simpleMessage("動画 URL を取得しました"),
    "forkCdnWatchHttp": MessageLookupByLibrary.simpleMessage("YouTube ページエラー"),
    "forkCheckCdn": MessageLookupByLibrary.simpleMessage("CDN 速度を確認"),
    "forkCheckFailed": MessageLookupByLibrary.simpleMessage("確認に失敗しました"),
    "forkCheckNow": MessageLookupByLibrary.simpleMessage("今すぐ確認"),
    "forkChecking": MessageLookupByLibrary.simpleMessage("確認中"),
    "forkChooseStrategy": MessageLookupByLibrary.simpleMessage(
      "Zapret ストラテジーを選択",
    ),
    "forkClear": MessageLookupByLibrary.simpleMessage("消去"),
    "forkClearCrashHistory": MessageLookupByLibrary.simpleMessage("クラッシュ履歴を消去"),
    "forkClearCrashHistoryTip": MessageLookupByLibrary.simpleMessage(
      "クラッシュ履歴とローカルの Mihomo クラッシュファイルは削除され、復元できません。",
    ),
    "forkClearDisplayedLog": MessageLookupByLibrary.simpleMessage("表示中のログを消去"),
    "forkClearHistory": MessageLookupByLibrary.simpleMessage("履歴を消去"),
    "forkClearJournal": MessageLookupByLibrary.simpleMessage("ジャーナルを消去"),
    "forkClearJournalTip": MessageLookupByLibrary.simpleMessage(
      "保存されたジャーナルは削除され、復元できません。",
    ),
    "forkClearJournalUnavailable": MessageLookupByLibrary.simpleMessage(
      "ジャーナルを消去できませんでした。",
    ),
    "forkClearTrafficHistoryBody": MessageLookupByLibrary.simpleMessage(
      "保存された履歴は削除されます。現在のセッションカウンターは変わりません。",
    ),
    "forkClearTrafficHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "トラフィック履歴を消去しますか？",
    ),
    "forkCommunityList": MessageLookupByLibrary.simpleMessage("コミュニティリストを使用"),
    "forkCompletedWithError": MessageLookupByLibrary.simpleMessage("エラーで終了"),
    "forkComponentIntegrity": MessageLookupByLibrary.simpleMessage(
      "コンポーネントの整合性 / WinDivert",
    ),
    "forkConcurrentEdit": MessageLookupByLibrary.simpleMessage(
      "ダウンロード中にファイルが変更されたため、同時編集を保持するため更新を停止しました",
    ),
    "forkConfirmedResults": MessageLookupByLibrary.simpleMessage("確認済みの結果"),
    "forkConflict": MessageLookupByLibrary.simpleMessage("競合"),
    "forkConflicts": MessageLookupByLibrary.simpleMessage("競合数"),
    "forkControlRun": MessageLookupByLibrary.simpleMessage("検証"),
    "forkCopyEntireLog": MessageLookupByLibrary.simpleMessage("ログ全体をコピー"),
    "forkCopyEntireLogFailed": MessageLookupByLibrary.simpleMessage(
      "ログ全体をコピーできませんでした",
    ),
    "forkCopyReport": MessageLookupByLibrary.simpleMessage("レポートをコピー"),
    "forkCoreBusy": MessageLookupByLibrary.simpleMessage(
      "現在の Mihomo 操作が完了するまでお待ちください",
    ),
    "forkCoreJournal": MessageLookupByLibrary.simpleMessage("コアジャーナル"),
    "forkCoreNotApplied": MessageLookupByLibrary.simpleMessage(
      "Mihomo の設定がまだ適用されていません",
    ),
    "forkCoreProtectionMissing": MessageLookupByLibrary.simpleMessage(
      "Zapret 保護用の確認済み Mihomo 設定がありません",
    ),
    "forkCoreRecoveredZapretStopped": MessageLookupByLibrary.simpleMessage(
      "Mihomo は復旧しましたが Zapret は起動しませんでした",
    ),
    "forkCoreRecovery": MessageLookupByLibrary.simpleMessage("クラッシュ後にコアを復元"),
    "forkCoreRecoveryFailed": MessageLookupByLibrary.simpleMessage(
      "Helper の確認または更新後に Mihomo を復旧できませんでした",
    ),
    "forkCoreUnavailable": MessageLookupByLibrary.simpleMessage(
      "Mihomo コアを利用できません",
    ),
    "forkCrashHistory": MessageLookupByLibrary.simpleMessage("クラッシュと復旧の履歴"),
    "forkCustomHttpsSources": MessageLookupByLibrary.simpleMessage(
      "カスタム HTTPS ソース",
    ),
    "forkCustomProfileBat": MessageLookupByLibrary.simpleMessage("コマンド"),
    "forkCustomProfileBatHint": MessageLookupByLibrary.simpleMessage(
      "Flowseal形式の.batファイルからwinws2コマンドラインを貼り付けるか、ファイルをインポートします。データとして解析され、スクリプトとして実行されることはありません。",
    ),
    "forkCustomProfileBatTooLarge": MessageLookupByLibrary.simpleMessage(
      "ファイルが64 KiBの制限を超えています。",
    ),
    "forkCustomProfileDescription": MessageLookupByLibrary.simpleMessage(
      "説明（任意）",
    ),
    "forkCustomProfileIncomplete": MessageLookupByLibrary.simpleMessage(
      "名前とコマンドは必須です。",
    ),
    "forkCustomProfileName": MessageLookupByLibrary.simpleMessage("名前"),
    "forkCustomProfiles": MessageLookupByLibrary.simpleMessage("カスタムプロファイル"),
    "forkCustomProfilesHint": MessageLookupByLibrary.simpleMessage(
      "プロファイルはFlowsealの.bat形式に従います：winws2コマンドラインが解析され、%BIN%、%LISTS%、game-filter変数が展開され、結果は組み込みカタログと同じセキュリティチェックを通過します。",
    ),
    "forkCustomSourceValidation": MessageLookupByLibrary.simpleMessage(
      "一意の名前と認証情報を含まない HTTPS URL が必要です",
    ),
    "forkDailyHistory": MessageLookupByLibrary.simpleMessage("日別履歴"),
    "forkDailyOff": MessageLookupByLibrary.simpleMessage("毎日、既定では無効"),
    "forkDebug": MessageLookupByLibrary.simpleMessage("デバッグ"),
    "forkDegraded": MessageLookupByLibrary.simpleMessage("制限あり / 高遅延"),
    "forkDeleteCustomProfile": MessageLookupByLibrary.simpleMessage(
      "プロファイルを削除",
    ),
    "forkDeleteCustomProfileConfirm": MessageLookupByLibrary.simpleMessage(
      "このカスタムプロファイルを削除しますか？エンジンは次の再起動後に使用を停止します。",
    ),
    "forkDiagnostics": MessageLookupByLibrary.simpleMessage("状態"),
    "forkDialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "IP4P アドレスを変換",
    ),
    "forkDialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "接続時に IP4P アドレスを変換する",
    ),
    "forkDirectDifferenceNote": MessageLookupByLibrary.simpleMessage(
      "「* DIRECT」はコアの合計トラフィックとプロキシ経由のトラフィックの差です。記録された観測のみ含まれます。",
    ),
    "forkDirectUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "DIRECT 経路を確認できませんでした",
    ),
    "forkDirectYandex": MessageLookupByLibrary.simpleMessage(
      "DIRECT は常に Yandex Internetometer を使用",
    ),
    "forkDisabled": MessageLookupByLibrary.simpleMessage("無効"),
    "forkDoctor": MessageLookupByLibrary.simpleMessage("ネットワークドクター"),
    "forkDoctorArpPurge": MessageLookupByLibrary.simpleMessage("ARP キャッシュ"),
    "forkDoctorConflicts": MessageLookupByLibrary.simpleMessage("競合ソフトウェア"),
    "forkDoctorConnectivity": MessageLookupByLibrary.simpleMessage("接続性"),
    "forkDoctorFlushDns": MessageLookupByLibrary.simpleMessage("DNS キャッシュ"),
    "forkDoctorPlatform": MessageLookupByLibrary.simpleMessage("プラットフォーム"),
    "forkDoctorProcessCleanup": MessageLookupByLibrary.simpleMessage(
      "孤児エンジンプロセス",
    ),
    "forkDoctorTcpTimestamps": MessageLookupByLibrary.simpleMessage(
      "TCP タイムスタンプ",
    ),
    "forkDoctorWindivert": MessageLookupByLibrary.simpleMessage(
      "WinDivert ドライバ",
    ),
    "forkDriverNotFound": MessageLookupByLibrary.simpleMessage(
      "実行中のサービスにドライバーが見つかりません",
    ),
    "forkDriverOwnership": m30,
    "forkEditCustomProfile": MessageLookupByLibrary.simpleMessage("プロファイルを編集"),
    "forkEditList": MessageLookupByLibrary.simpleMessage("リストを編集"),
    "forkEffectOpaque": MessageLookupByLibrary.simpleMessage("不透明"),
    "forkEffectUnavailableOpaque": MessageLookupByLibrary.simpleMessage(
      "効果は利用できません：不透明なフォールバック",
    ),
    "forkEmptyHistory": MessageLookupByLibrary.simpleMessage("履歴はありません"),
    "forkEmptyResponse": MessageLookupByLibrary.simpleMessage("空の応答"),
    "forkEmptySourceFile": MessageLookupByLibrary.simpleMessage(
      "取得元が空または短すぎるファイルを返しました",
    ),
    "forkEnableSmartHosts": MessageLookupByLibrary.simpleMessage(
      "スマート Hosts を有効化",
    ),
    "forkEngineChanged": MessageLookupByLibrary.simpleMessage(
      "確認中にエンジンが停止したか PID が変わりました",
    ),
    "forkEngineDebugTip": MessageLookupByLibrary.simpleMessage(
      "デバッグでは winws/winws2 の生出力を表示します。",
    ),
    "forkEngineExited": MessageLookupByLibrary.simpleMessage("確認中にエンジンが終了しました"),
    "forkEngineProcess": MessageLookupByLibrary.simpleMessage("エンジンとプロセス"),
    "forkErrors": MessageLookupByLibrary.simpleMessage("エラー"),
    "forkEtagSupport": MessageLookupByLibrary.simpleMessage("リモートリソースを確認"),
    "forkEtagSupportDesc": MessageLookupByLibrary.simpleMessage(
      "リモートリソースの変化を確認する",
    ),
    "forkEvents": MessageLookupByLibrary.simpleMessage("イベント"),
    "forkExcludeAuto": MessageLookupByLibrary.simpleMessage("自動追加しない"),
    "forkExcludedDomains": MessageLookupByLibrary.simpleMessage("除外ドメイン"),
    "forkExcludedIps": MessageLookupByLibrary.simpleMessage("除外 IP とサブネット"),
    "forkExclusions": MessageLookupByLibrary.simpleMessage("除外"),
    "forkExportCsv": MessageLookupByLibrary.simpleMessage("CSV 書き出し"),
    "forkExportLogsFailed": MessageLookupByLibrary.simpleMessage(
      "ログをエクスポートできませんでした",
    ),
    "forkExportServiceJournal": MessageLookupByLibrary.simpleMessage(
      "サービスログをエクスポート",
    ),
    "forkExportTodayLogs": MessageLookupByLibrary.simpleMessage(
      "本日のログをエクスポート (ZIP)",
    ),
    "forkFallbackDownloaded": MessageLookupByLibrary.simpleMessage(
      "予備ソースから取得済み",
    ),
    "forkFallbackHint": MessageLookupByLibrary.simpleMessage(
      "3 回の確認失敗、確認済み候補のみ、失敗時はロールバック",
    ),
    "forkFast": MessageLookupByLibrary.simpleMessage("高速"),
    "forkFastDesc": MessageLookupByLibrary.simpleMessage(
      "YouTube 予備選考、最大5候補、2回の確認",
    ),
    "forkFilesUpdated": MessageLookupByLibrary.simpleMessage("更新したファイル数"),
    "forkFilter": MessageLookupByLibrary.simpleMessage("フィルター"),
    "forkFull": MessageLookupByLibrary.simpleMessage("完全"),
    "forkFullDesc": MessageLookupByLibrary.simpleMessage("全ストラテジーを各2回完全テスト"),
    "forkGeoHideHint": MessageLookupByLibrary.simpleMessage(
      "GeoHide Hosts：ブロックされたサービス向け IP とプロキシ",
    ),
    "forkGeoPendingRestart": MessageLookupByLibrary.simpleMessage("コアの再起動後に適用"),
    "forkGeositeMatcher": MessageLookupByLibrary.simpleMessage("ドメイン照合アルゴリズム"),
    "forkGeositeMatcherDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインルール照合に使うアルゴリズム",
    ),
    "forkGlowIntensity": MessageLookupByLibrary.simpleMessage("グローの強度"),
    "forkGlowNote": MessageLookupByLibrary.simpleMessage(
      "0% ではグローは無効になります。キーボードのフォーカスは表示されます。",
    ),
    "forkGroupColumns": MessageLookupByLibrary.simpleMessage("グループの列数"),
    "forkHelperBusy": MessageLookupByLibrary.simpleMessage(
      "Zapret 操作中は Helper を利用できません。完了後に再試行してください",
    ),
    "forkHelperCheckedStartCore": MessageLookupByLibrary.simpleMessage(
      "Helper を確認しました。Zapret の前に Mihomo を起動してください",
    ),
    "forkHelperCheckedZapretStopped": MessageLookupByLibrary.simpleMessage(
      "Helper を確認しましたが Zapret は起動しませんでした",
    ),
    "forkHelperError": MessageLookupByLibrary.simpleMessage("Helper エラー"),
    "forkHelperJournal": MessageLookupByLibrary.simpleMessage("Helper ログ"),
    "forkHelperRecoveries": MessageLookupByLibrary.simpleMessage(
      "Helper / Zapret の復旧",
    ),
    "forkHelperReinstalled": MessageLookupByLibrary.simpleMessage(
      "Helper サービスを再インストールしました。Zapret2 カタログを読み込みました。",
    ),
    "forkHelperService": MessageLookupByLibrary.simpleMessage("Helper サービス"),
    "forkHelperUnavailableReinstall": MessageLookupByLibrary.simpleMessage(
      "Helper を利用できません。クライアントを再起動しサービスのインストールを確認してください。",
    ),
    "forkHelperUpdatedCatalogMissing": MessageLookupByLibrary.simpleMessage(
      "Helper を更新しましたが Zapret2 カタログはまだ利用できません",
    ),
    "forkHighLatency": MessageLookupByLibrary.simpleMessage("高遅延"),
    "forkHistorySaveFailed": MessageLookupByLibrary.simpleMessage(
      "自動選択の履歴を保存できませんでした",
    ),
    "forkHistoryTopFive": MessageLookupByLibrary.simpleMessage(
      "上位 5 件が強調表示され、順位が付けられます。履歴は読み取り専用です。",
    ),
    "forkHttpsInterval": MessageLookupByLibrary.simpleMessage(
      "Zapret HTTPS 確認間隔",
    ),
    "forkHttpsLatency": MessageLookupByLibrary.simpleMessage(
      "ネットワーク遅延 · HTTPS",
    ),
    "forkHttpsOnly": MessageLookupByLibrary.simpleMessage("HTTPS の取得元のみ許可されます"),
    "forkImportBat": MessageLookupByLibrary.simpleMessage(".batをインポート"),
    "forkInboundTfo": MessageLookupByLibrary.simpleMessage("TCP Fast Open"),
    "forkInboundTfoDesc": MessageLookupByLibrary.simpleMessage(
      "受信接続の TCP Fast Open",
    ),
    "forkInfo": MessageLookupByLibrary.simpleMessage("情報"),
    "forkInvalidGithubResponse": MessageLookupByLibrary.simpleMessage(
      "無効な GitHub 応答",
    ),
    "forkInvalidRedirect": MessageLookupByLibrary.simpleMessage("無効なリダイレクト"),
    "forkInvalidSourceEntries": MessageLookupByLibrary.simpleMessage(
      "取得元に有効な項目がありません",
    ),
    "forkInvalidValue": MessageLookupByLibrary.simpleMessage("無効な値"),
    "forkJournalArchiveFooter": m31,
    "forkJournalUnavailable": MessageLookupByLibrary.simpleMessage(
      "サービスログを利用できません",
    ),
    "forkJournals": MessageLookupByLibrary.simpleMessage("ジャーナル"),
    "forkKeepEmptyTemplate": MessageLookupByLibrary.simpleMessage(
      "空のテンプレートのため、ローカルファイルを保持しました",
    ),
    "forkLanAllowedIps": MessageLookupByLibrary.simpleMessage("許可された LAN アドレス"),
    "forkLanAllowedIpsDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルネットワークが到達できるアドレス",
    ),
    "forkLanDisallowedIps": MessageLookupByLibrary.simpleMessage(
      "ブロックされた LAN アドレス",
    ),
    "forkLanDisallowedIpsDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルネットワークが到達できないアドレス",
    ),
    "forkLastDays": m32,
    "forkLastError": MessageLookupByLibrary.simpleMessage("最後のエラー"),
    "forkLastThirtyRuns": MessageLookupByLibrary.simpleMessage("直近30件の完了テスト"),
    "forkLatestDirect": MessageLookupByLibrary.simpleMessage(
      "直近の DIRECT 結果。WinDivert の捕捉を証明するものではありません",
    ),
    "forkLaunchUnavailable": MessageLookupByLibrary.simpleMessage(
      "現在 Zapret を起動できません",
    ),
    "forkLevel": MessageLookupByLibrary.simpleMessage("レベル"),
    "forkListFile": MessageLookupByLibrary.simpleMessage("リストファイル"),
    "forkListSizeLimit": MessageLookupByLibrary.simpleMessage(
      "更新ファイルが 2 MiB の上限を超えています",
    ),
    "forkListsFooter": MessageLookupByLibrary.simpleMessage(
      "主要 4 リストを更新します。ユーザーファイル (*-user.txt) は保持されます。書き込み前に .bak を作成します。変更後に Zapret を再起動してください。youtube-bad-nodes.txt と list-auto.txt は更新されません。",
    ),
    "forkLiveSpeed": MessageLookupByLibrary.simpleMessage("リアルタイム速度"),
    "forkLiveTopFive": MessageLookupByLibrary.simpleMessage(
      "上位 5 件が強調表示され、順位が付けられます。確認済みの戦略を適用できます。",
    ),
    "forkLocalLogs": MessageLookupByLibrary.simpleMessage("ローカルログ"),
    "forkLogFooter": MessageLookupByLibrary.simpleMessage(
      "直近500件。アプリ実行中にローカルアーカイブを収集します。",
    ),
    "forkLogReadError": MessageLookupByLibrary.simpleMessage("ログの読み込みに失敗"),
    "forkMalwHint": MessageLookupByLibrary.simpleMessage(
      "IP ブロック対象サービス向け DNS + SNI プロキシ（ChatGPT、Spotify、Twitch など）",
    ),
    "forkManagement": MessageLookupByLibrary.simpleMessage("管理"),
    "forkManualHosts": MessageLookupByLibrary.simpleMessage("手動 Hosts"),
    "forkMaterial": MessageLookupByLibrary.simpleMessage("マテリアル"),
    "forkMaterialOpaque": MessageLookupByLibrary.simpleMessage("不透明"),
    "forkMaterialPreview": MessageLookupByLibrary.simpleMessage("マテリアルのプレビュー"),
    "forkMaterialPreviewNote": MessageLookupByLibrary.simpleMessage(
      "ローカルレイヤーのプレビューはおおよそです。実際のウィンドウのマテリアルは Windows が合成します。",
    ),
    "forkMenuMaterial": MessageLookupByLibrary.simpleMessage("メニューのマテリアル"),
    "forkMihomoAddParameter": MessageLookupByLibrary.simpleMessage("パラメータを追加"),
    "forkMihomoInvalidNote": MessageLookupByLibrary.simpleMessage(
      "保存された上書きを読み取れませんでした。データは保持されています。",
    ),
    "forkMihomoPendingNote": MessageLookupByLibrary.simpleMessage(
      "サブスクリプション設定はまだ利用できません",
    ),
    "forkMihomoProfileNote": MessageLookupByLibrary.simpleMessage(
      "これらの値は選択したプロフィールにのみ保存されます。アプリ管理、プラットフォーム依存、秘密のフィールドはここでは編集しません。",
    ),
    "forkMihomoProtection": MessageLookupByLibrary.simpleMessage(
      "Mihomo 接続の保護",
    ),
    "forkMihomoRestartNote": MessageLookupByLibrary.simpleMessage(
      "QUIC GSO と ECN：プロフィールを変更しても実行中のコアプロセスの設定はリセットされません。確実に適用するには VPN だけでなくコアを再起動してください。",
    ),
    "forkMissingDamaged": MessageLookupByLibrary.simpleMessage("欠落または破損"),
    "forkMode": MessageLookupByLibrary.simpleMessage("モード"),
    "forkModeRestartHint": MessageLookupByLibrary.simpleMessage(
      "Zapret の実行中は、再起動によってモードがすぐに適用されます。",
    ),
    "forkNetworkChecks": MessageLookupByLibrary.simpleMessage("ネットワーク確認"),
    "forkNetworkTests": MessageLookupByLibrary.simpleMessage("ネットワークテスト"),
    "forkNextZapretStart": MessageLookupByLibrary.simpleMessage(
      "次回の Zapret 起動時に適用",
    ),
    "forkNoConnection": MessageLookupByLibrary.simpleMessage("接続なし"),
    "forkNoCoreResponse": MessageLookupByLibrary.simpleMessage("コアの応答なし"),
    "forkNoEvents": MessageLookupByLibrary.simpleMessage("イベントなし"),
    "forkNoFinalists": MessageLookupByLibrary.simpleMessage(
      "正のスコアを得た最終候補はありません。予備選考は別に表示されます。",
    ),
    "forkNoRecordedData": MessageLookupByLibrary.simpleMessage(
      "保存されたデータはありません",
    ),
    "forkNoReply": MessageLookupByLibrary.simpleMessage("応答なし"),
    "forkNoResponse": MessageLookupByLibrary.simpleMessage("サーバーからの応答なし"),
    "forkNoTodayLogs": MessageLookupByLibrary.simpleMessage("本日の保存済みログなし"),
    "forkNoUpdate": MessageLookupByLibrary.simpleMessage("未更新"),
    "forkNoVerifiedResult": MessageLookupByLibrary.simpleMessage("確認済み結果なし"),
    "forkNotMeasuredYet": MessageLookupByLibrary.simpleMessage("まだ計測されていません"),
    "forkNotSelected": MessageLookupByLibrary.simpleMessage("未選択"),
    "forkOnlyConflicts": MessageLookupByLibrary.simpleMessage("競合のみ"),
    "forkOpacity": MessageLookupByLibrary.simpleMessage("不透明度"),
    "forkOrder": MessageLookupByLibrary.simpleMessage("並び順"),
    "forkOriginalAppearance": MessageLookupByLibrary.simpleMessage("元の外観"),
    "forkOriginalGeoResources": MessageLookupByLibrary.simpleMessage(
      "オリジナルのジオデータファイル",
    ),
    "forkOtherPingInterval": MessageLookupByLibrary.simpleMessage(
      "その他のサーバーの確認間隔",
    ),
    "forkPartialSuccess": MessageLookupByLibrary.simpleMessage("部分的に成功"),
    "forkPassed": MessageLookupByLibrary.simpleMessage("確認済み"),
    "forkPreparing": MessageLookupByLibrary.simpleMessage("準備中"),
    "forkPreviewButton": MessageLookupByLibrary.simpleMessage("ボタン"),
    "forkPreviewCard": MessageLookupByLibrary.simpleMessage("カード"),
    "forkPreviewMenu": MessageLookupByLibrary.simpleMessage("メニュー"),
    "forkPreviewRestartCore": MessageLookupByLibrary.simpleMessage("コアを再起動"),
    "forkPreviewTrafficSample": MessageLookupByLibrary.simpleMessage(
      "15 グループ ・ 7 プロキシ",
    ),
    "forkPreviewWindow": MessageLookupByLibrary.simpleMessage("ウィンドウ"),
    "forkPreviousRun": MessageLookupByLibrary.simpleMessage("以前の保存済みテスト"),
    "forkPrimarySource": MessageLookupByLibrary.simpleMessage("メイン"),
    "forkProcessingMode": MessageLookupByLibrary.simpleMessage("処理モード"),
    "forkProfileResourcesUnavailable": MessageLookupByLibrary.simpleMessage(
      "プロファイルの適用後にリソースを利用できます",
    ),
    "forkProfileScript": MessageLookupByLibrary.simpleMessage("プロファイル / スクリプト"),
    "forkProtectionHint": MessageLookupByLibrary.simpleMessage(
      "hosts、proxies、DNS、fake-ip、route-exclude-address。リストは個別に生成され、プロファイル設定は変更されません。",
    ),
    "forkQuicDisableEcn": MessageLookupByLibrary.simpleMessage("QUIC ECN を無効化"),
    "forkQuicDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC ECN を無効化します。コアの再起動が必要です",
    ),
    "forkQuicDisableGso": MessageLookupByLibrary.simpleMessage("QUIC GSO を無効化"),
    "forkQuicDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC GSO を無効化します。コアの再起動が必要です",
    ),
    "forkQuicToTcp": MessageLookupByLibrary.simpleMessage("QUIC の代わりに TCP を強制"),
    "forkQuicToTcpHint": MessageLookupByLibrary.simpleMessage(
      "QUIC パケット (UDP/443) を破棄し、クライアントを TCP にフォールバックさせます。zapret2 Lua プリセットに適用されます。実行中のエンジンは即座に再起動します。",
    ),
    "forkReachable": MessageLookupByLibrary.simpleMessage("接続可能"),
    "forkRealDirect": MessageLookupByLibrary.simpleMessage(
      "DIRECT 経由の実際の動画ストリーム",
    ),
    "forkReceivedHosts": MessageLookupByLibrary.simpleMessage("取得した Hosts"),
    "forkRecordedCoreEventsOnly": MessageLookupByLibrary.simpleMessage(
      "記録されたコアイベントのみです。取り逃したイベントやそれ以前のトラフィックは復元されません。",
    ),
    "forkRefreshExclusions": MessageLookupByLibrary.simpleMessage("除外を更新"),
    "forkRefreshStatus": MessageLookupByLibrary.simpleMessage("状態を更新"),
    "forkReinstallHelper": MessageLookupByLibrary.simpleMessage(
      "Helper を再インストール",
    ),
    "forkReinstallHelperDesc": MessageLookupByLibrary.simpleMessage(
      "現在の FlClashZ フォルダーから Mihomo と Zapret の共通サービスを更新",
    ),
    "forkReinstallHelperHint": MessageLookupByLibrary.simpleMessage(
      "現在の FlClashZ フォルダーの版でサービスを置き換えます。再インストール中は Helper が Mihomo Core と Zapret を停止するため、VPN とバイパスが一時中断されます。更新後に再起動してください。再インストール後に FlClashZ フォルダーを移動または削除しないでください。",
    ),
    "forkReinstallHelperQuestion": MessageLookupByLibrary.simpleMessage(
      "Helper サービスを再インストールしますか？",
    ),
    "forkReloadLists": MessageLookupByLibrary.simpleMessage("リストを再読み込み"),
    "forkReloadListsHint": MessageLookupByLibrary.simpleMessage(
      "ディスクからファイルを再読み込み",
    ),
    "forkReportSaveFailed": MessageLookupByLibrary.simpleMessage(
      "レポートを保存できませんでした",
    ),
    "forkReportStale": MessageLookupByLibrary.simpleMessage(
      "チェック中に状態が変化しました。診断をやり直してください。",
    ),
    "forkReportValidity": MessageLookupByLibrary.simpleMessage("レポートの有効性"),
    "forkResetMeasurements": MessageLookupByLibrary.simpleMessage("測定結果をリセット"),
    "forkResetSettings": MessageLookupByLibrary.simpleMessage("設定をリセット"),
    "forkRestartAll": MessageLookupByLibrary.simpleMessage("すべて再起動"),
    "forkRestartAllTip": MessageLookupByLibrary.simpleMessage(
      "Helper を確認して Mihomo と Zapret を再起動しますか？以前の状態と連動起動設定に従って復元します。",
    ),
    "forkRestartZapret": MessageLookupByLibrary.simpleMessage("Zapret を再起動"),
    "forkRestoreStateFailed": MessageLookupByLibrary.simpleMessage(
      "元の状態を復元できませんでした",
    ),
    "forkResults": MessageLookupByLibrary.simpleMessage("結果"),
    "forkRetention": MessageLookupByLibrary.simpleMessage("測定結果の保持期間"),
    "forkRetryInterval": MessageLookupByLibrary.simpleMessage("15分ごとに自動再試行"),
    "forkRetuneOnFailure": MessageLookupByLibrary.simpleMessage("失敗時に自動調整を再実行"),
    "forkRollbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "同時編集を検出したため、編集を保持するため自動ロールバックを省略しました",
    ),
    "forkRollbackRestored": MessageLookupByLibrary.simpleMessage(
      "更新が完了しませんでした。変更されたファイルは .bak から自動復元されました。",
    ),
    "forkRollbackUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "結果を確認または完全にロールバックできませんでした",
    ),
    "forkRunDiagnostics": MessageLookupByLibrary.simpleMessage("診断を実行"),
    "forkRunning": MessageLookupByLibrary.simpleMessage("実行中"),
    "forkSaveDiagnosticReport": MessageLookupByLibrary.simpleMessage(
      "診断レポートを保存",
    ),
    "forkSaveSettingsFailed": MessageLookupByLibrary.simpleMessage(
      "設定を保存できませんでした",
    ),
    "forkScoringHint": MessageLookupByLibrary.simpleMessage(
      "スコア：動作 = 2、制限あり = 1、応答なし = 0。完全テスト：0–6、予備選考：YouTube のみ、0–2。GoogleVideo は追加項目です。Discord Voice API は音声 UDP をテストしません。",
    ),
    "forkScreenFailed": MessageLookupByLibrary.simpleMessage("予備選考失敗"),
    "forkScreenOnly": MessageLookupByLibrary.simpleMessage("予備選考のみ"),
    "forkScreeningHint": MessageLookupByLibrary.simpleMessage(
      "Discord と GoogleVideo はテストされていません。",
    ),
    "forkSelectedMode": MessageLookupByLibrary.simpleMessage("選択中のモード"),
    "forkSelectedPingInterval": MessageLookupByLibrary.simpleMessage(
      "選択済みサーバーの確認間隔",
    ),
    "forkSelectedStrategy": MessageLookupByLibrary.simpleMessage("選択中のストラテジー"),
    "forkServiceJournal": MessageLookupByLibrary.simpleMessage("サービスログ"),
    "forkSessionAllCoreTraffic": MessageLookupByLibrary.simpleMessage(
      "セッション：コアの全トラフィック",
    ),
    "forkSessionProxyOnly": MessageLookupByLibrary.simpleMessage(
      "セッション：PROXY のみ",
    ),
    "forkSettingsJson": MessageLookupByLibrary.simpleMessage("設定 (JSON)"),
    "forkSettingsNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "現在の設定の適用が確認できていません",
    ),
    "forkSevenDays": MessageLookupByLibrary.simpleMessage("7 日間"),
    "forkSidebar24Hours": MessageLookupByLibrary.simpleMessage("過去24時間"),
    "forkSidebarSession": MessageLookupByLibrary.simpleMessage("セッション中"),
    "forkSidebarSpeed": MessageLookupByLibrary.simpleMessage("速度"),
    "forkSlow": MessageLookupByLibrary.simpleMessage("低速"),
    "forkSlowCdn": MessageLookupByLibrary.simpleMessage("測定済みの低速 CDN をブロック"),
    "forkSmartHosts": MessageLookupByLibrary.simpleMessage("スマート Hosts"),
    "forkSmartHostsHint": MessageLookupByLibrary.simpleMessage(
      "Mihomo Hosts を使用します。Windows の hosts と DNS 設定は変更されません。プロファイルと手動項目が優先されます。",
    ),
    "forkSortServersDesc": MessageLookupByLibrary.simpleMessage(
      "各グループ内のサーバーの並び順",
    ),
    "forkSourceMatches": MessageLookupByLibrary.simpleMessage("一致するソース"),
    "forkSourceNoEntries": MessageLookupByLibrary.simpleMessage(
      "更新を拒否しました：取得元に項目がありません",
    ),
    "forkSourceTooLarge": MessageLookupByLibrary.simpleMessage(
      "取得元が 10 MiB を超えています",
    ),
    "forkSources": MessageLookupByLibrary.simpleMessage("ソース"),
    "forkSpeedDownloadUrl": MessageLookupByLibrary.simpleMessage(
      "ダウンロード URL (GET)",
    ),
    "forkSpeedFailed": MessageLookupByLibrary.simpleMessage("測定失敗"),
    "forkSpeedGbps": MessageLookupByLibrary.simpleMessage("GB/s"),
    "forkSpeedKbps": MessageLookupByLibrary.simpleMessage("KB/s"),
    "forkSpeedMbps": MessageLookupByLibrary.simpleMessage("MB/s"),
    "forkSpeedTest": MessageLookupByLibrary.simpleMessage("速度を測定"),
    "forkSpeedTestAll": MessageLookupByLibrary.simpleMessage("全ノードの速度を測定"),
    "forkSpeedTestUrl": MessageLookupByLibrary.simpleMessage("速度測定サービス"),
    "forkSpeedThreshold": MessageLookupByLibrary.simpleMessage("速度のしきい値"),
    "forkSpeedUploadUrl": MessageLookupByLibrary.simpleMessage(
      "アップロード URL (POST)",
    ),
    "forkStartAutoTune": MessageLookupByLibrary.simpleMessage("自動調整を開始"),
    "forkStartWithMihomo": MessageLookupByLibrary.simpleMessage(
      "Mihomo と同時に Zapret を起動",
    ),
    "forkStartZapret": MessageLookupByLibrary.simpleMessage("Zapret を起動"),
    "forkStarted": MessageLookupByLibrary.simpleMessage("起動済み"),
    "forkState": MessageLookupByLibrary.simpleMessage("状態"),
    "forkStateZapret": MessageLookupByLibrary.simpleMessage("状態"),
    "forkStderr": MessageLookupByLibrary.simpleMessage("stderr 出力"),
    "forkStillRunning": MessageLookupByLibrary.simpleMessage("Zapret はまだ実行中です"),
    "forkStopPending": MessageLookupByLibrary.simpleMessage(
      "停止後も Zapret 操作が完了しませんでした",
    ),
    "forkStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Helper を利用できません：Zapret の停止を確認できません",
    ),
    "forkStopWithMihomo": MessageLookupByLibrary.simpleMessage(
      "Mihomo の停止時に Zapret も停止します",
    ),
    "forkStopZapret": MessageLookupByLibrary.simpleMessage("Zapret を停止"),
    "forkStopped": MessageLookupByLibrary.simpleMessage("停止中"),
    "forkStoreFakeIp": MessageLookupByLibrary.simpleMessage("Fake IP マッピングを保持"),
    "forkStoreFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "再起動をまたいで Fake IP マッピングを保持する",
    ),
    "forkStrategies": MessageLookupByLibrary.simpleMessage("ストラテジー"),
    "forkStrategy": MessageLookupByLibrary.simpleMessage("ストラテジー"),
    "forkStrategyLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "戦略を起動できませんでした",
    ),
    "forkSuccess": MessageLookupByLibrary.simpleMessage("成功"),
    "forkSystemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "forkTestFailed": MessageLookupByLibrary.simpleMessage("テスト失敗"),
    "forkTestResult": MessageLookupByLibrary.simpleMessage("テスト結果"),
    "forkThirtyDays": MessageLookupByLibrary.simpleMessage("30 日間"),
    "forkToday": MessageLookupByLibrary.simpleMessage("今日"),
    "forkTooManyRedirects": MessageLookupByLibrary.simpleMessage(
      "リダイレクトが多すぎます",
    ),
    "forkTrafficApplications": MessageLookupByLibrary.simpleMessage("アプリ"),
    "forkTrafficHistoryTab": MessageLookupByLibrary.simpleMessage("履歴"),
    "forkTrafficLists": MessageLookupByLibrary.simpleMessage("トラフィック処理リスト"),
    "forkTrafficOverview": MessageLookupByLibrary.simpleMessage("概要"),
    "forkTrafficStatistics": MessageLookupByLibrary.simpleMessage("トラフィック統計"),
    "forkTrafficVolume": MessageLookupByLibrary.simpleMessage("トラフィック量"),
    "forkTrialError": MessageLookupByLibrary.simpleMessage("起動またはテストエラー"),
    "forkTunDnsModeDesc": MessageLookupByLibrary.simpleMessage(
      "TUN リスナーが DNS を処理する方法",
    ),
    "forkTunEndpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "エンドポイント非依存 NAT",
    ),
    "forkTunEndpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "エンドポイント非依存の UDP NAT マッピング",
    ),
    "forkTunFailure": MessageLookupByLibrary.simpleMessage("コアが TUN エラーを報告"),
    "forkTunIcmpTimeout": MessageLookupByLibrary.simpleMessage("ICMP タイムアウト"),
    "forkTunIcmpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "コアが ICMP 応答を待つ時間",
    ),
    "forkTunInet6Address": MessageLookupByLibrary.simpleMessage(
      "TUN の IPv6 アドレス",
    ),
    "forkTunInet6AddressDesc": MessageLookupByLibrary.simpleMessage(
      "TUN インターフェースの IPv6 アドレス",
    ),
    "forkTunLoopbackAddress": MessageLookupByLibrary.simpleMessage(
      "TUN の loopback アドレス",
    ),
    "forkTunLoopbackAddressDesc": MessageLookupByLibrary.simpleMessage(
      "TUN インターフェースの loopback アドレス",
    ),
    "forkTunNoFailure": MessageLookupByLibrary.simpleMessage(
      "コアから TUN エラー報告なし（通信テストではありません）",
    ),
    "forkTunNotRequested": MessageLookupByLibrary.simpleMessage("未要求 / VPN オフ"),
    "forkTuneEarlyStop": MessageLookupByLibrary.simpleMessage(
      "6/6 を達成したため、テストを早期終了しました",
    ),
    "forkTuneInterrupted": MessageLookupByLibrary.simpleMessage(
      "テストを中断しました。以前の結果は保持されています",
    ),
    "forkTuneModesHint": MessageLookupByLibrary.simpleMessage(
      "最速、高速、または完全 · Mihomo DIRECT",
    ),
    "forkTuneRequirements": MessageLookupByLibrary.simpleMessage(
      "接続済みの Mihomo コアと戦略カタログが必要です。",
    ),
    "forkTuneResults": MessageLookupByLibrary.simpleMessage("自動調整結果"),
    "forkTuneSaveFailed": MessageLookupByLibrary.simpleMessage(
      "自動選択の結果を保存できませんでした",
    ),
    "forkUnavailable": MessageLookupByLibrary.simpleMessage("利用不可"),
    "forkUnconfirmed": MessageLookupByLibrary.simpleMessage("未確認"),
    "forkUndefined": MessageLookupByLibrary.simpleMessage("未確定"),
    "forkUnknownOther": MessageLookupByLibrary.simpleMessage("不明・その他"),
    "forkUnknownSource": MessageLookupByLibrary.simpleMessage("ソース未確認"),
    "forkUpdateChannel": MessageLookupByLibrary.simpleMessage("アップデートチャンネル"),
    "forkUpdateInterval": MessageLookupByLibrary.simpleMessage("更新間隔"),
    "forkUpdateLists": MessageLookupByLibrary.simpleMessage("リストを更新"),
    "forkUpdateListsHint": MessageLookupByLibrary.simpleMessage(
      "ローカル項目を保持して最新リストをダウンロード",
    ),
    "forkUpdateNow": MessageLookupByLibrary.simpleMessage("今すぐ更新"),
    "forkUseCache": MessageLookupByLibrary.simpleMessage("キャッシュまたは同梱リストを使用中"),
    "forkUserFilesKept": MessageLookupByLibrary.simpleMessage(
      "ユーザーファイル (*-user.txt) は上書きされていません。",
    ),
    "forkVerboseEngine": MessageLookupByLibrary.simpleMessage("Zapret の詳細ジャーナル"),
    "forkVeryFast": MessageLookupByLibrary.simpleMessage("非常に高速"),
    "forkVeryFastDesc": MessageLookupByLibrary.simpleMessage(
      "YouTube 予備選考、最大5候補、6/6で終了",
    ),
    "forkViewAppliedHosts": MessageLookupByLibrary.simpleMessage(
      "適用済み Hosts を表示",
    ),
    "forkViewAutoHosts": MessageLookupByLibrary.simpleMessage("自動エントリを表示"),
    "forkWatchdogHint": MessageLookupByLibrary.simpleMessage(
      "Helper がプロセスを復旧します（最大 3 回）",
    ),
    "forkWinDivertFilters": MessageLookupByLibrary.simpleMessage(
      "WinDivert フィルター",
    ),
    "forkWindowMaterial": MessageLookupByLibrary.simpleMessage("ウィンドウのマテリアル"),
    "forkWindowNativeMaterialNote": MessageLookupByLibrary.simpleMessage(
      "0% ではネイティブのマテリアルのみ表示されます。色やぼかし、フォールバックの背景は Windows が制御します。",
    ),
    "forkWindowOverlayOpacity": MessageLookupByLibrary.simpleMessage(
      "ウィンドウレイヤーの不透明度",
    ),
    "forkWindowParameters": MessageLookupByLibrary.simpleMessage("ウィンドウのパラメータ"),
    "forkWriteVerificationFailed": MessageLookupByLibrary.simpleMessage(
      "書き込み結果を確認できませんでした",
    ),
    "forkYouTubeOptimization": MessageLookupByLibrary.simpleMessage(
      "YouTube 最適化",
    ),
    "forkYoutubeListHint": MessageLookupByLibrary.simpleMessage(
      "Zapret2 GUI リストの問題のある CDN を 127.0.0.2 にリダイレクトします",
    ),
    "forkZapretLists": MessageLookupByLibrary.simpleMessage("Zapret リスト"),
    "forkZapretLogs": MessageLookupByLibrary.simpleMessage("Zapret ログ"),
    "forkZapretStrategies": MessageLookupByLibrary.simpleMessage(
      "Zapret ストラテジー",
    ),
    "fr": MessageLookupByLibrary.simpleMessage("フランス語"),
    "fullSettingsUnlocked": MessageLookupByLibrary.simpleMessage(
      "アプリを再起動するまで、すべての設定が表示されます",
    ),
    "general": MessageLookupByLibrary.simpleMessage("一般"),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m33,
    "geoUpdated": m34,
    "geodataLoader": MessageLookupByLibrary.simpleMessage("Geo低メモリモード"),
    "global": MessageLookupByLibrary.simpleMessage("グローバル"),
    "go": MessageLookupByLibrary.simpleMessage("開く"),
    "goDownload": MessageLookupByLibrary.simpleMessage("ダウンロードへ"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage(
      "追加ルール設定へ移動",
    ),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage("スクリプト設定へ移動"),
    "grid": MessageLookupByLibrary.simpleMessage("グリッド"),
    "groupCount": m35,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("個"),
    "groupTimeoutCount": m36,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("変更をキャッシュしますか？"),
    "hashByInUser": MessageLookupByLibrary.simpleMessage("インバウンドユーザーでハッシュ"),
    "healthCheck": MessageLookupByLibrary.simpleMessage("ヘルスチェック"),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "Helper サービスが利用できないため、TUN モードを有効にできません。FlClashX を再インストールしてください。",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("16進数"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("リストから隠す"),
    "hideIp": MessageLookupByLibrary.simpleMessage("IP を隠す"),
    "hideIpDesc": MessageLookupByLibrary.simpleMessage(
      "ダッシュボードとサービスチェックから送信元 IP を表示しません。",
    ),
    "hidePassword": MessageLookupByLibrary.simpleMessage("パスワードを隠す"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "タイムアウトしたプロキシを隠す",
    ),
    "hideTimeoutProxiesDesc": MessageLookupByLibrary.simpleMessage(
      "前回の遅延テストがタイムアウトしたプロキシを表示しない",
    ),
    "hopInterval": MessageLookupByLibrary.simpleMessage("ホップ間隔"),
    "host": MessageLookupByLibrary.simpleMessage("ホスト"),
    "hostname": MessageLookupByLibrary.simpleMessage("ホスト名"),
    "hotkeyConflictWith": m37,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "グローバルホットキーはウィンドウが非表示でも有効です。アクションをタップしてキーの組み合わせを記録します。",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("ホットキー管理"),
    "hotkeyNeedsModifier": m38,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("未設定"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "登録できませんでした。他のアプリが使用している可能性があります",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("時間"),
    "hoursAgo": m39,
    "hoursAgoShort": m40,
    "hoursShort": MessageLookupByLibrary.simpleMessage("時間"),
    "hue": MessageLookupByLibrary.simpleMessage("色相"),
    "icon": MessageLookupByLibrary.simpleMessage("アイコン"),
    "iconSets": MessageLookupByLibrary.simpleMessage("アイコンセット"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "アイコンセットはまだありません。「カスタムプロファイルのリソース → アイコンセット」で追加できます",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("アイコンスタイル"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("背景あり"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("非表示"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("背景なし"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("アイコンURL"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage(
      "電池の最適化を無視",
    ),
    "import": MessageLookupByLibrary.simpleMessage("インポート"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "このファイルはインポートできる設定ではありません",
    ),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "インポートすると、このプロファイルの現在のプロキシグループ、ルール、設定が置き換えられます",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("ファイルからインポート"),
    "importUrl": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "inbound": MessageLookupByLibrary.simpleMessage("インバウンド"),
    "includeInterface": MessageLookupByLibrary.simpleMessage("対象インターフェース"),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "対象インターフェースから入る通信だけが TUN を通り、除外インターフェースは無効になります。",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage("対象ユーザー ID"),
    "includeUidDesc": MessageLookupByLibrary.simpleMessage(
      "対象ユーザー ID のプロセスの通信だけが TUN を通ります。",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("無期限"),
    "init": MessageLookupByLibrary.simpleMessage("初期化"),
    "initFailed": MessageLookupByLibrary.simpleMessage("起動に失敗しました"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "FlClashX の起動中にエラーが発生したため、続行できません。詳細をコピーして問題を報告できます。繰り返し発生する場合は、データを消去すると起動できるようになることがあります。",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("発信元"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("発信元"),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage(
      "プロキシグループ名を入力してください",
    ),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage("ルールの内容を入力してください"),
    "installedAppsPermissionDeniedMessage":
        MessageLookupByLibrary.simpleMessage(
          "アプリ一覧の権限が拒否されたため、インストール済みアプリを取得できません。システム設定から手動で許可してください。",
        ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "このシステムでは、許可するまでインストール済みアプリの一覧が提供されません。許可すると、アプリごとのプロキシを設定できます。",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "アプリ一覧の権限が必要です",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage("インストール済みのフォント"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("スマート選択"),
    "interfaceName": MessageLookupByLibrary.simpleMessage("インターフェース名"),
    "interfaceNameDesc": MessageLookupByLibrary.simpleMessage(
      "インターフェース名は、アウトバウンド接続に使用するネットワークインターフェースです。",
    ),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage(
      "アウトバウンドインターフェース",
    ),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("クリア"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage("設定に従う"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("イントラネットIP"),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "192.168.0.0/16 のような CIDR 形式の IP 範囲を入力してください",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "DSCP マークは 63 を超えられません",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage(
      "ドメインまたは IP アドレスを入力してください",
    ),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("有効なアイコンセットではありません"),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンクまたはプロキシの共有リンクではありません",
    ),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "0.0.0.0:1053 のようなアドレスとポートを入力してください",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "tcp または udp のみ対応しています",
    ),
    "invalidPolicy": m41,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "443 や 8000-9000 のようなポートまたは範囲を入力してください",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "このQRコードにはプロファイルのリンクが含まれていません",
    ),
    "invalidProxy": m42,
    "invalidProxyProvider": m43,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "80 や 8000-9000 のような数値または範囲を / 区切りで入力してください",
    ),
    "invalidRuleSet": m44,
    "invalidSubRule": m45,
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP アドレス"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("不正利用の履歴"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("検出"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("組織"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "IP タイプを判定できませんでした",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("良好"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("レベル"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("普通"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("再確認"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("リスクあり"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("各ソース"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "アウトバウンド IP が不一致",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("判定不可"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage("レート制限"),
    "ipType": MessageLookupByLibrary.simpleMessage("タイプ"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("ビジネス"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("データセンター"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("モバイル回線"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("住宅"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("IP バージョン"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "IPv6 トラフィックは IPv6 が有効なときだけ受信します。",
    ),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "IPv6 を有効にすると、VPN で IPv6 インバウンドを許可します。",
    ),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage("IPv6タイムアウト（ms）"),
    "itemsCount": m46,
    "ja": MessageLookupByLibrary.simpleMessage("日本語"),
    "justNow": MessageLookupByLibrary.simpleMessage("たった今"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage("TCP キープアライブ待機時間"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCPキープアライブ間隔",
    ),
    "key": MessageLookupByLibrary.simpleMessage("キー"),
    "ko": MessageLookupByLibrary.simpleMessage("韓国語"),
    "label": MessageLookupByLibrary.simpleMessage("ラベル"),
    "language": MessageLookupByLibrary.simpleMessage("言語"),
    "large": MessageLookupByLibrary.simpleMessage("大"),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("最終更新"),
    "launchInterrupted": MessageLookupByLibrary.simpleMessage("起動が完了しませんでした"),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "前回、アプリは起動中に予期せず終了しました。今回の自動セットアップはスキップしました。手動で起動して再試行できます。",
    ),
    "light": MessageLookupByLibrary.simpleMessage("ライト"),
    "lineIssueTip": m47,
    "lineWrap": MessageLookupByLibrary.simpleMessage("折り返し"),
    "link": MessageLookupByLibrary.simpleMessage("リンク"),
    "list": MessageLookupByLibrary.simpleMessage("リスト"),
    "listen": MessageLookupByLibrary.simpleMessage("リッスン"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage("リッスンのルーティングマーク"),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "リッスンのルーティングマークは Linux でのみ有効です。",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage("リアルタイム接続"),
    "loading": MessageLookupByLibrary.simpleMessage("読み込み中…"),
    "local": MessageLookupByLibrary.simpleMessage("ローカル"),
    "localImage": MessageLookupByLibrary.simpleMessage("ローカル画像"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "ローカルネットワークの権限が拒否されたため gvisor スタックを使用します。LAN にはアクセスできません。",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("ローカルプロキシ"),
    "locationPermission": MessageLookupByLibrary.simpleMessage("位置情報の権限"),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "位置情報の権限が拒否されたため、現在の Wi-Fi 名を取得できません。システム設定で位置情報の権限を手動で有効にしてください。",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "システムの要件により、Wi-Fi 名の取得には位置情報の権限が必要です。Android では「常に許可」を選択してください。そうしないと、アプリがバックグラウンドにあるときに Wi-Fi 名を取得できません。",
    ),
    "locationPermissionGuide": m48,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "位置情報の権限が必要です",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("コアジャーナルのレベル"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("コアジャーナルを無効にすると、ジャーナルの項目が非表示になります。"),
    "logs": MessageLookupByLibrary.simpleMessage("ログ"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage("ログと診断"),
    "logsTest": MessageLookupByLibrary.simpleMessage("ログテスト"),
    "loopback": MessageLookupByLibrary.simpleMessage("UWP ループバック解除"),
    "managedByProvider": MessageLookupByLibrary.simpleMessage("プロバイダーが管理"),
    "managedByProviderTip": MessageLookupByLibrary.simpleMessage(
      "この値はサブスクリプションから来ています。自分で変更すると、以後の更新ではこの項目に触れません。右クリックまたは長押しでプロバイダーに戻せます。",
    ),
    "managedByYou": MessageLookupByLibrary.simpleMessage("自分で管理"),
    "managedSettingsHint": MessageLookupByLibrary.simpleMessage(
      "閉じた鍵が付いた薄い表示の設定はサブスクリプションが指定しています。タップすると自分で変更できます。",
    ),
    "managedSettingsOwnedHint": MessageLookupByLibrary.simpleMessage(
      "開いた鍵が付いた設定は自分で管理しています。右クリックまたは長押しでプロバイダーに戻せます。",
    ),
    "matchCase": MessageLookupByLibrary.simpleMessage("大文字と小文字を区別"),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage("送信元IPにマッチ"),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage("最大失敗回数"),
    "maxLengthTip": m49,
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage("常駐メモリ"),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage("アプリと共有"),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage("未使用のヒープ"),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage("使用中のヒープ"),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "コアは実行されていません",
    ),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage("ランタイムのオーバーヘッド"),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage("ゴルーチンスタック"),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "プロセスの常駐メモリからの推定値で、システムの表示とは異なる場合があります。",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "コアはアプリと同じプロセスで動作します。コア分はランタイム統計から推定し、残りはアプリと共有メモリとして計上します。",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("メモリ情報"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage("アプリとコアが使用するメモリ"),
    "memoryReleased": MessageLookupByLibrary.simpleMessage("メモリを解放しました"),
    "memoryReleasedSize": m50,
    "menuBarMode": MessageLookupByLibrary.simpleMessage("メニューバーに固定"),
    "menuBarModeDesc": MessageLookupByLibrary.simpleMessage(
      "アプリはメニューバーに常駐し、アイコンからポップオーバーとして開きます。Dock アイコンはありません。ズームボタンでも固定できます。",
    ),
    "messageTest": MessageLookupByLibrary.simpleMessage("メッセージテスト"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("これはメッセージです。"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("終了時に最小化"),
    "minutes": MessageLookupByLibrary.simpleMessage("分"),
    "minutesAgo": m51,
    "minutesAgoShort": m52,
    "minutesShort": MessageLookupByLibrary.simpleMessage("分"),
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixedポート"),
    "mode": MessageLookupByLibrary.simpleMessage("モード"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage("モノクロームアイコン"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("モノクローム"),
    "monthsAgo": m53,
    "monthsAgoShort": m54,
    "more": MessageLookupByLibrary.simpleMessage("その他"),
    "name": MessageLookupByLibrary.simpleMessage("名前"),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage("ボトムバー"),
    "network": MessageLookupByLibrary.simpleMessage("ネットワーク"),
    "networkAccessDeniedError": m55,
    "networkBadResponseError": m56,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage(
      "リクエストはキャンセルされました",
    ),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "サーバーに接続できませんでした。ネットワーク接続またはプロキシ設定を確認してください",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "サーバーのアドレスを解決できませんでした。URL が正しいこと、DNS が使えることを確認してください",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("ネットワーク名"),
    "networkNotFoundError": m57,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "リクエストが多すぎます（HTTP 429）。しばらく待ってから再試行してください",
    ),
    "networkRequestFailed": m58,
    "networkSecret": MessageLookupByLibrary.simpleMessage("ネットワークシークレット"),
    "networkServerError": m59,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("ネットワーク速度"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage("トラフィックの引き継ぎ"),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "リクエストがタイムアウトしました。ネットワークまたはプロキシを確認してから再試行してください",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "安全な接続に失敗しました。サーバー証明書が無効か、接続が傍受されている可能性があります",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("ネットワーク種別"),
    "newProxyChain": MessageLookupByLibrary.simpleMessage("新しいチェーン"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("次の一致"),
    "no": MessageLookupByLibrary.simpleMessage("いいえ"),
    "noData": MessageLookupByLibrary.simpleMessage("データがありません"),
    "noInfo": MessageLookupByLibrary.simpleMessage("情報がありません"),
    "noLogsToday": MessageLookupByLibrary.simpleMessage("今日のログはありません"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("ネットワークがありません"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("ネットワーク不使用アプリ"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage("ホスト名を解決しない"),
    "noSearchResults": MessageLookupByLibrary.simpleMessage("一致する結果はありません"),
    "nodes": MessageLookupByLibrary.simpleMessage("ノード"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage(
      "この外部リソースはテキストファイルではありません",
    ),
    "none": MessageLookupByLibrary.simpleMessage("なし"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "現在のプロキシグループは選択できません",
    ),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("同期間隔（分）"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "NTP を有効にすると、システムクロックではなく NTP サーバーから時刻を取得します。",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルを追加して始めましょう",
    ),
    "nullTip": m60,
    "numberRangeTip": m61,
    "numberTip": m62,
    "obfs": MessageLookupByLibrary.simpleMessage("難読化"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("難読化ホスト"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("難読化モード"),
    "obfsParam": MessageLookupByLibrary.simpleMessage("難読化パラメータ"),
    "obfsPassword": MessageLookupByLibrary.simpleMessage("難読化パスワード"),
    "onDemand": MessageLookupByLibrary.simpleMessage("オンデマンド"),
    "onDemandDesc": MessageLookupByLibrary.simpleMessage(
      "オンデマンドは、除外した Wi-Fi に接続している間プロキシを一時停止します。",
    ),
    "oneline": MessageLookupByLibrary.simpleMessage("1行"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "プロキシトラフィックのみ集計",
    ),
    "openLogsFolder": MessageLookupByLibrary.simpleMessage("ログフォルダーを開く"),
    "openVpnSettings": MessageLookupByLibrary.simpleMessage("VPN 設定を開く"),
    "optional": MessageLookupByLibrary.simpleMessage("任意"),
    "options": MessageLookupByLibrary.simpleMessage("オプション"),
    "originalRepository": MessageLookupByLibrary.simpleMessage("オリジナルリポジトリ"),
    "other": MessageLookupByLibrary.simpleMessage("その他"),
    "outbound": MessageLookupByLibrary.simpleMessage("アウトバウンド"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("出口"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("アウトバウンド IP"),
    "outboundLocation": MessageLookupByLibrary.simpleMessage("送信元の場所"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("アウトバウンドモード"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("宛先を上書き"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "宛先を上書きすると、元のアドレスではなく検出したドメインに接続します。",
    ),
    "overrideEntries": MessageLookupByLibrary.simpleMessage("上書き項目"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("純粋なIPを解析"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "純粋な IP を解析すると、IP アドレスしかない接続をスニッフィングします。",
    ),
    "password": MessageLookupByLibrary.simpleMessage("パスワード"),
    "paste": MessageLookupByLibrary.simpleMessage("貼り付け"),
    "peers": MessageLookupByLibrary.simpleMessage("ピア"),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage("アルバムから選択"),
    "pinWindow": MessageLookupByLibrary.simpleMessage("最前面に固定"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "スクリプト名を入力してください",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "有効なQRコードをアップロードしてください",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("プラグイン"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage("プラグイン暗号方式"),
    "pluginHost": MessageLookupByLibrary.simpleMessage("プラグインホスト"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("プラグインモード"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage("プラグインパスワード"),
    "pluginPath": MessageLookupByLibrary.simpleMessage("プラグインパス"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage("プラグインユーザー名"),
    "port": MessageLookupByLibrary.simpleMessage("ポート"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("別のポートを入力してください"),
    "portHopping": MessageLookupByLibrary.simpleMessage("ポートホッピング"),
    "portTip": m63,
    "portValue": m64,
    "ports": MessageLookupByLibrary.simpleMessage("ポート"),
    "preChannelTip": MessageLookupByLibrary.simpleMessage(
      "このプレリリース版は別アプリです。リンクからサブスクリプションを追加し直すか、個別のプロファイルファイルをインポートしてください。",
    ),
    "preChannelTipTitle": MessageLookupByLibrary.simpleMessage("FlClashX Pre"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("事前共有鍵"),
    "preferred": MessageLookupByLibrary.simpleMessage("優先"),
    "prerequisites": MessageLookupByLibrary.simpleMessage("前提条件"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("キーの組み合わせを押してください"),
    "preview": MessageLookupByLibrary.simpleMessage("プレビュー"),
    "previousMatch": MessageLookupByLibrary.simpleMessage("前の一致"),
    "privateKey": MessageLookupByLibrary.simpleMessage("秘密鍵"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage("秘密鍵のパスフレーズ"),
    "process": MessageLookupByLibrary.simpleMessage("プロセス"),
    "profile": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profileAddedTip": m65,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("有効な間隔を入力してください"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("自動更新間隔を入力してください"),
    "profileDaysFigure": m66,
    "profileDetails": MessageLookupByLibrary.simpleMessage("詳細"),
    "profileExpired": MessageLookupByLibrary.simpleMessage("期限切れ"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "プロファイルが変更されています。自動更新を無効にしますか？",
    ),
    "profileHoursFigure": m67,
    "profileLeftOfTotal": m68,
    "profileMinutesFigure": m69,
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル名を入力してください",
    ),
    "profileNoExpiry": MessageLookupByLibrary.simpleMessage("無期限"),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "このプロファイルにのみ適用されます。追加していない項目はデフォルト値を使用します。",
    ),
    "profileTrafficUnlimited": MessageLookupByLibrary.simpleMessage("無制限"),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "このプロファイルにのみ適用され、ネットワーク設定の TUN 上書き項目より優先されます。",
    ),
    "profileTypeCustom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "profileTypeFile": MessageLookupByLibrary.simpleMessage("ファイル"),
    "profileTypeSubscription": MessageLookupByLibrary.simpleMessage(
      "サブスクリプション",
    ),
    "profileUntil": m70,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "有効なプロファイルURLを入力してください",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルのURLを入力してください",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("プロファイルの並べ替え"),
    "project": MessageLookupByLibrary.simpleMessage("プロジェクト"),
    "protocol": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "protocolParam": MessageLookupByLibrary.simpleMessage("プロトコルパラメータ"),
    "protocolVersion": MessageLookupByLibrary.simpleMessage("プロトコルバージョン"),
    "providerInUse": m71,
    "providerReplacedTip": MessageLookupByLibrary.simpleMessage(
      "編集中にこのプロバイダーが置き換えられました。現在のものを編集するには開き直してください。",
    ),
    "providerUrlTip": MessageLookupByLibrary.simpleMessage("リモートリソースのみ対応しています"),
    "providers": MessageLookupByLibrary.simpleMessage("外部リソース"),
    "proxies": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "proxiesCount": m72,
    "proxiesProfileLabel": m73,
    "proxiesRemovedTip": m74,
    "proxiesReplacedTip": m75,
    "proxyChain": MessageLookupByLibrary.simpleMessage("チェーン"),
    "proxyChainDevice": MessageLookupByLibrary.simpleMessage("端末"),
    "proxyChainEntry": MessageLookupByLibrary.simpleMessage("入口"),
    "proxyChainExit": MessageLookupByLibrary.simpleMessage("出口"),
    "proxyChainHopsDesc": MessageLookupByLibrary.simpleMessage(
      "端末は入口に接続し、通信は出口からインターネットへ出ます。",
    ),
    "proxyChainIncomplete": MessageLookupByLibrary.simpleMessage(
      "名前を付けて、すべてのホップを選んでください",
    ),
    "proxyChainInternet": MessageLookupByLibrary.simpleMessage("インターネット"),
    "proxyChainIsMatchTarget": m76,
    "proxyChainIsRuleTarget": m77,
    "proxyChainMiddle": MessageLookupByLibrary.simpleMessage("中継"),
    "proxyChainMissingHop": m78,
    "proxyChainNameTaken": m79,
    "proxyChainProviderHop": m80,
    "proxyChainRepeatedHop": MessageLookupByLibrary.simpleMessage(
      "同じホップが2回選ばれています",
    ),
    "proxyChainUnchainableHop": m81,
    "proxyChainUnreadableFilter": m82,
    "proxyChains": MessageLookupByLibrary.simpleMessage("プロキシチェーン"),
    "proxyChainsDesc": MessageLookupByLibrary.simpleMessage(
      "通信は順番に各ホップを通り、サイトからは出口だけが見えます。チェーンはこの端末に保存されます。",
    ),
    "proxyChainsTitle": MessageLookupByLibrary.simpleMessage("プロキシチェーン"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage("プロキシグループが空です"),
    "proxyGroupInUse": m83,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "起動するとここにグループが表示されます",
    ),
    "proxyGroupsCount": m84,
    "proxyProviders": MessageLookupByLibrary.simpleMessage("プロキシプロバイダー"),
    "proxyType": MessageLookupByLibrary.simpleMessage("プロキシタイプ"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("キャッシュを整理"),
    "publicKey": MessageLookupByLibrary.simpleMessage("公開鍵"),
    "pullToTestDelay": MessageLookupByLibrary.simpleMessage("下に引いて遅延をテスト"),
    "pullToUpdateSubscription": MessageLookupByLibrary.simpleMessage(
      "下に引いてサブスクリプションを更新",
    ),
    "pureBlack": MessageLookupByLibrary.simpleMessage("ピュアブラック"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("ピュアブラックモード"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QRコード"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "QRコードをスキャンしてプロファイルを取得します",
    ),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "このリンクは長すぎて QR コードにできません。「リンクをコピー」を使ってください。",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("クイック操作"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("クイック編集"),
    "recentRequests": MessageLookupByLibrary.simpleMessage("最近のリクエスト"),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("おすすめ"),
    "recordType": MessageLookupByLibrary.simpleMessage("レコードタイプ"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redirポート"),
    "redo": MessageLookupByLibrary.simpleMessage("やり直す"),
    "regex": MessageLookupByLibrary.simpleMessage("正規表現"),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("メモリを解放"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage(
      "メモリの解放に失敗しました",
    ),
    "releaseToTestDelay": MessageLookupByLibrary.simpleMessage("指を離すと遅延をテスト"),
    "releaseToUpdateSubscription": MessageLookupByLibrary.simpleMessage(
      "指を離すとサブスクリプションを更新",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("リモート"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("リモート宛先"),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage("リモート DNS 解決"),
    "remove": MessageLookupByLibrary.simpleMessage("削除"),
    "rename": MessageLookupByLibrary.simpleMessage("名前を変更"),
    "renew": MessageLookupByLibrary.simpleMessage("更新する"),
    "replace": MessageLookupByLibrary.simpleMessage("置換"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("すべて置換"),
    "request": MessageLookupByLibrary.simpleMessage("リクエスト"),
    "requestHeaders": MessageLookupByLibrary.simpleMessage("リクエストヘッダー"),
    "requests": MessageLookupByLibrary.simpleMessage("リクエスト"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage("リクエストと更新"),
    "required": MessageLookupByLibrary.simpleMessage("必須"),
    "reset": MessageLookupByLibrary.simpleMessage("リセット"),
    "resetApp": MessageLookupByLibrary.simpleMessage("アプリをリセット"),
    "resetAppTip": MessageLookupByLibrary.simpleMessage(
      "すべてのプロファイル、設定、アプリの作業フォルダーを削除し、アプリを終了します。続行しますか？",
    ),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "このページには変更があります。リセットしてもよろしいですか？",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("リセットしてもよろしいですか？"),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔"),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "自動更新間隔は0より大きくしてください",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("リソース"),
    "respectRules": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "ルールに従うを有効にすると DNS 接続がルールに従います。Proxy Server Nameserver の設定が必要です。",
    ),
    "responseCode": MessageLookupByLibrary.simpleMessage("応答コード"),
    "restart": MessageLookupByLibrary.simpleMessage("再起動"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage("コアを再起動してもよろしいですか？"),
    "result": MessageLookupByLibrary.simpleMessage("結果"),
    "retry": MessageLookupByLibrary.simpleMessage("再試行"),
    "returnAllToProvider": MessageLookupByLibrary.simpleMessage("設定をプロバイダーに戻す"),
    "returnAllToProviderTip": MessageLookupByLibrary.simpleMessage(
      "自分で変更したすべての設定が再びサブスクリプションに従います。",
    ),
    "returnToProvider": MessageLookupByLibrary.simpleMessage("プロバイダーに戻す"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("ルートアドレス"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage("ルート除外アドレス"),
    "routingMark": MessageLookupByLibrary.simpleMessage("ルーティングマーク"),
    "ru": MessageLookupByLibrary.simpleMessage("ロシア語"),
    "rule": MessageLookupByLibrary.simpleMessage("ルール"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage("論理ルール AND"),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage("完全なドメインにマッチ"),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインキーワードにマッチ",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインの正規表現でマッチ",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "ドメインサフィックスにマッチ",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "ワイルドカードでマッチ（* と ? のみ対応）",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "DSCPマークにマッチ（tproxy udpインバウンドのみ）",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "宛先ポート範囲にマッチ",
    ),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage("IPの国コードにマッチ"),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Geosite 内のドメインにマッチ",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage("インバウンド名にマッチ"),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage(
      "インバウンドポートにマッチ",
    ),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage(
      "インバウンドタイプにマッチ",
    ),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "インバウンドユーザー名にマッチ（/ で複数指定可）",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "IPが属するASNにマッチ",
    ),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "IPアドレス範囲にマッチ（IP-CIDR6 は別名です）",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "IPアドレス範囲にマッチ",
    ),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "IPサフィックス範囲にマッチ",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage(
      "すべてのリクエストにマッチ（条件不要）",
    ),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "TCPまたはUDPにマッチ",
    ),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage("論理ルール NOT"),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage("論理ルール OR"),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "プロセス名でマッチ（Androidではパッケージ名にマッチ）",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "プロセス名の正規表現でマッチ（Androidではパッケージ名にマッチ）",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "プロセス名のワイルドカードでマッチ（* と ? のみ対応）",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "プロセスのフルパスでマッチ",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "プロセスパスの正規表現でマッチ",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "プロセスパスのワイルドカードでマッチ（* と ? のみ対応）",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "再マッチ名にマッチ（複数は / で区切る）",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "ルールセットを参照します。rule-providersの設定が必要です",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "送信元IPの国コードにマッチ",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "送信元IPが属するASNにマッチ",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "送信元IPアドレス範囲にマッチ",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "送信元IPサフィックス範囲にマッチ",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "送信元ポート範囲にマッチ",
    ),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "サブルールへマッチします。括弧の使い方に注意してください",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "LinuxのユーザーIDにマッチ",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("ルールが空です"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "ルールは 1 項目に 1 つのルールを書いた YAML リストにしてください。例：- DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent を直接接続",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "DNS over TLS をブロック",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage(
      "プロキシのループバックを防止",
    ),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage("QUIC をブロック"),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage("STUN をブロック"),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage("LAN 直接接続"),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple と Microsoft に直接接続",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("ルールプロバイダー"),
    "ruleSet": MessageLookupByLibrary.simpleMessage("ルールセット"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage(
      "ルールセットに使用できるエントリがありません",
    ),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage(
      "この mrs ファイルを読み込めません",
    ),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "ルールセットにドメインと IP 範囲が混在しているため、種類を判別できません",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("ルールターゲット"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "ルールは対応する種類で始めてください。例：DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("ルール"),
    "rulesCount": m85,
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("ランタイム設定"),
    "safeModeAppTitle": m86,
    "saturation": MessageLookupByLibrary.simpleMessage("彩度"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("変更を保存しますか？"),
    "script": MessageLookupByLibrary.simpleMessage("スクリプト"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "スクリプトモード：拡張スクリプトでプロファイル全体を書き換えます",
    ),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage("選択項目へスクロール"),
    "search": MessageLookupByLibrary.simpleMessage("検索"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secondsCount": m87,
    "secretKey": MessageLookupByLibrary.simpleMessage("キー"),
    "sectionsInEffect": m88,
    "select": MessageLookupByLibrary.simpleMessage("選択"),
    "selectAll": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage("ルールセットを選択してください"),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage(
      "振り分け戦略を選択してください",
    ),
    "send": MessageLookupByLibrary.simpleMessage("送信"),
    "sendDeviceHeaders": MessageLookupByLibrary.simpleMessage("HWID を送信"),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage("スマートフォンから送信"),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "スマートフォンから届いたリンクをインポートしますか？",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "このデバイスはローカルネットワークに接続されていません",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションリンクまたはプロキシ共有リンク",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "送信しました。もう一方のデバイスでインポートを確認してください。",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "FlClashX にリンクを送信",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "スマートフォンからリンクを受け取るには、FlClashX がローカルネットワークにアクセスするための「付近のデバイス」権限が必要です。アプリの設定でオンにしてください。",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "スマートフォンのカメラでコードをスキャンし、開いたページにリンクを貼り付けてください。両方のデバイスを同じネットワークに接続する必要があります。Android 17 以降でページが開かない場合は、スマートフォンのブラウザに「付近のデバイス」権限を許可してください。",
    ),
    "server": MessageLookupByLibrary.simpleMessage("サーバー"),
    "serviceAbnormalCount": m89,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage("すべて利用可能"),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("利用可能"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("ブロック済み"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("すべて検査"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage("近日提供予定"),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage(
      "許可されていない ISP",
    ),
    "serviceFailed": MessageLookupByLibrary.simpleMessage("検出に失敗しました"),
    "serviceManage": MessageLookupByLibrary.simpleMessage("サービスを管理"),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage("オリジナル作品のみ"),
    "servicePending": MessageLookupByLibrary.simpleMessage("未検査"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage("アクセス制限"),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage(
      "ダッシュボードに表示",
    ),
    "serviceStatus": MessageLookupByLibrary.simpleMessage("サービスの状態"),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("利用不可"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage("対象外の地域"),
    "settingEntries": MessageLookupByLibrary.simpleMessage("設定項目"),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "settingsCount": m90,
    "shareLinkUnreadable": m91,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage(
      "リンクからプロキシを読み取れませんでした",
    ),
    "shareLogs": MessageLookupByLibrary.simpleMessage("ジャーナルを共有"),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "別のデバイスの FlClashX でスキャンすると、このプロファイルをインポートできます。",
    ),
    "show": MessageLookupByLibrary.simpleMessage("表示"),
    "showLess": MessageLookupByLibrary.simpleMessage("折りたたむ"),
    "showMore": MessageLookupByLibrary.simpleMessage("展開"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "通知に停止ボタンを表示",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("パスワードを表示"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("サイレント起動"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "サイレント起動ではウィンドウを表示しません。",
    ),
    "singleAdd": MessageLookupByLibrary.simpleMessage("個別追加"),
    "singleImport": MessageLookupByLibrary.simpleMessage("個別インポート"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "ここにはリンクを 1 つだけ入力してください。複数の場合は一覧のクイック編集を使ってください",
    ),
    "singleValueTip": m92,
    "size": MessageLookupByLibrary.simpleMessage("カードのサイズ"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("証明書の検証をスキップ"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("スキップするドメイン"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "スキップするドメインにあるドメインを検出しても使用しません。",
    ),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("スキップする宛先アドレス"),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("スキップする送信元アドレス"),
    "slide": MessageLookupByLibrary.simpleMessage("スライド"),
    "sliders": MessageLookupByLibrary.simpleMessage("スライダ"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "sniffer": MessageLookupByLibrary.simpleMessage("スニッファー"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "スニッファーは TLS・HTTP・QUIC の通信からドメインを読み取り、ルールで照合できるようにします。",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("SOCKSポート"),
    "softStyle": MessageLookupByLibrary.simpleMessage("ソフト"),
    "sort": MessageLookupByLibrary.simpleMessage("並べ替え"),
    "source": MessageLookupByLibrary.simpleMessage("ソース"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊プロキシ"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊ルール"),
    "spectrum": MessageLookupByLibrary.simpleMessage("スペクトル"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage("速度統計"),
    "splitStrategy": MessageLookupByLibrary.simpleMessage("振り分け戦略"),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage(
      "振り分け戦略は空にできません",
    ),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("SSIDが空です"),
    "stableImportRetry": MessageLookupByLibrary.simpleMessage("再試行"),
    "stableImportSkip": MessageLookupByLibrary.simpleMessage("移行せずに続行"),
    "stableImportTip": MessageLookupByLibrary.simpleMessage(
      "FlClashX Pre はまだ FlClashX のプロファイルと設定を取り込めていません。FlClashX が起動している場合は終了してから再試行してください。",
    ),
    "stableImportTitle": MessageLookupByLibrary.simpleMessage(
      "FlClashX のプロファイルを移行",
    ),
    "stackMode": MessageLookupByLibrary.simpleMessage("スタックモード"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("スタックトレース"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "標準モード：プロファイルにルールを追加します",
    ),
    "start": MessageLookupByLibrary.simpleMessage("開始"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage("最初から作成"),
    "startVpn": MessageLookupByLibrary.simpleMessage("VPNを起動しています…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage("起動とバックグラウンド"),
    "status": MessageLookupByLibrary.simpleMessage("状態"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "DNS を無効にすると、システム DNS を使用します。",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("VPNを停止しています…"),
    "strategy": MessageLookupByLibrary.simpleMessage("戦略"),
    "strictRoute": MessageLookupByLibrary.simpleMessage("厳格なルーティング"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "厳格なルーティングは DNS などの通信が TUN を迂回するのを防ぎます。IPv6 がオフの場合、この端末の IPv6 通信は遮断されます。",
    ),
    "style": MessageLookupByLibrary.simpleMessage("スタイル"),
    "submit": MessageLookupByLibrary.simpleMessage("送信"),
    "subscriptionExpired": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションは終了しました",
    ),
    "subscriptionExpiresInDays": m93,
    "subscriptionExpiresSoon": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションがまもなく終了します",
    ),
    "subscriptionExpiresToday": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションは今日で終了します",
    ),
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage("サブスクリプション情報"),
    "subscriptionUpdated": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションを更新しました",
    ),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage("sudo のパスワードを入力"),
    "support": MessageLookupByLibrary.simpleMessage("サポート"),
    "suspended": MessageLookupByLibrary.simpleMessage("一時停止中…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("プロファイルを切り替え"),
    "sync": MessageLookupByLibrary.simpleMessage("同期"),
    "system": MessageLookupByLibrary.simpleMessage("システム"),
    "systemApp": MessageLookupByLibrary.simpleMessage("システムアプリ"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "tab": MessageLookupByLibrary.simpleMessage("タブ"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("タブアニメーション"),
    "takeOver": MessageLookupByLibrary.simpleMessage("変更する"),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage("アイコンをタップして再試行"),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage("タップして許可"),
    "target": MessageLookupByLibrary.simpleMessage("宛先"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP同時接続"),
    "testGroupServers": MessageLookupByLibrary.simpleMessage("グループのノードをテスト"),
    "testInterval": MessageLookupByLibrary.simpleMessage("テスト間隔"),
    "testUrl": MessageLookupByLibrary.simpleMessage("テストURL"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage("使用時にテスト"),
    "textScale": MessageLookupByLibrary.simpleMessage("テキストの拡大縮小"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage(
      "アプリ内の文字はこの大きさで表示されます",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("テーマ"),
    "themeColor": MessageLookupByLibrary.simpleMessage("テーマカラー"),
    "themeMode": MessageLookupByLibrary.simpleMessage("外観"),
    "time": MessageLookupByLibrary.simpleMessage("時刻"),
    "timeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("ティント"),
    "tip": MessageLookupByLibrary.simpleMessage("ヒント"),
    "toggle": MessageLookupByLibrary.simpleMessage("切り替え"),
    "tolerance": MessageLookupByLibrary.simpleMessage("許容値"),
    "tools": MessageLookupByLibrary.simpleMessage("設定"),
    "torch": MessageLookupByLibrary.simpleMessage("ライト"),
    "total": MessageLookupByLibrary.simpleMessage("合計"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("ダウンロード量"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("合計トラフィック"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("アップロード量"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("TProxyポート"),
    "traffic": MessageLookupByLibrary.simpleMessage("通信量"),
    "trafficPeak": m94,
    "trafficTotal": m95,
    "trafficUsage": MessageLookupByLibrary.simpleMessage("トラフィック統計"),
    "transport": MessageLookupByLibrary.simpleMessage("トランスポート"),
    "transportHeaders": m96,
    "tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "TUN の権限を取得できなかったため、オフにしました。",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage("TUN は管理者モードでのみ有効です。"),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "ここで追加した項目は、すべてのプロファイルの TUN 設定を上書きします。追加していない項目はプロファイル自身の設定のままです。カスタムプロファイル自身が追加した項目が優先されます。",
    ),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "TUN を起動できなかったため、オフにしました。",
    ),
    "tunnelRtt": MessageLookupByLibrary.simpleMessage("トンネル RTT"),
    "tunnelRttDesc": MessageLookupByLibrary.simpleMessage("ノードごとの遅延テストの代わりに、トンネル経由で速度テストサーバーまでの遅延を計測します。"),
    "turnOff": MessageLookupByLibrary.simpleMessage("オフにする"),
    "turnOn": MessageLookupByLibrary.simpleMessage("オンにする"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage("UDP リレーモード"),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("UDP タイムアウト"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "UDP タイムアウトは秒単位で、gvisor・system・mixed スタックでのみ有効です。",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("最高"),
    "undo": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "unfoldAllGroups": MessageLookupByLibrary.simpleMessage("すべてのグループを展開"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("統一遅延"),
    "unknown": MessageLookupByLibrary.simpleMessage("不明"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("不明なネットワークエラー"),
    "unmaximize": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "unnamed": MessageLookupByLibrary.simpleMessage("名称未設定"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage("固定を解除"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateErrorBusy": MessageLookupByLibrary.simpleMessage(
      "接続の開始または停止が終わるまでお待ちください。",
    ),
    "updateErrorChecksum": MessageLookupByLibrary.simpleMessage(
      "ダウンロードがリリースのチェックサムと一致しないため削除しました。",
    ),
    "updateErrorIdentity": MessageLookupByLibrary.simpleMessage(
      "ダウンロードがこのアプリと同じ署名ではないため削除しました。",
    ),
    "updateErrorIncomplete": MessageLookupByLibrary.simpleMessage(
      "ダウンロードが途中で終了しました。",
    ),
    "updateErrorInstall": MessageLookupByLibrary.simpleMessage(
      "アップデートをインストールできませんでした。",
    ),
    "updateErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "ダウンロードに失敗しました。接続を確認して再試行してください。",
    ),
    "updateErrorNoAsset": MessageLookupByLibrary.simpleMessage(
      "このリリースにはこのデバイス向けのビルドがありません。",
    ),
    "updateErrorNoChecksum": MessageLookupByLibrary.simpleMessage(
      "このリリースはチェックサムを公開していないため、ダウンロードを検証できません。",
    ),
    "updateErrorNotNewer": MessageLookupByLibrary.simpleMessage(
      "ダウンロードはこのアプリより新しくありません。",
    ),
    "updateErrorPermission": MessageLookupByLibrary.simpleMessage(
      "このソースからのアプリのインストールを許可してから、もう一度「インストール」をタップしてください。",
    ),
    "updateErrorSafeMode": MessageLookupByLibrary.simpleMessage(
      "セーフモードではアップデートをインストールしません。",
    ),
    "updateErrorTooLarge": MessageLookupByLibrary.simpleMessage(
      "ダウンロードがリリースの記載より大きいです。",
    ),
    "updateErrorUntrustedHost": MessageLookupByLibrary.simpleMessage(
      "ダウンロードが GitHub 以外のアドレスにリダイレクトされました。",
    ),
    "updateExiting": MessageLookupByLibrary.simpleMessage(
      "アップデートを完了するため終了しています…",
    ),
    "updateHandedOff": MessageLookupByLibrary.simpleMessage(
      "開いたインストーラでアップデートを完了してください。",
    ),
    "updateHide": MessageLookupByLibrary.simpleMessage("非表示"),
    "updateInstall": MessageLookupByLibrary.simpleMessage("インストール"),
    "updateInstalling": MessageLookupByLibrary.simpleMessage("インストーラを起動しています…"),
    "updateOpenedImage": MessageLookupByLibrary.simpleMessage(
      "このコピーはその場で置き換えられません。開いたディスクイメージからアプリを「アプリケーション」にドラッグしてください。",
    ),
    "updatePackageManager": MessageLookupByLibrary.simpleMessage(
      "このコピーはパッケージマネージャで管理されています。そちらで更新してください。",
    ),
    "updateReady": MessageLookupByLibrary.simpleMessage("ダウンロードと検証が完了しました。"),
    "updateUnsupported": MessageLookupByLibrary.simpleMessage(
      "このコピーは自動で更新できません。GitHub から新しいバージョンを入手してください。",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage("ダウンロードを確認しています…"),
    "updateViewOnGitHub": MessageLookupByLibrary.simpleMessage("GitHub で表示"),
    "updatingSubscription": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションを更新中…",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("アップロード"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage("アップロード帯域幅"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlTip": m97,
    "useHosts": MessageLookupByLibrary.simpleMessage("Hostsを使用"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("システムのHostsを使用"),
    "usedTraffic": MessageLookupByLibrary.simpleMessage("使用済みトラフィック"),
    "username": MessageLookupByLibrary.simpleMessage("ユーザー名"),
    "value": MessageLookupByLibrary.simpleMessage("値"),
    "vibration": MessageLookupByLibrary.simpleMessage("バイブレーション"),
    "vibrationDesc": MessageLookupByLibrary.simpleMessage(
      "タップの触覚フィードバック、長押し切り替えと起動時の振動。",
    ),
    "view": MessageLookupByLibrary.simpleMessage("表示"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("仮想 IPv4"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("ビビッド"),
    "vpnBlockedByAnotherApp": MessageLookupByLibrary.simpleMessage(
      "別のアプリが VPN をブロックしています",
    ),
    "vpnBlockedByAnotherAppTip": MessageLookupByLibrary.simpleMessage(
      "別の VPN アプリで「常時接続 VPN」がオンになっています。VPN 設定でそのアプリの設定をオフにしてから、もう一度開始してください。",
    ),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "VPN関連の設定変更を検出しました",
    ),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VPN は VpnService でシステムの全トラフィックを自動的にルーティングします。",
    ),
    "vpnPermissionNotGranted": m98,
    "vpnRestrictedByAdministrator": MessageLookupByLibrary.simpleMessage(
      "このデバイスでは管理者によって VPN が制限されています",
    ),
    "website": MessageLookupByLibrary.simpleMessage("ウェブサイト"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("ホワイトリストモード"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("システムに書き込む"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "システムに書き込むを有効にするとシステムクロックも設定します。Android では無視されます。",
    ),
    "yearsAgo": m99,
    "yearsAgoShort": m100,
    "yes": MessageLookupByLibrary.simpleMessage("はい"),
    "zhCN": MessageLookupByLibrary.simpleMessage("簡体字中国語"),
  };
}
