
reset=$'\033[0m'
bold=$'\033[1m'
dim=$'\033[2m'
mauve=$'\033[38;2;181;140;182m'
blue=$'\033[38;2;131;156;212m'
green=$'\033[38;2;77;180;101m'
red=$'\033[38;2;207;64;110m'

step() {
  printf '\n%s::%s %s%s%s\n' "$mauve" "$reset" "$bold" "$*" "$reset"
}

ok() {
  printf '%s✔%s %s\n' "$green" "$reset" "$*"
}

usage() {
  printf '%srebuild%s %s[command]%s\n\n' "$bold" "$reset" "$dim" "$reset"
  printf '  %ssystem%s   switch the finix system\n' "$blue" "$reset"
  printf '  %shome%s     activate home-manager\n' "$blue" "$reset"
  printf '  %sall%s      system, then home (default)\n' "$blue" "$reset"
  printf '  %supdate%s   update flake inputs, then all\n' "$blue" "$reset"
}

stage() {
  if [ -d "$flake/.git" ]; then
    git -C "$flake" add --all
  fi
}

rebuild_system() {
  step "system ($host)"
  stage
  sudo nixos-rebuild switch --flake "$flake#$host"
  ok "system switched"
}

rebuild_home() {
  step "home ($user)"
  stage
  local out
  out=$(nix build --no-link --print-out-paths "$flake#homeConfigurations.$user.activationPackage")
  HOME_MANAGER_BACKUP_EXT=hm-backup "$out/activate"
  ok "home activated"
}

update_inputs() {
  step "flake update"
  (cd "$flake" && nix flake update)
  ok "inputs updated"
}

case "${1:-all}" in
  system)
    rebuild_system
    ;;
  home)
    rebuild_home
    ;;
  all)
    rebuild_system
    rebuild_home
    ;;
  update)
    update_inputs
    rebuild_system
    rebuild_home
    ;;
  -h | --help | help)
    usage
    ;;
  *)
    printf '%serror:%s unknown command: %s\n\n' "$red" "$reset" "$1" >&2
    usage >&2
    exit 1
    ;;
esac
