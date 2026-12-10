-- xcyOS hyprland.lua — three-tier ownership (v6, ADR-035):
--   1. SYSTEM defaults: /usr/share/xcyos/defaults/hypr/*.lua (updated by
--      the distro; each require is its own protected Lua scope)
--   2. THIS file: your overrides (edit freely; migrations never touch it)
--   3. MACHINE-written files (theme output, xcy config set) — required
--      below under pcall so a missing file never blocks the session
-- Hyprland 0.57 dropped hyprlang (.conf); this is the Lua shape.
require("/usr/share/xcyos/defaults/hypr/00-env")
require("/usr/share/xcyos/defaults/hypr/10-daemons")
require("/usr/share/xcyos/defaults/hypr/20-input")
require("/usr/share/xcyos/defaults/hypr/30-look")
require("/usr/share/xcyos/defaults/hypr/40-keybinds")
require("/usr/share/xcyos/defaults/hypr/50-rules")

-- machine-written tiers (pcall: optional by construction)
pcall(require, "xcy-theme")   -- xcy theme output (hypr colors)
pcall(require, "xcy")         -- xcy config set overrides

-- your overrides below — later hl.config() calls merge over the system
-- defaults (Hyprland merges every hl.config() call):
-- hl.config({ general = { gaps_in = 6 } })
