{ pkgs, ... }:

{
  security.wrappers.btop = {
    owner = "root";
    group = "root";
    capabilities = "cap_perfmon=ep";
    source = "${pkgs.btop}/bin/btop";
  };

  environment.pathsToLink = [ "/share/bash-completion" ];

  environment.variables._ZO_DOCTOR = "0";

  environment.variables = {
    HISTSIZE = "999999";
    HISTFILESIZE = "999999";
    HISTCONTROL = "ignoreboth";
    HISTTIMEFORMAT = "%F %T";
    GRAVEYARD = "$HOME/.local/share/graveyard";
  };

  systemd.user.services.clean-graveyard = {
    description = "Clean old files from rip2 graveyard";
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      GRAVEYARD_DIR="''${GRAVEYARD:-$HOME/.local/share/graveyard}"
      if [ -d "$GRAVEYARD_DIR" ]; then
        ${pkgs.findutils}/bin/find "$GRAVEYARD_DIR" -mindepth 1 -mtime +30 -delete
      fi
    '';
  };

  systemd.user.timers.clean-graveyard = {
    description = "Daily cleanup of rip2 graveyard files older than 30 days";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
    };
  };

  programs = {
    command-not-found.enable = false;
    nix-index.enable = true;
    bash = {
      completion.enable = true;
      loginShellInit = ''
        if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
          start-hyprland
        fi
      '';
      interactiveShellInit = ''
        if [ -f ~/.cache/wal/sequences ]; then
          (cat ~/.cache/wal/sequences &)
        fi

        eval "$(pay-respects bash --alias)"
        eval "$(zoxide init bash)"
        eval "$(fzf --bash)"
        fastfetch

        # Bind CTRL-f to insert 'zl' followed by a newline
        bind '"\C-f":"zl\n"'

        unalias ll 2>/dev/null
        ll() {
          lsd -alh "$@"
        }

        zl() {
          if [ -n "$1" ]; then
            z "$@" && ll
          else
            z - && ll
          fi
        }

        mkdrg() {
          mkdir -p "$1" && cd "$1"
        }

        cdls() {
          if [ -n "$1" ]; then
            builtin cd "$@" && ll
          else
            builtin cd && ll
          fi
        }
      '';
      shellAliases = {
        grep = "rg";
        b = "cd ..";
        h = "history | rg ";
        v = "nvim";
        sv = "sudo nvim";
        updt = ''nix flake update && sudo nixos-rebuild switch --flake .#"$HOSTNAME"'';
        ebrc = "v ~/.dotfiles/flakes/bash.nix"; # adjust if nested deeper
        ll = "lsd -alh";
        cp = "cp -i";
        mv = "mv -i";
        tree = "tree -s -h --du";
        dh = "df -h";
        rm = "rip";
        rebootsafe = "sudo shutdown -r now";
        rebootforce = "sudo shutdown -r -n now";
        sj = "ssh ryan@192.168.1.58";
        sg = "ssh ryan@192.168.1.39";
        sn = "kitty +kitten ssh ryan@192.168.1.67";
        revault = "sshfs -o allow_other,default_permissions ryan@192.168.1.67:/mnt/vault3 /mnt/vault3";
      };
    };
  };
}
