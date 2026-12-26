# dotfiles

first iteration of my Arch hyprland setup: ICARUS

              @@                                                                                   
             @@@@               *:                                                                 
              -=**@            #-@                                                                 
               #*.+-@@       @*%                                                                   
             @  #% =::@    @@@                                                   @@                
          @**@   =* -::@                                              @@       +.@                 
        @*@       @# =#@* @@          @                           @*=*       +:-@                  
                @  #=#@.@-%.@       @ @                         @-+      @@@*#                     
                 %=@@= @% % @#     #.@    @*@                  @             @@:=#@                
                 @@ -@ -#:% :+*@ @#%      @-:*                              @@-:@@. -@             
                  @=-=@** -%%= =           @-- #  @%                      @@%@%@  @@= =            
                    @ =@#:+ :#:=           %@@@  =#+@                      * -@   =.@ @@           
                      @+=#=:=+ %@        @    @: @   @@                    *@  @@ # # @+           
                   *@  @@*@%+: : :    %-%      @:#  * +@                 %@   @@  *.+=**@          
                   # @   @%##: +*  @ #:         @=: + : + =@                  :# @ #* % %          
                    #:%   = *#++==:-:           @=   @# =  @    %@#=:        :-@#@ #::@ @          
                      @@   @==#@#* == +=        @: . @.    #   @@+%%**#    @-@  @ =+ :% =          
                            @==###%+ :=  @      @@:   ==   =@ @@=  =@@@@  @  @@**-+*.-= :@         
                             @ -*@**# :   :@     @@    *   =@ @@@@@% +%@    @ #.-=%-:#+ =          
                              @--=#*=%*@# : =+@% @@#     + -@@#@@@@@%:#@    .:= @ @-+:* +          
                               @#=*#.#@@.=.:   -=*@@  . :@#@@@%@@@@@@@@    @ =:**@@::: :@          
                           @=*- %=- - *@    #  - + ==    = *= =#@@@@@@  @:@ @**%@+-#.*             
                          @:@@@@@%: #=  ##=##@:==:=  .  -:.#*#+#:@@    @@*=% *#@+%#=--:@           
                         @+@%@@@#@*:. @-@#:  .=+   -      ==      -@  @=#=@%@%%@@#@#  @            
                       @+=#@@@%@@@+=#@++@@@@@+@#@@=  -.   :    :    .@+=@@@=@@#   . :@             
                      @= ::@@@   @@@:+%@**@#@@@@@@@= =:=##:        +#@@@:     .:+*@@               
                     @=:  #:=       @@@@: #*@@@@@@@%::@@#:  - :+#=.= -+=-.-###%%+%@                
                    @@. :+*@            @@@@@@@#@@@@@@@-=  =. =@%@:*-=*#=:::=@@                    
                   @=  #@                     @@@@@@@@@@@@@@@@@@@%=:%@@@@@@@                       
               @@@@ .@@                              @@@        @:  :@                             
             @* -:-@=-                                          @@*  @                             
                @@@%-#                                           @+=   @                           
                                                                  @@+*  =                          
                                                                     @@#- -: *@                    
                                                                        @%@=:@                     
                                                                             @@                    



## whats included

| category | Contents |
|---|---|
| **Window manager** | `config/hypr/` — Hyprland 0.56.2 Lua config (`hyprland.lua`, `keybinds.lua`, `rules.lua`, `hyprlock.conf`, `scripts/`, `lua/`) |
| **Wallpaper engine** | `config/hyprlax/` — Hyprlax 4-layer parallax config, sets, presets, `switch_wallpaper.sh` |
| **Bar** | `config/waybar/` — `config.jsonc`, `style.css`, `scripts/` |
| **Terminal** | `config/kitty/` — `kitty.conf` |
| **Launcher** | `config/rofi/` — `config.rasi`, `colors.rasi`, `themes/` |
| **Notifications** | `config/dunst/` — `dunstrc` |
| **Shell** | `home/` — `.bashrc`, `.bash_profile`, `.zshrc`, `.profile`, `.local/bin/env`, `.hyprlax_reload_wrapper.sh` |
| **Other** | `config/btop/`, `cava/`, `fastfetch/`, `gtk-3.0/`, `gtk-4.0/`, `nwg-look/`, `quickshell/`, `hyprexpose/`, `wlogout/`, `systemd/`, `opencode/`, `spicetify/` |
| **Wallpapers** | `wallpapers/` — ~59 images across `Wallpapers/`, `WallpaperPresets/`, `Non-themed wallpapaers/` |
| **bin** | `bin/` — Spicetify custom apps, extensions, themes, JS helpers |
| **Packages** | `packages/` — `pacman.txt`, `aur.txt`, `flatpak.txt`, `pip.txt` |

## specific items you may need to change for your specific device

- `config/hypr/hyprland.lua` — monitor name `eDP-1` (laptop display)
- `config/waybar/config.jsonc` — `hwmon-path` for temperature, `interface: "wlp0s20f3"` for network
- `config/fastfetch/config.jsonc` — references `/home/icarus/Pictures/fastfetch-ascii-art.png` (update path if your username differs)
- Absolute paths throughout (`/home/icarus/...`) — replace with your actual username

## installation process

```bash

git clone https://github.com/<your-username>/dotfiles.git ~/dotfiles
cd ~/dotfiles


chmod +x install.sh
./install.sh


```

this does the following:
1. Backs up any existing config files to `~/.dotfiles-backup-<timestamp>/`
2. Symlinks `~/dotfiles/config/*` into `~/.config/`
3. Symlinks `~/dotfiles/home/*` into `~`
4. Copies wallpapers to `~/Pictures/`
5. Symlinks `~/dotfiles/bin/*` into `~/bin/`
6. Optionally installs packages from `packages/` lists

existing files are renamed out of the way first instead of being disabled

## Packages

Install everything manually (or via the installer):

```bash
# Official repos
sudo pacman -S --needed - < packages/pacman.txt

# AUR (requires yay)
yay -S --needed - < packages/aur.txt

# Flatpaks — see packages/flatpak.txt

# pip
pip install --user -r packages/pip.txt
```

## Setup

```bash
cd ~/dotfiles
git init
git add .
git commit -m "Initial dotfiles backup"
git remote add origin https://github.com/<your-username>/dotfiles.git
git branch -M main
git push -u origin main
```

## NOT INCLUDED

- **Spicetify** (~11 MB) — install via `spicetify-cli` 
- **private keys / vpn information** — `~/.gnupg/`, `~/.pki/`, `*.key`, `certificate.crt`, `private.key` 
