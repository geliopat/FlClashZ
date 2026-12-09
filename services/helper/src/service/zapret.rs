//! Built-in Windows Zapret strategy catalog and launch argument builders.
//!
//! Strategy definitions and argument assembly are ported from
//! geliopat/zapret2-gui at 8dd17fcbcca405a50f497a6e2346ca263901d775.
//! Flowseal 2 batch profiles are parsed into arguments; every packaged
//! profile uses the same winws2 engine.

use serde::{Deserialize, Serialize};
use std::io::{Error, ErrorKind};
use std::path::Path;

pub(super) mod custom_profiles;
pub(super) use custom_profiles::CustomProfileInput;
pub(super) mod doctor;
mod imported_strategies;
pub(super) mod windivert;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum TunnelMode {
    Full,
    Strict,
    GameMode,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum ZapretLaunchMode {
    StrictSplit,
    FullBypass,
    /// Gaming mode: widens the capture filters with the game port ranges and
    /// appends the neutral `fake_plain` game sections (Lua presets). Flowseal 2
    /// profiles bake their GameFilter sections in at parse time, so for them
    /// Game is intentionally identical to Full.
    Game,
}

impl Default for ZapretLaunchMode {
    fn default() -> Self {
        Self::FullBypass
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
struct AutoLists {
    general: String,
    general_user: String,
    exclude: String,
    exclude_user: String,
    auto_path: String,
}

const FLOWSEAL2: &[ZapretStrategy] = &[
    ZapretStrategy {
        id: "flowseal-alt",
        name: "Flowseal 2 ALT — основной профиль",
        filename: "general (ALT).bat",
        description: "Основной рабочий профиль Flowseal 2 из каталога 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt11",
        name: "Flowseal 2 ALT11 — усиленный 4K",
        filename: "general (ALT11).bat",
        description: "Усиленный профиль Flowseal 2 для YouTube 4K и Discord.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-general",
        name: "Flowseal 2 General",
        filename: "general.bat",
        description: "Общий профиль Flowseal 2 с базовыми правилами сайтов и сервисов.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-fake-tls-auto",
        name: "Flowseal 2 FAKE TLS AUTO",
        filename: "general (FAKE TLS AUTO).bat",
        description: "Автоматический Fake TLS профиль Flowseal 2.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-simple-fake",
        name: "Flowseal 2 SIMPLE FAKE",
        filename: "general (SIMPLE FAKE).bat",
        description: "Упрощённый Fake профиль Flowseal 2.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt2",
        name: "Flowseal 2 ALT2",
        filename: "general (ALT2).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt3",
        name: "Flowseal 2 ALT3",
        filename: "general (ALT3).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt4",
        name: "Flowseal 2 ALT4",
        filename: "general (ALT4).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt5",
        name: "Flowseal 2 ALT5",
        filename: "general (ALT5).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt6",
        name: "Flowseal 2 ALT6",
        filename: "general (ALT6).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt7",
        name: "Flowseal 2 ALT7",
        filename: "general (ALT7).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt8",
        name: "Flowseal 2 ALT8",
        filename: "general (ALT8).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt9",
        name: "Flowseal 2 ALT9",
        filename: "general (ALT9).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt10",
        name: "Flowseal 2 ALT10",
        filename: "general (ALT10).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt12",
        name: "Flowseal 2 ALT12",
        filename: "general (ALT12).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt13",
        name: "Flowseal 2 ALT13",
        filename: "general (ALT13).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-alt14",
        name: "Flowseal 2 ALT14",
        filename: "general (ALT14).bat",
        description: "Официальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-exp",
        name: "Flowseal 2 EXP",
        filename: "general (EXP).bat",
        description: "Экспериментальный профиль Flowseal 2.0.0.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-fake-tls-auto-alt",
        name: "Flowseal 2 FAKE TLS AUTO ALT",
        filename: "general (FAKE TLS AUTO ALT).bat",
        description: "Вариант автоматического Fake TLS профиля Flowseal 2.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-fake-tls-auto-alt2",
        name: "Flowseal 2 FAKE TLS AUTO ALT2",
        filename: "general (FAKE TLS AUTO ALT2).bat",
        description: "Вариант автоматического Fake TLS профиля Flowseal 2.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-fake-tls-auto-alt3",
        name: "Flowseal 2 FAKE TLS AUTO ALT3",
        filename: "general (FAKE TLS AUTO ALT3).bat",
        description: "Вариант автоматического Fake TLS профиля Flowseal 2.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-fake-tls-auto-alt4",
        name: "Flowseal 2 FAKE TLS AUTO ALT4",
        filename: "general (FAKE TLS AUTO ALT4).bat",
        description: "Вариант автоматического Fake TLS профиля Flowseal 2.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-simple-fake-alt",
        name: "Flowseal 2 SIMPLE FAKE ALT",
        filename: "general (SIMPLE FAKE ALT).bat",
        description: "Вариант упрощённого Fake профиля Flowseal 2.",
        engine: "winws2",
        category: "flowseal2",
    },
    ZapretStrategy {
        id: "flowseal-simple-fake-alt2",
        name: "Flowseal 2 SIMPLE FAKE ALT2",
        filename: "general (SIMPLE FAKE ALT2).bat",
        description: "Вариант упрощённого Fake профиля Flowseal 2.",
        engine: "winws2",
        category: "flowseal2",
    },
    // The two YouTube WebSocket profiles are gone with Flowseal 2.0.0: the
    // archive carries 24 `general*.bat` where the 2.0.0-rc2 one carried 26, and
    // `general (YouTube WS).bat` and `general (YouTube WS2).bat` are the two
    // it dropped. A catalog entry naming a file that is never staged would
    // fail at launch, so they go with the archive.
];
const LUA_STRATEGIES: &[ZapretStrategy] = &[
    ZapretStrategy { id: "antidpi", name: "zapret2 Универсальный Lua", filename: "zapret-antidpi.lua", description: "Официальная базовая библиотека Lua-стратегий zapret2", engine: "winws2", category: "zapret2" },
    ZapretStrategy { id: "discord-light", name: "zapret2 Discord Лёгкий", filename: "zapret-discord-light.lua", description: "Лёгкий desync для Discord с минимальными задержками: TCP плюс голос по UDP.", engine: "winws2", category: "zapret2" },
    ZapretStrategy { id: "extsplit", name: "zapret2 SNI-граница", filename: "zapret-extsplit.lua", description: "Резка TLS по границе SNI-расширения: расширение с именем сайта уходит отдельным сегментом, плюс стандартный фейк.", engine: "winws2", category: "zapret2" },
    ZapretStrategy { id: "firstbyte", name: "zapret2 Первый байт", filename: "zapret-firstbyte.lua", description: "Первый байт ClientHello уходит отдельным сегментом, остальное целиком: минимальная резка при полном фейке.", engine: "winws2", category: "zapret2" },
    ZapretStrategy { id: "ipfrag", name: "zapret2 IP-фрагменты", filename: "zapret-ipfrag.lua", description: "Все пакеты обхода режутся на IP-фрагменты: fallback против жёсткого DPI, но часть сетей фрагменты не пропускает.", engine: "winws2", category: "zapret2" },
    ZapretStrategy { id: "sites-light", name: "zapret2 Только сайты", filename: "zapret-sites-light.lua", description: "Минимальное вмешательство для слабых машин и мобильных раздач: одна резка без фейков.", engine: "winws2", category: "zapret2" },
    ZapretStrategy { id: "syndata", name: "zapret2 SYN-данные", filename: "zapret-syndata.lua", description: "Фейковый ClientHello уезжает прямо в SYN-пакете, до основного трафика: DPI теряет начало потока.", engine: "winws2", category: "zapret2" },
    ZapretStrategy { id: "tspu-max", name: "zapret2 ТСПУ Макс", filename: "zapret-tspu-max.lua", description: "Жёсткий desync для сурового ТСПУ ценой скорости: переупорядочивание сегментов и тройные фейки.", engine: "winws2", category: "zapret2" },
    ZapretStrategy { id: "yt4k", name: "zapret2 YouTube 4K", filename: "zapret-yt4k.lua", description: "Агрессивный desync для YouTube 4K: тройные фейки и многоточечная резка по TCP, плюс фейк QUIC по UDP.", engine: "winws2", category: "zapret2" },
];

#[derive(Debug, Clone, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct ZapretStrategy {
    pub id: &'static str,
    pub name: &'static str,
    pub filename: &'static str,
    pub description: &'static str,
    pub engine: &'static str,
    pub category: &'static str,
}

#[derive(Debug)]
pub struct ZapretLaunch {
    /// Owned because custom profiles resolve dynamically; builtin ids are
    /// copied from the catalog on every launch, which is negligible next to
    /// the .bat parse that follows.
    pub strategy_id: String,
    pub engine: &'static str,
    pub executable: &'static str,
    pub args: Vec<String>,
}

#[derive(Debug, Clone, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct ZapretStrategyInfo {
    pub id: &'static str,
    pub name: &'static str,
    pub filename: &'static str,
    pub description: &'static str,
    pub engine: &'static str,
    pub category: &'static str,
    pub supports_split_mode: bool,
}

pub fn strategy_info() -> Vec<ZapretStrategyInfo> {
    strategies()
        .into_iter()
        .map(|strategy| {
            let supports_split_mode = FLOWSEAL2.iter().any(|item| item.id == strategy.id)
                || LUA_STRATEGIES.iter().any(|item| item.id == strategy.id);
            ZapretStrategyInfo {
                id: strategy.id,
                name: strategy.name,
                filename: strategy.filename,
                description: strategy.description,
                engine: strategy.engine,
                category: strategy.category,
                supports_split_mode,
            }
        })
        .collect()
}

/// Stored custom profiles as catalog rows with the exact JSON shape of
/// `strategy_info()`, so the desktop client parses them without a second
/// model. Custom profiles never support split modes: the pasted command
/// line means exactly what it says (Full only).
pub fn custom_profile_catalog() -> Result<Vec<serde_json::Value>, Error> {
    Ok(custom_profiles::list()?
        .into_iter()
        .map(|profile| {
            serde_json::json!({
                "id": profile.id,
                "name": profile.name,
                "filename": profile.file,
                "description": profile.description,
                "engine": "winws2",
                "category": "custom",
                "supportsSplitMode": false,
            })
        })
        .collect())
}

pub fn strategies() -> Vec<ZapretStrategy> {
    let mut result = FLOWSEAL2.to_vec();
    result.push(ZapretStrategy {
        id: "zapret2-ru-ultimate",
        name: "zapret2 РФ Ultimate (YouTube 4K + Discord)",
        filename: "zapret2-ru-ultimate.lua",
        description: "Флагманский профиль на ядре winws2 v2: Flowseal payload + Lua desync + seqovl=681 + conntrack 4K",
        engine: "winws2",
        category: "zapret2",
    });
    for item in imported_strategies::all() {
        result.push(ZapretStrategy {
            id: item.id,
            name: item.name,
            filename: item.filename,
            description: item.description,
            engine: "winws2",
            category: "zapret2",
        });
    }
    result.extend_from_slice(LUA_STRATEGIES);
    result
}

/// Validated, read-only infrastructure exclusions sent by the desktop host.
#[derive(Debug, Clone, Default, Deserialize, PartialEq, Eq)]
#[serde(deny_unknown_fields)]
pub struct ZapretInfrastructure {
    #[serde(default)]
    pub domains: Vec<String>,
    #[serde(default)]
    pub ips: Vec<String>,
}

#[cfg(windows)]
impl ZapretInfrastructure {
    pub fn validate(&self) -> Result<(), Error> {
        if self.domains.len() > 8192 || self.ips.len() > 8192 {
            return Err(Error::new(
                ErrorKind::InvalidInput,
                "Too many Mihomo infrastructure exclusions",
            ));
        }
        for domain in &self.domains {
            let valid = !domain.is_empty()
                && domain.len() <= 253
                && domain.split('.').all(|label| {
                    !label.is_empty()
                        && label.len() <= 63
                        && !label.starts_with('-')
                        && !label.ends_with('-')
                        && label
                            .bytes()
                            .all(|ch| ch.is_ascii_alphanumeric() || ch == b'-')
                });
            if !valid {
                return Err(Error::new(
                    ErrorKind::InvalidInput,
                    "Invalid Mihomo infrastructure hostname",
                ));
            }
        }
        for value in &self.ips {
            let (address, prefix) = match value.split_once('/') {
                Some((address, prefix)) => (address, Some(prefix)),
                None => (value.as_str(), None),
            };
            let ip: std::net::IpAddr = address.parse().map_err(|_| {
                Error::new(ErrorKind::InvalidInput, "Invalid infrastructure IP address")
            })?;
            if let Some(prefix) = prefix {
                let maximum = if ip.is_ipv4() { 32 } else { 128 };
                if prefix.parse::<u8>().map_or(true, |n| n > maximum) {
                    return Err(Error::new(
                        ErrorKind::InvalidInput,
                        "Invalid infrastructure CIDR prefix",
                    ));
                }
            }
        }
        Ok(())
    }

    pub fn prepare(&self) -> Result<(), Error> {
        self.validate()?;
        super::zapret_lists::write_infrastructure(
            "mihomo-hostlist-exclude.txt",
            self.domains.join("\n"),
        )?;
        super::zapret_lists::write_infrastructure("mihomo-ipset-exclude.txt", self.ips.join("\n"))?;
        Ok(())
    }

    /// Every registered strategy has an explicit TCP/UDP filter in each
    /// processing profile. Apply both exclusions even to previously
    /// ungated voice, QUIC, game and imported profiles.
    pub fn apply(&self, args: &mut Vec<String>) {
        let mut protected = Vec::with_capacity(args.len());
        for arg in args.drain(..) {
            let profile = arg.starts_with("--filter-tcp=") || arg.starts_with("--filter-udp=");
            protected.push(arg);
            if profile {
                if !self.domains.is_empty() {
                    protected.push("--hostlist-exclude=lists/mihomo-hostlist-exclude.txt".into());
                }
                if !self.ips.is_empty() {
                    protected.push("--ipset-exclude=lists/mihomo-ipset-exclude.txt".into());
                }
            }
        }
        *args = protected;
    }
}

pub fn build_launch(
    bin_dir: &Path,
    strategy_id: &str,
    launch_mode: ZapretLaunchMode,
    quic_to_tcp: bool,
    auto_hostlist: bool,
) -> Result<ZapretLaunch, Error> {
    let known = strategies().into_iter().find(|item| item.id == strategy_id);
    let Some(strategy) = known else {
        // Unknown builtin id: a stored custom profile may still claim it.
        let Some((profile, bat_path)) = custom_profiles::resolve(strategy_id)? else {
            return Err(Error::new(
                ErrorKind::InvalidInput,
                format!("Unknown Zapret strategy: {strategy_id}"),
            ));
        };
        let bat = std::fs::read_to_string(&bat_path).map_err(|error| {
            Error::new(
                ErrorKind::NotFound,
                format!("Custom profile file is unreadable: {error}"),
            )
        })?;
        // Custom profiles are Flowseal-format data: Full mode only, no
        // split-mode stripping, no auto-hostlist gating and no QUIC splice —
        // the pasted command line means exactly what it says.
        let mut args = parse_custom_profile_args(&bat)?;
        args.insert(0, "--debug=0".to_string());
        validate_referenced_files(bin_dir, &args)?;
        return Ok(ZapretLaunch {
            strategy_id: profile.id,
            engine: "winws2",
            executable: "winws2.exe",
            args,
        });
    };
    let lists_dir = bin_dir.join("lists");
    // Split modes intentionally affect only Flowseal 2 and built-in Lua presets.
    // Ultimate and imported/user strategies keep their own filters unchanged.
    let supports_split_mode = FLOWSEAL2.iter().any(|item| item.id == strategy.id)
        || LUA_STRATEGIES.iter().any(|item| item.id == strategy.id);
    let tunnel_mode = if !supports_split_mode {
        TunnelMode::Full
    } else {
        match launch_mode {
            ZapretLaunchMode::StrictSplit => TunnelMode::Strict,
            ZapretLaunchMode::Game => TunnelMode::GameMode,
            ZapretLaunchMode::FullBypass => TunnelMode::Full,
        }
    };
    for name in [
        "list-general.txt",
        "list-general-user.txt",
        "list-exclude.txt",
        "list-exclude-user.txt",
        "list-google.txt",
        "ipset-all.txt",
        "ipset-exclude.txt",
        "ipset-exclude-user.txt",
    ] {
        require_file(&lists_dir.join(name))?;
    }
    // The learned auto-hostlist (zapret2-gui parity) gates the Lua presets'
    // ungated TCP section and joins the Ultimate profile's domain section.
    // Flowseal 2 and imported strategies keep their pinned commands untouched.
    let auto_lists = auto_hostlist.then(|| AutoLists {
        general: "lists/list-general.txt".into(),
        general_user: "lists/list-general-user.txt".into(),
        exclude: "lists/list-exclude.txt".into(),
        exclude_user: "lists/list-exclude-user.txt".into(),
        auto_path: "lists/list-auto.txt".into(),
    });
    let (executable, mut args) = match strategy.engine {
        "winws2" => {
            let args = if strategy.category == "flowseal2" {
                StrategyBuilder::build_flowseal2_args(bin_dir, strategy.filename, tunnel_mode)?
            } else if strategy.id == "zapret2-ru-ultimate" {
                // The builder's contract: the learned file is WRITTEN by the
                // engine, so it always gets the absolute lists_dir path (the
                // read-only includes keep the l() resolver inside the builder).
                let auto_arg = auto_lists.as_ref().map(|_| {
                    lists_dir
                        .join("list-auto.txt")
                        .to_string_lossy()
                        .replace('\\', "/")
                });
                StrategyBuilder::build_ultimate_args_with_auto(
                    bin_dir,
                    &lists_dir,
                    auto_arg.as_deref(),
                )
            } else if let Some(imported) = imported_strategies::find(strategy.id) {
                let list_path = |name: &str| format!("lists/{name}");
                StrategyBuilder::build_imported_args(imported, None, &list_path)
            } else {
                let script_path = bin_dir.join("strategies").join(strategy.filename);
                require_file(&script_path)?;
                StrategyBuilder::build_lua_preset_args(
                    tunnel_mode,
                    "1024-65535",
                    "1024-65535",
                    Some("--lua-init=@zapret-lib.lua"),
                    Some(&format!("--lua-init=@strategies/{}", strategy.filename)),
                    "lists/list-google.txt",
                    "lists/ipset-all.txt",
                    auto_lists.as_ref(),
                    strategy.id == "syndata",
                )
            };
            ("winws2.exe", args)
        }
        _ => {
            return Err(Error::new(
                ErrorKind::InvalidInput,
                "Unsupported Zapret engine",
            ))
        }
    };
    args.insert(0, "--debug=0".to_string());
    if quic_to_tcp {
        apply_quic_to_tcp(&mut args, strategy.id);
    }
    validate_referenced_files(bin_dir, &args)?;
    Ok(ZapretLaunch {
        strategy_id: strategy.id.to_string(),
        engine: strategy.engine,
        executable,
        args,
    })
}

fn require_file(path: &Path) -> Result<(), Error> {
    if path.is_file() {
        Ok(())
    } else {
        Err(Error::new(
            ErrorKind::NotFound,
            format!("Required Zapret file is missing: {}", path.display()),
        ))
    }
}

/// Parse a user-supplied .bat into winws2 arguments. The text is data, never
/// executed; %BIN% collapses to nothing (the engine's cwd is the asset root,
/// so no argument should reference it) and the remainder goes through the
/// same Flowseal 2 parser the bundled catalog uses, including its rejection
/// of leftover batch variables and non-flag arguments.
pub fn parse_custom_profile_args(bat: &str) -> Result<Vec<String>, Error> {
    let expanded = bat.replace("%BIN%", "");
    StrategyBuilder::parse_flowseal2_batch_args(&expanded, TunnelMode::Full)
}

/// QUIC-to-TCP kill switch (zapret2-gui parity): drop UDP/443 so QUIC
/// Initials never leave the machine and clients fall back to TCP. Only the
/// built-in Lua presets take it — their root filters always capture
/// UDP/443 — while Flowseal 2 profiles ship their own QUIC handling and
/// imported strategies keep their own rules untouched.
///
/// `drop()` exists only in zapret-antidpi.lua. When the preset does not
/// load it yet, the antidpi registration is spliced in ahead of the lib
/// and preset inits: antidpi's top level is pure function definitions, and
/// loading it first keeps the preset's own fake()/multisplit() definitions
/// the last ones registered, so preset behaviour is unchanged.
fn apply_quic_to_tcp(args: &mut Vec<String>, strategy_id: &str) {
    if !LUA_STRATEGIES.iter().any(|item| item.id == strategy_id) {
        return;
    }
    // Idempotent: a profile that already drops never gets a second section.
    if args.iter().any(|arg| arg == "--lua-desync=drop") {
        return;
    }
    // The drop section goes ahead of every other section: the engine picks
    // the first fully matching section, so UDP/443 must not reach the
    // preset's QUIC (or game) sections. The unnamed leading `--new` closes
    // the section before it; an empty unnamed first section is already the
    // normal STRICT layout and the engine passes it through.
    let Some(section_at) = args.iter().position(|arg| arg.starts_with("--new")) else {
        return;
    };
    args.splice(
        section_at..section_at,
        [
            "--new=quic_to_tcp".to_string(),
            "--filter-udp=443".to_string(),
            "--lua-desync=drop".to_string(),
        ],
    );
    // The antidpi strategy itself already loads the library (from
    // strategies/); the other presets need the root copy registered.
    let antidpi_loaded = args
        .iter()
        .any(|arg| arg.starts_with("--lua-init") && arg.contains("zapret-antidpi.lua"));
    if antidpi_loaded {
        return;
    }
    let Some(init_at) = args.iter().position(|arg| arg.starts_with("--lua-init")) else {
        // No Lua runtime registered at all: fail closed rather than inject
        // an init the engine would never load.
        return;
    };
    args.splice(
        init_at..init_at,
        ["--lua-init=@zapret-antidpi.lua".to_string()],
    );
}

fn validate_referenced_files(bin_dir: &Path, args: &[String]) -> Result<(), Error> {
    for arg in args {
        let candidate =
            if let Some((_, value)) = arg.split_once("=@").or_else(|| arg.split_once(":@")) {
                Some(value)
            } else if let Some((_, value)) = arg.split_once('=') {
                if arg.starts_with("--hostlist=")
                    || arg.starts_with("--hostlist-exclude=")
                    || arg.starts_with("--ipset=")
                    || arg.starts_with("--ipset-exclude=")
                {
                    Some(value)
                } else if arg.starts_with("--dpi-desync-fake-")
                    || arg.starts_with("--dpi-desync-split-seqovl-pattern=")
                {
                    Some(value)
                } else {
                    None
                }
            } else {
                None
            };
        if let Some(value) = candidate {
            if value.starts_with("0x") || value == "!" || value.contains(',') {
                continue;
            }
            let path = bin_dir.join(value.replace('/', std::path::MAIN_SEPARATOR_STR));
            require_file(&path)?;
        }
    }
    Ok(())
}

impl ZapretLaunch {
    pub fn strategy_id(&self) -> &str {
        &self.strategy_id
    }
}

struct StrategyBuilder;

impl StrategyBuilder {
    const DISCORD_MEDIA_DOMAINS: &'static str =
        "discord.media,gateway.discord.gg,discord.com,discordapp.com,discordapp.net,discordcdn.com,discord.gg,dis.gd,discord.co,discord.app,tenor.com,tenor.co,giphy.com";

    fn sanitize_port_spec(raw: &str) -> String {
        let ok = !raw.is_empty()
            && raw.len() <= 64
            && raw
                .chars()
                .all(|c| c.is_ascii_digit() || c == ',' || c == '-');
        if ok {
            raw.to_string()
        } else {
            "1024-65535".to_string()
        }
    }

    fn build_flowseal2_args(
        bin_dir: &Path,
        filename: &str,
        mode: TunnelMode,
    ) -> Result<Vec<String>, Error> {
        let profile_path = bin_dir.join("strategies").join("flowseal2").join(filename);
        require_file(&profile_path)?;
        let profile = std::fs::read_to_string(&profile_path)?;
        Self::parse_flowseal2_batch_args(&profile, mode)
    }

    /// Parse only the pinned winws2 command from an upstream profile. The batch
    /// file is data, never executed by the Helper or passed to a shell.
    fn parse_flowseal2_batch_args(profile: &str, mode: TunnelMode) -> Result<Vec<String>, Error> {
        let mut command = String::new();
        let mut collecting = false;
        let mut continued = false;

        for line in profile.lines() {
            if !collecting {
                let lower = line.to_ascii_lowercase();
                let Some(position) = lower.find("winws2.exe") else {
                    continue;
                };
                let after_executable = line[position + "winws2.exe".len()..]
                    .trim_start()
                    .trim_start_matches('"')
                    .trim_start();
                let (part, has_more) = Self::strip_batch_continuation(after_executable);
                command.push_str(part);
                collecting = true;
                continued = has_more;
                if !continued {
                    break;
                }
                continue;
            }

            let trimmed = line.trim();
            if trimmed.is_empty()
                || trimmed.starts_with("::")
                || trimmed.to_ascii_lowercase().starts_with("rem ")
            {
                continue;
            }
            let (part, has_more) = Self::strip_batch_continuation(trimmed);
            command.push(' ');
            command.push_str(part);
            continued = has_more;
            if !continued {
                break;
            }
        }

        if !collecting || continued || command.trim().is_empty() {
            return Err(Error::new(
                ErrorKind::InvalidData,
                "Flowseal 2 profile has no complete winws2 command",
            ));
        }

        // `service.bat load_youtube_ws` expands the two YouTube WebSocket
        // variables. Helper never manages the `utils\youtube_ws.enabled`
        // flag file, so the upstream default applies: mode ws-disorder.
        // The Lua paths use this tree's `lua/` convention (the engine's cwd
        // is the asset root; upstream spells them `..\lua\` from bin\).
        let youtube_ws_options = concat!(
            "--wf-tcp-empty=1 --ipcache-hostname=1 ",
            "--lua-init=@lua/wssize-compensate.lua ",
            "--lua-init=@lua/wssize-retry.lua",
        );
        let youtube_ws_profile = concat!(
            "--name=GooglevideoWS --filter-tcp=443 ",
            "--hostlist-domains=googlevideo.com --payload=all --in-range=-s1 ",
            "--lua-desync=wssize_first_retry --lua-desync=wssize_compensate ",
            "--in-range=x --lua-desync=wssize:wsize=1:scale=1 ",
            "--payload=tls_client_hello ",
            // The ws-disorder mode action, inlined where upstream expands
            // %YoutubeWSActions% into the profile.
            "--lua-desync=multidisorder:pos=1,midsld-1:ip_id=zero --new",
        );
        for (variable, value) in [
            ("%LUA%", "lua/"),
            ("%LISTS%", "lists/"),
            ("%GameFilterTCP%", "1024-65535"),
            ("%GameFilterUDP%", "1024-65535"),
            ("%YoutubeWSOptions%", youtube_ws_options),
            ("%YoutubeWSProfile%", youtube_ws_profile),
        ] {
            command = command.replace(variable, value);
        }
        if command.contains('%') {
            return Err(Error::new(
                ErrorKind::InvalidData,
                "Flowseal 2 profile contains an unsupported batch variable",
            ));
        }

        let mut args = Self::split_windows_command_line(&command)?;
        if args.is_empty() || args.iter().any(|arg| !arg.starts_with("--")) {
            return Err(Error::new(
                ErrorKind::InvalidData,
                "Flowseal 2 profile contains an invalid winws2 argument",
            ));
        }

        if mode == TunnelMode::Strict {
            args.retain(|arg| !arg.contains("list-general") && !arg.contains("ipset-all.txt"));
        }
        // GameMode is intentionally identical to Full here: every shipped
        // Flowseal 2 profile interpolates %GameFilterTCP%/%GameFilterUDP%
        // (1024-65535) into both the root filters and the always-present
        // "GameFilter TCP/UDP" sections, so the game behaviour is baked in.
        Ok(args)
    }

    fn strip_batch_continuation(line: &str) -> (&str, bool) {
        let trimmed = line.trim_end();
        if let Some(part) = trimmed.strip_suffix('^') {
            (part.trim_end(), true)
        } else {
            (trimmed, false)
        }
    }

    fn split_windows_command_line(command: &str) -> Result<Vec<String>, Error> {
        let mut args = Vec::new();
        let mut current = String::new();
        let mut quoted = false;
        let mut token_started = false;

        for character in command.chars() {
            match character {
                '"' => {
                    quoted = !quoted;
                    token_started = true;
                }
                value if value.is_whitespace() && !quoted => {
                    if token_started {
                        args.push(std::mem::take(&mut current));
                        token_started = false;
                    }
                }
                value => {
                    current.push(value);
                    token_started = true;
                }
            }
        }

        if quoted {
            return Err(Error::new(
                ErrorKind::InvalidData,
                "Flowseal 2 profile has unmatched command-line quotes",
            ));
        }
        if token_started {
            args.push(current);
        }
        Ok(args)
    }

    fn build_imported_args(
        imported: &imported_strategies::ImportedStrategy,
        auto: Option<&str>,
        list_path: &dyn Fn(&str) -> String,
    ) -> Vec<String> {
        let mut args: Vec<String> = vec![
            "--wf-tcp-out=80,443,2053,2083,2087,2096,8443".into(),
            "--wf-udp-out=443,19294-19344,50000-65535".into(),
            "--lua-init=@zapret-lib.lua".into(),
            "--lua-init=@zapret-antidpi.lua".into(),
            "--lua-init=@zapret-auto.lua".into(),
        ];
        for name in imported.blobs {
            if let Some(file) = imported_strategies::blob_file(name) {
                args.push(format!("--blob={}:@{}", name, file));
            }
        }
        for (slug, profile_args) in imported.profiles {
            args.push(format!("--new={}", slug));
            for arg in *profile_args {
                if let Some(pos) = arg.find("{L}") {
                    let file = &arg[pos + 3..];
                    args.push(format!("{}{}", &arg[..pos], list_path(file)));
                } else {
                    args.push(arg.to_string());
                }
            }
        }
        if let Some(auto_path) = auto {
            let anchor = format!("--hostlist-exclude={}", list_path("list-exclude-user.txt"));
            StrategyBuilder::insert_after_in_section(
                &mut args,
                "domain_tls",
                &anchor,
                &[format!("--hostlist-auto={}", auto_path)],
            );
        }
        args
    }

    /// Builds zapret2 Ultimate configuration for Russia on winws2 v2.
    /// Thin wrapper: reads the auto-hostlist setting and resolves
    /// the absolute auto path from the user lists directory; the
    /// argument list itself is built by the pure inner function so
    /// tests can pin both states. bin_dir is passed through for the
    /// list-path resolver (relative "lists/..." when the files sit
    /// next to the engine, absolute lists_dir otherwise).

    fn build_ultimate_args_with_auto(
        bin_dir: &Path,
        lists_dir: &Path,
        auto: Option<&str>,
    ) -> Vec<String> {
        // Same resolver as the other builders: prefer the relative
        // "lists/..." path when the file sits next to the engine
        // (stock mode), otherwise the absolute lists_dir path. The
        // relative form MUST NOT be assumed: in Monkey mode the engine
        // spawns with cwd=bin/monkey/, where lists/ is deliberately
        // not mirrored (both modes share the stock bin/lists/), and
        // a missing hostlist file makes the engine silently run with
        // an empty list — a quiet no-op, not an error.
        let l = |file: &str| {
            if bin_dir.join("lists").join(file).is_file() {
                format!("lists/{}", file)
            } else {
                lists_dir.join(file).to_string_lossy().replace('\\', "/")
            }
        };
        let mut args = vec![
            "--wf-tcp-out=80,443,2053,2083,2087,2096,8443".into(),
            "--wf-udp-out=443,19294-19344,50000-65535".into(),

            // Lua library initialization (relative to bin_dir)
            "--lua-init=@zapret-lib.lua".into(),
            "--lua-init=@zapret-antidpi.lua".into(),

            // Load pre-crafted binary packet payloads
            "--blob=quic_google:@quic_initial_www_google_com.bin".into(),
            "--blob=discord_udp:@ACTIVE_DISCORD_UDP.bin".into(),
            "--blob=tls_google:@tls_clienthello_www_google_com.bin".into(),
            "--blob=tls_max_ru:@tls_clienthello_max_ru.bin".into(),
            "--blob=stun2:@stun2.bin".into(),

            // 1. YouTube QUIC Handshake Bypass (UDP 443)
            "--new=quic_youtube".into(),
            "--filter-udp=443".into(),
            format!("--hostlist={}", l("list-general.txt")),
            format!("--hostlist={}", l("list-general-user.txt")),
            format!("--hostlist-exclude={}", l("list-exclude.txt")),
            "--payload=quic_initial".into(),
            "--lua-desync=fake:blob=quic_google:repeats=11".into(),

            // 2. Discord Voice UDP & STUN Media (19294-19344, 50000-65535)
            "--new=discord_voice".into(),
            "--filter-udp=19294-19344,50000-65535".into(),
            "--payload=all".into(),
            "--out-range=n1-n4".into(),
            "--lua-desync=fake:blob=discord_udp:repeats=6".into(),

            // 3. Discord Media & Voice Gateway TCP (443, 2053, 2083, 2087, 2096, 8443)
            "--new=discord_media".into(),
            "--filter-tcp=443,2053,2083,2087,2096,8443".into(),
            format!("--hostlist-domains={}", StrategyBuilder::DISCORD_MEDIA_DOMAINS),
            "--payload=tls_client_hello".into(),
            "--out-range=n1-n4".into(),
            "--lua-desync=fake:blob=tls_google:repeats=8:tcp_ts=1000".into(),
            "--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:tcp_ts=1000".into(),

            // 4. YouTube 4K Google TCP (443) - seqovl=681 + TLS Fake Google + out-range=n1-n4 for 60FPS
            "--new=youtube_4k".into(),
            "--filter-tcp=443".into(),
            format!("--hostlist={}", l("list-google.txt")),
            "--payload=tls_client_hello".into(),
            "--out-range=n1-n4".into(),
            "--lua-desync=fake:blob=tls_google:repeats=8:tcp_ts=1000:ip_id=zero".into(),
            "--lua-desync=multisplit:pos=2:seqovl=681:seqovl_pattern=tls_google:tcp_ts=1000:ip_id=zero".into(),

            // 5. General Blocked Websites HTTPS (80,443) - seqovl=664 + TLS Fake max_ru
            "--new=general_https".into(),
            "--filter-tcp=80,443".into(),
            format!("--hostlist={}", l("list-general.txt")),
            format!("--hostlist={}", l("list-general-user.txt")),
            format!("--hostlist-exclude={}", l("list-exclude.txt")),
            "--payload=tls_client_hello".into(),
            "--out-range=n1-n4".into(),
            "--lua-desync=fake:blob=tls_max_ru:repeats=8:tcp_ts=1000".into(),
            "--lua-desync=multisplit:pos=2:seqovl=664:seqovl_pattern=tls_max_ru:tcp_ts=1000".into(),

            // 6. General HTTP (80)
            "--new=general_http".into(),
            "--filter-tcp=80".into(),
            format!("--hostlist={}", l("list-general.txt")),
            "--payload=http_req".into(),
            "--lua-desync=fake:blob=tls_max_ru:tcp_ts=1000".into(),
            "--lua-desync=multisplit:pos=2:seqovl=664:seqovl_pattern=tls_max_ru:tcp_ts=1000".into(),

            // 7. IPSet All Fallback
            "--new=ipset_fallback".into(),
            "--filter-tcp=80,443,8443".into(),
            format!("--ipset={}", l("ipset-all.txt")),
            format!("--hostlist-exclude={}", l("list-exclude.txt")),
            "--payload=tls_client_hello".into(),
            "--out-range=n1-n4".into(),
            "--lua-desync=fake:blob=tls_max_ru:repeats=8:tcp_ts=1000".into(),
            "--lua-desync=multisplit:pos=2:seqovl=664:seqovl_pattern=tls_max_ru:tcp_ts=1000".into(),
        ];

        if let Some(auto_path) = auto {
            // Auto-hostlist (design §3): only the two general
            // sections learn — youtube_4k/discord_media are gated on
            // their own narrow sets and must not apply their
            // specialized handling to random learned domains, and
            // ipset_fallback is an IP filter, not a domain one. The
            // auto path is absolute (the engine WRITES to this file,
            // so it must land in the user lists directory); every
            // other list path goes through the same l() resolver as
            // the vec above — including the insert anchors, which
            // must match the resolved lines exactly, or the insert
            // silently does nothing. At the same time — and only
            // with the setting on — the general sections gain the
            // exclude pairs they historically lacked, because the
            // invariant "exclude always wins" must hold in every
            // section that carries auto: general_https gets the user
            // exclude next to its static one; general_http gets the
            // whole pair (its include side is NOT extended —
            // list-general-user stays out of this section, as
            // before). With the setting off and stock lists present
            // the argument list above is byte for byte the
            // historical one.
            StrategyBuilder::insert_after_in_section(
                &mut args,
                "general_https",
                &format!("--hostlist-exclude={}", l("list-exclude.txt")),
                &[
                    format!("--hostlist-exclude={}", l("list-exclude-user.txt")),
                    format!("--hostlist-auto={}", auto_path),
                ],
            );
            StrategyBuilder::insert_after_in_section(
                &mut args,
                "general_http",
                &format!("--hostlist={}", l("list-general.txt")),
                &[
                    format!("--hostlist-exclude={}", l("list-exclude.txt")),
                    format!("--hostlist-exclude={}", l("list-exclude-user.txt")),
                    format!("--hostlist-auto={}", auto_path),
                ],
            );
        }

        args
    }

    /// Inserts `new_lines` right after `anchor` inside the named
    /// `--new=<section>` span of an argument list. A missing section
    /// or anchor leaves the list untouched (the builders' tests pin
    /// the shapes this is used with).

    fn build_lua_preset_args(
        mode: TunnelMode,
        game_tcp: &str,
        game_udp: &str,
        lib_init: Option<&str>,
        preset_init: Option<&str>,
        google_list: &str,
        ipset_all: &str,
        auto: Option<&AutoLists>,
        syndata: bool,
    ) -> Vec<String> {
        let is_strict = mode == TunnelMode::Strict;
        let is_game = mode == TunnelMode::GameMode;

        let mut args: Vec<String> = Vec::new();

        // Root WinDivert capture filters. STRICT never narrows them
        // (capture without desync is harmless; parity with Flowseal);
        // GAME widens them by the game port specs.
        if is_game {
            args.push(format!(
                "--wf-tcp-out=80,443,2053,2083,2087,2096,8443,{}",
                game_tcp
            ));
            args.push(format!(
                "--wf-udp-out=443,19294-19344,50000-65535,{}",
                game_udp
            ));
        } else {
            args.push("--wf-tcp-out=80,443,2053,2083,2087,2096,8443".into());
            args.push("--wf-udp-out=443,19294-19344,50000-65535".into());
        }

        // UDP fake payloads, mirrored from the flagship's sections. Without
        // them the UDP sections below would have no blob to send; the
        // files live in bin/ next to the engine, same as the flagship.
        args.push("--blob=discord_udp:@ACTIVE_DISCORD_UDP.bin".into());
        args.push("--blob=quic_google:@quic_initial_www_google_com.bin".into());
        if is_game {
            args.push("--blob=game_udp:@ACTIVE_GAME_UDP.bin".into());
        }

        // The preset's TLS desync pair: identical parameters in the
        // FULL section and in both STRICT gated sections. The mode
        // changes WHERE desync applies, never HOW it desyncs.
        let fake_tls = "--lua-desync=fake:blob=fake_default_tls:tcp_md5:tls_mod=rnd,rndsni,dupsid";
        let multisplit = "--lua-desync=multisplit:pos=2:seqovl=5:seqovl_pattern=0x1603030000";
        // The syndata preset's extra instance: same fake blob and
        // mutation as fake_tls, but delivered inside the SYN packet.
        // Placed before the section's payload lines (see below), so
        // no --payload restriction applies to it.
        let syndata_spec =
            "--lua-desync=syndata:blob=fake_default_tls:tcp_md5:tls_mod=rnd,rndsni,dupsid";

        if is_strict {
            // STRICT (design variant A): the ungated TCP section is
            // replaced by two gated sections on port 443 only, so
            // desync touches YouTube/Discord traffic and nothing
            // else. No port 80, no http_req pair, no Cloudflare
            // ports. The lua-init lines move in front of the sections:
            // their FULL position was inside the unnamed first
            // section, which STRICT does not have; the flagship
            // places --lua-init before all sections, so this follows
            // its proven layout.
            if let Some(init) = lib_init {
                args.push(init.into());
            }
            if let Some(init) = preset_init {
                args.push(init.into());
            }
            args.push("--new=discord_tcp".into());
            args.push("--filter-tcp=443".into());
            args.push(format!(
                "--hostlist-domains={}",
                StrategyBuilder::DISCORD_MEDIA_DOMAINS
            ));
            if syndata {
                args.push(syndata_spec.into());
            }
            args.push("--payload=tls_client_hello".into());
            args.push(fake_tls.into());
            args.push("--payload=tls_client_hello".into());
            args.push(multisplit.into());
            args.push("--new=google_tcp".into());
            args.push("--filter-tcp=443".into());
            args.push(format!("--hostlist={}", google_list));
            if syndata {
                args.push(syndata_spec.into());
            }
            args.push("--payload=tls_client_hello".into());
            args.push(fake_tls.into());
            args.push("--payload=tls_client_hello".into());
            args.push(multisplit.into());
        } else {
            // FULL (and the GAME base): the historical ungated TCP
            // section, byte for byte when auto is None.
            args.push("--filter-tcp=80,443,2053,2083,2087,2096,8443".into());
            if let Some(auto) = auto {
                // Auto-hostlist gating (design §3), right after the
                // filter, before the payload lines: listed hosts get
                // desync immediately, unlisted ones go through the
                // engine's failure detector and are learned into the
                // auto file. list-google is part of the gate on
                // purpose, not an option: youtube/googlevideo live
                // only in list-google, and without it a YouTube
                // preset would route its own traffic through the
                // failure detector (and the auto-tune probes with
                // it) instead of the immediate include.
                args.push(format!("--hostlist={}", auto.general));
                args.push(format!("--hostlist={}", auto.general_user));
                args.push(format!("--hostlist={}", google_list));
                args.push(format!("--hostlist-exclude={}", auto.exclude));
                args.push(format!("--hostlist-exclude={}", auto.exclude_user));
                args.push(format!("--hostlist-auto={}", auto.auto_path));
            }
            if let Some(init) = lib_init {
                args.push(init.into());
            }
            if let Some(init) = preset_init {
                args.push(init.into());
            }
            if syndata {
                args.push(syndata_spec.into());
            }
            args.push("--payload=tls_client_hello".into());
            args.push(fake_tls.into());
            args.push("--payload=http_req".into());
            args.push("--lua-desync=fake:blob=fake_default_http:tcp_md5".into());
            args.push("--payload=tls_client_hello,http_req".into());
            args.push(multisplit.into());
        }

        // UDP sections. Previously branch 4 captured voice/QUIC UDP via
        // --wf-udp-out but defined no --filter-udp section, so Discord
        // voice and YouTube QUIC passed through untouched: voice did
        // not work on any discovered preset. These two sections mirror
        // the flagship's discord_voice and quic_youtube sections (same
        // blobs, same repeats); the QUIC section is intentionally
        // ungated like branch 4's TCP section. Caveat: presets whose
        // fake() loops (yt4k, tspu-max) triple the UDP fakes too
        // (voice: up to 72 in a burst at flow start, out-range
        // n1-n4 x 18, ~86 KB; QUIC: 33 per Initial, vs the
        // flagship's 6/11), and sites-light's pass-through fake()
        // leaves UDP unprotected by design.
        args.push("--new=discord_voice".into());
        args.push("--filter-udp=19294-19344,50000-65535".into());
        args.push("--payload=all".into());
        args.push("--out-range=n1-n4".into());
        args.push("--lua-desync=fake:blob=discord_udp:repeats=6".into());
        if !is_strict {
            // STRICT drops the quic section entirely (parity with
            // Flowseal STRICT): YouTube over QUIC gets no desync and
            // the browser is expected to fall back to TCP. The voice
            // section above stays: voice is Discord.
            args.push("--new=quic".into());
            args.push("--filter-udp=443".into());
            args.push("--payload=quic_initial".into());
            args.push("--lua-desync=fake:blob=quic_google:repeats=11".into());
        }

        if is_game {
            // GAME sections go after the base sections (same order
            // as Flowseal). The game range overlaps base ports
            // (2053, 2083, 2087, 2096, 8443); which section the
            // engine picks on overlap is an upstream assumption
            // (first fully matching section), not a verified fact —
            // see the design draft's open checks. Both sections call
            // the neutral fake_plain() from zapret-lib.lua, never the
            // preset's fake(): game behaviour stays identical on
            // every preset (no yt4k triple send, no sites-light
            // pass-through).
            args.push("--new=game_tcp".into());
            args.push(format!("--filter-tcp={}", game_tcp));
            args.push(format!("--ipset={}", ipset_all));
            args.push("--payload=tls_client_hello,http_req".into());
            args.push("--lua-desync=fake_plain:blob=fake_default_tls".into());
            args.push("--new=game_udp".into());
            args.push(format!("--filter-udp={}", game_udp));
            args.push(format!("--ipset={}", ipset_all));
            args.push("--payload=all".into());
            args.push("--out-range=n1-n3".into());
            args.push("--lua-desync=fake_plain:blob=game_udp:repeats=12".into());
        }

        args
    }

    fn insert_after_in_section(
        args: &mut Vec<String>,
        section: &str,
        anchor: &str,
        new_lines: &[String],
    ) {
        let marker = format!("--new={}", section);
        let Some(start) = args.iter().position(|a| a == &marker) else {
            return;
        };
        let end = args
            .iter()
            .skip(start + 1)
            .position(|a| a.starts_with("--new="))
            .map(|p| start + 1 + p)
            .unwrap_or(args.len());
        if let Some(rel) = args[start..end].iter().position(|a| a == anchor) {
            let at = start + rel + 1;
            for (i, line) in new_lines.iter().enumerate() {
                args.insert(at + i, line.clone());
            }
        }
    }

    /// Adds the auto hostlist only to a TCP block that is explicitly
    /// gated by one of the general hostlists. Keep it after all hostlist
    /// exclusions so the exclude rules retain their intended precedence.
    fn inject_auto_into_block(block: &mut Vec<String>, auto_arg: &str) {
        let is_tcp = block.iter().any(|arg| arg.starts_with("--filter-tcp="));
        let has_general_hostlist = block.iter().any(|arg| {
            arg.starts_with("--hostlist=")
                && (arg.contains("list-general.txt") || arg.contains("list-general-user.txt"))
        });
        let already_has_auto = block.iter().any(|arg| arg.starts_with("--hostlist-auto="));

        if !is_tcp || !has_general_hostlist || already_has_auto {
            return;
        }

        if let Some(last_exclude) = block
            .iter()
            .rposition(|arg| arg.starts_with("--hostlist-exclude="))
        {
            block.insert(last_exclude + 1, auto_arg.to_string());
        }
    }

    /// Inserts `--hostlist-auto=<auto_path>` into every section of
    /// a Flowseal argument list that is (a) TCP (`--filter-tcp`)
    /// and (b) gated on list-general.txt, right after the section's
    /// last `--hostlist-exclude` line (design §3). UDP sections
    /// carrying list-general (the QUIC sections at the head of each
    /// preset) are deliberately skipped: the UDP failure detector
    /// is out of phase-1 scope, and google-only / ipset-only /
    /// domains-only sections are not general sections.
    fn inject_auto_hostlist(args: Vec<String>, auto_path: &str) -> Vec<String> {
        let auto_arg = format!("--hostlist-auto={}", auto_path);
        let mut out: Vec<String> = Vec::with_capacity(args.len() + 4);
        let mut block: Vec<String> = Vec::new();
        for arg in args {
            if arg == "--new" {
                StrategyBuilder::inject_auto_into_block(&mut block, &auto_arg);
                out.append(&mut block);
                out.push(arg);
            } else {
                block.push(arg);
            }
        }
        StrategyBuilder::inject_auto_into_block(&mut block, &auto_arg);
        out.append(&mut block);
        out
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn catalog_contains_all_builtin_gui_profiles() {
        let items = strategies();
        // 24 Flowseal 2 profiles (2.0.0 dropped the two YouTube WebSocket
        // ones), 9 Lua and 1 Ultimate here, plus the 26 imported kinlay0.
        assert_eq!(items.len(), 60);
        assert_eq!(
            items.iter().filter(|s| s.category == "flowseal2").count(),
            24
        );
        assert_eq!(
            items
                .iter()
                .filter(|s| s.id.starts_with("kinlay0-"))
                .count(),
            26
        );
        assert_eq!(items.iter().filter(|s| s.engine == "winws2").count(), 60);
        assert!(items.iter().all(|strategy| strategy.engine == "winws2"));
        for id in [
            "flowseal-alt",
            "flowseal-alt11",
            "flowseal-general",
            "flowseal-fake-tls-auto",
            "flowseal-simple-fake",
        ] {
            assert!(
                items.iter().any(|strategy| strategy.id == id),
                "missing stable ID {id}"
            );
        }
    }

    #[test]
    fn flowseal2_profiles_parse_to_winws2_arguments() {
        let profile = r#"
@echo off
start "zapret: %~n0" /min "%BIN%winws2.exe" --wf-tcp-out=80,443,%GameFilterTCP% ^

--lua-init=@"%LUA%blobs.lua" ^
--hostlist="%LISTS%list-general.txt" ^
--ipset="%LISTS%ipset-all.txt" ^
--hostlist="%LISTS%list-google.txt"
"#;
        let args = StrategyBuilder::parse_flowseal2_batch_args(profile, TunnelMode::Full).unwrap();
        assert!(args
            .iter()
            .any(|arg| arg == "--wf-tcp-out=80,443,1024-65535"));
        assert!(args.iter().any(|arg| arg == "--lua-init=@lua/blobs.lua"));
        assert!(args
            .iter()
            .any(|arg| arg == "--hostlist=lists/list-general.txt"));
        assert!(args
            .iter()
            .any(|arg| arg == "--hostlist=lists/list-google.txt"));
        assert!(!args.iter().any(|arg| arg.contains("winws.exe")));
    }

    #[test]
    fn strict_split_flowseal2_removes_general_lists_but_keeps_specialized_lists() {
        let profile = r#"
start "zapret" /min "%BIN%winws2.exe" --wf-tcp-out=80,443 ^
--hostlist="%LISTS%list-general.txt" ^
--hostlist="%LISTS%list-general-user.txt" ^
--ipset="%LISTS%ipset-all.txt" ^
--hostlist="%LISTS%list-google.txt"
"#;
        let args =
            StrategyBuilder::parse_flowseal2_batch_args(profile, TunnelMode::Strict).unwrap();
        assert!(!args.iter().any(|arg| arg.contains("list-general")));
        assert!(!args.iter().any(|arg| arg.contains("ipset-all.txt")));
        assert!(args
            .iter()
            .any(|arg| arg == "--hostlist=lists/list-google.txt"));
    }

    #[test]
    fn flowseal2_parser_rejects_profiles_without_winws2() {
        let profile = r#"start "zapret" /min "%BIN%winws.exe" --wf-tcp=80"#;
        assert!(StrategyBuilder::parse_flowseal2_batch_args(profile, TunnelMode::Full).is_err());
    }

    #[test]
    fn flowseal2_expands_youtube_ws_variables_to_the_upstream_default() {
        // Every shipped Flowseal 2 profile calls `service.bat load_youtube_ws`
        // and interpolates %YoutubeWSOptions% / %YoutubeWSProfile%; without an
        // expansion the parser used to reject all of them. Pin the upstream
        // default (ws-disorder, no utils\youtube_ws.enabled flag) here.
        let profile = r#"
start "zapret" /min "%BIN%winws2.exe" --wf-tcp-out=443,%GameFilterTCP% %YoutubeWSOptions% ^
--blob=zero4:0x00000000 ^
--name="Discord Voice" ^
--filter-udp=443 ^
%YoutubeWSProfile% ^
--new
"#;
        let args = StrategyBuilder::parse_flowseal2_batch_args(profile, TunnelMode::Full).unwrap();
        assert!(args
            .iter()
            .any(|arg| arg == "--lua-init=@lua/wssize-compensate.lua"));
        assert!(args
            .iter()
            .any(|arg| arg == "--lua-init=@lua/wssize-retry.lua"));
        assert!(args.iter().any(|arg| arg == "--name=GooglevideoWS"));
        assert!(args
            .iter()
            .any(|arg| arg == "--lua-desync=wssize:wsize=1:scale=1"));
        assert!(args
            .iter()
            .any(|arg| { arg == "--lua-desync=multidisorder:pos=1,midsld-1:ip_id=zero" }));
        assert!(args.iter().all(|arg| !arg.contains('%')));
    }

    #[test]
    fn staged_flowseal2_profiles_parse_with_only_winws2_assets_when_requested() {
        let Ok(asset_dir) = std::env::var("FLCLASHZ_ZAPRET_TEST_ASSET_DIR") else {
            return;
        };
        let bin_dir = Path::new(&asset_dir);
        for strategy in FLOWSEAL2 {
            for mode in [
                ZapretLaunchMode::FullBypass,
                ZapretLaunchMode::StrictSplit,
                ZapretLaunchMode::Game,
            ] {
                let launch = build_launch(bin_dir, strategy.id, mode, false, false).unwrap_or_else(
                    |error| {
                        panic!(
                            "{} failed to parse against staged Flowseal 2 assets: {error}",
                            strategy.id
                        )
                    },
                );
                assert_eq!(launch.executable, "winws2.exe", "{}", strategy.id);
                assert_eq!(launch.engine, "winws2", "{}", strategy.id);
                assert!(launch.args.iter().all(|arg| arg.starts_with("--")));
            }
        }
    }

    #[test]
    fn auto_hostlist_gates_lua_presets_and_joins_ultimate_when_enabled() {
        let Ok(asset_dir) = std::env::var("FLCLASHZ_ZAPRET_TEST_ASSET_DIR") else {
            return;
        };
        let bin_dir = Path::new(&asset_dir);

        // Lua preset, FULL: the learned list joins the gated TCP section.
        let launch = build_launch(bin_dir, "yt4k", ZapretLaunchMode::FullBypass, false, true)
            .expect("yt4k builds against staged assets");
        assert!(launch
            .args
            .iter()
            .any(|arg| arg == "--hostlist-auto=lists/list-auto.txt"));
        // The gating design puts the static includes right before the learned
        // list, after the section filter.
        let auto_at = launch
            .args
            .iter()
            .position(|arg| arg == "--hostlist-auto=lists/list-auto.txt")
            .expect("auto arg present");
        assert_eq!(
            launch.args[auto_at - 1],
            "--hostlist-exclude=lists/list-exclude-user.txt"
        );

        // Lua preset, STRICT: the gated sections never receive the learner.
        let strict = build_launch(bin_dir, "yt4k", ZapretLaunchMode::StrictSplit, false, true)
            .expect("yt4k strict builds");
        assert!(!strict
            .args
            .iter()
            .any(|arg| arg.starts_with("--hostlist-auto=")));

        // Disabled: nothing changes for anyone.
        let off = build_launch(bin_dir, "yt4k", ZapretLaunchMode::FullBypass, false, false)
            .expect("yt4k builds without auto");
        assert!(!off
            .args
            .iter()
            .any(|arg| arg.starts_with("--hostlist-auto=")));

        // Ultimate joins the learner too.
        let ultimate = build_launch(
            bin_dir,
            "zapret2-ru-ultimate",
            ZapretLaunchMode::FullBypass,
            false,
            true,
        )
        .expect("ultimate builds");
        assert!(ultimate
            .args
            .iter()
            .any(|arg| arg.starts_with("--hostlist-auto=")));
    }

    #[test]
    fn custom_profile_resolves_through_build_launch_from_storage() {
        let Ok(asset_dir) = std::env::var("FLCLASHZ_ZAPRET_TEST_ASSET_DIR") else {
            return;
        };
        let bin_dir = Path::new(&asset_dir);
        let bat = "start \"t\" /min \"%BIN%winws2.exe\" --wf-tcp=443 --filter-tcp=443 --hostlist=%LISTS%list-general.txt";
        let saved = super::custom_profiles::save(super::custom_profiles::CustomProfileInput {
            id: String::new(),
            name: "Staged Launch Test".to_string(),
            description: String::new(),
            bat: bat.to_string(),
        })
        .expect("a valid Flowseal-style line saves");
        // The id derives from the name; the launch path must accept it even
        // though it is not a builtin, parse the stored .bat, and fold %BIN%
        // away while %LISTS% becomes the engine-relative lists/ form.
        let launch = build_launch(
            bin_dir,
            &saved.id,
            ZapretLaunchMode::FullBypass,
            false,
            false,
        )
        .unwrap_or_else(|error| {
            let _ = super::custom_profiles::delete(&saved.id);
            panic!("custom profile failed to build: {error}")
        });
        let _ = super::custom_profiles::delete(&saved.id);
        assert_eq!(launch.engine, "winws2");
        assert_eq!(launch.strategy_id, saved.id);
        assert_eq!(launch.executable, "winws2.exe");
        assert!(launch.args.contains(&"--wf-tcp=443".to_string()));
        assert!(launch.args.contains(&"--filter-tcp=443".to_string()));
        assert!(launch
            .args
            .contains(&"--hostlist=lists/list-general.txt".to_string()));
        assert!(
            !launch.args.iter().any(|arg| arg.contains('%')),
            "unexpanded variable reached the engine: {:?}",
            launch.args
        );
    }

    #[test]
    fn quic_to_tcp_prepends_the_drop_section_and_loads_antidpi_first() {
        let build = |mode: TunnelMode| {
            let mut args = StrategyBuilder::build_lua_preset_args(
                mode,
                "1024-65535",
                "1024-65535",
                Some("--lua-init=@zapret-lib.lua"),
                Some("--lua-init=@strategies/zapret-yt4k.lua"),
                "lists/list-google.txt",
                "lists/ipset-all.txt",
                None,
                false,
            );
            args.insert(0, "--debug=0".to_string());
            args
        };

        // FULL: the drop section lands before every named section, and the
        // antidpi init lands before the lib and preset inits so the
        // preset's fake()/multisplit() stay the last definitions.
        let mut full = build(TunnelMode::Full);
        apply_quic_to_tcp(&mut full, "yt4k");
        let antidpi_at = full
            .iter()
            .position(|arg| arg == "--lua-init=@zapret-antidpi.lua")
            .expect("antidpi init injected");
        let lib_at = full
            .iter()
            .position(|arg| arg == "--lua-init=@zapret-lib.lua")
            .expect("lib init present");
        let preset_at = full
            .iter()
            .position(|arg| arg == "--lua-init=@strategies/zapret-yt4k.lua")
            .expect("preset init present");
        assert!(antidpi_at < lib_at && lib_at < preset_at);
        let drop_at = full
            .iter()
            .position(|arg| arg == "--lua-desync=drop")
            .expect("drop desync injected");
        let first_section_at = full
            .iter()
            .position(|arg| arg.starts_with("--new"))
            .expect("a section marker exists");
        assert_eq!(
            full[first_section_at], "--new=quic_to_tcp",
            "the drop section must be the first section"
        );
        assert_eq!(full[drop_at + 1], "--new=discord_voice");
        assert!(full.contains(&"--filter-udp=443".to_string()));

        // STRICT keeps the layout: the drop section is first, then the
        // gated sections follow unchanged.
        let mut strict = build(TunnelMode::Strict);
        apply_quic_to_tcp(&mut strict, "yt4k");
        let strict_discord_at = strict
            .iter()
            .position(|arg| arg == "--new=discord_tcp")
            .expect("strict discord section");
        let strict_drop_at = strict
            .iter()
            .position(|arg| arg == "--lua-desync=drop")
            .expect("drop desync");
        assert_eq!(strict[strict_drop_at - 2], "--new=quic_to_tcp");
        assert_eq!(strict[strict_drop_at - 1], "--filter-udp=443");
        assert_eq!(strict_discord_at, strict_drop_at + 1);

        // Idempotent: applying twice never duplicates the section.
        let once = {
            let mut args = build(TunnelMode::Full);
            apply_quic_to_tcp(&mut args, "yt4k");
            args
        };
        let mut twice = once.clone();
        apply_quic_to_tcp(&mut twice, "yt4k");
        assert_eq!(once, twice);

        // Non-preset strategies keep their arguments untouched.
        let mut untouched = build(TunnelMode::Full);
        apply_quic_to_tcp(&mut untouched, "zapret2-ru-ultimate");
        assert!(!untouched.iter().any(|arg| arg == "--lua-desync=drop"));
    }

    #[test]
    fn game_mode_widens_lua_presets_and_appends_fake_plain_sections() {
        let build = |mode: TunnelMode| {
            StrategyBuilder::build_lua_preset_args(
                mode,
                "1024-65535",
                "1024-65535",
                Some("--lua-init=@zapret-lib.lua"),
                Some("--lua-init=@strategies/zapret-yt4k.lua"),
                "lists/list-google.txt",
                "lists/ipset-all.txt",
                None,
                false,
            )
        };
        let full = build(TunnelMode::Full);
        let game = build(TunnelMode::GameMode);

        // Full mode must keep the narrow root filters and no game sections.
        assert!(full
            .iter()
            .any(|arg| arg == "--wf-tcp-out=80,443,2053,2083,2087,2096,8443"));
        assert!(!full.iter().any(|arg| arg == "--new=game_tcp"));

        // Game mode widens the root capture filters by the game port specs…
        assert!(game
            .iter()
            .any(|arg| arg == "--wf-tcp-out=80,443,2053,2083,2087,2096,8443,1024-65535"));
        assert!(game
            .iter()
            .any(|arg| arg == "--wf-udp-out=443,19294-19344,50000-65535,1024-65535"));
        // …and appends the neutral fake_plain game sections last.
        assert!(game.iter().any(|arg| arg == "--new=game_tcp"));
        assert!(game.iter().any(|arg| arg == "--filter-tcp=1024-65535"));
        assert!(game.iter().any(|arg| arg == "--new=game_udp"));
        assert!(game
            .iter()
            .any(|arg| arg == "--lua-desync=fake_plain:blob=game_udp:repeats=12"));
        // The base sections stay intact: game only adds, never replaces.
        assert!(game.iter().any(|arg| arg == "--new=discord_voice"));
        assert!(game.iter().any(|arg| arg == "--new=quic"));
    }

    #[test]
    fn game_mode_is_identical_to_full_for_flowseal2_profiles() {
        // Flowseal 2 profiles bake the GameFilter sections in via the
        // %GameFilterTCP%/%GameFilterUDP% interpolation, so selecting Game
        // must not change the parsed arguments for them.
        let profile = r#"
start "zapret" /min "%BIN%winws2.exe" --wf-tcp-out=80,443,%GameFilterTCP% ^
--hostlist="%LISTS%list-general.txt" ^
--filter-tcp=%GameFilterTCP% ^
--filter-udp=%GameFilterUDP%
"#;
        let full = StrategyBuilder::parse_flowseal2_batch_args(profile, TunnelMode::Full).unwrap();
        let game =
            StrategyBuilder::parse_flowseal2_batch_args(profile, TunnelMode::GameMode).unwrap();
        assert_eq!(full, game);
        assert!(full
            .iter()
            .any(|arg| arg == "--wf-tcp-out=80,443,1024-65535"));
    }

    #[test]
    fn lua_profiles_use_the_winws2_lua_cli() {
        let lua = StrategyBuilder::build_lua_preset_args(
            TunnelMode::Full,
            "1024-65535",
            "1024-65535",
            Some("--lua-init=@zapret-lib.lua"),
            Some("--lua-init=@strategies/zapret-yt4k.lua"),
            "lists/list-google.txt",
            "lists/ipset-all.txt",
            None,
            false,
        );
        assert!(lua.iter().any(|a| a.starts_with("--lua-desync=")));
        assert!(!lua.iter().any(|a| a.starts_with("--dpi-desync=")));
    }

    #[test]
    fn split_mode_capabilities_are_limited_to_flowseal_and_builtin_lua() {
        let metadata = strategy_info();
        for strategy in FLOWSEAL2.iter().chain(LUA_STRATEGIES.iter()) {
            assert!(
                metadata
                    .iter()
                    .any(|item| item.id == strategy.id && item.supports_split_mode),
                "{} should support split modes",
                strategy.id,
            );
        }
        assert!(metadata
            .iter()
            .any(|item| item.id == "zapret2-ru-ultimate" && !item.supports_split_mode));
        for strategy in imported_strategies::all() {
            assert!(
                metadata
                    .iter()
                    .any(|item| item.id == strategy.id && !item.supports_split_mode),
                "{} must keep its own rules",
                strategy.id,
            );
        }
    }

    #[test]
    fn strict_split_lua_keeps_discord_and_google_but_drops_youtube_quic() {
        let args = StrategyBuilder::build_lua_preset_args(
            TunnelMode::Strict,
            "1024-65535",
            "1024-65535",
            Some("--lua-init=@zapret-lib.lua"),
            Some("--lua-init=@strategies/zapret-yt4k.lua"),
            "lists/list-google.txt",
            "lists/ipset-all.txt",
            None,
            false,
        );

        assert!(args.iter().any(|arg| arg == "--new=discord_tcp"));
        assert!(args.iter().any(|arg| arg == "--new=discord_voice"));
        assert!(args.iter().any(|arg| arg == "--new=google_tcp"));
        assert!(!args.iter().any(|arg| arg == "--new=quic"));
        assert!(!args.iter().any(|arg| arg.contains("list-general")));
        assert!(args.iter().any(|arg| arg.contains("list-google.txt")));
    }

    #[test]
    fn full_bypass_lua_keeps_ungated_tcp_and_youtube_quic_sections() {
        let args = StrategyBuilder::build_lua_preset_args(
            TunnelMode::Full,
            "1024-65535",
            "1024-65535",
            Some("--lua-init=@zapret-lib.lua"),
            Some("--lua-init=@strategies/zapret-yt4k.lua"),
            "lists/list-google.txt",
            "lists/ipset-all.txt",
            None,
            false,
        );

        assert!(args.iter().any(|arg| arg == "--new=quic"));
        assert!(args
            .iter()
            .any(|arg| arg == "--filter-tcp=80,443,2053,2083,2087,2096,8443"));
        assert!(!args.iter().any(|arg| arg.contains("list-general.txt")));
        assert!(!args.iter().any(|arg| arg.starts_with("--hostlist-auto=")));
    }

    #[test]
    fn auto_hostlist_is_added_only_to_tcp_general_sections_after_excludes() {
        let args = vec![
            "--wf-tcp=80,443".into(),
            "--new".into(),
            "--filter-tcp=80,443".into(),
            "--hostlist=lists/list-general.txt".into(),
            "--hostlist=lists/list-general-user.txt".into(),
            "--hostlist-exclude=lists/list-exclude.txt".into(),
            "--hostlist-exclude=lists/list-exclude-user.txt".into(),
            "--dpi-desync=fake".into(),
            "--new".into(),
            "--filter-udp=443".into(),
            "--hostlist=lists/list-general.txt".into(),
            "--hostlist-exclude=lists/list-exclude.txt".into(),
            "--new".into(),
            "--filter-tcp=443".into(),
            "--hostlist=lists/list-google.txt".into(),
            "--hostlist-exclude=lists/list-exclude.txt".into(),
        ];

        let result = StrategyBuilder::inject_auto_hostlist(args, "lists/list-auto.txt");
        let auto_positions: Vec<usize> = result
            .iter()
            .enumerate()
            .filter_map(|(index, arg)| {
                (arg == "--hostlist-auto=lists/list-auto.txt").then_some(index)
            })
            .collect();

        assert_eq!(auto_positions.len(), 1);
        assert_eq!(
            result[auto_positions[0] - 1],
            "--hostlist-exclude=lists/list-exclude-user.txt"
        );
        assert_eq!(result[auto_positions[0] + 1], "--dpi-desync=fake");
    }

    #[test]
    fn every_imported_strategy_has_a_registered_blob_mapping() {
        for item in imported_strategies::all() {
            for name in item.blobs {
                assert!(
                    imported_strategies::blob_file(name).is_some()
                        || imported_strategies::is_runtime_blob(name),
                    "{} has no blob mapping for {name}",
                    item.id
                );
            }
        }
    }
}
