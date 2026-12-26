-- ~/.config/hypr/rules.lua -- Migrated from rules.conf -- Docs: [https://wiki.hypr.land/Configuring/Basics/Window-Rules/]

local window_opacity = 0.7

hl.layer_rule({ match = { namespace = "rofi" }, blur = true, ignore_alpha = 0.15, })

-- Opacity rule for your regular apps
hl.window_rule({ name = "opacity-apps", match = { class = ".*" }, opacity = window_opacity, })

-- No opacity rule for these apps (exact class match for known variants)
hl.window_rule({ name = "no-opacity-firefox", match = { class = "^(firefox|Firefox)$" }, opacity = 1.0, })
hl.window_rule({ name = "no-opacity-opera", match = { class = "^(opera|Opera)$" }, opacity = 1.0, })
hl.window_rule({ name = "no-opacity-nautilus", match = { class = "^org.gnome.Nautilus$" }, opacity = 1.0, })
hl.window_rule({ name = "no-opacity-discord", match = { class = "^(discord|Discord)$" }, opacity = 1.0, })

hl.window_rule({ name = "float-soffice-test", match = { class = "soffice" }, float = true, })
hl.window_rule({ name = "float-pavucontrol", match = { class = "^(pavucontrol)$" }, float = true, })
hl.window_rule({ name = "float-nm-connection-editor", match = { class = "^(nm-connection-editor)$" }, float = true, })
hl.window_rule({ name = "float-blueman-manager", match = { class = "^(blueman-manager)$" }, float = true, })
hl.window_rule({ name = "float-open-file", match = { title = "^(Open File)$" }, float = true, })
hl.window_rule({ name = "float-save-file", match = { title = "^(Save File)$" }, float = true, })

-- Make Obsidian float by default
hl.window_rule({ name = "obsidian-float", match = { class = "Obsidian" }, float = true, })

-- Ensure kitty terminals always tile properly (no float, no fullscreen, no maximize)
hl.window_rule({ name = "kitty-tiling", match = { class = "kitty" }, float = false, fullscreen = false, maximize = false })

-- hl.window_rule({ name = "overskride-tiling", match = { class = "overskride" }, float = true, fullscreen = false, maximize = false })