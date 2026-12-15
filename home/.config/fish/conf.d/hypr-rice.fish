# Hyprland-only tweaks from the hypr-rice setup. Does nothing in KDE or other sessions.
if set -q HYPRLAND_INSTANCE_SIGNATURE; and status is-interactive
    set -g fish_greeting
    # "(user /current/dir) " like the OpenIndiana prompt in the photo
    function fish_prompt
        printf '(%s %s) ' $USER $PWD
    end
    function fish_right_prompt
    end
    function fish_mode_prompt
    end
end
