{ config, pkgs, ... }:

let
  snapshotScript = pkgs.writeShellApplication {
    name = "vault3-btrfs-snapshot";
    runtimeInputs = with pkgs; [
      btrfs-progs
      coreutils
      findutils
      gnugrep
    ];
    text = ''
      SOURCE_SUBVOL="/mnt/vault3/@data"
      SNAPSHOT_DIR="/mnt/vault3/.snapshots"
      MAX_SNAPSHOTS=168
      PROTECTED_SUBVOL_ID="257"
      DRY_RUN="false"

      # Abort immediately if source subvolume is not mounted/present
      if ! btrfs subvolume show "$SOURCE_SUBVOL" >/dev/null 2>&1; then
        echo "ERROR: $SOURCE_SUBVOL is not a valid mounted Btrfs subvolume. Aborting."
        exit 1
      fi

      mkdir -p "$SNAPSHOT_DIR"

      TIMESTAMP="$(date +"%Y-%m-%d-%H%M")"
      NEW_SNAPSHOT="$SNAPSHOT_DIR/$TIMESTAMP"

      if [ ! -e "$NEW_SNAPSHOT" ]; then
        echo "Creating read-only snapshot: $NEW_SNAPSHOT"
        btrfs subvolume snapshot -r "$SOURCE_SUBVOL" "$NEW_SNAPSHOT"
      fi

      # Collect prunable snapshots inside .snapshots (excluding subvolume ID 257) sorted oldest -> newest
      PRUNABLE_SNAPSHOTS=()
      while IFS= read -r snap; do
        # Verify item is actually a Btrfs subvolume before considering it
        if ! SUBVOL_INFO="$(btrfs subvolume show "$snap" 2>/dev/null)"; then
          echo "Skipping non-subvolume path: $snap"
          continue
        fi

        if echo "$SUBVOL_INFO" | grep -Eq "^[[:space:]]*Subvolume ID:[[:space:]]*$PROTECTED_SUBVOL_ID$"; then
          echo "Skipping protected subvolume $PROTECTED_SUBVOL_ID: $snap"
          continue
        fi

        PRUNABLE_SNAPSHOTS+=("$snap")
      done < <(find "$SNAPSHOT_DIR" -mindepth 1 -maxdepth 1 -type d | sort)

      TOTAL="''${#PRUNABLE_SNAPSHOTS[@]}"
      echo "Current prunable snapshot count: $TOTAL (max: $MAX_SNAPSHOTS)"

      if [ "$TOTAL" -gt "$MAX_SNAPSHOTS" ]; then
        DELETE_COUNT=$((TOTAL - MAX_SNAPSHOTS))
        for ((i = 0; i < DELETE_COUNT; i++)); do
          OLD_SNAP="''${PRUNABLE_SNAPSHOTS[$i]}"

          # Hard safety check: refuse to delete anything outside /mnt/vault3/.snapshots/
          if [[ "$OLD_SNAP" != /mnt/vault3/.snapshots/* ]]; then
            echo "SAFETY ABORT: Refusing to delete path outside snapshot directory: $OLD_SNAP"
            exit 1
          fi

          if [ "$DRY_RUN" = "true" ]; then
            echo "DRY RUN: Would delete oldest snapshot: $OLD_SNAP"
          else
            echo "Deleting oldest snapshot: $OLD_SNAP"
            btrfs subvolume delete "$OLD_SNAP"
          fi
        done
      fi
    '';
  };
in
{
  systemd.services.vault3-btrfs-snapshot = {
    description = "Take and prune Btrfs snapshots for /mnt/vault3/@data";
    after = [ "mnt-vault3.mount" ];
    requires = [ "mnt-vault3.mount" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${snapshotScript}/bin/vault3-btrfs-snapshot";
    };
  };

  systemd.timers.vault3-btrfs-snapshot = {
    description = "Run Btrfs snapshots every 2 hours";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "00/2:00:00";
      Persistent = true;
      Unit = "vault3-btrfs-snapshot.service";
    };
  };
}
