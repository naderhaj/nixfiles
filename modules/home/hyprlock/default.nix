{ pkgs, ... }:
{
  home.packages = [ pkgs.hyprlock ];

  # Lock screen in the style of gvolpe's hyprlock: blurred screenshot of the
  # desktop behind a centered rounded card with a greeting, the NixOS logo
  # and a pill-shaped password field. Triggered by Mod+Alt+L (see niri config).
  home.file.".config/hypr/hyprlock.conf".text = ''
    general {
        hide_cursor = true
    }

    background {
        monitor =
        path = screenshot
        blur_passes = 3
        blur_size = 8
        noise = 0.01
    }

    # Centered card
    shape {
        monitor =
        size = 960, 540
        color = rgba(13, 17, 28, 0.85)
        rounding = 270
        border_size = 1
        border_color = rgba(255, 255, 255, 0.85)
        position = 0, 0
        halign = center
        valign = center
    }

    label {
        monitor =
        text = Enter your password, $USER
        color = rgba(235, 235, 235, 1.0)
        font_size = 22
        font_family = Iosevka
        position = 0, 150
        halign = center
        valign = center
    }

    image {
        monitor =
        path = ${pkgs.nixos-icons}/share/icons/hicolor/256x256/apps/nix-snowflake.png
        size = 130
        rounding = 0
        border_size = 0
        position = 0, 10
        halign = center
        valign = center
    }

    input-field {
        monitor =
        size = 300, 44
        outline_thickness = 0
        rounding = 22
        inner_color = rgba(235, 235, 235, 1.0)
        font_color = rgb(20, 20, 20)
        dots_size = 0.3
        dots_spacing = 0.3
        dots_center = true
        fade_on_empty = false
        placeholder_text =
        check_color = rgba(127, 200, 255, 1.0)
        fail_color = rgba(240, 100, 100, 1.0)
        position = 0, -150
        halign = center
        valign = center
    }
  '';
}
