# ~/.config/fish/config.fish
# Previous version: config.fish.bak-2026-12-12
#
# This used to just source /usr/share/cachyos-fish-config/cachyos-config.fish.
# The useful parts of that file are copied below, minus the broken or noisy ones.

# --- PATH (needed by scripts too, so it comes before the interactive check) ---
fish_add_path -g ~/.local/bin ~/.cargo/bin
test -f ~/.fish_profile; and source ~/.fish_profile

status is-interactive; or exit

# --- Notifications when a long command finishes (CachyOS "done" plugin) -----
test -f /usr/share/cachyos-fish-config/conf.d/done.fish; and source /usr/share/cachyos-fish-config/conf.d/done.fish
set -g __done_min_cmd_duration 10000
set -g __done_notification_urgency_level low

# --- Greeting ----------------------------------------------------------------
# No fastfetch on every new shell. Run `fastfetch` yourself when you want it.
set -g fish_greeting

# --- Colors --------------------------------------------------------------------
# Syntax highlighting colors. Preview others with `fish_config theme demo`,
# list them with `fish_config theme list`.
fish_config theme choose catppuccin-mocha --color-theme=dark

# --- Prompt (pure) -------------------------------------------------------------
# Two lines: directory, git branch and timing on top, ❯ underneath.
set -g pure_color_primary         blue
set -g pure_color_info            cyan
set -g pure_color_mute            brblack
set -g pure_color_success         green
set -g pure_color_danger          red
set -g pure_color_warning         yellow
set -g pure_color_git_branch      magenta
set -g pure_color_git_dirty       yellow
set -g pure_shorten_prompt_current_directory_length 1   # ~/.c/fish instead of /home/ace/.config/fish
set -g pure_truncate_prompt_current_directory_keeps 3
set -g pure_threshold_command_duration 3
set -g pure_show_jobs true
set -g pure_show_exit_status true

# Same as pure's own version, but without the leading ~ (~/Quill shows as Quill,
# and your home folder itself shows as "home").
function _pure_parse_directory --argument-names max_path_length
    set -l folder (fish_prompt_pwd_dir_length=$pure_shorten_prompt_current_directory_length prompt_pwd)
    if test -n "$max_path_length"; and test (string length -- $folder) -gt $max_path_length
        set folder (fish_prompt_pwd_dir_length=1 prompt_pwd)
    end
    if test "$pure_truncate_prompt_current_directory_keeps" -ge 1
        set folder (string split / -- $folder | tail -n $pure_truncate_prompt_current_directory_keeps | string join /)
    end
    set folder (string replace -r '^~/' '' -- $folder)
    test "$folder" = '~'; and set folder home
    echo $folder
end

# --- Man pages through bat ---------------------------------------------------------
set -gx MANROFFOPT -c
set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"

# --- !! and !$ ---------------------------------------------------------------------
# Typing !! inserts the last command (so `sudo !!` works), !$ its last argument.
function __history_previous_command
    switch (commandline -t)
        case '!'
            commandline -t $history[1]
            commandline -f repaint
        case '*'
            commandline -i !
    end
end

function __history_previous_command_arguments
    switch (commandline -t)
        case '!'
            commandline -t ''
            commandline -f history-token-search-backward
        case '*'
            commandline -i '$'
    end
end

bind ! __history_previous_command
bind '$' __history_previous_command_arguments

# --- Listing -------------------------------------------------------------------------
# Plain `ls` no longer shows hidden files and a long listing every time.
alias ls 'eza --group-directories-first --icons=auto'
alias la 'eza -a --group-directories-first --icons=auto'
alias ll 'eza -l --git --group-directories-first --icons=auto'
alias lla 'eza -al --git --group-directories-first --icons=auto'
alias lt 'eza -T --level=2 --group-directories-first --icons=auto'

# --- Abbreviations (expand as you type, so history shows the real command) ----------
abbr -a .. 'cd ..'
abbr -a ... 'cd ../..'
abbr -a .... 'cd ../../..'
abbr -a gs 'git status -sb'
abbr -a gd 'git diff'
abbr -a gl 'git log --oneline --graph -20'

# Pacman / CachyOS
abbr -a update 'sudo cachyos-rate-mirrors && sudo pacman -Syu'
abbr -a mirror 'sudo cachyos-rate-mirrors'
abbr -a cleanup 'sudo pacman -Rns (pacman -Qtdq)'
abbr -a fixpacman 'sudo rm /var/lib/pacman/db.lck'
abbr -a grubup 'sudo grub-mkconfig -o /boot/grub/grub.cfg'
abbr -a jctl 'journalctl -p 3 -xb'
alias big "expac -H M '%m\t%n' | sort -h | nl"
alias rip "expac --timefmt='%Y-%m-%d %T' '%l\t%n %v' | sort | tail -200 | nl"

alias grep 'grep --color=auto'
alias wget 'wget -c'

function history
    builtin history --show-time='%F %T ' $argv
end

alias neofetch fastfetch
