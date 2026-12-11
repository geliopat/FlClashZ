// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fr locale. All the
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
  String get localeName => 'fr';

  static String m0(count) =>
      "${Intl.plural(count, one: '${count} sélectionnée', other: '${count} sélectionnées')}";

  static String m1(name) => "${name} ajouté aux proxys locaux";

  static String m2(name) => "${name} est déjà dans les proxys locaux";

  static String m3(count, skipped) =>
      "${count} à ajouter, ${skipped} ignorés car déjà présents";

  static String m4(detail) => "Impossible d’effacer les données : ${detail}";

  static String m5(code) =>
      "Windows a refusé d’exécuter FlClashCore.exe (erreur ${code}). Une stratégie de contrôle des applications, telle que Smart App Control ou AppLocker, bloque les programmes non signés ; autorisez FlClashX dans cette stratégie ou désactivez-la, puis réessayez.";

  static String m6(name) =>
      "L’app n’a pas réussi à finir de démarrer deux fois de suite. Pour sortir de cette boucle, le profil ${name} a été désélectionné et la configuration automatique a été ignorée. Vous pouvez le sélectionner de nouveau à tout moment.";

  static String m7(count, label) =>
      "${Intl.plural(count, one: '1 règle SUB-RULE a été abandonnée, car les profils personnalisés ne prennent pas en charge les sous-règles', other: '${label} règles SUB-RULE ont été abandonnées, car les profils personnalisés ne prennent pas en charge les sous-règles')}";

  static String m8(message) =>
      "Le cœur ne peut pas analyser ce proxy : ${message}";

  static String m9(proxy, target) =>
      "${proxy} se connecte via ${target}, qui renvoie à ${proxy} ; la connexion boucle";

  static String m10(name) =>
      "Le nom ${name} est déjà utilisé par un autre proxy ou groupe de proxys";

  static String m11(path) =>
      "Les groupes de proxys se référencent mutuellement en boucle : ${path}";

  static String m12(name) =>
      "Le repli si vide doit être un proxy, mais ${name} n’existe pas ou est un groupe de proxys";

  static String m13(name, message) =>
      "${name} n’est pas une regex valide : ${message}";

  static String m14(name) => "Le proxy de connexion ${name} n’existe pas";

  static String m15(names) =>
      "Ces fournisseurs de proxys n’existent pas : ${names}";

  static String m16(names) =>
      "Ces proxys ou stratégies n’existent pas : ${names}";

  static String m17(name) =>
      "${name} est un nom de stratégie intégré et ne peut pas être utilisé ici";

  static String m18(count) =>
      "${count} éléments posent problème, et l’application de ce profil peut échouer";

  static String m19(count) =>
      "${Intl.plural(count, one: 'il y a 1 jour', other: 'il y a ${count} jours')}";

  static String m20(count) =>
      "${Intl.plural(count, other: 'il y a ${count} j')}";

  static String m21(label) =>
      "Voulez-vous vraiment supprimer les éléments sélectionnés (${label}) ?";

  static String m22(label) =>
      "Voulez-vous vraiment supprimer cet élément (${label}) ?";

  static String m23(label) => "Détails de ${label}";

  static String m24(name) =>
      "La connexion via ${name} renvoie au proxy qui l’utilise ; la connexion a donc été arrêtée";

  static String m25(label) => "${label} ne peut pas être vide";

  static String m26(label) => "${label} existe déjà";

  static String m27(address) =>
      "Le contrôleur externe permet de piloter le cœur via ${address}.";

  static String m28(count) => "${count} éléments en échec";

  static String m29(label, message) => "${label} : ${message}";

  static String m30(count) =>
      "Pilotes actifs : ${count} · propriété de FlClashZ non confirmée";

  static String m31(count) =>
      "Jusqu\'à ${count} entrées récentes. Les archives sur disque sont inchangées.";

  static String m32(count) => "${count} derniers jours";

  static String m33(name) => "${name} est déjà à jour";

  static String m34(name) => "${name} mis à jour";

  static String m35(count) =>
      "${Intl.plural(count, one: '1 groupe', other: '${count} groupes')}";

  static String m36(count) => "${count} expirés";

  static String m37(action) =>
      "Déjà utilisé par « ${action} ». L’enregistrer le déplace ici.";

  static String m38(modifiers) =>
      "Incluez au moins l’une de ces touches : ${modifiers}";

  static String m39(count) =>
      "${Intl.plural(count, one: 'il y a 1 heure', other: 'il y a ${count} heures')}";

  static String m40(count) =>
      "${Intl.plural(count, other: 'il y a ${count} h')}";

  static String m41(target) => "${target} n’est pas une stratégie valide";

  static String m42(proxyName) => "${proxyName} n’est pas un proxy valide";

  static String m43(providerName) =>
      "${providerName} n’est pas un fournisseur de proxys valide";

  static String m44(ruleSet) => "${ruleSet} n’est pas un jeu de règles valide";

  static String m45(subRule) => "${subRule} n’est pas un SUB_RULE valide";

  static String m46(count) =>
      "${Intl.plural(count, one: '1 élément', other: '${count} éléments')}";

  static String m47(line, message) => "Ligne ${line} : ${message}";

  static String m48(appName) =>
      "1. Ouvrez Réglages système > Confidentialité et sécurité\n2. Choisissez Service de localisation\n3. Trouvez ${appName} dans la liste et cochez-le\n\nUne fois terminé, revenez dans l’app pour continuer. Merci de votre coopération.";

  static String m49(label, max) =>
      "${label} ne doit pas dépasser ${max} caractères";

  static String m50(size) => "${size} libérés";

  static String m51(count) =>
      "${Intl.plural(count, one: 'il y a 1 minute', other: 'il y a ${count} minutes')}";

  static String m52(count) =>
      "${Intl.plural(count, other: 'il y a ${count} min')}";

  static String m53(count) =>
      "${Intl.plural(count, one: 'il y a 1 mois', other: 'il y a ${count} mois')}";

  static String m54(count) =>
      "${Intl.plural(count, other: 'il y a ${count} m')}";

  static String m55(code) =>
      "Le serveur a refusé l’accès (HTTP ${code}). Le lien a peut-être expiré, ou les identifiants sont incorrects";

  static String m56(code) => "Le serveur a rejeté la requête (HTTP ${code})";

  static String m57(code) =>
      "Rien n’a été trouvé à cette adresse (HTTP ${code}). Vérifiez que l’URL est correcte";

  static String m58(detail) => "Échec de la requête réseau : ${detail}";

  static String m59(code) =>
      "Le serveur a rencontré un problème (HTTP ${code}). Réessayez plus tard";

  static String m60(label) => "Aucun élément (${label}) pour le moment";

  static String m61(label, min, max) =>
      "${label} doit être compris entre ${min} et ${max}";

  static String m62(label) => "${label} doit être un nombre";

  static String m63(label) => "${label} doit être compris entre 1024 et 49151";

  static String m64(port) => "Port ${port}";

  static String m65(name) => "Profil ${name} ajouté";

  static String m66(days) =>
      "${Intl.plural(days, one: '1 jour', other: '${days} jours')}";

  static String m67(hours) =>
      "${Intl.plural(hours, one: '1 heure', other: '${hours} heures')}";

  static String m68(total) => "restants sur ${total}";

  static String m69(minutes) =>
      "${Intl.plural(minutes, one: '1 minute', other: '${minutes} minutes')}";

  static String m70(date) => "jusqu\'au ${date}";

  static String m71(label, profiles) =>
      "${label} est encore utilisé par ${profiles}, qui ne fonctionneront plus correctement s’il est supprimé. Voulez-vous vraiment le supprimer ?";

  static String m72(count, label) =>
      "${Intl.plural(count, one: '1 proxy', other: '${label} proxys')}";

  static String m73(name, count) => "${name} et autres (${count} proxys)";

  static String m74(removed) =>
      "Ces proxys seront supprimés : ${removed}. Une ligne dont le nom a changé compte comme un nouveau proxy, et les profils personnalisés qui nomment les proxys supprimés les signaleront comme manquants. Appliquer quand même ?";

  static String m75(removed, added) =>
      "Ces proxys seront supprimés : ${removed}. Ceux-ci seront ajoutés : ${added}. Une ligne dont le nom a changé compte comme un nouveau proxy, et les profils personnalisés qui nomment les proxys supprimés les signaleront comme manquants. Appliquer quand même ?";

  static String m76(name) =>
      "${name} est la cible MATCH. Choisissez une autre cible avant de la désactiver ou de la supprimer";

  static String m77(name) =>
      "${name} est la cible de règles ajoutées. Changez leur cible avant de la désactiver ou de la supprimer";

  static String m78(name) => "${name} n’est pas dans ce profil";

  static String m79(name) => "${name} est déjà un nom de ce profil";

  static String m80(name) =>
      "${name} tire ses nœuds d’un fournisseur, ce que les chaînes ne prennent pas encore en charge";

  static String m81(name) =>
      "${name} contient des proxys qui ne peuvent pas passer par un autre saut, comme direct";

  static String m82(name) =>
      "Le filtre de ${name} utilise une syntaxe que l’app ne sait pas encore lire";

  static String m83(label) =>
      "${label} est encore nommé par des règles, des groupes de proxys, des proxys de connexion, le DNS ou le NTP de ce profil, qui cesseront de fonctionner s’il est supprimé. Voulez-vous vraiment le supprimer ?";

  static String m84(count, label) =>
      "${Intl.plural(count, one: '1 groupe de proxys', other: '${label} groupes de proxys')}";

  static String m85(count, label) =>
      "${Intl.plural(count, one: '1 règle', other: '${label} règles')}";

  static String m86(appName) => "${appName} (mode sans échec)";

  static String m87(count) =>
      "${Intl.plural(count, one: '1 seconde', other: '${count} secondes')}";

  static String m88(count) => "${count} actifs";

  static String m89(count) =>
      "${Intl.plural(count, one: '1 problème', other: '${count} problèmes')}";

  static String m90(count) =>
      "${Intl.plural(count, one: '1 réglage', other: '${count} réglages')}";

  static String m91(link) => "Aucun proxy n’a pu être lu dans ${link}";

  static String m92(label) => "${label} doit être un seul élément";

  static String m93(days) =>
      "Votre abonnement expire dans ${Intl.plural(days, one: '1 jour', other: '${days} jours')}";

  static String m94(value) => "Pic ${value}";

  static String m95(value) => "Total ${value}";

  static String m96(transport) => "En-têtes ${transport}";

  static String m97(label) => "${label} doit être une URL";

  static String m98(appName) =>
      "Vous n\'avez pas autorisé ${appName} à se connecter en VPN";

  static String m99(count) =>
      "${Intl.plural(count, one: 'il y a 1 an', other: 'il y a ${count} ans')}";

  static String m100(count) =>
      "${Intl.plural(count, other: 'il y a ${count} a')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("À propos"),
    "aboutCoreSha256": MessageLookupByLibrary.simpleMessage("SHA256 du noyau"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Contrôle d’accès"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Seules les apps sélectionnées passent par le VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "Le contrôle d’accès choisit les apps qui utilisent le proxy.",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "Le contrôle d’accès des apps est désactivé",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Les apps sélectionnées sont exclues du VPN",
    ),
    "accessControlSelectedCount": m0,
    "accessControlSettings": MessageLookupByLibrary.simpleMessage(
      "Réglages du contrôle d’accès",
    ),
    "account": MessageLookupByLibrary.simpleMessage("Compte"),
    "action": MessageLookupByLibrary.simpleMessage("Action"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage(
      "Tester tous les délais",
    ),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("Mode direct"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage("Mode global"),
    "actionMode": MessageLookupByLibrary.simpleMessage("Changer de mode"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("Proxy système"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("Mode règles"),
    "actionStart": MessageLookupByLibrary.simpleMessage("Démarrer/Arrêter"),
    "actionTun": MessageLookupByLibrary.simpleMessage("TUN"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour les profils",
    ),
    "actionView": MessageLookupByLibrary.simpleMessage("Afficher/Masquer"),
    "add": MessageLookupByLibrary.simpleMessage("Ajouter"),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("Ajouter un proxy"),
    "addFilters": MessageLookupByLibrary.simpleMessage("Ajouter des filtres"),
    "addFromClipboard": MessageLookupByLibrary.simpleMessage(
      "Ajouter depuis le presse-papiers",
    ),
    "addNodes": MessageLookupByLibrary.simpleMessage("Ajouter des nœuds"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage(
      "Ajouter une entrée de remplacement",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Ajouter un profil"),
    "addProxyChain": MessageLookupByLibrary.simpleMessage("Ajouter une chaîne"),
    "addProxyChainHop": MessageLookupByLibrary.simpleMessage(
      "Ajouter un relais",
    ),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Ajouter un groupe de proxys",
    ),
    "addRule": MessageLookupByLibrary.simpleMessage("Ajouter une règle"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage(
      "Ajouter un réglage",
    ),
    "addSsid": MessageLookupByLibrary.simpleMessage("Ajouter un SSID"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage(
      "Ajouter aux proxys locaux",
    ),
    "addedRules": MessageLookupByLibrary.simpleMessage("Règles ajoutées"),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage(
      "Paramètres supplémentaires",
    ),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage("Préfixe du nom"),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage("Suffixe du nom"),
    "address": MessageLookupByLibrary.simpleMessage("Adresse"),
    "advancedConfig": MessageLookupByLibrary.simpleMessage(
      "Configuration avancée",
    ),
    "advancedConfigDesc": MessageLookupByLibrary.simpleMessage(
      "La configuration avancée regroupe le réseau, le DNS, les règles ajoutées et les scripts.",
    ),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage(
      "Profil chiffré",
    ),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage("Clé secrète age"),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "Ce profil est chiffré avec age et nécessite une clé secrète age pour être déchiffré",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("J’accepte"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage(
      "Tous les proxys référencés",
    ),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "Tous les fournisseurs de proxys référencés",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Autoriser les apps à contourner le VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Autoriser le LAN"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("IP autorisées"),
    "alreadyInLocalProxies": m2,
    "announcement": MessageLookupByLibrary.simpleMessage("Annonce"),
    "answers": MessageLookupByLibrary.simpleMessage("Réponses"),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "Contrôle d’accès des apps",
    ),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage(
      "Aucun proxy local",
    ),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage(
      "Ajouter le DNS du système",
    ),
    "applied": MessageLookupByLibrary.simpleMessage("Appliqué"),
    "applyNow": MessageLookupByLibrary.simpleMessage("Appliquer maintenant"),
    "authentication": MessageLookupByLibrary.simpleMessage("Authentification"),
    "authenticationDesc": MessageLookupByLibrary.simpleMessage(
      "L’authentification demande un nom d’utilisateur et un mot de passe sur le port du proxy local.",
    ),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Le proxy système n’est pas appliqué tant que l’authentification est activée.",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("Autoriser"),
    "authorized": MessageLookupByLibrary.simpleMessage("Autorisé"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Rechercher les mises à jour automatiquement",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Fermer les connexions automatiquement",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "La fermeture automatique coupe les connexions ouvertes lorsque vous changez de proxy.",
    ),
    "autoInclude": MessageLookupByLibrary.simpleMessage(
      "Inclure automatiquement",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Lancement automatique"),
    "autoRestartMihomo": MessageLookupByLibrary.simpleMessage(
      "Redémarrage automatique de Mihomo",
    ),
    "autoRestartZapret": MessageLookupByLibrary.simpleMessage(
      "Redémarrage automatique de Zapret",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Démarrage automatique"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Le démarrage automatique active le proxy à l’ouverture de l’app.",
    ),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Définir automatiquement le DNS du système",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage(
      "Mise à jour automatique",
    ),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de mise à jour automatique",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Retour"),
    "basicInfo": MessageLookupByLibrary.simpleMessage("Infos de base"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage("Stratégies de base"),
    "batchAdd": MessageLookupByLibrary.simpleMessage("Ajout groupé"),
    "batchImport": MessageLookupByLibrary.simpleMessage("Importation groupée"),
    "batchListInputTip": MessageLookupByLibrary.simpleMessage(
      "Un élément par ligne, ou séparés par des virgules",
    ),
    "batchMapInputTip": MessageLookupByLibrary.simpleMessage(
      "Une entrée par ligne : la clé, un espace, puis la valeur",
    ),
    "batchPreviewTip": m3,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage(
      "Une URL par ligne",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Ignorer l’optimisation de la batterie maintient l’app active en arrière-plan.",
    ),
    "beta": MessageLookupByLibrary.simpleMessage("Bêta"),
    "bind": MessageLookupByLibrary.simpleMessage("Lier"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Mode liste noire"),
    "blockConnection": MessageLookupByLibrary.simpleMessage(
      "Bloquer la connexion",
    ),
    "brightness": MessageLookupByLibrary.simpleMessage("Luminosité"),
    "buyPlan": MessageLookupByLibrary.simpleMessage("Renouveler l\'abonnement"),
    "buyTraffic": MessageLookupByLibrary.simpleMessage("Acheter du trafic"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Domaines contournés"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines contournés ne s’appliquent que si le proxy système est activé.",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Contourner les adresses privées",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Avec « Contourner les adresses privées » activé, les adresses LAN, de bouclage et multicast ne passent pas par TUN.",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage(
      "Algorithme de cache",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Le cache est corrompu. Le vider ?",
    ),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("Taille du cache"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Autorisez l’accès à l’appareil photo dans les réglages du système pour scanner des codes QR, ou choisissez une image de code QR dans l’album.",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Autorisation de l’appareil photo requise",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "Appareil photo indisponible",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Annuler"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage(
      "Tout désélectionner",
    ),
    "cannotSave": MessageLookupByLibrary.simpleMessage(
      "Enregistrement impossible",
    ),
    "cardNormal": MessageLookupByLibrary.simpleMessage("Normal"),
    "cardRow": MessageLookupByLibrary.simpleMessage("Ligne"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "Échec du changement de proxy ; la sélection précédente a été rétablie",
    ),
    "changeServer": MessageLookupByLibrary.simpleMessage("Changer de serveur"),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage(
      "Changements majeurs",
    ),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("Nouveautés"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage(
      "Corrections de bugs",
    ),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage(
      "Performances",
    ),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("Annulations"),
    "checkUpdate": MessageLookupByLibrary.simpleMessage(
      "Rechercher des mises à jour",
    ),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "L’app est déjà à jour",
    ),
    "cipher": MessageLookupByLibrary.simpleMessage("Chiffrement"),
    "clearData": MessageLookupByLibrary.simpleMessage("Effacer les données"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "Cela supprime tous les profils, réglages et données locales, puis ferme l’app. Rouvrez-la pour repartir de zéro.",
    ),
    "clearDataFailed": m4,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage("Vider le cache DNS"),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage(
      "Échec du vidage du cache DNS",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Effacer la recherche"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage(
      "Empreinte client",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Exporter vers le presse-papiers",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Importer depuis le presse-papiers",
    ),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de copier dans le presse-papiers. La sélection est peut-être trop volumineuse",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Fermer"),
    "closeConnections": MessageLookupByLibrary.simpleMessage(
      "Fermer les connexions",
    ),
    "color": MessageLookupByLibrary.simpleMessage("Couleur"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("Style de couleur"),
    "compact": MessageLookupByLibrary.simpleMessage("Compact"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirmer"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment effacer toutes les données ?",
    ),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment supprimer ce groupe de proxys ?",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment quitter la fenêtre actuelle ?",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment forcer le plantage du cœur ?",
    ),
    "congestionControl": MessageLookupByLibrary.simpleMessage(
      "Contrôle de congestion",
    ),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "Contrôle de congestion TCP",
    ),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Le contrôle de congestion TCP ne fonctionne qu’avec la pile mips.",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Connecté"),
    "connecting": MessageLookupByLibrary.simpleMessage("Connexion…"),
    "connection": MessageLookupByLibrary.simpleMessage("Connexion"),
    "connectionStats": MessageLookupByLibrary.simpleMessage(
      "Statistiques de connexion",
    ),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Connexions en direct, requêtes récentes et requêtes DNS",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Connexions"),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivité : "),
    "content": MessageLookupByLibrary.simpleMessage("Contenu"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage(
      "Le contenu ne peut pas être vide",
    ),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "Gérer les règles ajoutées globales",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copier"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copier les variables d’environnement",
    ),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copier le lien"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copié avec succès"),
    "core": MessageLookupByLibrary.simpleMessage("Cœur"),
    "coreBlockedByPolicyTip": m5,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Windows Smart App Control a bloqué FlClashCore.exe car il n’est pas signé. Ouvrez Sécurité Windows → Contrôle des applications et du navigateur → Paramètres de Smart App Control, choisissez Désactivé, puis relancez FlClashX. Smart App Control ne peut pas être réactivé sans réinstaller Windows.",
    ),
    "coreRestartByCommandFailed": MessageLookupByLibrary.simpleMessage(
      "La commande n’a pas pu redémarrer le cœur",
    ),
    "coreRestartedByCommand": MessageLookupByLibrary.simpleMessage(
      "Cœur redémarré par une commande",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("État du cœur"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("Plantage détecté"),
    "crashDetectedTip": m6,
    "crashTest": MessageLookupByLibrary.simpleMessage("Test de plantage"),
    "create": MessageLookupByLibrary.simpleMessage("Créer"),
    "creationTime": MessageLookupByLibrary.simpleMessage("Date de création"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "Contient le bouton de démarrage et ne peut pas être retiré",
    ),
    "custom": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "customColor": MessageLookupByLibrary.simpleMessage(
      "Couleur personnalisée",
    ),
    "customImportDroppedSubRules": m7,
    "customIssueCoreRejected": m8,
    "customIssueDialerLoop": m9,
    "customIssueDuplicateName": m10,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage(
      "Le nom est vide",
    ),
    "customIssueGroupLoop": m11,
    "customIssueInvalidEmptyFallback": m12,
    "customIssueInvalidFilter": m13,
    "customIssueMissingDialer": m14,
    "customIssueMissingProviders": m15,
    "customIssueMissingProxies": m16,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "Aucun proxy ni fournisseur de proxys n’est sélectionné ; le cœur rejette donc ce groupe",
    ),
    "customIssueReservedName": m17,
    "customIssuesSummary": m18,
    "customProfile": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "customProfileResources": MessageLookupByLibrary.simpleMessage(
      "Ressources des profils personnalisés",
    ),
    "customProfileResourcesDesc": MessageLookupByLibrary.simpleMessage(
      "Les ressources des profils personnalisés sont les proxys, fournisseurs de règles, filtres et jeux d’icônes que vous ajoutez vous-même pour les profils personnalisés.",
    ),
    "cut": MessageLookupByLibrary.simpleMessage("Couper"),
    "dark": MessageLookupByLibrary.simpleMessage("Sombre"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Tableau de bord"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage(
      "Disponibles à l’ajout",
    ),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "Échec de l’enregistrement de la modification ; elle a été annulée",
    ),
    "daysAgo": m19,
    "daysAgoShort": m20,
    "daysShort": MessageLookupByLibrary.simpleMessage("j"),
    "defaultSelected": MessageLookupByLibrary.simpleMessage(
      "Sélection par défaut",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("Par défaut"),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "La configuration doit être un mappage YAML avec un nom et un type",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("Délai"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("Échec"),
    "delayTest": MessageLookupByLibrary.simpleMessage("Test de délai"),
    "delayTestAll": MessageLookupByLibrary.simpleMessage(
      "Tester toutes les latences",
    ),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage(
      "Délai d’expiration du test de latence",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "deleteMultipTip": m21,
    "deleteTip": m22,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Un client proxy multiplateforme basé sur Mihomo, simple d’utilisation, open source et sans publicité.",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Destination"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "GeoIP de destination",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "ASN de l’IP de destination",
    ),
    "details": m23,
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Utilise une API tierce : ipinfo.io",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Mode développeur"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Le mode développeur est activé.",
    ),
    "deviceIdNotSent": MessageLookupByLibrary.simpleMessage(
      "L\'abonnement exige un HWID, mais l\'application n\'en a pas envoyé. Activez l\'envoi du HWID dans les réglages du profil.",
    ),
    "deviceIdUnsupported": MessageLookupByLibrary.simpleMessage(
      "L\'abonnement exige un HWID, mais cette plateforme ne peut pas en fournir.",
    ),
    "deviceIdUnsupportedTitle": MessageLookupByLibrary.simpleMessage(
      "HWID non pris en charge",
    ),
    "deviceLimitReached": MessageLookupByLibrary.simpleMessage(
      "Limite d\'appareils atteinte",
    ),
    "dialerProxy": MessageLookupByLibrary.simpleMessage("Proxy de connexion"),
    "dialerProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Le proxy de connexion est la sortie utilisée pour joindre le serveur NTP.",
    ),
    "dialerProxyLoopStopped": m24,
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage(
      "Désactiver le transfert ICMP",
    ),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Avec le transfert ICMP désactivé, TUN répond lui-même au ping, qui n’indique donc plus la latence réelle.",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage(
      "Désactiver le keep-alive TCP",
    ),
    "disableUDP": MessageLookupByLibrary.simpleMessage("Désactiver UDP"),
    "disabled": MessageLookupByLibrary.simpleMessage("Désactivé"),
    "discardChanges": MessageLookupByLibrary.simpleMessage(
      "Abandonner les modifications ?",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Avertissement"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "FlClashZ est un client gratuit et open source basé sur FlClashX, utilisant le moteur Mihomo et les composants Zapret2 et Flowseal. Voici une brève description de ce qu’il fait, de ce qu’il ne fait pas et de la manière dont il traite les données. En sélectionnant « J’accepte », vous acceptez ces conditions.",
    ),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "Le code source de FlClashZ est ouvert et distribué sous licence GPL-3.0. L’application est un fork de FlClashX.\n\nLe moteur Mihomo, Zapret2, Flowseal et les autres composants tiers sont distribués conformément à leurs licences respectives. Les auteurs ne sont pas responsables des versions modifiées ou distribuées par des tiers.",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage("Licence"),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "L’application ne contient aucun système intégré d’analyse, de télémétrie, de publicité ou d’envoi automatique de rapports de plantage aux développeurs.\n\nLes développeurs de l’application ne collectent pas les URL d’abonnement, le contenu des configurations, les informations sur les serveurs, les sites visités, les connexions, le trafic ni les journaux.",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "Confidentialité et données",
    ),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "C’est à vous de juger si l’utilisation de l’application est légale dans votre pays, et vous êtes responsable de ce que vous en faites.\n\nL’application est fournie « telle quelle », sans aucune garantie. Les développeurs ne sont pas responsables des dommages liés à son utilisation ou à l’impossibilité de l’utiliser, ni des abonnements, configurations et liens tiers.",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage(
      "Responsabilité",
    ),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "L’application gère les configurations, achemine le trafic réseau selon les règles définies et fournit des outils pour contourner les restrictions DPI sur votre appareil.\n\nNous ne vendons rien et ne fournissons ni serveurs proxy, ni nœuds, ni abonnements, ni accès au réseau. Tous les serveurs et abonnements proviennent de fournisseurs tiers ; leur légalité, leur sécurité et leur qualité relèvent de vos relations avec ces fournisseurs. L’application n’est pas affiliée à ces fournisseurs et n’en est pas responsable.",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage(
      "Ce que c’est, et ce que ce n’est pas",
    ),
    "disconnected": MessageLookupByLibrary.simpleMessage("Déconnecté"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "Nouvelle version disponible",
    ),
    "dnsCacheAlgorithmDesc": MessageLookupByLibrary.simpleMessage(
      "LRU ou RLRU : comment les entrées expirées sont évacuées quand le cache est plein.",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage("Cache DNS vidé"),
    "dnsCacheMaxSizeDesc": MessageLookupByLibrary.simpleMessage("Nombre maximum d’entrées du cache ; 0 désactive le cache DNS."),
    "dnsDefaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "DNS d\'amorçage utilisé pour résoudre les noms d\'hôte des serveurs énumérés ci-dessous ; adresses IP uniquement, protocoles chiffrés autorisés.",
    ),
    "dnsDirectNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Serveurs résolvant les domaines laissés sur la sortie directe ; s\'il est vide, ils suivent les réglages Nameserver partagés.",
    ),
    "dnsDirectNameserverFollowPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Permettre à la résolution directe de suivre les règles Nameserver Policy ; désactivé par défaut et actif uniquement lorsque Direct Nameserver est défini.",
    ),
    "dnsEnhancedModeDesc": MessageLookupByLibrary.simpleMessage(
      "Comment les domaines sont mappés aux adresses : normal, fake-ip ou redir-host.",
    ),
    "dnsFakeIpDisableMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Transforme fake-ip en mode pass-through qui conserve les réponses réelles ; uniquement pour déboguer fake-ip.",
    ),
    "dnsFakeIpFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Domaines qui conservent leurs adresses réelles au lieu de fausses, p. ex. localhost.",
    ),
    "dnsFakeIpRange6Desc": MessageLookupByLibrary.simpleMessage("Le pool IPv6 pour les adresses fake-ip ; vide, fd00::/108 est utilisé."),
    "dnsFakeIpRangeDesc": MessageLookupByLibrary.simpleMessage(
      "Le pool IPv4 dont fake-ip tire les fausses adresses ; celui de mihomo est 198.18.0.0/16 par défaut.",
    ),
    "dnsFakeIpTtlDesc": MessageLookupByLibrary.simpleMessage(
      "Secondes pendant lesquelles un mappage fake-ip reste en cache avant d’être rafraîchi.",
    ),
    "dnsFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Serveurs de secours consultés pour vérification ; les configurer active le filtre de fallback avec le code geoip CN par défaut.",
    ),
    "dnsFallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Domaines dont les réponses de fallback sont acceptées même si le filtre de fallback les refuserait.",
    ),
    "dnsFallbackFilterGeoipCodeDesc": MessageLookupByLibrary.simpleMessage(
      "Code pays auquel une réponse de fallback doit appartenir ; par défaut CN.",
    ),
    "dnsFallbackFilterGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "La base GeoIP utilisée pour évaluer les réponses de fallback ; vide désactive la vérification.",
    ),
    "dnsFallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Catégories geosite utilisées avec la vérification GeoIP pour évaluer les réponses de fallback.",
    ),
    "dnsFallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "Plages CIDR acceptées pour les réponses de fallback ; par défaut 240.0.0.0/4.",
    ),
    "dnsFallbackLazyQueryDesc": MessageLookupByLibrary.simpleMessage(
      "Interroger Fallback uniquement lorsque la réponse Nameserver échoue au filtre de fallback, au lieu d\'interroger les deux à la fois.",
    ),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Sans cette entrée, TUN détourne toutes les requêtes DNS vers le port 53 (any:53).",
    ),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("Détournement DNS"),
    "dnsIpv6Desc": MessageLookupByLibrary.simpleMessage(
      "Répondre aux requêtes AAAA ; désactivé par défaut pour que les domaines ne soient résolus qu’en IPv4.",
    ),
    "dnsIpv6TimeoutDesc": MessageLookupByLibrary.simpleMessage("Durée d’attente d’une réponse AAAA avant d’abandonner, en secondes."),
    "dnsListenDesc": MessageLookupByLibrary.simpleMessage(
      "L'adresse et le port sur lesquels le serveur DNS intégré écoute, par exemple 127.0.0.1:1053.",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Mode DNS"),
    "dnsNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Serveurs DNS principaux répondant aux requêtes de domaine ordinaires.",
    ),
    "dnsNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Règles de serveur par domaine (clés geosite autorisées) ; elles priment sur Nameserver et Fallback.",
    ),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Les entrées ajoutées ici remplacent le DNS de tous les profils URL et fichier ; tout ce qui n’est pas ajouté garde le réglage du profil. Les profils personnalisés définissent leur DNS dans leur contenu.",
    ),
    "dnsPreferH3Desc": MessageLookupByLibrary.simpleMessage("Préférer DNS sur HTTP/3 lorsqu’un serveur le prend en charge."),
    "dnsProxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Serveurs résolvant les noms d\'hôte des nœuds proxy ; s\'il est vide, ils suivent Nameserver Policy, Nameserver et Fallback.",
    ),
    "dnsProxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Règles par domaine pour la résolution des nœuds proxy ; actives uniquement lorsque Proxy Server Nameserver est défini.",
    ),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("Requêtes DNS"),
    "dnsUseHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Résoudre les noms à partir des enregistrements hosts de la configuration.",
    ),
    "dnsUseSystemHostsDesc": MessageLookupByLibrary.simpleMessage(
      "Lire aussi le fichier hosts du système avec les enregistrements de la configuration.",
    ),
    "docked": MessageLookupByLibrary.simpleMessage("Ancrée"),
    "domain": MessageLookupByLibrary.simpleMessage("Domaine"),
    "done": MessageLookupByLibrary.simpleMessage("Terminé"),
    "download": MessageLookupByLibrary.simpleMessage("Réception"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Bande passante de réception",
    ),
    "downloadTooLarge": MessageLookupByLibrary.simpleMessage(
      "Le fichier est trop volumineux pour être téléchargé",
    ),
    "duration": MessageLookupByLibrary.simpleMessage("Durée"),
    "edit": MessageLookupByLibrary.simpleMessage("Modifier"),
    "editDashboard": MessageLookupByLibrary.simpleMessage(
      "Modifier le tableau de bord",
    ),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Modifier les règles globales",
    ),
    "editProxy": MessageLookupByLibrary.simpleMessage("Modifier le proxy"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Modifier le groupe de proxys",
    ),
    "editRule": MessageLookupByLibrary.simpleMessage("Modifier la règle"),
    "editSsid": MessageLookupByLibrary.simpleMessage("Modifier le SSID"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Éditeur indisponible",
    ),
    "elapsed": MessageLookupByLibrary.simpleMessage("Durée"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage("Repli si vide"),
    "emptyTip": m25,
    "en": MessageLookupByLibrary.simpleMessage("Anglais"),
    "enabled": MessageLookupByLibrary.simpleMessage("Activé"),
    "error": MessageLookupByLibrary.simpleMessage("Erreur"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("Détails de l’erreur"),
    "es": MessageLookupByLibrary.simpleMessage("Espagnol"),
    "exclude": MessageLookupByLibrary.simpleMessage(
      "Masquer des tâches récentes",
    ),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage(
      "Ports de destination exclus",
    ),
    "excludeDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "Le trafic vers les ports de destination exclus ne passe pas par TUN.",
    ),
    "excludeFilter": MessageLookupByLibrary.simpleMessage("Filtre d’exclusion"),
    "excludeInterface": MessageLookupByLibrary.simpleMessage(
      "Interfaces exclues",
    ),
    "excludeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "Le trafic qui arrive sur les interfaces exclues, par exemple docker0, ne passe pas par TUN.",
    ),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage(
      "Ports source exclus",
    ),
    "excludeSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "Le trafic issu des ports source exclus ne passe pas par TUN.",
    ),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("SSID exclus"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "Lorsque vous êtes connecté à un Wi-Fi dont le SSID est exclu, l’état d’exécution de l’app change automatiquement.",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage("ID utilisateur exclus"),
    "excludeUidDesc": MessageLookupByLibrary.simpleMessage(
      "Le trafic des processus des ID utilisateur exclus ne passe pas par TUN.",
    ),
    "existsTip": m26,
    "exit": MessageLookupByLibrary.simpleMessage("Quitter"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage(
      "Quitter le plein écran",
    ),
    "exitNodes": MessageLookupByLibrary.simpleMessage("Nœuds de sortie"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("Statut attendu"),
    "expireTime": MessageLookupByLibrary.simpleMessage("Date d’expiration"),
    "expiredShort": MessageLookupByLibrary.simpleMessage("expirée"),
    "expiresTodayShort": MessageLookupByLibrary.simpleMessage("aujourd'hui"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Exporter le fichier"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Exporter les journaux"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage(
      "Exportation réussie",
    ),
    "extend": MessageLookupByLibrary.simpleMessage("Extension"),
    "extendMode": MessageLookupByLibrary.simpleMessage("Mode d’extension"),
    "extendScript": MessageLookupByLibrary.simpleMessage("Script d’extension"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "Contrôleur externe",
    ),
    "externalControllerDesc": m27,
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage(
      "Secret du contrôleur externe",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("Lien externe"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("Très grande"),
    "fade": MessageLookupByLibrary.simpleMessage("Fondu"),
    "failedCount": m28,
    "failedItem": m29,
    "fakeipDisableMapping": MessageLookupByLibrary.simpleMessage(
      "Désactiver le mappage Fake-IP",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Filtre Fake-IP"),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage(
      "Mode du filtre Fake-IP",
    ),
    "fakeipFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "En mode filtre Fake-IP, la liste noire exclut les correspondances, la liste blanche ne falsifie que les correspondances, et « rule » les traite comme des règles.",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Plage Fake-IP"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage(
      "Plage Fake-IP (IPv6)",
    ),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("TTL Fake-IP"),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Filtre de repli"),
    "file": MessageLookupByLibrary.simpleMessage("Fichier"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "Le fichier a été modifié. Enregistrer les modifications ?",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("Filtrer"),
    "filters": MessageLookupByLibrary.simpleMessage("Filtres"),
    "findProcessAlways": MessageLookupByLibrary.simpleMessage("Toujours"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage(
      "Recherche de processus",
    ),
    "findProcessStrict": MessageLookupByLibrary.simpleMessage(
      "Quand les règles en ont besoin",
    ),
    "floating": MessageLookupByLibrary.simpleMessage("Flottante"),
    "foldAllGroups": MessageLookupByLibrary.simpleMessage(
      "Replier tous les groupes",
    ),
    "followProfile": MessageLookupByLibrary.simpleMessage("Suivre le profil"),
    "followSystem": MessageLookupByLibrary.simpleMessage("Suivre le système"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Police"),
    "fontSize": MessageLookupByLibrary.simpleMessage("Taille"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Forcer le mappage DNS",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Forcer le mappage DNS analyse aussi les connexions dont le domaine provient d’un mappage DNS.",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("Domaines forcés"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines forcés sont aussi analysés ; les autres connexions qui ont déjà un domaine sont laissées telles quelles.",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment forcer le redémarrage du cœur ?",
    ),
    "forkAccentBlendNote": MessageLookupByLibrary.simpleMessage(
      "Contrôle la force avec laquelle la couleur d\'accent du thème se mélange au fond du matériau.",
    ),
    "forkAccentColorIntensity": MessageLookupByLibrary.simpleMessage(
      "Intensité de la couleur d\'accent",
    ),
    "forkActiveStrategy": MessageLookupByLibrary.simpleMessage(
      "Stratégie active",
    ),
    "forkAdBlock": MessageLookupByLibrary.simpleMessage(
      "Blocage des publicités",
    ),
    "forkAddCustomProfile": MessageLookupByLibrary.simpleMessage(
      "Ajouter un profil",
    ),
    "forkAdditional": MessageLookupByLibrary.simpleMessage("supplémentaire"),
    "forkAdditionalCoreSettings": MessageLookupByLibrary.simpleMessage(
      "Paramètres supplémentaires du cœur",
    ),
    "forkAllApplied": MessageLookupByLibrary.simpleMessage(
      "Toutes les entrées appliquées dans Mihomo",
    ),
    "forkAllEvents": MessageLookupByLibrary.simpleMessage(
      "Tous les événements",
    ),
    "forkAppliedConfiguration": MessageLookupByLibrary.simpleMessage(
      "Configuration appliquée",
    ),
    "forkAppliedHosts": MessageLookupByLibrary.simpleMessage("Hosts appliqués"),
    "forkApplyStrategy": MessageLookupByLibrary.simpleMessage(
      "Appliquer la stratégie ?",
    ),
    "forkArchiveSaved": MessageLookupByLibrary.simpleMessage(
      "Archive enregistrée",
    ),
    "forkAuthor": MessageLookupByLibrary.simpleMessage("Auteur du fork"),
    "forkAutoCdn": MessageLookupByLibrary.simpleMessage(
      "Test automatique de débit CDN",
    ),
    "forkAutoFallback": MessageLookupByLibrary.simpleMessage(
      "Stratégie de secours automatique",
    ),
    "forkAutoHostlist": MessageLookupByLibrary.simpleMessage(
      "Apprentissage de la liste de hotes automatique",
    ),
    "forkAutoHostlistHint": MessageLookupByLibrary.simpleMessage(
      "Les domaines que le moteur detecte comme bloques sont appris dans list-auto.txt, puis desync immediatement. Supprimer un domaine appris l\'epingle dans les exclusions utilisateur ; il n\'est plus jamais appris.",
    ),
    "forkAutoTune": MessageLookupByLibrary.simpleMessage(
      "Réglage automatique des stratégies",
    ),
    "forkAutoTuneHistory": MessageLookupByLibrary.simpleMessage(
      "Historique du réglage automatique",
    ),
    "forkAutoTuneMode": MessageLookupByLibrary.simpleMessage(
      "Mode de réglage automatique",
    ),
    "forkAutoTuneOnFailureWithoutResults": MessageLookupByLibrary.simpleMessage(
      "Ajustement automatique sans résultat confirmé",
    ),
    "forkAutoUpdate": MessageLookupByLibrary.simpleMessage(
      "Mise à jour automatique",
    ),
    "forkAutomaticFromProfile": MessageLookupByLibrary.simpleMessage(
      "Automatiquement depuis le profil",
    ),
    "forkAverage": MessageLookupByLibrary.simpleMessage("moyenne"),
    "forkBackupSource": MessageLookupByLibrary.simpleMessage("Secours"),
    "forkBindAddress": MessageLookupByLibrary.simpleMessage("Adresse d’écoute"),
    "forkBindAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Adresse à laquelle les écoutes locales se lient",
    ),
    "forkBlur": MessageLookupByLibrary.simpleMessage("Flou"),
    "forkButtonMaterial": MessageLookupByLibrary.simpleMessage(
      "Matériau des boutons",
    ),
    "forkCancelTest": MessageLookupByLibrary.simpleMessage("Annuler le test"),
    "forkCardColumns": MessageLookupByLibrary.simpleMessage("Colonnes dans le groupe"),
    "forkCardMaterial": MessageLookupByLibrary.simpleMessage(
      "Matériau des cartes",
    ),
    "forkCatalogUnavailable": MessageLookupByLibrary.simpleMessage(
      "Catalogue de stratégies indisponible",
    ),
    "forkCdnBudgetExhausted": MessageLookupByLibrary.simpleMessage(
      "Délai global de vérification dépassé",
    ),
    "forkCdnCheckBusy": MessageLookupByLibrary.simpleMessage(
      "Vérification déjà en cours",
    ),
    "forkCdnFast": MessageLookupByLibrary.simpleMessage("Rapide"),
    "forkCdnHint": MessageLookupByLibrary.simpleMessage(
      "Les mesures utilisent des URL vidéo signées et jusqu’à 3 Mio par nœud. Les résultats inconnus ne créent aucun blocage. Les anciennes mesures expirent automatiquement.",
    ),
    "forkCdnInsufficientSample": MessageLookupByLibrary.simpleMessage(
      "Échantillon insuffisant pour la mesure",
    ),
    "forkCdnLocalMapping": MessageLookupByLibrary.simpleMessage(
      "Le nœud pointe déjà vers une adresse locale",
    ),
    "forkCdnMeasured": MessageLookupByLibrary.simpleMessage("Mesurés"),
    "forkCdnNoMeasurements": MessageLookupByLibrary.simpleMessage(
      "Aucune mesure fiable ; listes inchangées",
    ),
    "forkCdnNoStreamUrls": MessageLookupByLibrary.simpleMessage(
      "YouTube n’a pas fourni de liens vidéo directs",
    ),
    "forkCdnNotMedia": MessageLookupByLibrary.simpleMessage(
      "Le CDN n’a pas renvoyé de média",
    ),
    "forkCdnProbeBusy": MessageLookupByLibrary.simpleMessage(
      "Aucun emplacement disponible ou délai dépassé",
    ),
    "forkCdnProcessChanged": MessageLookupByLibrary.simpleMessage(
      "La stratégie a changé pendant la vérification ; résultat ignoré",
    ),
    "forkCdnRedirectRejected": MessageLookupByLibrary.simpleMessage(
      "Redirection CDN refusée",
    ),
    "forkCdnStreamHttp": MessageLookupByLibrary.simpleMessage(
      "Erreur de réponse du CDN",
    ),
    "forkCdnStreamUrls": MessageLookupByLibrary.simpleMessage(
      "Liens vidéo obtenus",
    ),
    "forkCdnWatchHttp": MessageLookupByLibrary.simpleMessage(
      "Erreur de la page YouTube",
    ),
    "forkCheckCdn": MessageLookupByLibrary.simpleMessage("Tester le débit CDN"),
    "forkCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la vérification",
    ),
    "forkCheckNow": MessageLookupByLibrary.simpleMessage("Vérifier maintenant"),
    "forkChecking": MessageLookupByLibrary.simpleMessage("Vérification"),
    "forkChooseStrategy": MessageLookupByLibrary.simpleMessage(
      "Choisir une stratégie Zapret",
    ),
    "forkClear": MessageLookupByLibrary.simpleMessage("Effacer"),
    "forkClearCrashHistory": MessageLookupByLibrary.simpleMessage(
      "Effacer l\'historique des plantages",
    ),
    "forkClearCrashHistoryTip": MessageLookupByLibrary.simpleMessage(
      "L\'historique des plantages et ses fichiers Mihomo locaux seront supprimés et ne pourront pas être restaurés.",
    ),
    "forkClearDisplayedLog": MessageLookupByLibrary.simpleMessage(
      "Effacer le journal affiché",
    ),
    "forkClearHistory": MessageLookupByLibrary.simpleMessage(
      "Effacer l\'historique",
    ),
    "forkClearJournal": MessageLookupByLibrary.simpleMessage(
      "Effacer le journal",
    ),
    "forkClearJournalTip": MessageLookupByLibrary.simpleMessage(
      "Le journal conservé sera supprimé et ne pourra pas être restauré.",
    ),
    "forkClearJournalUnavailable": MessageLookupByLibrary.simpleMessage(
      "Le journal n\'a pas pu être effacé.",
    ),
    "forkClearTrafficHistoryBody": MessageLookupByLibrary.simpleMessage(
      "L\'historique conservé sera supprimé. Le compteur de la session actuelle reste inchangé.",
    ),
    "forkClearTrafficHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Effacer l\'historique du trafic ?",
    ),
    "forkCommunityList": MessageLookupByLibrary.simpleMessage(
      "Utiliser la liste communautaire",
    ),
    "forkCompletedWithError": MessageLookupByLibrary.simpleMessage(
      "Terminé avec une erreur",
    ),
    "forkComponentIntegrity": MessageLookupByLibrary.simpleMessage(
      "Intégrité des composants / WinDivert",
    ),
    "forkConcurrentEdit": MessageLookupByLibrary.simpleMessage(
      "Le fichier a changé pendant le téléchargement ; mise à jour arrêtée pour préserver la modification simultanée",
    ),
    "forkConfirmedResults": MessageLookupByLibrary.simpleMessage(
      "Résultats confirmés",
    ),
    "forkConflict": MessageLookupByLibrary.simpleMessage("Conflit"),
    "forkConflicts": MessageLookupByLibrary.simpleMessage("Conflits"),
    "forkControlRun": MessageLookupByLibrary.simpleMessage("Vérification"),
    "forkCopyEntireLog": MessageLookupByLibrary.simpleMessage(
      "Copier tout le journal",
    ),
    "forkCopyEntireLogFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de copier tout le journal",
    ),
    "forkCopyReport": MessageLookupByLibrary.simpleMessage("Copier le rapport"),
    "forkCoreBusy": MessageLookupByLibrary.simpleMessage(
      "Attendez la fin de l’opération Mihomo en cours",
    ),
    "forkCoreJournal": MessageLookupByLibrary.simpleMessage("Journal du noyau"),
    "forkCoreNotApplied": MessageLookupByLibrary.simpleMessage(
      "La configuration Mihomo n’a pas encore été appliquée",
    ),
    "forkCoreProtectionMissing": MessageLookupByLibrary.simpleMessage(
      "Aucune configuration Mihomo confirmée pour protéger Zapret",
    ),
    "forkCoreRecoveredZapretStopped": MessageLookupByLibrary.simpleMessage(
      "Mihomo rétabli, mais Zapret n’a pas démarré",
    ),
    "forkCoreRecovery": MessageLookupByLibrary.simpleMessage(
      "Rétablir le noyau après un plantage",
    ),
    "forkCoreRecoveryFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de rétablir Mihomo après la vérification ou la mise à jour de Helper",
    ),
    "forkCoreUnavailable": MessageLookupByLibrary.simpleMessage(
      "Noyau Mihomo indisponible",
    ),
    "forkCrashHistory": MessageLookupByLibrary.simpleMessage(
      "Historique des pannes et des recouvrements",
    ),
    "forkCustomHttpsSources": MessageLookupByLibrary.simpleMessage(
      "Sources HTTPS personnalisées",
    ),
    "forkCustomProfileBat": MessageLookupByLibrary.simpleMessage("Commande"),
    "forkCustomProfileBatHint": MessageLookupByLibrary.simpleMessage(
      "Collez la ligne de commande winws2 d\'un fichier .bat de style Flowseal, ou importez-en un. Elle est analysee comme des donnees et jamais executee comme un script.",
    ),
    "forkCustomProfileBatTooLarge": MessageLookupByLibrary.simpleMessage(
      "Le fichier depasse la limite de 64 KiB.",
    ),
    "forkCustomProfileDescription": MessageLookupByLibrary.simpleMessage(
      "Description (facultatif)",
    ),
    "forkCustomProfileIncomplete": MessageLookupByLibrary.simpleMessage(
      "Le nom et la commande sont obligatoires.",
    ),
    "forkCustomProfileName": MessageLookupByLibrary.simpleMessage("Nom"),
    "forkCustomProfiles": MessageLookupByLibrary.simpleMessage(
      "Profils personnalises",
    ),
    "forkCustomProfilesHint": MessageLookupByLibrary.simpleMessage(
      "Les profils suivent le format .bat de Flowseal : la ligne de commande winws2 est analysee, les variables %BIN%, %LISTS% et game-filter sont developpees, et le resultat passe les memes controles de securite que le catalogue integre.",
    ),
    "forkCustomSourceValidation": MessageLookupByLibrary.simpleMessage(
      "Un nom unique et une URL HTTPS sans identifiants sont requis",
    ),
    "forkDailyHistory": MessageLookupByLibrary.simpleMessage(
      "Historique quotidien",
    ),
    "forkDailyOff": MessageLookupByLibrary.simpleMessage(
      "Quotidien, désactivé par défaut",
    ),
    "forkDebug": MessageLookupByLibrary.simpleMessage("Débogage"),
    "forkDegraded": MessageLookupByLibrary.simpleMessage(
      "Restreint / latence élevée",
    ),
    "forkDeleteCustomProfile": MessageLookupByLibrary.simpleMessage(
      "Supprimer le profil",
    ),
    "forkDeleteCustomProfileConfirm": MessageLookupByLibrary.simpleMessage(
      "Supprimer ce profil personnalise ? Le moteur cessera de l\'utiliser apres le prochain redemarrage.",
    ),
    "forkDiagnostics": MessageLookupByLibrary.simpleMessage("État"),
    "forkDialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "Convertir les adresses IP4P",
    ),
    "forkDialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "Convertit les adresses IP4P à la connexion",
    ),
    "forkDirectDifferenceNote": MessageLookupByLibrary.simpleMessage(
      "* DIRECT est la différence entre le trafic total et le trafic proxifié du cœur. Seules les observations enregistrées sont incluses.",
    ),
    "forkDirectUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Route DIRECT non confirmée",
    ),
    "forkDirectYandex": MessageLookupByLibrary.simpleMessage(
      "DIRECT utilise toujours Yandex Internetometer",
    ),
    "forkDisabled": MessageLookupByLibrary.simpleMessage("Désactivé"),
    "forkDoctor": MessageLookupByLibrary.simpleMessage("Docteur réseau"),
    "forkDoctorArpPurge": MessageLookupByLibrary.simpleMessage("Cache ARP"),
    "forkDoctorConflicts": MessageLookupByLibrary.simpleMessage(
      "Logiciel en conflit",
    ),
    "forkDoctorConnectivity": MessageLookupByLibrary.simpleMessage(
      "Connectivité",
    ),
    "forkDoctorFlushDns": MessageLookupByLibrary.simpleMessage("Cache DNS"),
    "forkDoctorPlatform": MessageLookupByLibrary.simpleMessage("Plateforme"),
    "forkDoctorProcessCleanup": MessageLookupByLibrary.simpleMessage(
      "Processus orphelins du moteur",
    ),
    "forkDoctorTcpTimestamps": MessageLookupByLibrary.simpleMessage(
      "Horodatages TCP",
    ),
    "forkDoctorWindivert": MessageLookupByLibrary.simpleMessage(
      "Pilote WinDivert",
    ),
    "forkDriverNotFound": MessageLookupByLibrary.simpleMessage(
      "Pilote introuvable parmi les services actifs",
    ),
    "forkDriverOwnership": m30,
    "forkEditCustomProfile": MessageLookupByLibrary.simpleMessage(
      "Modifier le profil",
    ),
    "forkEditList": MessageLookupByLibrary.simpleMessage("Modifier la liste"),
    "forkEffectOpaque": MessageLookupByLibrary.simpleMessage("Opaque"),
    "forkEffectUnavailableOpaque": MessageLookupByLibrary.simpleMessage(
      "Effet indisponible : repli opaque",
    ),
    "forkEmptyHistory": MessageLookupByLibrary.simpleMessage(
      "L’historique est vide",
    ),
    "forkEmptyResponse": MessageLookupByLibrary.simpleMessage("Réponse vide"),
    "forkEmptySourceFile": MessageLookupByLibrary.simpleMessage(
      "La source a renvoyé un fichier vide ou trop court",
    ),
    "forkEnableSmartHosts": MessageLookupByLibrary.simpleMessage(
      "Activer Hosts intelligent",
    ),
    "forkEngineChanged": MessageLookupByLibrary.simpleMessage(
      "Le moteur s’est arrêté ou a changé de PID pendant la vérification",
    ),
    "forkEngineDebugTip": MessageLookupByLibrary.simpleMessage(
      "Le débogage affiche la sortie brute de winws/winws2.",
    ),
    "forkEngineExited": MessageLookupByLibrary.simpleMessage(
      "Le moteur s’est arrêté pendant la vérification",
    ),
    "forkEngineProcess": MessageLookupByLibrary.simpleMessage(
      "Moteur et processus",
    ),
    "forkErrors": MessageLookupByLibrary.simpleMessage("Erreurs"),
    "forkEtagSupport": MessageLookupByLibrary.simpleMessage(
      "Vérifier les ressources distantes",
    ),
    "forkEtagSupportDesc": MessageLookupByLibrary.simpleMessage(
      "Vérifier si les ressources distantes ont changé",
    ),
    "forkEvents": MessageLookupByLibrary.simpleMessage("Événements"),
    "forkExcludeAuto": MessageLookupByLibrary.simpleMessage(
      "Ne pas ajouter automatiquement",
    ),
    "forkExcludedDomains": MessageLookupByLibrary.simpleMessage(
      "Domaines exclus",
    ),
    "forkExcludedIps": MessageLookupByLibrary.simpleMessage(
      "IP et sous-réseaux exclus",
    ),
    "forkExclusions": MessageLookupByLibrary.simpleMessage("Exclusions"),
    "forkExportCsv": MessageLookupByLibrary.simpleMessage("Exporter CSV"),
    "forkExportLogsFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’exporter les journaux",
    ),
    "forkExportServiceJournal": MessageLookupByLibrary.simpleMessage(
      "Exporter le journal du service",
    ),
    "forkExportTodayLogs": MessageLookupByLibrary.simpleMessage(
      "Exporter les journaux du jour (ZIP)",
    ),
    "forkFallbackDownloaded": MessageLookupByLibrary.simpleMessage(
      "Téléchargé depuis la source de secours",
    ),
    "forkFallbackHint": MessageLookupByLibrary.simpleMessage(
      "Trois vérifications échouées ; candidats confirmés uniquement ; retour arrière en cas d’échec",
    ),
    "forkFast": MessageLookupByLibrary.simpleMessage("Rapide"),
    "forkFastDesc": MessageLookupByLibrary.simpleMessage(
      "Présélection YouTube, 5 finalistes maximum, deux vérifications",
    ),
    "forkFilesUpdated": MessageLookupByLibrary.simpleMessage(
      "Fichiers mis à jour",
    ),
    "forkFilter": MessageLookupByLibrary.simpleMessage("Filtre"),
    "forkFull": MessageLookupByLibrary.simpleMessage("Complet"),
    "forkFullDesc": MessageLookupByLibrary.simpleMessage(
      "Toutes les stratégies, deux tests complets chacune",
    ),
    "forkGeoHideHint": MessageLookupByLibrary.simpleMessage(
      "Hosts GeoHide : IP et proxys pour les services bloqués",
    ),
    "forkGeoPendingRestart": MessageLookupByLibrary.simpleMessage(
      "Appliqué après le redémarrage du cœur",
    ),
    "forkGeositeMatcher": MessageLookupByLibrary.simpleMessage(
      "Algorithme de correspondance de domaines",
    ),
    "forkGeositeMatcherDesc": MessageLookupByLibrary.simpleMessage(
      "Algorithme utilisé pour les règles de domaines",
    ),
    "forkGlowIntensity": MessageLookupByLibrary.simpleMessage(
      "Intensité de la lueur",
    ),
    "forkGlowNote": MessageLookupByLibrary.simpleMessage(
      "0 % désactive la lueur. Le focus clavier reste visible.",
    ),
    "forkGroupColumns": MessageLookupByLibrary.simpleMessage("Colonnes de groupes"),
    "forkHelperBusy": MessageLookupByLibrary.simpleMessage(
      "Helper indisponible pendant une opération Zapret ; réessayez après sa fin",
    ),
    "forkHelperCheckedStartCore": MessageLookupByLibrary.simpleMessage(
      "Helper vérifié. Démarrez Mihomo avant Zapret",
    ),
    "forkHelperCheckedZapretStopped": MessageLookupByLibrary.simpleMessage(
      "Helper vérifié, mais Zapret n’a pas démarré",
    ),
    "forkHelperError": MessageLookupByLibrary.simpleMessage("Erreur de Helper"),
    "forkHelperJournal": MessageLookupByLibrary.simpleMessage(
      "Journal de Helper",
    ),
    "forkHelperRecoveries": MessageLookupByLibrary.simpleMessage(
      "Recupérations Helper / Zapret",
    ),
    "forkHelperReinstalled": MessageLookupByLibrary.simpleMessage(
      "Service Helper réinstallé. Catalogue Zapret2 chargé.",
    ),
    "forkHelperService": MessageLookupByLibrary.simpleMessage("Service Helper"),
    "forkHelperUnavailableReinstall": MessageLookupByLibrary.simpleMessage(
      "Helper indisponible. Redémarrez le client et vérifiez l’installation du service.",
    ),
    "forkHelperUpdatedCatalogMissing": MessageLookupByLibrary.simpleMessage(
      "Helper mis à jour, mais le catalogue Zapret2 reste indisponible",
    ),
    "forkHighLatency": MessageLookupByLibrary.simpleMessage("Latence élevée"),
    "forkHistorySaveFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’enregistrer l’historique des tests automatiques",
    ),
    "forkHistoryTopFive": MessageLookupByLibrary.simpleMessage(
      "Les cinq meilleures stratégies sont mises en évidence et classées. L’historique est en lecture seule.",
    ),
    "forkHttpsInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de vérification HTTPS de Zapret",
    ),
    "forkHttpsLatency": MessageLookupByLibrary.simpleMessage(
      "Latence réseau · HTTPS",
    ),
    "forkHttpsOnly": MessageLookupByLibrary.simpleMessage(
      "Seules les sources HTTPS sont autorisées",
    ),
    "forkImportBat": MessageLookupByLibrary.simpleMessage("Importer .bat"),
    "forkInboundTfo": MessageLookupByLibrary.simpleMessage("TCP Fast Open"),
    "forkInboundTfoDesc": MessageLookupByLibrary.simpleMessage(
      "TCP Fast Open pour les connexions entrantes",
    ),
    "forkInfo": MessageLookupByLibrary.simpleMessage("Information"),
    "forkInvalidGithubResponse": MessageLookupByLibrary.simpleMessage(
      "Réponse GitHub invalide",
    ),
    "forkInvalidRedirect": MessageLookupByLibrary.simpleMessage(
      "Redirection invalide",
    ),
    "forkInvalidSourceEntries": MessageLookupByLibrary.simpleMessage(
      "La source ne contient aucune entrée valide",
    ),
    "forkInvalidValue": MessageLookupByLibrary.simpleMessage(
      "Valeur non valide",
    ),
    "forkJournalArchiveFooter": m31,
    "forkJournalUnavailable": MessageLookupByLibrary.simpleMessage(
      "Journal du service indisponible",
    ),
    "forkJournals": MessageLookupByLibrary.simpleMessage("Journaux"),
    "forkKeepEmptyTemplate": MessageLookupByLibrary.simpleMessage(
      "Modèle vide ; fichier local conservé",
    ),
    "forkLanAllowedIps": MessageLookupByLibrary.simpleMessage(
      "Adresses LAN autorisées",
    ),
    "forkLanAllowedIpsDesc": MessageLookupByLibrary.simpleMessage(
      "Adresses que le réseau local peut atteindre",
    ),
    "forkLanDisallowedIps": MessageLookupByLibrary.simpleMessage(
      "Adresses LAN bloquées",
    ),
    "forkLanDisallowedIpsDesc": MessageLookupByLibrary.simpleMessage(
      "Adresses que le réseau local ne peut pas atteindre",
    ),
    "forkLastDays": m32,
    "forkLastError": MessageLookupByLibrary.simpleMessage("Dernière erreur"),
    "forkLastThirtyRuns": MessageLookupByLibrary.simpleMessage(
      "30 derniers tests terminés",
    ),
    "forkLatestDirect": MessageLookupByLibrary.simpleMessage(
      "Derniers résultats DIRECT, sans preuve d’interception WinDivert",
    ),
    "forkLaunchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Zapret ne peut pas démarrer pour le moment",
    ),
    "forkLevel": MessageLookupByLibrary.simpleMessage("Niveau"),
    "forkListFile": MessageLookupByLibrary.simpleMessage("Fichier de liste"),
    "forkListSizeLimit": MessageLookupByLibrary.simpleMessage(
      "Le fichier mis à jour dépasse la limite de 2 Mio",
    ),
    "forkListsFooter": MessageLookupByLibrary.simpleMessage(
      "Quatre listes principales sont mises à jour. Les fichiers utilisateur (*-user.txt) sont conservés. Un .bak est créé avant écriture. Redémarrez Zapret après modification. youtube-bad-nodes.txt et list-auto.txt ne sont pas mis à jour.",
    ),
    "forkLiveSpeed": MessageLookupByLibrary.simpleMessage("Vitesse en direct"),
    "forkLiveTopFive": MessageLookupByLibrary.simpleMessage(
      "Les cinq meilleures stratégies sont mises en évidence et classées. Les stratégies confirmées peuvent être appliquées.",
    ),
    "forkLocalLogs": MessageLookupByLibrary.simpleMessage("Journaux locaux"),
    "forkLogFooter": MessageLookupByLibrary.simpleMessage(
      "500 derniers événements. L’archive locale est collectée pendant le fonctionnement de l’application.",
    ),
    "forkLogReadError": MessageLookupByLibrary.simpleMessage(
      "Erreur de lecture du journal",
    ),
    "forkMalwHint": MessageLookupByLibrary.simpleMessage(
      "DNS + proxy SNI pour les services bloqués par IP (ChatGPT, Spotify, Twitch, etc.)",
    ),
    "forkManagement": MessageLookupByLibrary.simpleMessage("Gestion"),
    "forkManualHosts": MessageLookupByLibrary.simpleMessage("Hosts manuels"),
    "forkMaterial": MessageLookupByLibrary.simpleMessage("Matériau"),
    "forkMaterialOpaque": MessageLookupByLibrary.simpleMessage("Opaque"),
    "forkMaterialPreview": MessageLookupByLibrary.simpleMessage(
      "Aperçu des matériaux",
    ),
    "forkMaterialPreviewNote": MessageLookupByLibrary.simpleMessage(
      "L\'aperçu local des couches est approximatif. C\'est Windows qui compose le matériau réel de la fenêtre.",
    ),
    "forkMenuMaterial": MessageLookupByLibrary.simpleMessage(
      "Matériau des menus",
    ),
    "forkMihomoAddParameter": MessageLookupByLibrary.simpleMessage(
      "Ajouter un paramètre",
    ),
    "forkMihomoInvalidNote": MessageLookupByLibrary.simpleMessage(
      "Les remplacements enregistrés n’ont pas pu être lus. Les données ont été conservées.",
    ),
    "forkMihomoPendingNote": MessageLookupByLibrary.simpleMessage(
      "Les paramètres de l’abonnement ne sont pas encore disponibles",
    ),
    "forkMihomoProfileNote": MessageLookupByLibrary.simpleMessage(
      "Ces valeurs sont enregistrées uniquement dans le profil sélectionné. Les champs gérés par l’application, propres à la plateforme ou secrets ne sont pas modifiés ici.",
    ),
    "forkMihomoProtection": MessageLookupByLibrary.simpleMessage(
      "Protection des connexions Mihomo",
    ),
    "forkMihomoRestartNote": MessageLookupByLibrary.simpleMessage(
      "QUIC GSO et ECN : changer de profil ne réinitialise pas les options déjà fixées dans le processus du cœur. Redémarrez le cœur, pas seulement le VPN, pour les appliquer efficacement.",
    ),
    "forkMissingDamaged": MessageLookupByLibrary.simpleMessage(
      "Manquants ou endommagés",
    ),
    "forkMode": MessageLookupByLibrary.simpleMessage("Mode"),
    "forkModeRestartHint": MessageLookupByLibrary.simpleMessage(
      "Lorsque Zapret fonctionne, le mode est appliqué immédiatement par un redémarrage.",
    ),
    "forkNetworkChecks": MessageLookupByLibrary.simpleMessage(
      "Vérifications réseau",
    ),
    "forkNetworkTests": MessageLookupByLibrary.simpleMessage("Tests réseau"),
    "forkNextZapretStart": MessageLookupByLibrary.simpleMessage(
      "Appliqué au prochain démarrage de Zapret",
    ),
    "forkNoConnection": MessageLookupByLibrary.simpleMessage(
      "Pas de connexion",
    ),
    "forkNoCoreResponse": MessageLookupByLibrary.simpleMessage(
      "Aucune réponse du noyau",
    ),
    "forkNoEvents": MessageLookupByLibrary.simpleMessage("Aucun événement"),
    "forkNoFinalists": MessageLookupByLibrary.simpleMessage(
      "Aucun finaliste avec un score positif. La présélection est affichée séparément.",
    ),
    "forkNoRecordedData": MessageLookupByLibrary.simpleMessage(
      "Aucune donnée enregistrée",
    ),
    "forkNoReply": MessageLookupByLibrary.simpleMessage("Aucune réponse"),
    "forkNoResponse": MessageLookupByLibrary.simpleMessage(
      "Le serveur n’a pas répondu",
    ),
    "forkNoTodayLogs": MessageLookupByLibrary.simpleMessage(
      "Aucun journal enregistré aujourd’hui",
    ),
    "forkNoUpdate": MessageLookupByLibrary.simpleMessage(
      "Pas encore mis à jour",
    ),
    "forkNoVerifiedResult": MessageLookupByLibrary.simpleMessage(
      "Aucun résultat vérifié",
    ),
    "forkNotMeasuredYet": MessageLookupByLibrary.simpleMessage(
      "Pas encore mesuré",
    ),
    "forkNotSelected": MessageLookupByLibrary.simpleMessage("Non sélectionnée"),
    "forkOnlyConflicts": MessageLookupByLibrary.simpleMessage(
      "Conflits uniquement",
    ),
    "forkOpacity": MessageLookupByLibrary.simpleMessage("Opacité"),
    "forkOrder": MessageLookupByLibrary.simpleMessage("Ordre"),
    "forkOriginalAppearance": MessageLookupByLibrary.simpleMessage(
      "Apparence d\'origine",
    ),
    "forkOriginalGeoResources": MessageLookupByLibrary.simpleMessage(
      "Fichiers de géodonnées d’origine",
    ),
    "forkOtherPingInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de vérification des autres serveurs",
    ),
    "forkPartialSuccess": MessageLookupByLibrary.simpleMessage(
      "Partiellement réussi",
    ),
    "forkPassed": MessageLookupByLibrary.simpleMessage("Vérifié"),
    "forkPreparing": MessageLookupByLibrary.simpleMessage("Préparation"),
    "forkPreviewButton": MessageLookupByLibrary.simpleMessage("Bouton"),
    "forkPreviewCard": MessageLookupByLibrary.simpleMessage("Carte"),
    "forkPreviewMenu": MessageLookupByLibrary.simpleMessage("Menu"),
    "forkPreviewRestartCore": MessageLookupByLibrary.simpleMessage(
      "Redémarrer le cœur",
    ),
    "forkPreviewTrafficSample": MessageLookupByLibrary.simpleMessage(
      "15 groupes · 7 proxys",
    ),
    "forkPreviewWindow": MessageLookupByLibrary.simpleMessage("Fenêtre"),
    "forkPreviousRun": MessageLookupByLibrary.simpleMessage(
      "Test précédemment enregistré",
    ),
    "forkPrimarySource": MessageLookupByLibrary.simpleMessage("Principal"),
    "forkProcessingMode": MessageLookupByLibrary.simpleMessage(
      "Mode de traitement",
    ),
    "forkProfileResourcesUnavailable": MessageLookupByLibrary.simpleMessage(
      "Les ressources sont disponibles après l’application du profil",
    ),
    "forkProfileScript": MessageLookupByLibrary.simpleMessage(
      "Profil / script",
    ),
    "forkProtectionHint": MessageLookupByLibrary.simpleMessage(
      "hosts, proxies, DNS, fake-ip et route-exclude-address. Les listes sont générées séparément ; le profil reste inchangé.",
    ),
    "forkQuicDisableEcn": MessageLookupByLibrary.simpleMessage(
      "Désactiver QUIC ECN",
    ),
    "forkQuicDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "Désactive QUIC ECN ; un redémarrage du cœur est requis",
    ),
    "forkQuicDisableGso": MessageLookupByLibrary.simpleMessage(
      "Désactiver QUIC GSO",
    ),
    "forkQuicDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "Désactive QUIC GSO ; un redémarrage du cœur est requis",
    ),
    "forkQuicToTcp": MessageLookupByLibrary.simpleMessage(
      "Imposer TCP plutot que QUIC",
    ),
    "forkQuicToTcpHint": MessageLookupByLibrary.simpleMessage(
      "Les paquets QUIC (UDP/443) sont supprimes pour que les clients reviennent a TCP. S\'applique aux presets Lua de zapret2 ; un moteur en cours redemarre immediatement.",
    ),
    "forkReachable": MessageLookupByLibrary.simpleMessage(
      "Connexion disponible",
    ),
    "forkRealDirect": MessageLookupByLibrary.simpleMessage(
      "Flux vidéo réel via DIRECT",
    ),
    "forkReceivedHosts": MessageLookupByLibrary.simpleMessage("Hosts reçus"),
    "forkRecordedCoreEventsOnly": MessageLookupByLibrary.simpleMessage(
      "Événements du cœur enregistrés uniquement. Les événements manquants et le trafic antérieur ne sont pas reconstruits.",
    ),
    "forkRefreshExclusions": MessageLookupByLibrary.simpleMessage(
      "Actualiser les exclusions",
    ),
    "forkRefreshStatus": MessageLookupByLibrary.simpleMessage(
      "Actualiser l’état",
    ),
    "forkReinstallHelper": MessageLookupByLibrary.simpleMessage(
      "Réinstaller Helper",
    ),
    "forkReinstallHelperDesc": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour le service commun de Mihomo et Zapret depuis le dossier FlClashZ actuel",
    ),
    "forkReinstallHelperHint": MessageLookupByLibrary.simpleMessage(
      "Le service sera remplacé par la version du dossier FlClashZ actuel. Helper arrêtera Mihomo Core et Zapret pendant la réinstallation ; le VPN et le contournement seront temporairement interrompus. Relancez-les après la mise à jour. Ne déplacez ni ne supprimez le dossier FlClashZ après la réinstallation du service.",
    ),
    "forkReinstallHelperQuestion": MessageLookupByLibrary.simpleMessage(
      "Réinstaller le service Helper ?",
    ),
    "forkReloadLists": MessageLookupByLibrary.simpleMessage(
      "Recharger les listes",
    ),
    "forkReloadListsHint": MessageLookupByLibrary.simpleMessage(
      "Recharger les fichiers depuis le disque",
    ),
    "forkReportSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’enregistrer le rapport",
    ),
    "forkReportStale": MessageLookupByLibrary.simpleMessage(
      "L\'état a changé pendant les vérifications. Relancez le diagnostic.",
    ),
    "forkReportValidity": MessageLookupByLibrary.simpleMessage(
      "Validité du rapport",
    ),
    "forkResetMeasurements": MessageLookupByLibrary.simpleMessage(
      "Réinitialiser les mesures",
    ),
    "forkResetSettings": MessageLookupByLibrary.simpleMessage(
      "Réinitialiser les paramètres",
    ),
    "forkRestartAll": MessageLookupByLibrary.simpleMessage("Tout redémarrer"),
    "forkRestartAllTip": MessageLookupByLibrary.simpleMessage(
      "Vérifier Helper et redémarrer Mihomo et Zapret ? Le VPN et Zapret seront rétablis selon leur état précédent et le démarrage lié.",
    ),
    "forkRestartZapret": MessageLookupByLibrary.simpleMessage(
      "Redémarrer Zapret",
    ),
    "forkRestoreStateFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de restaurer l’état initial",
    ),
    "forkResults": MessageLookupByLibrary.simpleMessage("Résultats"),
    "forkRetention": MessageLookupByLibrary.simpleMessage(
      "Conservation des mesures",
    ),
    "forkRetryInterval": MessageLookupByLibrary.simpleMessage(
      "Nouvelles tentatives toutes les 15 minutes",
    ),
    "forkRetuneOnFailure": MessageLookupByLibrary.simpleMessage(
      "Relancer l’ajustement automatique en cas d’échec",
    ),
    "forkRollbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "Modification simultanée détectée ; restauration automatique ignorée pour la préserver",
    ),
    "forkRollbackRestored": MessageLookupByLibrary.simpleMessage(
      "La mise à jour n’a pas abouti. Les fichiers modifiés ont été restaurés automatiquement depuis le .bak.",
    ),
    "forkRollbackUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Impossible de confirmer ou d’annuler entièrement le résultat",
    ),
    "forkRunDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Lancer le diagnostic",
    ),
    "forkRunning": MessageLookupByLibrary.simpleMessage("En cours"),
    "forkSaveDiagnosticReport": MessageLookupByLibrary.simpleMessage(
      "Enregistrer le rapport de diagnostic",
    ),
    "forkSaveSettingsFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’enregistrer les paramètres",
    ),
    "forkScoringHint": MessageLookupByLibrary.simpleMessage(
      "Score : fonctionne = 2, restreint = 1, aucune réponse = 0. Test complet : 0–6 ; présélection : YouTube uniquement, 0–2. GoogleVideo est complémentaire. L’API vocale Discord ne teste pas l’UDP vocal.",
    ),
    "forkScreenFailed": MessageLookupByLibrary.simpleMessage(
      "Présélection échouée",
    ),
    "forkScreenOnly": MessageLookupByLibrary.simpleMessage(
      "Présélection uniquement",
    ),
    "forkScreeningHint": MessageLookupByLibrary.simpleMessage(
      "Discord et GoogleVideo n’ont pas été testés.",
    ),
    "forkSelectedMode": MessageLookupByLibrary.simpleMessage(
      "Mode sélectionné",
    ),
    "forkSelectedPingInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de vérification des serveurs sélectionnés",
    ),
    "forkSelectedStrategy": MessageLookupByLibrary.simpleMessage(
      "Stratégie sélectionnée",
    ),
    "forkServiceJournal": MessageLookupByLibrary.simpleMessage(
      "Journal du service",
    ),
    "forkSessionAllCoreTraffic": MessageLookupByLibrary.simpleMessage(
      "Session : tout le trafic du cœur",
    ),
    "forkSessionProxyOnly": MessageLookupByLibrary.simpleMessage(
      "Session : PROXY uniquement",
    ),
    "forkSettingsJson": MessageLookupByLibrary.simpleMessage(
      "Paramètres (JSON)",
    ),
    "forkSettingsNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "Application des réglages actuels non confirmée",
    ),
    "forkSevenDays": MessageLookupByLibrary.simpleMessage("7 jours"),
    "forkSidebar24Hours": MessageLookupByLibrary.simpleMessage(
      "Dernières 24 heures",
    ),
    "forkSidebarSession": MessageLookupByLibrary.simpleMessage(
      "Pour la session",
    ),
    "forkSidebarSpeed": MessageLookupByLibrary.simpleMessage("Vitesse"),
    "forkSlow": MessageLookupByLibrary.simpleMessage("Ralenti"),
    "forkSlowCdn": MessageLookupByLibrary.simpleMessage(
      "Bloquer les CDN lents mesurés",
    ),
    "forkSmartHosts": MessageLookupByLibrary.simpleMessage("Hosts intelligent"),
    "forkSmartHostsHint": MessageLookupByLibrary.simpleMessage(
      "Utilise les Hosts de Mihomo. Le fichier hosts Windows et les paramètres DNS restent inchangés. Les entrées du profil et manuelles sont prioritaires.",
    ),
    "forkSortServersDesc": MessageLookupByLibrary.simpleMessage(
      "Ordre des serveurs dans chaque groupe",
    ),
    "forkSourceMatches": MessageLookupByLibrary.simpleMessage("Correspond à"),
    "forkSourceNoEntries": MessageLookupByLibrary.simpleMessage(
      "Mise à jour refusée : la source ne contient aucune entrée",
    ),
    "forkSourceTooLarge": MessageLookupByLibrary.simpleMessage(
      "La source dépasse 10 Mio",
    ),
    "forkSources": MessageLookupByLibrary.simpleMessage("Sources"),
    "forkSpeedDownloadUrl": MessageLookupByLibrary.simpleMessage(
      "URL de téléchargement (GET)",
    ),
    "forkSpeedFailed": MessageLookupByLibrary.simpleMessage("Échec du test"),
    "forkSpeedGbps": MessageLookupByLibrary.simpleMessage("Go/s"),
    "forkSpeedKbps": MessageLookupByLibrary.simpleMessage("Ko/s"),
    "forkSpeedMbps": MessageLookupByLibrary.simpleMessage("Mo/s"),
    "forkSpeedTest": MessageLookupByLibrary.simpleMessage("Tester la vitesse"),
    "forkSpeedTestAll": MessageLookupByLibrary.simpleMessage(
      "Tester la vitesse de tous les nœuds",
    ),
    "forkSpeedTestUrl": MessageLookupByLibrary.simpleMessage(
      "Service de test de débit",
    ),
    "forkSpeedThreshold": MessageLookupByLibrary.simpleMessage(
      "Seuil de débit",
    ),
    "forkSpeedUploadUrl": MessageLookupByLibrary.simpleMessage(
      "URL d’envoi (POST)",
    ),
    "forkStartAutoTune": MessageLookupByLibrary.simpleMessage(
      "Lancer le réglage automatique",
    ),
    "forkStartWithMihomo": MessageLookupByLibrary.simpleMessage(
      "Démarrer Zapret avec Mihomo",
    ),
    "forkStartZapret": MessageLookupByLibrary.simpleMessage("Démarrer Zapret"),
    "forkStarted": MessageLookupByLibrary.simpleMessage("Démarré"),
    "forkState": MessageLookupByLibrary.simpleMessage("État"),
    "forkStateZapret": MessageLookupByLibrary.simpleMessage("État"),
    "forkStderr": MessageLookupByLibrary.simpleMessage("Sortie stderr"),
    "forkStillRunning": MessageLookupByLibrary.simpleMessage(
      "Zapret fonctionne toujours",
    ),
    "forkStopPending": MessageLookupByLibrary.simpleMessage(
      "L’opération Zapret ne s’est pas terminée après l’arrêt",
    ),
    "forkStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Helper indisponible : arrêt de Zapret non confirmé",
    ),
    "forkStopWithMihomo": MessageLookupByLibrary.simpleMessage(
      "Zapret s’arrête également lorsque Mihomo s’arrête",
    ),
    "forkStopZapret": MessageLookupByLibrary.simpleMessage("Arrêter Zapret"),
    "forkStopped": MessageLookupByLibrary.simpleMessage("Arrêté"),
    "forkStoreFakeIp": MessageLookupByLibrary.simpleMessage(
      "Conserver les correspondances d’IP factices",
    ),
    "forkStoreFakeIpDesc": MessageLookupByLibrary.simpleMessage(
      "Conserver les correspondances d’IP factices entre les redémarrages",
    ),
    "forkStrategies": MessageLookupByLibrary.simpleMessage("Stratégies"),
    "forkStrategy": MessageLookupByLibrary.simpleMessage("Stratégie"),
    "forkStrategyLaunchFailed": MessageLookupByLibrary.simpleMessage(
      "La stratégie n’a pas démarré",
    ),
    "forkSuccess": MessageLookupByLibrary.simpleMessage("Réussi"),
    "forkSystemProxy": MessageLookupByLibrary.simpleMessage("Proxy système"),
    "forkTestFailed": MessageLookupByLibrary.simpleMessage("Test échoué"),
    "forkTestResult": MessageLookupByLibrary.simpleMessage("Résultat du test"),
    "forkThirtyDays": MessageLookupByLibrary.simpleMessage("30 jours"),
    "forkToday": MessageLookupByLibrary.simpleMessage("Aujourd\'hui"),
    "forkTooManyRedirects": MessageLookupByLibrary.simpleMessage(
      "Trop de redirections",
    ),
    "forkTrafficApplications": MessageLookupByLibrary.simpleMessage(
      "Applications",
    ),
    "forkTrafficHistoryTab": MessageLookupByLibrary.simpleMessage("Historique"),
    "forkTrafficLists": MessageLookupByLibrary.simpleMessage(
      "Listes de traitement du trafic",
    ),
    "forkTrafficOverview": MessageLookupByLibrary.simpleMessage("Aperçu"),
    "forkTrafficStatistics": MessageLookupByLibrary.simpleMessage(
      "Statistiques de trafic",
    ),
    "forkTrafficVolume": MessageLookupByLibrary.simpleMessage(
      "Volume de trafic",
    ),
    "forkTrialError": MessageLookupByLibrary.simpleMessage(
      "Erreur de lancement ou de test",
    ),
    "forkTunDnsModeDesc": MessageLookupByLibrary.simpleMessage(
      "Comment l’écoute TUN prend en charge le DNS",
    ),
    "forkTunEndpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "NAT indépendant du point final",
    ),
    "forkTunEndpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "Mappage NAT UDP indépendant du point final",
    ),
    "forkTunFailure": MessageLookupByLibrary.simpleMessage(
      "Le noyau signale une erreur TUN",
    ),
    "forkTunIcmpTimeout": MessageLookupByLibrary.simpleMessage(
      "Délai d’attente ICMP",
    ),
    "forkTunIcmpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Durant combien de temps le cœur attend une réponse ICMP",
    ),
    "forkTunInet6Address": MessageLookupByLibrary.simpleMessage(
      "Adresses IPv6 du TUN",
    ),
    "forkTunInet6AddressDesc": MessageLookupByLibrary.simpleMessage(
      "Adresses IPv6 de l’interface TUN",
    ),
    "forkTunLoopbackAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses loopback du TUN",
    ),
    "forkTunLoopbackAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Adresses loopback de l’interface TUN",
    ),
    "forkTunNoFailure": MessageLookupByLibrary.simpleMessage(
      "Aucune erreur TUN signalée par le noyau (pas un test du trafic)",
    ),
    "forkTunNotRequested": MessageLookupByLibrary.simpleMessage(
      "Non demandé / VPN désactivé",
    ),
    "forkTuneEarlyStop": MessageLookupByLibrary.simpleMessage(
      "Score de 6/6 obtenu ; test terminé en avance",
    ),
    "forkTuneInterrupted": MessageLookupByLibrary.simpleMessage(
      "Test interrompu ; résultats précédents conservés",
    ),
    "forkTuneModesHint": MessageLookupByLibrary.simpleMessage(
      "Très rapide, rapide ou complet · Mihomo DIRECT",
    ),
    "forkTuneRequirements": MessageLookupByLibrary.simpleMessage(
      "Un noyau Mihomo connecté et un catalogue de stratégies sont requis.",
    ),
    "forkTuneResults": MessageLookupByLibrary.simpleMessage(
      "Résultats du réglage automatique",
    ),
    "forkTuneSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’enregistrer les résultats des tests automatiques",
    ),
    "forkUnavailable": MessageLookupByLibrary.simpleMessage("Indisponible"),
    "forkUnconfirmed": MessageLookupByLibrary.simpleMessage("Non confirmé"),
    "forkUndefined": MessageLookupByLibrary.simpleMessage("Non définie"),
    "forkUnknownOther": MessageLookupByLibrary.simpleMessage("Inconnu / autre"),
    "forkUnknownSource": MessageLookupByLibrary.simpleMessage(
      "Source non confirmée",
    ),
    "forkUpdateChannel": MessageLookupByLibrary.simpleMessage("Canal de mises à jour"),
    "forkUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de mise à jour",
    ),
    "forkUpdateLists": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour les listes",
    ),
    "forkUpdateListsHint": MessageLookupByLibrary.simpleMessage(
      "Télécharger les listes actuelles en conservant les entrées locales",
    ),
    "forkUpdateNow": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour maintenant",
    ),
    "forkUseCache": MessageLookupByLibrary.simpleMessage(
      "Liste en cache ou intégrée utilisée",
    ),
    "forkUserFilesKept": MessageLookupByLibrary.simpleMessage(
      "Les fichiers utilisateur (*-user.txt) n’ont pas été écrasés.",
    ),
    "forkVerboseEngine": MessageLookupByLibrary.simpleMessage("Journal détaillé de Zapret"),
    "forkVeryFast": MessageLookupByLibrary.simpleMessage("Très rapide"),
    "forkVeryFastDesc": MessageLookupByLibrary.simpleMessage(
      "Présélection YouTube, 5 finalistes maximum, arrêt à 6/6",
    ),
    "forkViewAppliedHosts": MessageLookupByLibrary.simpleMessage(
      "Voir les Hosts appliqués",
    ),
    "forkViewAutoHosts": MessageLookupByLibrary.simpleMessage(
      "Voir les entrées automatiques",
    ),
    "forkWatchdogHint": MessageLookupByLibrary.simpleMessage(
      "Helper rétablit le processus, jusqu’à trois tentatives",
    ),
    "forkWinDivertFilters": MessageLookupByLibrary.simpleMessage(
      "Filtres WinDivert",
    ),
    "forkWindowMaterial": MessageLookupByLibrary.simpleMessage(
      "Matériau de la fenêtre",
    ),
    "forkWindowNativeMaterialNote": MessageLookupByLibrary.simpleMessage(
      "À 0 %, seul le matériau natif est visible. Windows en contrôle la couleur, le flou et le fond de repli.",
    ),
    "forkWindowOverlayOpacity": MessageLookupByLibrary.simpleMessage(
      "Opacité de la couche de fenêtre",
    ),
    "forkWindowParameters": MessageLookupByLibrary.simpleMessage(
      "Paramètres de la fenêtre",
    ),
    "forkWriteVerificationFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de vérifier le résultat de l’écriture",
    ),
    "forkYouTubeOptimization": MessageLookupByLibrary.simpleMessage(
      "Optimisation YouTube",
    ),
    "forkYoutubeListHint": MessageLookupByLibrary.simpleMessage(
      "Les CDN problématiques de la liste Zapret2 GUI sont redirigés vers 127.0.0.2",
    ),
    "forkZapretLists": MessageLookupByLibrary.simpleMessage("Listes Zapret"),
    "forkZapretLogs": MessageLookupByLibrary.simpleMessage("Journaux Zapret"),
    "forkZapretStrategies": MessageLookupByLibrary.simpleMessage(
      "Stratégies Zapret",
    ),
    "fr": MessageLookupByLibrary.simpleMessage("Français"),
    "fullSettingsUnlocked": MessageLookupByLibrary.simpleMessage(
      "Tous les réglages sont ouverts jusqu\'au redémarrage de l\'application",
    ),
    "general": MessageLookupByLibrary.simpleMessage("Général"),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m33,
    "geoUpdated": m34,
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Mode Geo à faible mémoire",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Aller"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Télécharger"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage(
      "Aller à la configuration des règles ajoutées",
    ),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Aller à la configuration du script",
    ),
    "grid": MessageLookupByLibrary.simpleMessage("Grille"),
    "groupCount": m35,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("groupes"),
    "groupTimeoutCount": m36,
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Mettre les modifications en cache ?",
    ),
    "hashByInUser": MessageLookupByLibrary.simpleMessage(
      "Hachage par utilisateur entrant",
    ),
    "healthCheck": MessageLookupByLibrary.simpleMessage("Contrôle d’état"),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "Service Helper indisponible ; le mode TUN ne peut pas être activé. Réinstallez FlClashX pour le rétablir.",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("Hex"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("Masquer de la liste"),
    "hideIp": MessageLookupByLibrary.simpleMessage("Masquer l’IP"),
    "hideIpDesc": MessageLookupByLibrary.simpleMessage(
      "Retire l’IP de sortie du tableau de bord et des vérifications de services.",
    ),
    "hidePassword": MessageLookupByLibrary.simpleMessage(
      "Masquer le mot de passe",
    ),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Masquer les proxys expirés",
    ),
    "hideTimeoutProxiesDesc": MessageLookupByLibrary.simpleMessage(
      "Ignorer les proxys dont le dernier test de délai a expiré",
    ),
    "hopInterval": MessageLookupByLibrary.simpleMessage("Intervalle de saut"),
    "host": MessageLookupByLibrary.simpleMessage("Hôte"),
    "hostname": MessageLookupByLibrary.simpleMessage("Nom d’hôte"),
    "hotkeyConflictWith": m37,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "Les raccourcis globaux fonctionnent même lorsque la fenêtre est masquée. Appuyez sur une action pour enregistrer sa combinaison de touches.",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Gestion des raccourcis",
    ),
    "hotkeyNeedsModifier": m38,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("Non défini"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "Non enregistré, il est peut-être pris par une autre app",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("heures"),
    "hoursAgo": m39,
    "hoursAgoShort": m40,
    "hoursShort": MessageLookupByLibrary.simpleMessage("h"),
    "hue": MessageLookupByLibrary.simpleMessage("Teinte"),
    "icon": MessageLookupByLibrary.simpleMessage("Icône"),
    "iconSets": MessageLookupByLibrary.simpleMessage("Jeux d’icônes"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "Aucun jeu d’icônes pour le moment. Ajoutez-en dans Ressources des profils personnalisés → Jeux d’icônes",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Style des icônes"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("Pleines"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("Masquées"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("Simples"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("URL de l’icône"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Ignorer l’optimisation de la batterie",
    ),
    "import": MessageLookupByLibrary.simpleMessage("Importer"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "Ce fichier n’est pas une configuration importable",
    ),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "L’importation remplace les groupes de proxys, les règles et les réglages actuels de ce profil",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage(
      "Importer depuis un fichier",
    ),
    "importUrl": MessageLookupByLibrary.simpleMessage(
      "Importer depuis une URL",
    ),
    "inbound": MessageLookupByLibrary.simpleMessage("Entrant"),
    "includeInterface": MessageLookupByLibrary.simpleMessage(
      "Interfaces incluses",
    ),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "Seul le trafic arrivant sur les interfaces incluses passe par TUN, et les interfaces exclues ne s’appliquent plus.",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage("ID utilisateur inclus"),
    "includeUidDesc": MessageLookupByLibrary.simpleMessage(
      "Seul le trafic des processus des ID utilisateur inclus passe par TUN.",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("N’expire jamais"),
    "init": MessageLookupByLibrary.simpleMessage("Initialisation"),
    "initFailed": MessageLookupByLibrary.simpleMessage("Échec du démarrage"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "FlClashX a rencontré une erreur au démarrage et ne peut pas continuer. Copiez les détails pour signaler le problème. Si cela se reproduit, effacer les données permet généralement de relancer l’app.",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("Initiateur"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("De"),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage(
      "Saisissez le nom du groupe de proxys",
    ),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez le contenu de la règle",
    ),
    "installedAppsPermissionDeniedMessage":
        MessageLookupByLibrary.simpleMessage(
          "L’autorisation de la liste des apps a été refusée ; les apps installées ne peuvent donc pas être listées. Veuillez l’accorder manuellement dans les réglages du système.",
        ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Ce système masque la liste des apps installées tant que l’autorisation n’est pas accordée. Accordez-la pour configurer le proxy par app.",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Autorisation de la liste des apps requise",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage(
      "Polices installées",
    ),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage(
      "Sélection intelligente",
    ),
    "interfaceName": MessageLookupByLibrary.simpleMessage("Nom de l’interface"),
    "interfaceNameDesc": MessageLookupByLibrary.simpleMessage(
      "Le nom de l’interface est l’interface réseau utilisée par les connexions sortantes.",
    ),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage(
      "Interface sortante",
    ),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("Aucune"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage(
      "Personnalisée",
    ),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage(
      "Suivre la configuration",
    ),
    "intranetIP": MessageLookupByLibrary.simpleMessage("IP du réseau local"),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez une plage d’IP au format CIDR, par exemple 192.168.0.0/16",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "Une marque DSCP ne peut pas dépasser 63",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez un domaine ou une adresse IP",
    ),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Jeu d’icônes non valide",
    ),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage(
      "Ce n’est ni un lien d’abonnement ni un lien de partage de proxy",
    ),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez une adresse et un port, par exemple 0.0.0.0:1053",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "Seuls tcp ou udp sont pris en charge",
    ),
    "invalidPolicy": m41,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez un port ou une plage, par exemple 443 ou 8000-9000",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "Ce code QR ne contient pas de lien de profil",
    ),
    "invalidProxy": m42,
    "invalidProxyProvider": m43,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez des nombres ou des plages tels que 80 ou 8000-9000, séparés par /",
    ),
    "invalidRuleSet": m44,
    "invalidSubRule": m45,
    "ipAddress": MessageLookupByLibrary.simpleMessage("Adresse IP"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("Antécédents d’abus"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("Indicateurs"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("Organisation"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de déterminer le type de l’IP",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("Bonne"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("Niveau"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("Normale"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage(
      "Vérifier à nouveau",
    ),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("À risque"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("Sources"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "IP sortante différente",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("Aucun type"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage(
      "Limite de débit atteinte",
    ),
    "ipType": MessageLookupByLibrary.simpleMessage("Type"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("Entreprise"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("Centre de données"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("Réseau mobile"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("Résidentielle"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("Version d’IP"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "Le trafic IPv6 n’est reçu que si IPv6 est activé.",
    ),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "Avec IPv6 activé, le VPN autorise le trafic IPv6 entrant.",
    ),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage(
      "Délai d’expiration IPv6 (ms)",
    ),
    "itemsCount": m46,
    "ja": MessageLookupByLibrary.simpleMessage("Japonais"),
    "justNow": MessageLookupByLibrary.simpleMessage("À l’instant"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage(
      "Inactivité keep-alive TCP",
    ),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Intervalle keep-alive TCP",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Clé"),
    "ko": MessageLookupByLibrary.simpleMessage("Coréen"),
    "label": MessageLookupByLibrary.simpleMessage("Libellé"),
    "language": MessageLookupByLibrary.simpleMessage("Langue"),
    "large": MessageLookupByLibrary.simpleMessage("Grande"),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("Dernière mise à jour"),
    "launchInterrupted": MessageLookupByLibrary.simpleMessage(
      "Démarrage inachevé",
    ),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "L’app s’est arrêtée de façon inattendue lors de son dernier démarrage. La configuration automatique a été ignorée pour ce lancement ; vous pouvez la démarrer manuellement pour réessayer.",
    ),
    "light": MessageLookupByLibrary.simpleMessage("Clair"),
    "lineIssueTip": m47,
    "lineWrap": MessageLookupByLibrary.simpleMessage("Retour à la ligne"),
    "link": MessageLookupByLibrary.simpleMessage("Lien"),
    "list": MessageLookupByLibrary.simpleMessage("Liste"),
    "listen": MessageLookupByLibrary.simpleMessage("Écoute"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage(
      "Marque de routage d’écoute",
    ),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "La marque de routage d’écoute ne fonctionne que sous Linux.",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage(
      "Connexions en direct",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Chargement…"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localImage": MessageLookupByLibrary.simpleMessage("Image locale"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "Autorisation du réseau local refusée : la pile gvisor est utilisée, le LAN est inaccessible.",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("Proxys locaux"),
    "locationPermission": MessageLookupByLibrary.simpleMessage(
      "Autorisation de localisation",
    ),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "L’autorisation de localisation a été refusée ; le nom du Wi-Fi actuel ne peut donc pas être lu. Veuillez l’activer manuellement dans les réglages du système.",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Le système exige l’autorisation de localisation pour lire le nom du Wi-Fi. Sur Android, choisissez « Toujours autoriser », sinon le nom du Wi-Fi ne peut pas être lu lorsque l’app est en arrière-plan.",
    ),
    "locationPermissionGuide": m48,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Autorisation de localisation requise",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("Niveau du journal du noyau"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("Si vous désactivez le journal du noyau, l’entrée du journal est masquée."),
    "logs": MessageLookupByLibrary.simpleMessage("Journaux"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Journaux et diagnostic",
    ),
    "logsTest": MessageLookupByLibrary.simpleMessage("Test des journaux"),
    "loopback": MessageLookupByLibrary.simpleMessage(
      "Exemption de bouclage UWP",
    ),
    "managedByProvider": MessageLookupByLibrary.simpleMessage(
      "Géré par votre fournisseur",
    ),
    "managedByProviderTip": MessageLookupByLibrary.simpleMessage(
      "Cette valeur vient de votre abonnement. Si vous la changez vous-même, les mises à jour de l’abonnement ne la toucheront plus. Clic droit ou appui long sur la ligne pour la rendre au fournisseur.",
    ),
    "managedByYou": MessageLookupByLibrary.simpleMessage("Géré par vous"),
    "managedSettingsHint": MessageLookupByLibrary.simpleMessage(
      "Les réglages grisés avec un cadenas fermé sont définis par votre abonnement. Touchez-en un pour le modifier vous-même.",
    ),
    "managedSettingsOwnedHint": MessageLookupByLibrary.simpleMessage(
      "Un cadenas ouvert marque les réglages que vous avez repris ; faites un clic droit ou un appui long sur l’un d’eux pour le rendre au fournisseur.",
    ),
    "matchCase": MessageLookupByLibrary.simpleMessage("Respecter la casse"),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage(
      "Faire correspondre l’IP source",
    ),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage("Échecs maximum"),
    "maxLengthTip": m49,
    "maximize": MessageLookupByLibrary.simpleMessage("Agrandir"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage(
      "Mémoire résidente",
    ),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage("App et partagée"),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage("Tas inactif"),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage("Tas utilisé"),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "Le cœur n’est pas en cours d’exécution",
    ),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage(
      "Surcharge du runtime",
    ),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage(
      "Piles de goroutines",
    ),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "Estimation d’après la mémoire résidente du processus ; elle peut différer de ce qu’indique le système.",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "Le cœur s’exécute dans le processus de l’app. Sa part est estimée à partir des statistiques du runtime, et le reste compte comme mémoire de l’app et partagée.",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Infos mémoire"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Mémoire utilisée par l’app et le cœur",
    ),
    "memoryReleased": MessageLookupByLibrary.simpleMessage("Mémoire libérée"),
    "memoryReleasedSize": m50,
    "menuBarMode": MessageLookupByLibrary.simpleMessage(
      "Épingler à la barre de menus",
    ),
    "menuBarModeDesc": MessageLookupByLibrary.simpleMessage(
      "L\'app vit dans la barre de menus : la fenêtre s\'ouvre en popover depuis son icône, sans icône dans le Dock. Le bouton zoom l\'épingle aussi.",
    ),
    "messageTest": MessageLookupByLibrary.simpleMessage("Test de message"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "Ceci est un message.",
    ),
    "minimize": MessageLookupByLibrary.simpleMessage("Réduire"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Réduire à la fermeture",
    ),
    "minutes": MessageLookupByLibrary.simpleMessage("minutes"),
    "minutesAgo": m51,
    "minutesAgoShort": m52,
    "minutesShort": MessageLookupByLibrary.simpleMessage("min"),
    "mixedPort": MessageLookupByLibrary.simpleMessage("Port mixte"),
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage("Icône monochrome"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m53,
    "monthsAgoShort": m54,
    "more": MessageLookupByLibrary.simpleMessage("Plus"),
    "name": MessageLookupByLibrary.simpleMessage("Nom"),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage(
      "Barre inférieure",
    ),
    "network": MessageLookupByLibrary.simpleMessage("Réseau"),
    "networkAccessDeniedError": m55,
    "networkBadResponseError": m56,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage(
      "La requête a été annulée",
    ),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "Impossible de se connecter au serveur. Vérifiez votre connexion réseau ou vos réglages de proxy",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "Impossible de résoudre l’adresse du serveur. Vérifiez que l’URL est correcte et que le DNS fonctionne",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("Nom du réseau"),
    "networkNotFoundError": m57,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Trop de requêtes (HTTP 429). Patientez un instant puis réessayez",
    ),
    "networkRequestFailed": m58,
    "networkSecret": MessageLookupByLibrary.simpleMessage("Secret du réseau"),
    "networkServerError": m59,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Débit réseau"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage(
      "Prise en charge du trafic",
    ),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "La requête a expiré. Vérifiez votre réseau ou votre proxy, puis réessayez",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "Échec de la connexion sécurisée. Le certificat du serveur est peut-être invalide, ou la connexion est interceptée",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Type de réseau"),
    "newProxyChain": MessageLookupByLibrary.simpleMessage("Nouvelle chaîne"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("Résultat suivant"),
    "no": MessageLookupByLibrary.simpleMessage("Non"),
    "noData": MessageLookupByLibrary.simpleMessage("Aucune donnée"),
    "noInfo": MessageLookupByLibrary.simpleMessage("Aucune information"),
    "noLogsToday": MessageLookupByLibrary.simpleMessage(
      "Aucun journal pour aujourd\'hui",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Aucun réseau"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("Apps sans réseau"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage(
      "Ne pas résoudre le nom d’hôte",
    ),
    "noSearchResults": MessageLookupByLibrary.simpleMessage("Aucun résultat"),
    "nodes": MessageLookupByLibrary.simpleMessage("Nœuds"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage(
      "Cette ressource externe n’est pas un fichier texte",
    ),
    "none": MessageLookupByLibrary.simpleMessage("Aucun"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Le groupe de proxys actuel n’est pas sélectionnable",
    ),
    "ntpInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de synchronisation (minutes)",
    ),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "NTP récupère l’heure auprès d’un serveur NTP au lieu de l’horloge système.",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Ajoutez un profil pour commencer",
    ),
    "nullTip": m60,
    "numberRangeTip": m61,
    "numberTip": m62,
    "obfs": MessageLookupByLibrary.simpleMessage("Obfuscation"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("Hôte d’obfuscation"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("Mode d’obfuscation"),
    "obfsParam": MessageLookupByLibrary.simpleMessage(
      "Paramètre d’obfuscation",
    ),
    "obfsPassword": MessageLookupByLibrary.simpleMessage(
      "Mot de passe d’obfuscation",
    ),
    "onDemand": MessageLookupByLibrary.simpleMessage("À la demande"),
    "onDemandDesc": MessageLookupByLibrary.simpleMessage(
      "À la demande met le proxy en pause sur les Wi-Fi exclus.",
    ),
    "oneline": MessageLookupByLibrary.simpleMessage("Une ligne"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Ne compter que le trafic proxy",
    ),
    "openLogsFolder": MessageLookupByLibrary.simpleMessage(
      "Ouvrir le dossier des journaux",
    ),
    "openVpnSettings": MessageLookupByLibrary.simpleMessage(
      "Ouvrir les paramètres VPN",
    ),
    "optional": MessageLookupByLibrary.simpleMessage("Facultatif"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "originalRepository": MessageLookupByLibrary.simpleMessage(
      "Dépôt d’origine",
    ),
    "other": MessageLookupByLibrary.simpleMessage("Autre"),
    "outbound": MessageLookupByLibrary.simpleMessage("Sortant"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("Sortie"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("IP sortante"),
    "outboundLocation": MessageLookupByLibrary.simpleMessage(
      "Emplacement de sortie",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Mode sortant"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Remplacer la destination",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "Remplacer la destination se connecte au domaine détecté plutôt qu’à l’adresse d’origine.",
    ),
    "overrideEntries": MessageLookupByLibrary.simpleMessage(
      "Entrées de remplacement",
    ),
    "parsePureIp": MessageLookupByLibrary.simpleMessage(
      "Analyser les IP seules",
    ),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Analyser les IP seules inspecte les connexions qui ne portent qu’une adresse IP.",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Mot de passe"),
    "paste": MessageLookupByLibrary.simpleMessage("Coller"),
    "peers": MessageLookupByLibrary.simpleMessage("Pairs"),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Choisir dans l’album",
    ),
    "pinWindow": MessageLookupByLibrary.simpleMessage("Épingler la fenêtre"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir un nom de script",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Veuillez importer un code QR valide",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("Plugin"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage(
      "Chiffrement du plugin",
    ),
    "pluginHost": MessageLookupByLibrary.simpleMessage("Hôte du plugin"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("Mode du plugin"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage(
      "Mot de passe du plugin",
    ),
    "pluginPath": MessageLookupByLibrary.simpleMessage("Chemin du plugin"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage(
      "Nom d’utilisateur du plugin",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir un autre port",
    ),
    "portHopping": MessageLookupByLibrary.simpleMessage("Saut de port"),
    "portTip": m63,
    "portValue": m64,
    "ports": MessageLookupByLibrary.simpleMessage("Ports"),
    "preChannelTip": MessageLookupByLibrary.simpleMessage(
      "Cette préversion est une application à part. Ajoutez de nouveau vos abonnements par lien ou importez des fichiers de profil individuels.",
    ),
    "preChannelTipTitle": MessageLookupByLibrary.simpleMessage("FlClashX Pre"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("Clé prépartagée"),
    "preferred": MessageLookupByLibrary.simpleMessage("Préféré"),
    "prerequisites": MessageLookupByLibrary.simpleMessage("Prérequis"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "Appuyez sur une combinaison de touches",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Aperçu"),
    "previousMatch": MessageLookupByLibrary.simpleMessage("Résultat précédent"),
    "privateKey": MessageLookupByLibrary.simpleMessage("Clé privée"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage(
      "Phrase secrète de la clé privée",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Processus"),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileAddedTip": m65,
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez saisir un intervalle valide",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez saisir l’intervalle de mise à jour automatique",
        ),
    "profileDaysFigure": m66,
    "profileDetails": MessageLookupByLibrary.simpleMessage("Détails"),
    "profileExpired": MessageLookupByLibrary.simpleMessage("Expirée"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Le profil a été modifié. Désactiver la mise à jour automatique ?",
    ),
    "profileHoursFigure": m67,
    "profileLeftOfTotal": m68,
    "profileMinutesFigure": m69,
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le nom du profil",
    ),
    "profileNoExpiry": MessageLookupByLibrary.simpleMessage("Sans expiration"),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "S’applique uniquement à ce profil ; tout ce qui n’est pas ajouté utilise la valeur par défaut.",
    ),
    "profileTrafficUnlimited": MessageLookupByLibrary.simpleMessage("Illimité"),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "S’applique uniquement à ce profil et prime sur les entrées de remplacement TUN des réglages réseau.",
    ),
    "profileTypeCustom": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "profileTypeFile": MessageLookupByLibrary.simpleMessage("Fichier"),
    "profileTypeSubscription": MessageLookupByLibrary.simpleMessage(
      "Abonnement",
    ),
    "profileUntil": m70,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir une URL de profil valide",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir l’URL du profil",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profils"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Trier les profils"),
    "project": MessageLookupByLibrary.simpleMessage("Projet"),
    "protocol": MessageLookupByLibrary.simpleMessage("Protocole"),
    "protocolParam": MessageLookupByLibrary.simpleMessage(
      "Paramètre du protocole",
    ),
    "protocolVersion": MessageLookupByLibrary.simpleMessage(
      "Version du protocole",
    ),
    "providerInUse": m71,
    "providerReplacedTip": MessageLookupByLibrary.simpleMessage(
      "Ce fournisseur a été remplacé pendant que vous le modifiiez. Rouvrez-le pour modifier l’actuel.",
    ),
    "providerUrlTip": MessageLookupByLibrary.simpleMessage(
      "Seuls les fournisseurs distants sont pris en charge",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("Ressources externes"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxys"),
    "proxiesCount": m72,
    "proxiesProfileLabel": m73,
    "proxiesRemovedTip": m74,
    "proxiesReplacedTip": m75,
    "proxyChain": MessageLookupByLibrary.simpleMessage("Chaîne"),
    "proxyChainDevice": MessageLookupByLibrary.simpleMessage("Appareil"),
    "proxyChainEntry": MessageLookupByLibrary.simpleMessage("Entrée"),
    "proxyChainExit": MessageLookupByLibrary.simpleMessage("Sortie"),
    "proxyChainHopsDesc": MessageLookupByLibrary.simpleMessage(
      "L’appareil se connecte à l’entrée, et le trafic sort vers Internet par la sortie.",
    ),
    "proxyChainIncomplete": MessageLookupByLibrary.simpleMessage(
      "Nommez la chaîne et choisissez chaque saut",
    ),
    "proxyChainInternet": MessageLookupByLibrary.simpleMessage("Internet"),
    "proxyChainIsMatchTarget": m76,
    "proxyChainIsRuleTarget": m77,
    "proxyChainMiddle": MessageLookupByLibrary.simpleMessage("Relais"),
    "proxyChainMissingHop": m78,
    "proxyChainNameTaken": m79,
    "proxyChainProviderHop": m80,
    "proxyChainRepeatedHop": MessageLookupByLibrary.simpleMessage(
      "Le même saut est choisi deux fois",
    ),
    "proxyChainUnchainableHop": m81,
    "proxyChainUnreadableFilter": m82,
    "proxyChains": MessageLookupByLibrary.simpleMessage("Chaîne de proxys"),
    "proxyChainsDesc": MessageLookupByLibrary.simpleMessage(
      "Le trafic passe par les sauts dans l’ordre et les sites ne voient que la sortie. Les chaînes restent sur cet appareil.",
    ),
    "proxyChainsTitle": MessageLookupByLibrary.simpleMessage(
      "Chaînes de proxys",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Groupe de proxys"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "Le groupe de proxys est vide",
    ),
    "proxyGroupInUse": m83,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "Les groupes s’affichent ici une fois le cœur démarré",
    ),
    "proxyGroupsCount": m84,
    "proxyProviders": MessageLookupByLibrary.simpleMessage(
      "Fournisseurs de proxys",
    ),
    "proxyType": MessageLookupByLibrary.simpleMessage("Type de proxy"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Nettoyer le cache"),
    "publicKey": MessageLookupByLibrary.simpleMessage("Clé publique"),
    "pullToTestDelay": MessageLookupByLibrary.simpleMessage(
      "Tirez pour tester la latence",
    ),
    "pullToUpdateSubscription": MessageLookupByLibrary.simpleMessage(
      "Tirez pour mettre à jour l’abonnement",
    ),
    "pureBlack": MessageLookupByLibrary.simpleMessage("Noir pur"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Mode noir pur"),
    "qrcode": MessageLookupByLibrary.simpleMessage("Code QR"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scannez un code QR pour obtenir un profil",
    ),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "Ce lien est trop long pour un code QR. Utilisez Copier le lien.",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("Actions rapides"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("Modification rapide"),
    "recentRequests": MessageLookupByLibrary.simpleMessage("Requêtes récentes"),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("Suggestions"),
    "recordType": MessageLookupByLibrary.simpleMessage("Type d’enregistrement"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Port Redir"),
    "redo": MessageLookupByLibrary.simpleMessage("Rétablir"),
    "regex": MessageLookupByLibrary.simpleMessage("Regex"),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("Libérer la mémoire"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la libération de la mémoire",
    ),
    "releaseToTestDelay": MessageLookupByLibrary.simpleMessage(
      "Relâchez pour tester la latence",
    ),
    "releaseToUpdateSubscription": MessageLookupByLibrary.simpleMessage(
      "Relâchez pour mettre à jour l’abonnement",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Distant"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Destination distante",
    ),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage(
      "Résolution DNS distante",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Retirer"),
    "rename": MessageLookupByLibrary.simpleMessage("Renommer"),
    "renew": MessageLookupByLibrary.simpleMessage("Renouveler"),
    "replace": MessageLookupByLibrary.simpleMessage("Remplacer"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Tout remplacer"),
    "request": MessageLookupByLibrary.simpleMessage("Requête"),
    "requestHeaders": MessageLookupByLibrary.simpleMessage(
      "En-têtes de requête",
    ),
    "requests": MessageLookupByLibrary.simpleMessage("Requêtes"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage(
      "Requêtes et mises à jour",
    ),
    "required": MessageLookupByLibrary.simpleMessage("Obligatoire"),
    "reset": MessageLookupByLibrary.simpleMessage("Réinitialiser"),
    "resetApp": MessageLookupByLibrary.simpleMessage(
      "Réinitialiser l’application",
    ),
    "resetAppTip": MessageLookupByLibrary.simpleMessage(
      "Tous les profils, les réglages et le dossier de travail de l’application seront supprimés, puis l’application se fermera. Continuer ?",
    ),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "Cette page contient des modifications. Voulez-vous vraiment réinitialiser ?",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment réinitialiser ?",
    ),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de mise à jour automatique",
    ),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "L’intervalle de mise à jour automatique doit être supérieur à 0",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Ressources"),
    "respectRules": MessageLookupByLibrary.simpleMessage(
      "Respecter les règles",
    ),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Respecter les règles fait passer les connexions DNS selon les règles et nécessite un Proxy Server Nameserver.",
    ),
    "responseCode": MessageLookupByLibrary.simpleMessage("Code de réponse"),
    "restart": MessageLookupByLibrary.simpleMessage("Redémarrer"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment redémarrer le cœur ?",
    ),
    "result": MessageLookupByLibrary.simpleMessage("Résultat"),
    "retry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "returnAllToProvider": MessageLookupByLibrary.simpleMessage(
      "Rendre les réglages au fournisseur",
    ),
    "returnAllToProviderTip": MessageLookupByLibrary.simpleMessage(
      "Tous les réglages que vous avez changés vous-même suivront de nouveau l’abonnement.",
    ),
    "returnToProvider": MessageLookupByLibrary.simpleMessage(
      "Rendre au fournisseur",
    ),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Adresses de route"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses de route exclues",
    ),
    "routingMark": MessageLookupByLibrary.simpleMessage("Marque de routage"),
    "ru": MessageLookupByLibrary.simpleMessage("Russe"),
    "rule": MessageLookupByLibrary.simpleMessage("Règle"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage(
      "Règle logique ET",
    ),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au domaine complet",
    ),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à un mot-clé de domaine",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une regex de domaine",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à un suffixe de domaine",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Correspondance par caractères génériques ; seuls * et ? sont pris en charge",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à la marque DSCP (entrant UDP tproxy uniquement)",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à la plage de ports de destination",
    ),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au code pays de l’IP",
    ),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond aux domaines de Geosite",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom entrant",
    ),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au port entrant",
    ),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au type entrant",
    ),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom d’utilisateur entrant ; séparez plusieurs noms par /",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à l’ASN de l’IP",
    ),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage d’adresses IP ; IP-CIDR6 n’est qu’un alias",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage d’adresses IP",
    ),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage de suffixes d’IP",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à toutes les requêtes, sans condition",
    ),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à TCP ou UDP",
    ),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage(
      "Règle logique NON",
    ),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage(
      "Règle logique OU",
    ),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom du processus ; correspond au nom du paquet sur Android",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par regex au nom du processus ; correspond au nom du paquet sur Android",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par caractères génériques au nom du processus ; seuls * et ? sont pris en charge",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au chemin complet du processus",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par regex au chemin du processus",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par caractères génériques au chemin du processus ; seuls * et ? sont pris en charge",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom de rematch ; séparez plusieurs noms par /",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "Référence un jeu de règles ; nécessite rule-providers",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au code pays de l’IP source",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à l’ASN de l’IP source",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage d’adresses IP source",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage de suffixes d’IP source",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à la plage de ports source",
    ),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond vers une sous-règle ; attention aux parenthèses",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à l’ID d’utilisateur Linux",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("La règle est vide"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "Les règles doivent former une liste YAML avec une règle par élément, par exemple - DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent en direct",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "Bloquer DNS over TLS",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage(
      "Bloquer le bouclage du proxy",
    ),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage("Bloquer QUIC"),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage("Bloquer STUN"),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage(
      "LAN en direct",
    ),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple et Microsoft en direct",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage(
      "Fournisseurs de règles",
    ),
    "ruleSet": MessageLookupByLibrary.simpleMessage("Jeu de règles"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage(
      "Le jeu de règles ne contient aucune entrée exploitable",
    ),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage(
      "Ce fichier mrs est illisible",
    ),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "Le jeu de règles mélange des domaines et des plages d’IP : son type est indéterminable",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Cible de la règle"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "La règle doit commencer par un type pris en charge, par exemple DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("Règles"),
    "rulesCount": m85,
    "runtimeConfig": MessageLookupByLibrary.simpleMessage(
      "Configuration d’exécution",
    ),
    "safeModeAppTitle": m86,
    "saturation": MessageLookupByLibrary.simpleMessage("Saturation"),
    "save": MessageLookupByLibrary.simpleMessage("Enregistrer"),
    "saveChanges": MessageLookupByLibrary.simpleMessage(
      "Enregistrer les modifications ?",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptModeDesc": MessageLookupByLibrary.simpleMessage(
      "Mode script : réécrit tout le profil avec un script d’extension",
    ),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage(
      "Défiler jusqu’à la sélection",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Rechercher"),
    "seconds": MessageLookupByLibrary.simpleMessage("secondes"),
    "secondsCount": m87,
    "secretKey": MessageLookupByLibrary.simpleMessage("Clé"),
    "sectionsInEffect": m88,
    "select": MessageLookupByLibrary.simpleMessage("Sélectionner"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Tout sélectionner"),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner un jeu de règles",
    ),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner une stratégie de répartition",
    ),
    "send": MessageLookupByLibrary.simpleMessage("Envoyer"),
    "sendDeviceHeaders": MessageLookupByLibrary.simpleMessage(
      "Envoyer le HWID",
    ),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage(
      "Envoyer depuis le téléphone",
    ),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Importer le lien envoyé depuis le téléphone ?",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "Cet appareil n\'est connecté à aucun réseau local",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "Lien d\'abonnement ou lien de partage de proxy",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "Envoyé. Confirmez l\'importation sur l\'autre appareil.",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "Envoyer un lien à FlClashX",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Pour recevoir un lien depuis le téléphone, FlClashX a besoin de l\'autorisation Appareils à proximité, qui lui donne accès au réseau local. Activez-la dans les paramètres de l\'application.",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "Scannez le code avec l\'appareil photo du téléphone, puis collez le lien dans la page qui s\'ouvre. Les deux appareils doivent être sur le même réseau. Si la page ne s\'ouvre pas sous Android 17 ou plus récent, accordez au navigateur du téléphone l\'autorisation Appareils à proximité.",
    ),
    "server": MessageLookupByLibrary.simpleMessage("Serveur"),
    "serviceAbnormalCount": m89,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage(
      "Tout est disponible",
    ),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("Disponible"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("Bloqué"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("Tout vérifier"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage(
      "Bientôt disponible",
    ),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage(
      "FAI non autorisé",
    ),
    "serviceFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la vérification",
    ),
    "serviceManage": MessageLookupByLibrary.simpleMessage("Gérer les services"),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage(
      "Contenus originaux uniquement",
    ),
    "servicePending": MessageLookupByLibrary.simpleMessage("Non vérifié"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage(
      "Accès restreint",
    ),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage(
      "Affiché sur le tableau de bord",
    ),
    "serviceStatus": MessageLookupByLibrary.simpleMessage("État des services"),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("Indisponible"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage(
      "Région non prise en charge",
    ),
    "settingEntries": MessageLookupByLibrary.simpleMessage("réglages"),
    "settings": MessageLookupByLibrary.simpleMessage("Paramètres"),
    "settingsCount": m90,
    "shareLinkUnreadable": m91,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage(
      "Aucun proxy n’a pu être lu dans les liens",
    ),
    "shareLogs": MessageLookupByLibrary.simpleMessage("Partager les journaux"),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "Scannez avec FlClashX sur un autre appareil pour importer ce profil.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Afficher"),
    "showLess": MessageLookupByLibrary.simpleMessage("Réduire"),
    "showMore": MessageLookupByLibrary.simpleMessage("Développer"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "Bouton Arrêter dans la notification",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage(
      "Afficher le mot de passe",
    ),
    "silentLaunch": MessageLookupByLibrary.simpleMessage(
      "Lancement silencieux",
    ),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Le lancement silencieux démarre l’app sans afficher la fenêtre.",
    ),
    "singleAdd": MessageLookupByLibrary.simpleMessage("Ajout unique"),
    "singleImport": MessageLookupByLibrary.simpleMessage("Importation unique"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "Saisissez un seul lien ici ; pour en modifier plusieurs, utilisez la modification rapide de la liste",
    ),
    "singleValueTip": m92,
    "size": MessageLookupByLibrary.simpleMessage("Taille des cartes"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Ignorer la vérification du certificat",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Domaines ignorés"),
    "skipDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Un domaine détecté figurant dans la liste des domaines ignorés n’est pas utilisé.",
    ),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses de destination ignorées",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses sources ignorées",
    ),
    "slide": MessageLookupByLibrary.simpleMessage("Glissement"),
    "sliders": MessageLookupByLibrary.simpleMessage("Curseurs"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("Protocoles"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Le sniffer lit le domaine dans le trafic TLS, HTTP et QUIC afin que les règles puissent le reconnaître.",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Port SOCKS"),
    "softStyle": MessageLookupByLibrary.simpleMessage("Doux"),
    "sort": MessageLookupByLibrary.simpleMessage("Trier"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Proxy spécial"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Règles spéciales"),
    "spectrum": MessageLookupByLibrary.simpleMessage("Spectre"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage(
      "Statistiques de débit",
    ),
    "splitStrategy": MessageLookupByLibrary.simpleMessage(
      "Stratégie de répartition",
    ),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage(
      "La stratégie de répartition ne peut pas être vide",
    ),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("Les SSID sont vides"),
    "stableImportRetry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "stableImportSkip": MessageLookupByLibrary.simpleMessage(
      "Continuer sans eux",
    ),
    "stableImportTip": MessageLookupByLibrary.simpleMessage(
      "FlClashX Pre n\'a pas encore pu reprendre les profils et réglages de FlClashX. Si FlClashX est ouvert, quittez-le et réessayez.",
    ),
    "stableImportTitle": MessageLookupByLibrary.simpleMessage(
      "Récupérer vos profils FlClashX",
    ),
    "stackMode": MessageLookupByLibrary.simpleMessage("Mode de pile"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("Trace de pile"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "standardModeDesc": MessageLookupByLibrary.simpleMessage(
      "Mode standard : ajoute des règles par-dessus le profil",
    ),
    "start": MessageLookupByLibrary.simpleMessage("Démarrer"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage("Partir de zéro"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Démarrage du VPN…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage(
      "Démarrage et arrière-plan",
    ),
    "status": MessageLookupByLibrary.simpleMessage("État"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Si DNS est désactivé, le DNS du système est utilisé.",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Arrêter"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Arrêt du VPN…"),
    "strategy": MessageLookupByLibrary.simpleMessage("Stratégie"),
    "strictRoute": MessageLookupByLibrary.simpleMessage("Route stricte"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "La route stricte empêche le trafic tel que le DNS de contourner TUN et, avec IPv6 désactivé, bloque les connexions IPv6 de cet appareil.",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "submit": MessageLookupByLibrary.simpleMessage("Valider"),
    "subscriptionExpired": MessageLookupByLibrary.simpleMessage(
      "Votre abonnement a expiré",
    ),
    "subscriptionExpiresInDays": m93,
    "subscriptionExpiresSoon": MessageLookupByLibrary.simpleMessage(
      "L’abonnement expire bientôt",
    ),
    "subscriptionExpiresToday": MessageLookupByLibrary.simpleMessage(
      "Votre abonnement expire aujourd’hui",
    ),
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "Infos d’abonnement",
    ),
    "subscriptionUpdated": MessageLookupByLibrary.simpleMessage(
      "Abonnement mis à jour",
    ),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Saisissez votre mot de passe pour sudo",
    ),
    "support": MessageLookupByLibrary.simpleMessage("Assistance"),
    "suspended": MessageLookupByLibrary.simpleMessage("Suspendu…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Changer de profil"),
    "sync": MessageLookupByLibrary.simpleMessage("Synchroniser"),
    "system": MessageLookupByLibrary.simpleMessage("Système"),
    "systemApp": MessageLookupByLibrary.simpleMessage("Apps système"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Proxy système"),
    "tab": MessageLookupByLibrary.simpleMessage("Onglet"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage(
      "Animation des onglets",
    ),
    "takeOver": MessageLookupByLibrary.simpleMessage("Modifier"),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage(
      "Appuyez sur l’icône pour réessayer",
    ),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage(
      "Appuyez pour autoriser",
    ),
    "target": MessageLookupByLibrary.simpleMessage("Cible"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP simultané"),
    "testGroupServers": MessageLookupByLibrary.simpleMessage("Tester les membres du groupe"),
    "testInterval": MessageLookupByLibrary.simpleMessage("Intervalle de test"),
    "testUrl": MessageLookupByLibrary.simpleMessage("URL de test"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage(
      "Tester à l’utilisation",
    ),
    "textScale": MessageLookupByLibrary.simpleMessage("Taille du texte"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage(
      "Le texte de l’app ressemblera à ceci",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Thème"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Couleur du thème"),
    "themeMode": MessageLookupByLibrary.simpleMessage("Apparence"),
    "time": MessageLookupByLibrary.simpleMessage("Heure"),
    "timeout": MessageLookupByLibrary.simpleMessage("Expiré"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("Teinté"),
    "tip": MessageLookupByLibrary.simpleMessage("Astuce"),
    "toggle": MessageLookupByLibrary.simpleMessage("Basculer"),
    "tolerance": MessageLookupByLibrary.simpleMessage("Tolérance"),
    "tools": MessageLookupByLibrary.simpleMessage("Paramètres"),
    "torch": MessageLookupByLibrary.simpleMessage("Lampe torche"),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("Reçu"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Trafic total"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("Envoyé"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Port TProxy"),
    "traffic": MessageLookupByLibrary.simpleMessage("Trafic"),
    "trafficPeak": m94,
    "trafficTotal": m95,
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Trafic utilisé"),
    "transport": MessageLookupByLibrary.simpleMessage("Transport"),
    "transportHeaders": m96,
    "tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "TUN n’a pas pu être autorisé et a donc été désactivé.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "TUN ne fonctionne qu’en mode administrateur.",
    ),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Les entrées ajoutées ici remplacent les réglages TUN de tous les profils ; tout ce qui n’est pas ajouté garde le réglage du profil. Les entrées qu’un profil personnalisé ajoute lui-même priment.",
    ),
    "tunStartFailed": MessageLookupByLibrary.simpleMessage(
      "TUN n’a pas pu démarrer et a donc été désactivé.",
    ),
    "tunnelRtt": MessageLookupByLibrary.simpleMessage("RTT du tunnel"),
    "tunnelRttDesc": MessageLookupByLibrary.simpleMessage(
      "Mesure la latence jusqu'au serveur de débit via le tunnel au lieu du test par nœud.",
    ),
    "turnOff": MessageLookupByLibrary.simpleMessage("Désactiver"),
    "turnOn": MessageLookupByLibrary.simpleMessage("Activer"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage("Mode de relais UDP"),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("Délai UDP"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Le délai UDP est en secondes et ne fonctionne qu’avec les piles gvisor, system et mixed.",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("Ultra"),
    "undo": MessageLookupByLibrary.simpleMessage("Annuler"),
    "unfoldAllGroups": MessageLookupByLibrary.simpleMessage(
      "Déplier tous les groupes",
    ),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Délai unifié"),
    "unknown": MessageLookupByLibrary.simpleMessage("Inconnu"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Erreur réseau inconnue",
    ),
    "unmaximize": MessageLookupByLibrary.simpleMessage("Restaurer"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Sans nom"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage(
      "Désépingler la fenêtre",
    ),
    "update": MessageLookupByLibrary.simpleMessage("Mettre à jour"),
    "updateErrorBusy": MessageLookupByLibrary.simpleMessage(
      "Attendez que la connexion ait fini de démarrer ou de s\'arrêter.",
    ),
    "updateErrorChecksum": MessageLookupByLibrary.simpleMessage(
      "Le téléchargement ne correspond pas à la somme de contrôle de la version et a été supprimé.",
    ),
    "updateErrorIdentity": MessageLookupByLibrary.simpleMessage(
      "Le téléchargement n\'est pas signé comme cette app et a été supprimé.",
    ),
    "updateErrorIncomplete": MessageLookupByLibrary.simpleMessage(
      "Le téléchargement s\'est interrompu.",
    ),
    "updateErrorInstall": MessageLookupByLibrary.simpleMessage(
      "La mise à jour n\'a pas pu être installée.",
    ),
    "updateErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Le téléchargement a échoué. Vérifiez la connexion et réessayez.",
    ),
    "updateErrorNoAsset": MessageLookupByLibrary.simpleMessage(
      "Cette version n\'a pas de build pour cet appareil.",
    ),
    "updateErrorNoChecksum": MessageLookupByLibrary.simpleMessage(
      "Cette version ne publie pas de somme de contrôle, le téléchargement ne peut donc pas être vérifié.",
    ),
    "updateErrorNotNewer": MessageLookupByLibrary.simpleMessage(
      "Le téléchargement n\'est pas plus récent que cette app.",
    ),
    "updateErrorPermission": MessageLookupByLibrary.simpleMessage(
      "Autorisez l\'installation d\'apps depuis cette source, puis touchez à nouveau Installer.",
    ),
    "updateErrorSafeMode": MessageLookupByLibrary.simpleMessage(
      "Le mode sans échec n\'installe pas les mises à jour.",
    ),
    "updateErrorTooLarge": MessageLookupByLibrary.simpleMessage(
      "Le téléchargement est plus gros que ce qu\'annonce la version.",
    ),
    "updateErrorUntrustedHost": MessageLookupByLibrary.simpleMessage(
      "Le téléchargement a été redirigé vers une adresse hors de GitHub.",
    ),
    "updateExiting": MessageLookupByLibrary.simpleMessage(
      "Fermeture pour terminer la mise à jour…",
    ),
    "updateHandedOff": MessageLookupByLibrary.simpleMessage(
      "Terminez la mise à jour dans le programme d\'installation ouvert.",
    ),
    "updateHide": MessageLookupByLibrary.simpleMessage("Masquer"),
    "updateInstall": MessageLookupByLibrary.simpleMessage("Installer"),
    "updateInstalling": MessageLookupByLibrary.simpleMessage(
      "Lancement du programme d\'installation…",
    ),
    "updateOpenedImage": MessageLookupByLibrary.simpleMessage(
      "Cette copie ne peut pas être remplacée sur place. Faites glisser l\'app de l\'image disque ouverte vers Applications.",
    ),
    "updatePackageManager": MessageLookupByLibrary.simpleMessage(
      "Cette copie est gérée par votre gestionnaire de paquets. Mettez-la à jour depuis celui-ci.",
    ),
    "updateReady": MessageLookupByLibrary.simpleMessage(
      "Téléchargé et vérifié.",
    ),
    "updateUnsupported": MessageLookupByLibrary.simpleMessage(
      "Cette copie ne peut pas se mettre à jour seule. Téléchargez la nouvelle version sur GitHub.",
    ),
    "updateVerifying": MessageLookupByLibrary.simpleMessage(
      "Vérification du téléchargement…",
    ),
    "updateViewOnGitHub": MessageLookupByLibrary.simpleMessage(
      "Voir sur GitHub",
    ),
    "updatingSubscription": MessageLookupByLibrary.simpleMessage(
      "Mise à jour de l’abonnement…",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("Envoi"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Bande passante d’envoi",
    ),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlTip": m97,
    "useHosts": MessageLookupByLibrary.simpleMessage("Utiliser hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Utiliser les hosts du système",
    ),
    "usedTraffic": MessageLookupByLibrary.simpleMessage("Trafic utilisé"),
    "username": MessageLookupByLibrary.simpleMessage("Nom d’utilisateur"),
    "value": MessageLookupByLibrary.simpleMessage("Valeur"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibrations"),
    "vibrationDesc": MessageLookupByLibrary.simpleMessage(
      "Retour tactile, vibration de l\'appui long et au lancement.",
    ),
    "view": MessageLookupByLibrary.simpleMessage("Afficher"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("IPv4 virtuelle"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("Vif"),
    "vpnBlockedByAnotherApp": MessageLookupByLibrary.simpleMessage(
      "VPN bloqué par une autre app",
    ),
    "vpnBlockedByAnotherAppTip": MessageLookupByLibrary.simpleMessage(
      "Une autre app VPN a le « VPN permanent » activé. Désactivez-le pour cette app dans les paramètres VPN, puis relancez.",
    ),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "Modification de la configuration liée au VPN détectée",
    ),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Le VPN fait passer automatiquement tout le trafic du système par VpnService.",
    ),
    "vpnPermissionNotGranted": m98,
    "vpnRestrictedByAdministrator": MessageLookupByLibrary.simpleMessage(
      "L\'administrateur de cet appareil restreint le VPN",
    ),
    "website": MessageLookupByLibrary.simpleMessage("Site web"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Mode liste blanche"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage(
      "Écrire dans le système",
    ),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Écrire dans le système règle aussi l’horloge système ; Android l’ignore.",
    ),
    "yearsAgo": m99,
    "yearsAgoShort": m100,
    "yes": MessageLookupByLibrary.simpleMessage("Oui"),
    "zhCN": MessageLookupByLibrary.simpleMessage("Chinois simplifié"),
  };
}
