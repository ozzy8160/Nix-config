{  pkgs, ... }:
  {
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
      withUWSM = true;
    };
    environment.systemPackages = with pkgs; [
      awww
      blueman
      brightnessctl
      dunst
      gearlever
      grim
      hyprcursor
      hyprlock
      hypridle
      hyprpolkitagent
      kdePackages.kdenlive
      nemo
      networkmanagerapplet
      pywal
      rofi
      searxng
      slurp
      sway
      pavucontrol
      pulseaudio
      pipewire
      qimgv
      wf-recorder
      waybar
      xclip
    ];
}
