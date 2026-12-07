#!/bin/sh
# Writes this Mac's identity files outside the repo, then builds.
set -eu

repo_url="https://github.com/CuriousCorrelation/nix-darwin"
repo_dir="${NIX_DARWIN_DIR:-$HOME/.config}"
identity="$HOME/.config/git/identity"
accounts="$HOME/.config/gh-allow/accounts.nix"

# Reads the terminal so `curl ... | sh` can still ask.
ask() {
  printf '%s' "$1" >/dev/tty
  [ -n "${2:-}" ] && printf ' [%s]' "$2" >/dev/tty
  printf ': ' >/dev/tty
  IFS= read -r answer </dev/tty || answer=""
  [ -n "$answer" ] || answer="${2:-}"
  printf '%s' "$answer"
}

yes_no() {
  case "$(ask "$1 (y/n)" "$2")" in
    y | Y | yes) return 0 ;;
    *) return 1 ;;
  esac
}

# A path under $HOME without a leading ~/ or / or a trailing /.
home_path() {
  printf '%s' "$1" | sed -e "s|^$HOME/||" -e 's|^~/||' -e 's|^/||' -e 's|/*$||'
}

nix_str() {
  printf '"%s"' "$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\${/\\${/g')"
}

nix_dirs() {
  for d in $1; do
    printf '      %s\n' "$(nix_str "$(home_path "$d")")"
  done
}

keep_existing() {
  [ -e "$1" ] && ! yes_no "$1 exists, replace it" n
}

write_identity() {
  keep_existing "$identity" && return 0
  default_name="$(id -F 2>/dev/null || printf '%s' "$USER")"
  name="$(ask 'Git name' "$default_name")"
  email="$(ask 'Git email')"
  mkdir -p "$(dirname "$identity")"
  printf '[user]\n  name = %s\n  email = %s\n' "$name" "$email" >"$identity"
  echo "Wrote $identity"
}

write_accounts() {
  yes_no 'Keep a personal and a work GitHub account apart on this Mac' n || return 0
  keep_existing "$accounts" && return 0

  echo "Paths are under your home folder, e.g. Lab/oss or .ssh/id_ed25519."
  p_command="$(ask 'Personal gh command' gh-personal)"
  p_key="$(home_path "$(ask 'Personal SSH key' .ssh/id_ed25519)")"
  p_dirs="$(ask 'Personal repo folders, space separated')"

  w_command="$(ask 'Work gh command' gh-work)"
  w_org="$(ask 'Work GitHub organisation')"
  w_host="$(ask 'Work SSH host alias' github-work)"
  w_key="$(home_path "$(ask 'Work SSH key' .ssh/id_ed25519_work)")"
  w_root="$(home_path "$(ask 'Work folder' Lab/work)")"
  w_dirs="$(ask 'Work repo folders, space separated' "$w_root")"
  w_name="$(ask 'Work Git name' "$(id -F 2>/dev/null || printf '%s' "$USER")")"
  w_email="$(ask 'Work Git email')"
  w_identity=".config/git/work-identity"

  mkdir -p "$(dirname "$accounts")"
  {
    echo "# Written by install.sh, read by nix-darwin."
    echo "{"
    echo "  personal = {"
    echo "    command = $(nix_str "$p_command");"
    echo "    key = $(nix_str "$p_key");"
    echo "    dirs = ["
    nix_dirs "$p_dirs"
    echo "    ];"
    echo "  };"
    echo "  work = {"
    echo "    command = $(nix_str "$w_command");"
    echo "    host = $(nix_str "$w_host");"
    echo "    org = $(nix_str "$w_org");"
    echo "    key = $(nix_str "$w_key");"
    echo "    root = $(nix_str "$w_root");"
    echo "    name = $(nix_str "$w_name");"
    echo "    identityFile = $(nix_str "$w_identity");"
    echo "    dirs = ["
    nix_dirs "$w_dirs"
    echo "    ];"
    echo "  };"
    echo "}"
  } >"$accounts"
  printf '[user]\n  name = %s\n  email = %s\n' "$w_name" "$w_email" >"$HOME/$w_identity"
  echo "Wrote $accounts and ~/$w_identity"
}

install_lix() {
  command -v nix >/dev/null 2>&1 && return 0
  yes_no 'Nix is missing, install Lix' y || {
    echo "Install Lix, then run this again." >&2
    exit 1
  }
  curl -sSf -L https://install.lix.systems/lix | sh -s -- install
  # Puts nix on PATH for the rest of this script.
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
}

clone_repo() {
  [ -d "$repo_dir/.git" ] && return 0
  # git clone fails on a non-empty ~/.config, checkout stops before
  # overwriting a file
  mkdir -p "$repo_dir"
  git -C "$repo_dir" init -q
  git -C "$repo_dir" remote add origin "$repo_url"
  git -C "$repo_dir" fetch -q origin main
  git -C "$repo_dir" checkout -q -b main --track origin/main
}

build() {
  yes_no 'Build and switch to the config now' y || return 0
  flake="$repo_dir#default"
  if command -v darwin-rebuild >/dev/null 2>&1; then
    sudo darwin-rebuild switch --impure --flake "$flake"
  else
    sudo nix --extra-experimental-features 'nix-command flakes' \
      run nix-darwin/master#darwin-rebuild -- switch --impure --flake "$flake"
  fi
}

write_identity
write_accounts
install_lix
clone_repo
build
