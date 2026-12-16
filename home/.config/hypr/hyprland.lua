-- dwm-on-OpenIndiana look for Hyprland 0.57 (Lua config).
-- Flat gray windows with thin light borders over a landscape, no animations,
-- no rounding, no blur, no shadows. dwm-style master layout and keybinds.

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- full path: ~/.local/bin is not always on PATH in a fresh graphical session
local terminal = os.getenv("HOME") .. "/.local/bin/quill"
local menu = 'wmenu-run -f "Nimbus Mono PS Bold 11" -N 222222 -n eeeeee -M 222222 -m eeeeee -S bbbbbb -s 222222'

---- autostart ----
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaybg -m fill -i " .. os.getenv("HOME") .. "/Pictures/Wallpapers/hills.jpg")
    hl.exec_cmd("mako")
    -- lock on lid close / suspend and on `loginctl lock-session` (Super+Shift+L)
    hl.exec_cmd([[swayidle -w before-sleep 'loginctl lock-session; sleep 1' lock 'pidof hyprlock || (hyprlock &)']])
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    -- Bluetooth tray icon (shows in Waybar's tray)
    hl.exec_cmd("blueman-applet")
    -- hl.exec_cmd(terminal .. ' -e fish -C "fastfetch -c rice"')
end)

-- put ~/.local/bin first so launchers find the claude-desktop wrapper there
-- (it starts Claude with GNOME Keyring so the sign-in survives a restart)
hl.env("PATH", os.getenv("HOME") .. "/.local/bin:" .. (os.getenv("PATH") or "/usr/bin"))
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- Qt/KDE apps (Dolphin etc.): use KDE's theme plugin so they follow your
-- Breeze Dark colours instead of the light Qt default.
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")  -- was "kde"; qt6ct avoids needing Plasma

---- look ----
hl.config({
    general = {
        layout = "master",
        gaps_in = 14,
        gaps_out = 34,
        border_size = 2,
        col = {
            active_border = "rgb(bbbbbb)",
            inactive_border = "rgb(444444)",
        },
        resize_on_border = true,
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = { enabled = false },
        blur = { enabled = false },
    },
    animations = { enabled = false },
    master = {
        new_status = "master",
        mfact = 0.55,
    },
    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        background_color = 0xff222222,
    },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        touchpad = {
            natural_scroll = false,
            tap_to_click = true,
        },
    },
})

-- Quill restores its last window size, which can make Hyprland float it.
-- Floating windows always sit above tiled ones, so keep Quill tiled.
hl.window_rule({
    name = "tile-quill",
    match = { class = "^quill$" },
    tile = true,
})

hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

---- keys: dwm defaults plus a few extras ----
local mod = "SUPER"
local function key(k) return mod .. " + " .. k end

hl.bind(key("SHIFT + Return"), hl.dsp.exec_cmd(terminal))
hl.bind(key("Return"), hl.dsp.exec_cmd(terminal))
hl.bind(key("P"), hl.dsp.exec_cmd("fuzzel"))          -- installed apps
hl.bind(key("SHIFT + P"), hl.dsp.exec_cmd(menu))      -- dmenu-style: any command by name
hl.bind(key("E"), hl.dsp.exec_cmd("dolphin"))          -- file manager
hl.bind(key("C"), hl.dsp.window.close())
hl.bind(key("SHIFT + C"), hl.dsp.window.close())  -- dwm's original
hl.bind(key("SHIFT + Q"), hl.dsp.exit())
hl.bind(key("SHIFT + L"), hl.dsp.exec_cmd("loginctl lock-session"))  -- lock screen

hl.bind(key("J"), hl.dsp.layout("cyclenext"))
hl.bind(key("K"), hl.dsp.layout("cycleprev"))
hl.bind(key("SHIFT + J"), hl.dsp.layout("swapnext"))
hl.bind(key("SHIFT + K"), hl.dsp.layout("swapprev"))
hl.bind(key("H"), hl.dsp.layout("mfact -0.05"))
hl.bind(key("L"), hl.dsp.layout("mfact +0.05"))
hl.bind(key("Z"), hl.dsp.layout("swapwithmaster master"))
hl.bind(key("I"), hl.dsp.layout("addmaster"))
hl.bind(key("D"), hl.dsp.layout("removemaster"))

hl.bind(key("SHIFT + Space"), hl.dsp.window.float({ action = "toggle" }))
hl.bind(key("F"), hl.dsp.window.fullscreen())
hl.bind(key("B"), hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))

for i = 1, 9 do
    hl.bind(key(tostring(i)), hl.dsp.focus({ workspace = i }))
    hl.bind(key("SHIFT + " .. i), hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind(key("Tab"), hl.dsp.focus({ workspace = "previous" }))

-- Alt+Tab / Alt+Shift+Tab: step through the windows on the current tag only
-- (left to right, top to bottom). Never switches to another tag.
local function pos(w)
    local a = w.at
    if type(a) ~= "table" then return 0, 0 end
    return a.x or a[1] or 0, a.y or a[2] or 0
end

local function cycle_windows(step)
    local here = hl.get_active_workspace()
    if not here or not here.id then return end
    local list = {}
    for _, w in ipairs(hl.get_windows({ mapped = true })) do
        local ws = w.workspace
        if ws and ws.id == here.id and not w.hidden then
            table.insert(list, w)
        end
    end
    if #list < 2 then return end
    table.sort(list, function(a, b)
        local ax, ay = pos(a)
        local bx, by = pos(b)
        if ax ~= bx then return ax < bx end
        return ay < by
    end)
    local cur = 0
    for i, w in ipairs(list) do
        if w.active then cur = i break end
    end
    local nxt = ((cur - 1 + step) % #list) + 1
    if cur == 0 then nxt = 1 end
    local addr = list[nxt].address
    if addr:sub(1, 2) ~= "0x" then addr = "0x" .. addr end
    hl.dispatch(hl.dsp.focus({ window = "address:" .. addr }))
end

hl.bind("ALT + Tab", function() cycle_windows(1) end)
hl.bind("ALT + SHIFT + Tab", function() cycle_windows(-1) end)

hl.bind(key("mouse:272"), hl.dsp.window.drag(), { mouse = true })
hl.bind(key("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- screenshots to ~/Pictures/Screenshots: whole screen / a region
local shot = '~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png'
hl.bind("Print", hl.dsp.exec_cmd("grim " .. shot))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('grim -g "$(slurp)" ' .. shot))

-- laptop keys
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), held)
