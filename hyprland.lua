-- ====================================================================
-- HYPRLAND LUA CONFIGURATION (Hyprland 0.57+)
-- Restaurada para Gabriel (InnerLevel / Cozy Setup)
-- ====================================================================

------------------
---- MONITORS ----
------------------
-- Pantalla Principal (Portátil)
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = 1.0,
})

-- Pantalla Externa (Clonando/Espejo a la principal)
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "auto",
    scale    = 1.0,
    mirror   = "eDP-1",
})

-- Regla genérica de respaldo
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})


---------------------
---- MY PROGRAMS ----
---------------------
local terminal       = "kitty"
local browser        = "/home/gabriel/Downloads/zen.linux-x86_64/zen/zen"
local fileManager    = "thunar"
local menu           = "pkill rofi || rofi -show drun -modi drun,filebrowser,run,window"
local wofiMenu       = "pkill wofi || wofi --show drun"
local overviewMenu   = "/home/gabriel/.config/hypr/scripts/OverviewToggle.sh"
local wallpaperMenu  = "/home/gabriel/.config/hypr/UserScripts/WallpaperSelect.sh"


-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function () 
    -- Fondo de pantalla restaurado
    hl.exec_cmd("swaybg -i /home/gabriel/Pictures/wallpapers/sunset.jpeg -m fill")
    -- Barra Waybar
    hl.exec_cmd("systemctl --user restart waybar")
    -- Notificaciones y polkit
    hl.exec_cmd("swaync")
    hl.exec_cmd("/home/gabriel/.config/hypr/scripts/Polkit.sh")
    -- Gestor de portapapeles
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    -- Handy speech-to-text (tray + CLI triggers)
    hl.exec_cmd("handy --start-hidden")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("GDK_BACKEND", "wayland,x11,*")


-----------------------
---- LOOK AND FEEL ----
-----------------------
local wallust = {
    color0  = "rgba(313131aa)",
    color10 = "rgba(45404caa)",
    color12 = "rgb(896A76)",
    color14 = "rgb(92A55A)",
}
do
    local home = os.getenv("HOME")
    local f = io.open(home .. "/.config/hypr/wallust/wallust-hyprland.conf", "r")
    if f then
        for line in f:lines() do
            local var, hex = line:match("%$([%w_]+)%s*=%s*rgb%((%x+)%)")
            if var and hex then
                wallust[var] = "rgb(" .. hex .. ")"
            end
        end
        f:close()
    end
end

hl.config({
    general = {
        gaps_in  = 2,
        gaps_out = 0,
        border_size = 2,
        col = {
            active_border   = { colors = { wallust.color12 or "rgb(896A76)", wallust.color14 or "rgb(92A55A)" }, angle = 45 },
            inactive_border = wallust.color10 or "rgba(595959aa)",
        },
        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,
        active_opacity   = 1.0,
        inactive_opacity = 0.95,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 6,
            passes    = 2,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Curvas y animaciones suaves
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })

hl.config({
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_status = "master",
    },
    binds = {
        workspace_back_and_forth = 1,
        allow_workspace_cycles   = true,
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
})


---------------------------------------------------
---- INPUT (TECLADO EN ESPAÑOL Y CONFIGURACIÓN) ----
---------------------------------------------------
hl.config({
    input = {
        kb_layout  = "es",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        numlock_by_default = true,
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
})

-- hl.gesture({
--     fingers   = 3,
--     direction = "horizontal",
--     action    = "workspace"
-- })


---------------------------------------
---- WORKSPACE RULES (LAYOUTS) --------
---------------------------------------
-- Workspace 1: El centro de mando (Master)
hl.workspace_rule({ workspace = "1", layout = "master" })
-- Workspace 2: El caos creativo (Dwindle)
hl.workspace_rule({ workspace = "2", layout = "dwindle" })
-- Workspace 3: Inmersión total (Master)
hl.workspace_rule({ workspace = "3", layout = "master" })


---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"

-- Lanzadores y gestión de ventanas
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + R",      hl.dsp.exec_cmd(wofiMenu))
hl.bind(mainMod .. " + W",      hl.dsp.exec_cmd(wallpaperMenu))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("/home/gabriel/.config/hypr/UserScripts/WallpaperEffects.sh"))
hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
hl.bind(mainMod .. " + C",      hl.dsp.window.close())
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + SPACE",  hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",      hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + J",      hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + M",      hl.dsp.layout("swapwithmaster"))
hl.bind(mainMod .. " + SHIFT + O", hl.dsp.layout("orientationnext"))

-- Navegador Zen Browser
hl.bind(mainMod .. " + B",          hl.dsp.exec_cmd(browser))

-- Handy speech-to-text
hl.bind(mainMod .. " + T",          hl.dsp.exec_cmd("/home/gabriel/.config/hypr/scripts/handy_toggle.sh"))

-- Waybar: alternar y refrescar
hl.bind(mainMod .. " + SHIFT + B",  hl.dsp.exec_cmd("killall -SIGUSR1 waybar || systemctl --user restart waybar"))
hl.bind(mainMod .. " + ALT + R",    hl.dsp.exec_cmd("systemctl --user restart waybar; /home/gabriel/.config/hypr/scripts/Refresh.sh"))

-- Kitty Aesthetics menu (live preview for themes, fonts, size, opacity, padding, cursor)
hl.bind(mainMod .. " + ALT + K",    hl.dsp.exec_cmd("/home/gabriel/.config/hypr/scripts/Kitty_aesthetics.sh"))

-- Navegación de foco con teclas de flecha
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Mover ventanas con teclas de flecha
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.move({ direction = "down" }))

-- Navegación de espacios de trabajo (Workspaces 1-10)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Mover / redimensionar con el ratón
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Controles multimedia y brillo del portátil
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"),                                 { locked = true })
hl.bind("XF86AudioPause",       hl.dsp.exec_cmd("playerctl play-pause"),                           { locked = true })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"),                           { locked = true })
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"),                             { locked = true })

-- Capturas de pantalla
hl.bind(mainMod .. " + PRINT",  hl.dsp.exec_cmd("/home/gabriel/.config/hypr/scripts/ScreenShot.sh --now"))
hl.bind("PRINT",                hl.dsp.exec_cmd("/home/gabriel/.config/hypr/scripts/ScreenShot.sh --area"))


--------------------------------
---- WINDOWS RULES -------------
--------------------------------
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})
