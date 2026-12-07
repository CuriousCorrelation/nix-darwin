#!/bin/sh
# Writes this machine's accounts and identities outside the repo, then builds.
set -eu

repo_dir="${NIX_DARWIN_DIR:-$HOME/.config}"
accounts="$HOME/.config/gh-allow/accounts.nix"
identities="$HOME/.config/git"

# Reads the terminal so `curl ... | sh` can still ask.
ask() {
  printf '%s' "$1" >/dev/tty
  [ -n "${2:-}" ] && printf ' [%s]' "$2" >/dev/tty
  printf ': ' >/dev/tty
  IFS= read -r answer </dev/tty || answer=""
  [ -n "$answer" ] || answer="${2:-}"
  printf '%s' "$answer"
}

# Asks again until the answer isn't empty.
need() {
  while :; do
    a="$(ask "$@")"
    [ -n "$a" ] && { printf '%s' "$a"; return 0; }
  done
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

# A Nix list of the words in $1, as home paths when $2 is `path`.
nix_list() {
  printf '['
  for x in $1; do
    [ "$2" = path ] && x="$(home_path "$x")"
    printf ' %s' "$(nix_str "$x")"
  done
  printf ' ]'
}

# Asks for one account, appends it to $body and writes its identity file.
account() {
  label="$1"
  identity="$2"
  key="$(home_path "$(need "  SSH key for $label" .ssh/id_ed25519)")"
  dirs="$(ask "  Folders for $label, space separated")"
  name="$(need "  Git name for $label")"
  email="$(need "  Git email for $label")"
  body="$body    $(nix_str "$label") = {
      key = $(nix_str "$key");
      dirs = $(nix_list "$dirs" path);
"
  if [ "$3" = other ]; then
    host="$(need "  SSH host alias for $label" "github-$label")"
    orgs="$(ask "  GitHub organisations for $label, space separated")"
    body="$body      host = $(nix_str "$host");
      orgs = $(nix_list "$orgs" word);
"
  fi
  body="$body    };
"
  printf '[user]\n  name = %s\n  email = %s\n' "$name" "$email" >"$identity"
  echo "Wrote $identity"
}

write_accounts() {
  if [ -e "$accounts" ] && ! yes_no "$accounts exists, replace it" n; then
    return 0
  fi
  mkdir -p "$(dirname "$accounts")" "$identities"
  echo "Labels are short names for GitHub accounts; gh for one is gh-<label>."
  echo "Paths are under your home folder, e.g. .ssh/id_ed25519."
  main="$(need 'Main account label')"
  body=""
  account "$main" "$identities/identity" main
  while yes_no 'Another account on this machine' n; do
    label="$(need 'Account label')"
    account "$label" "$identities/identity-$label" other
  done
  {
    echo "# Written by install.sh, read by nix-darwin."
    echo "{"
    echo "  main = $(nix_str "$main");"
    echo "  accounts = {"
    printf '%s' "$body"
    echo "  };"
    echo "}"
  } >"$accounts"
  echo "Wrote $accounts"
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
  repo_url="${NIX_DARWIN_REPO:-}"
  [ -n "$repo_url" ] || repo_url="$(need 'URL of this repo')"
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

write_accounts
install_lix
clone_repo
build
