{
  pkgs,
  inputs,
  ...
}: let
  # Links opened inside the Hearthstone Wine prefix (HDT's HSReplay login,
  # account pages) cannot reach the desktop's browser from the steam-run
  # sandbox: a browser started there fails to find the running one and opens
  # a "Close Zen" dialog instead, which also knocks the nested desktop out of
  # fullscreen. Wine's winebrowser is pointed at this script (see
  # hearthstone-setup); it passes the link over a FIFO in the host directory
  # bound into the sandbox, and `hearthstone` opens it outside.
  hsUrlFifo = "/tmp/.wine-1000/open-url";
  hsOpenUrl = pkgs.writeShellScript "hearthstone-open-url" ''
    [ -p ${hsUrlFifo} ] || exit 1
    # Bounded, so a stale FIFO with no reader cannot hang winebrowser.
    exec ${pkgs.coreutils}/bin/timeout 3 ${pkgs.bash}/bin/bash -c \
      'printf "%s\n" "$1" > "$2"' _ "$1" ${hsUrlFifo}
  '';
in {
  services.hyprsunset = {
    enable = true; # start as a user service on login

    transitions = {
      # Apply warm profile every night at 22:00
      night = {
        calendar = "*-*-* 22:30:00";
        requests = [
          ["temperature" "2500"] # lower = warmer
          # [ "gamma" "85" ]         # optional: 85% perceived brightness
        ];
      };

      # Reset to normal every morning at 06:00
      day = {
        calendar = "*-*-* 06:00:00";
        requests = [
          ["identity"] # disables the tint
          # [ "gamma" "100" ]        # optional: reset gamma to 100%
        ];
      };
    };
  };

  # Minimal mako: simple toast notifications with gitlab dark theme
  services.mako = {
    enable = true;
    settings = {
      anchor = "top-right";
      background-color = "#28262b";
      text-color = "#ececef";
      border-color = "#535158";
      border-radius = 8;
      border-size = 1;
      default-timeout = 5000;
      font = "JetBrains Mono 12";
      height = 100;
      width = 350;
      padding = "10";
      margin = "10";
      layer = "overlay";

      "urgency=low" = {
        default-timeout = 3000;
      };

      "urgency=high" = {
        default-timeout = 10000;
      };

      "app-name=Spotify" = {
        invisible = 1;
      };
    };
  };

  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true; # Enable if using XWayland
    package = pkgs.bibata-cursors; # Example package
    name = "Bibata-Modern-Classic"; # Cursor theme name
    size = 16;
  };

  # Dark GTK theme + dark color-scheme preference.
  # color-scheme = prefer-dark is what the gtk portal reports to Chromium/Vivaldi,
  # turning the white page right-click (context) menu dark.
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  services.hyprpaper = {
    enable = true;

    settings = {
      ipc = "on"; # or: true

      splash = false;
      splash_offset = 2.0;

      preload = [
        "/home/misha/wallpapers/main.png"
      ];

      wallpaper = [
        "DP-3,contain:/home/misha/wallpapers/main.png"
      ];
    };
  };

  programs.waybar = {
    enable = true;
    settings = {
      mainBar = {
        layer = "top";
        position = "bottom";
        height = 28;
        margin-bottom = 6;
        margin-left = 8;
        margin-right = 8;
        spacing = 0;
        mode = "dock";
        exclusive = true;

        modules-left = [];
        modules-center = ["clock"];
        modules-right = ["tray"];

        tray = {
          icon-size = 18;
          spacing = 10;
        };

        clock = {
          interval = 1;
          format = "{:%A • %H:%M • %d/%m}";
          tooltip-format = "<tt><big>{calendar}</big></tt>";
          calendar = {
            mode = "year";
            mode-mon-col = 3;
            week-start = 1;
            on-scroll = 1;
            format = {
              months = "<span color='#e9be74'><b>{}</b></span>";
              days = "<span color='#ececef'><b>{}</b></span>";
              weekdays = "<span color='#d99530'><b>{}</b></span>";
              today = "<span color='#f57f6c'><b><u>{}</u></b></span>";
            };
          };
          actions = {
            on-click-right = "mode";
            on-click-forward = "tz_up";
            on-click-backward = "tz_down";
            on-scroll-up = "shift_up";
            on-scroll-down = "shift_down";
          };
        };
      };
    };

    style = ''
      /* GitLab Dark theme for Waybar */
      * {
        border: none;
        border-radius: 0;
        font-family: \"JetBrains Mono\", monospace;
        font-size: 13px;
        min-height: 0;
      }

      window#waybar {
        background-color: transparent;
        border-radius: 12px;
        color: #ececef;
      }

      #clock {
        background-color: #28262b;
        color: #ececef;
        padding: 6px 16px;
        border-radius: 10px;
        border: 1px solid #434248;
        font-weight: bold;
        font-size: 14px;
        box-shadow: 0 2px 4px rgba(0, 0, 0, 0.3);
      }

      #clock:hover {
        background-color: #333238;
        border-color: #737278;
      }

      #tray {
        background-color: #28262b;
        color: #ececef;
        padding: 6px 16px;
        border-radius: 10px;
        border: 1px solid #434248;
        margin-left: 8px;
        box-shadow: 0 2px 4px rgba(0, 0, 0, 0.3);
      }

      #tray > .passive {
        -gtk-icon-effect: dim;
      }

      #tray > .needs-attention {
        -gtk-icon-effect: highlight;
        background-color: #f57f6c;
      }

      tooltip {
        background-color: #28262b;
        border: 1px solid #434248;
        border-radius: 8px;
        color: #ececef;
      }

      tooltip label {
        color: #ececef;
      }
    '';
  };

  programs.wofi = {
    enable = true;

    settings = {
      show = "drun";
      prompt = "run:";
      allow_markup = true;
      width = 720;
      height = 360;
      lines = 10;
    };

    # GitLab Dark theme (cool dark grays with orange accent)
    style = ''
      /* ----- GitLab Dark palette ----- */
      /* https://gitlab.com - dark mode UI colors */
      @define-color bg        #1f1e24;  /* darkest background */
      @define-color bg-alt    #28262b;  /* normal dark background */
      @define-color surface   #333238;  /* gray-900 */
      @define-color text      #ececef;  /* text */
      @define-color subtext   #bfbfc3;  /* gray-200 */
      @define-color accent    #d99530;  /* orange */
      @define-color accent2   #7fb6ed;  /* blue */

      /* ----- base widgets ----- */
      * { font-family: JetBrainsMono Nerd Font, monospace; font-size: 14px; }
      window {
        background: @bg;
        border-radius: 10px;
        border: 1px solid alpha(@accent, 0.25);
      }
      #outer-box { padding: 12px; }
      #input {
        margin-bottom: 10px;
        padding: 8px 10px;
        background: @surface;
        color: @text;
        border-radius: 8px;
        border: 1px solid alpha(@accent, 0.20);
      }
      #scroll {
        background: @bg-alt;
        border-radius: 8px;
        padding: 6px;
      }
      #list { background: transparent; }

      /* ----- rows ----- */
      #entry {
        padding: 6px 8px;
        border-radius: 6px;
        color: @text;
      }
      #entry:hover   { background: alpha(@accent2, 0.12); }
      #entry:selected{
        background: alpha(@accent, 0.20);
        outline: 1px solid alpha(@accent, 0.35);
      }
      #text, #text:selected { color: @text; }

      /* optional: hide scrollbar */
      scrollbar { background: transparent; }
    '';
  };

  # hypridle aborts on startup when it cannot find a config, and systemd keeps
  # restarting it: the crashed boot on Aug 31 hit 10,684 restarts, one coredump
  # every 10s, and idle-lock never worked. home-manager only writes
  # ~/.config/hypr/hypridle.conf when `settings` is non-empty, so `enable` alone
  # is not enough. Absolute store paths because the user unit has a bare PATH.
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "${pkgs.procps}/bin/pidof hyprlock || ${pkgs.hyprlock}/bin/hyprlock";
        before_sleep_cmd = "${pkgs.systemd}/bin/loginctl lock-session";
        after_sleep_cmd = "${pkgs.hyprland}/bin/hyprctl dispatch dpms on";
      };

      listener = [
        {
          timeout = 600; # 10 min -> lock
          on-timeout = "${pkgs.systemd}/bin/loginctl lock-session";
        }
        {
          timeout = 900; # 15 min -> screen off
          on-timeout = "${pkgs.hyprland}/bin/hyprctl dispatch dpms off";
          on-resume = "${pkgs.hyprland}/bin/hyprctl dispatch dpms on";
        }
      ];
    };
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        no_fade_in = true;
        no_fade_out = true;
        hide_cursor = false;
        grace = 0;
        disable_loading_bar = true;
      };

      background = [
        {
          monitor = "";
          path = "/home/misha/wallpapers/main.png";
          blur_passes = 2;
          contrast = 1;
          brightness = 0.5;
          vibrancy = 0.2;
          vibrancy_darkness = 0.2;
        }
      ];

      input-field = [
        {
          monitor = "";
          size = "250, 60";
          outline_thickness = 2;
          dots_size = 0.2;
          dots_spacing = 0.35;
          dots_center = true;
          outer_color = "rgba(0, 0, 0, 0)";
          inner_color = "rgba(40, 38, 43, 0.8)"; # gitlab dark background with transparency
          font_color = "rgb(236, 236, 239)"; # gitlab text foreground
          fade_on_empty = false;
          rounding = -1;
          check_color = "rgb(217, 149, 48)"; # gitlab orange
          placeholder_text = "Input Password...";
          hide_input = false;
          position = "0, -200";
          halign = "center";
          valign = "center";
        }
      ];

      label = [
        {
          monitor = "";
          text = "cmd[update:1000] echo \"$(date +\"%A, %B %d\")\"";
          color = "rgba(236, 236, 239, 0.75)"; # gitlab text foreground with transparency
          font_size = 22;
          font_family = "JetBrains Mono";
          position = "0, 300";
          halign = "center";
          valign = "center";
        }
        {
          monitor = "";
          text = "cmd[update:1000] echo \"$(date +\"%-I:%M\")\"";
          color = "rgba(236, 236, 239, 0.75)"; # gitlab text foreground with transparency
          font_size = 95;
          font_family = "JetBrains Mono Nerd Font";
          position = "0, 200";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };

  # Hearthstone runs from Battle.net in its own Wine prefix under Proton
  # Experimental, with steam-run supplying the FHS environment Proton expects.
  # There is no Steam client: steamcmd fetches Proton with an anonymous login.
  # GE-Proton from nixpkgs is no substitute, because HDT's memory reader could
  # not see the game under it.
  #
  # `hearthstone-setup` downloads Proton, creates the prefix and installs HDT
  # with the .NET it needs; running it again updates Proton. The first
  # `hearthstone` launch then installs Battle.net, which installs the game.
  #
  # Hearthstone Deck Tracker (unpacked into ~/Games/HDT, it updates itself)
  # runs in the same prefix with Proton's wine. It must share the game's
  # wineserver to see the Hearthstone process, but the Steam FHS sandbox gives
  # every invocation a private /tmp, where wine keeps the server socket. Bind
  # the host's socket directory in so both launchers reach one wineserver.
  #
  # HDT's overlay is a transparent layered window. Hyprland shows each X11
  # window through rootless XWayland, where that window's cleared areas never
  # reach the screen (stale popups, black background). So `hearthstone` runs
  # everything inside a rootful XWayland instead: one fullscreen Wayland
  # window holding its own X11 desktop, where picom composites the overlay
  # the way a normal X11 session does.
  home.packages = let
    hsRun =
      (pkgs.steam.override {
        extraBwrapArgs = ["--bind" "/tmp/.wine-1000" "/tmp/.wine-1000"];
      }).run;
    env = ''
      proton="$HOME/.local/share/proton-experimental"
      steamcmdHome="$HOME/.local/share/steamcmd"
      # Proton requires this and copies Steam client files from it when they
      # exist; steamcmd's root stands in for the missing client.
      export STEAM_COMPAT_CLIENT_INSTALL_PATH="$steamcmdHome/.local/share/Steam"
      export STEAM_COMPAT_DATA_PATH="$HOME/Games/battlenet"
      export WINEPREFIX="$STEAM_COMPAT_DATA_PATH/pfx"
      hdtDir="$HOME/Games/HDT"
      # Stable path to hsOpenUrl for the prefix's registry; store paths change.
      openUrl="$HOME/.local/share/hearthstone/open-url"
      install -d -m 700 /tmp/.wine-1000
    '';

    # Opens the links hsOpenUrl passes over the FIFO in the desktop's browser,
    # until the nested desktop closes. Only http(s): anything running in the
    # prefix can write here.
    urlForwarder = pkgs.writeShellScript "hearthstone-url-forwarder" ''
      fifo=${hsUrlFifo}
      rm -f "$fifo"
      mkfifo -m 600 "$fifo"
      # Read-write, so opening never blocks waiting for a writer.
      exec 3<>"$fifo"
      while ${pkgs.xorg.xdpyinfo}/bin/xdpyinfo -display :2 >/dev/null 2>&1; do
        IFS= read -r -t 5 url <&3 || continue
        case "$url" in
          http://* | https://*) ${pkgs.xdg-utils}/bin/xdg-open "$url" >/dev/null 2>&1 & ;;
        esac
      done
      rm -f "$fifo"
    '';

    hearthstoneSetup = pkgs.writeShellScriptBin "hearthstone-setup" ''
      set -eu
      ${env}
      if ${pkgs.procps}/bin/pgrep -f 'Battle\.net\.exe|Hearthstone\.exe|HearthstoneDeckTracker\.exe' >/dev/null; then
        echo "Close Battle.net, Hearthstone and HDT first." >&2
        exit 1
      fi
      tmp=$(mktemp -d)
      trap 'rm -rf "$tmp"' EXIT

      echo ">> Proton Experimental"
      mkdir -p "$steamcmdHome"
      HOME="$steamcmdHome" ${pkgs.steamcmd}/bin/steamcmd \
        +@sSteamCmdForcePlatformType linux +force_install_dir "$proton" \
        +login anonymous +app_info_update 1 +app_update 1493710 validate +quit
      [ -x "$proton/proton" ] || { echo "Proton download failed." >&2; exit 1; }

      if [ ! -e "$WINEPREFIX/system.reg" ]; then
        echo ">> Wine prefix"
        mkdir -p "$STEAM_COMPAT_DATA_PATH"
        ${hsRun}/bin/steam-run "$proton/proton" run wineboot
      fi
      ${hsRun}/bin/steam-run "$proton/files/bin/wineserver" -w

      # HDT needs .NET. Proton's Wine fails its installers with error 1603, the
      # nixpkgs one does not. winetricks skips what is already installed. The
      # .NET installers leave the prefix on an older Windows version; msdelta,
      # which HDT's updater needs, wants Windows 10.
      echo ">> .NET, fonts and msdelta for HDT"
      (
        wine=${pkgs.wineWowPackages.stable}/bin
        export WINE=$wine/wine WINESERVER=$wine/wineserver PATH=$wine:$PATH
        ${pkgs.winetricks}/bin/winetricks -q dotnet472 corefonts dotnet48
        $wine/wine winecfg /v win10
        ${pkgs.winetricks}/bin/winetricks -q msdelta
        $wine/wineserver -w
      )

      echo ">> Link hand-off to the desktop browser"
      WINEFSYNC=1 ${hsRun}/bin/steam-run "$proton/files/bin/wine" reg add \
        'HKCU\Software\Wine\WineBrowser' /v Browsers /t REG_SZ /d "$openUrl" /f
      ${hsRun}/bin/steam-run "$proton/files/bin/wineserver" -w

      if [ ! -e "$hdtDir/HearthstoneDeckTracker.exe" ]; then
        # The installer is a Squirrel bundle. Unpack it into the layout its
        # updater expects rather than running it under Wine.
        echo ">> Hearthstone Deck Tracker"
        ${pkgs.curl}/bin/curl -fL -o "$tmp/HDT-Installer.exe" \
          https://hdt-downloads-hongkong.s3.ap-east-1.amazonaws.com/HDT-Installer.exe
        ${pkgs.p7zip}/bin/7z x -y -o"$tmp/res" "$tmp/HDT-Installer.exe" >/dev/null
        nupkg=$(echo "$tmp"/res/*-full.nupkg)
        version=$(basename "$nupkg" -full.nupkg)
        version=''${version##*-}
        mkdir -p "$hdtDir/packages" "$hdtDir/app-$version"
        cp "$nupkg" "$tmp/res/RELEASES" "$hdtDir/packages/"
        cp "$tmp/res/Update.exe" "$hdtDir/"
        ${pkgs.unzip}/bin/unzip -q "$nupkg" 'lib/net472/*' -d "$tmp/app"
        mv "$tmp/app/lib/net472/"* "$hdtDir/app-$version/"
        cp "$hdtDir/app-$version/HearthstoneDeckTracker_ExecutionStub.exe" "$hdtDir/HearthstoneDeckTracker.exe"
      fi

      echo "Done. Run hearthstone; its first launch installs Battle.net."
    '';

    battlenet = pkgs.writeShellScriptBin "battlenet" ''
      set -eu
      ${env}
      launcher="$WINEPREFIX/drive_c/Program Files (x86)/Battle.net/Battle.net Launcher.exe"
      if [ ! -e "$launcher" ]; then
        # First launch: the installer starts Battle.net when it finishes.
        setup="$STEAM_COMPAT_DATA_PATH/Battle.net-Setup.exe"
        if ! ${pkgs.curl}/bin/curl -fL -o "$setup" \
          'https://downloader.battle.net/download/getInstaller?os=win&installer=Battle.net-Setup.exe'; then
          rm -f "$setup"
          ${pkgs.libnotify}/bin/notify-send Battle.net \
            "Couldn't download the installer from downloader.battle.net. Check that the VPN lets it through."
          exit 1
        fi
        exec ${hsRun}/bin/steam-run "$proton/proton" run "$setup"
      fi
      exec ${hsRun}/bin/steam-run "$proton/proton" run "$launcher" "$@"
    '';

    # Start Battle.net first; HDT launched before it can keep Battle.net from
    # starting. WINEFSYNC matches the game's sync method (Bob's Buddy crashes
    # otherwise).
    hdt = pkgs.writeShellScriptBin "hdt" ''
      ${env}
      export WINEFSYNC=1
      cd "$hdtDir"
      # HDT's own log stops dead on a crash; Wine's output holds the reason.
      # Keep the previous run's, since the usual fix is starting HDT again.
      log="''${XDG_STATE_HOME:-$HOME/.local/state}/hdt/wine.log"
      mkdir -p "$(dirname "$log")"
      [ -f "$log" ] && mv "$log" "$log.1"
      exec ${hsRun}/bin/steam-run "$proton/files/bin/wine" HearthstoneDeckTracker.exe "$@" >"$log" 2>&1
    '';

    # Wine windows get no decorations; the game fills the nested desktop.
    # Maximized, not fullscreen: Openbox raises a fullscreen window above
    # "always on top" ones, which would hide HDT's overlay. Set Hearthstone's
    # own display mode to windowed (1920x1080) for the same reason.
    openboxRc = pkgs.writeText "hearthstone-openbox-rc.xml" ''
      <?xml version="1.0" encoding="UTF-8"?>
      <openbox_config xmlns="http://openbox.org/3.4/rc">
        <applications>
          <application class="steam_proton">
            <decor>no</decor>
          </application>
          <application class="steam_proton" title="Hearthstone">
            <decor>no</decor>
            <maximized>yes</maximized>
          </application>
        </applications>
      </openbox_config>
    '';

    hearthstone = pkgs.writeShellScriptBin "hearthstone" ''
      set -u
      ${env}
      # Links leave the nested desktop for the real one.
      hostDisplay=''${DISPLAY:-}
      export DISPLAY=:2
      pgrep=${pkgs.procps}/bin/pgrep
      xdpyinfo=${pkgs.xorg.xdpyinfo}/bin/xdpyinfo

      if [ ! -x "$proton/proton" ] || [ ! -e "$hdtDir/HearthstoneDeckTracker.exe" ]; then
        ${pkgs.libnotify}/bin/notify-send Hearthstone "Run hearthstone-setup in a terminal first."
        exit 1
      fi

      # HDT's memory reader only attaches reliably once the game has loaded.
      startHdtAfterGame() {
        until $pgrep -f 'Hearthstone\.exe' >/dev/null; do
          $xdpyinfo >/dev/null 2>&1 || return
          sleep 2
        done
        $pgrep -f 'HearthstoneDeckTracker\.exe' >/dev/null && return
        sleep 20
        exec ${hdt}/bin/hdt
      }

      # Already running (the nested desktop stays until its window closes):
      # bring it up instead of failing to start a second X server on :2.
      if $xdpyinfo >/dev/null 2>&1; then
        ${pkgs.hyprland}/bin/hyprctl dispatch workspace 9 >/dev/null
        [ -p ${hsUrlFifo} ] || DISPLAY=$hostDisplay ${urlForwarder} &
        $pgrep -f 'Battle\.net\.exe' >/dev/null || ${battlenet}/bin/battlenet &
        startHdtAfterGame &
        exit 0
      fi

      ${pkgs.xwayland}/bin/Xwayland "$DISPLAY" -fullscreen -geometry 1920x1080 -noreset &
      xwayland=$!
      # Wine outlives its display: without this, a headless Battle.net keeps
      # running, and the next launch only hands off to it and shows nothing.
      stop() {
        kill "$xwayland" 2>/dev/null
        ${hsRun}/bin/steam-run "$proton/files/bin/wineserver" -k
      }
      trap stop EXIT

      until $xdpyinfo >/dev/null 2>&1; do
        kill -0 "$xwayland" 2>/dev/null || exit 1
        sleep 0.2
      done

      ${pkgs.openbox}/bin/openbox --config-file ${openboxRc} &
      ${pkgs.picom}/bin/picom --backend glx --vsync &
      DISPLAY=$hostDisplay ${urlForwarder} &
      ${battlenet}/bin/battlenet &
      startHdtAfterGame &

      wait "$xwayland"
    '';
  in [hearthstoneSetup battlenet hdt hearthstone];

  home.file.".local/share/hearthstone/open-url".source = hsOpenUrl;

  xdg.desktopEntries.hearthstone = {
    name = "Hearthstone";
    genericName = "Hearthstone with Deck Tracker";
    exec = "hearthstone";
    terminal = false;
    categories = ["Game"];
  };

  xdg.desktopEntries.battlenet = {
    name = "Battle.net";
    genericName = "Game Launcher";
    exec = "battlenet";
    terminal = false;
    categories = ["Game"];
  };

  xdg.desktopEntries.hdt = {
    name = "Hearthstone Deck Tracker";
    genericName = "Deck Tracker";
    exec = "hdt";
    terminal = false;
    categories = ["Game"];
  };

  xdg.desktopEntries.zen = {
    name = "Zen Browser";
    genericName = "Web Browser";
    exec = "zen %u";
    terminal = false;
    categories = ["Network" "WebBrowser"];
    mimeType = ["text/html" "x-scheme-handler/http" "x-scheme-handler/https"];
  };

  # Set Zen Browser as default browser and VLC as default video player
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "zen.desktop";
      "x-scheme-handler/http" = "zen.desktop";
      "x-scheme-handler/https" = "zen.desktop";
      "x-scheme-handler/about" = "zen.desktop";
      "x-scheme-handler/unknown" = "zen.desktop";
      "application/pdf" = "zen.desktop";

      # Video files - VLC as default
      "video/mp4" = "vlc.desktop";
      "video/mpeg" = "vlc.desktop";
      "video/quicktime" = "vlc.desktop";
      "video/x-msvideo" = "vlc.desktop";
      "video/x-ms-wmv" = "vlc.desktop";
      "video/x-flv" = "vlc.desktop";
      "video/webm" = "vlc.desktop";
      "video/3gpp" = "vlc.desktop";
      "video/mp2t" = "vlc.desktop";
      "video/x-matroska" = "vlc.desktop";
    };
  };
}
