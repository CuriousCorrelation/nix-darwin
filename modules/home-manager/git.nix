{
  pkgs,
  lib,
  config,
  ...
}: let
  gh = "${pkgs.github-cli}/bin/gh";
  git = "${pkgs.git}/bin/git";

  accountsFile = "${config.home.homeDirectory}/.config/gh-allow/accounts.nix";
  cfg = config.githubAccounts;
  accounts = cfg.accounts;
  labels = lib.attrNames accounts;
  others = lib.filter (l: l != cfg.main) labels;

  # Remotes that belong to an account other than the main one.
  remoteOf = l: let
    a = accounts.${l};
  in
    "(" + lib.concatStringsSep "|" ([(lib.escapeRegex a.host)]
      ++ map (o: "github\\.com[:/]${lib.escapeRegex o}/") a.orgs) + ")";
  otherRemotes = lib.concatStringsSep "|" (map remoteOf others);

  under = a: b: a == b || lib.hasPrefix "${a}/" b;
  pairs = lib.concatMap (i: map (j: [i j]) (lib.filter (j: j > i) labels)) labels;
  overlaps =
    lib.concatMap (p: let
      a = builtins.elemAt p 0;
      b = builtins.elemAt p 1;
    in
      lib.concatMap
      (x: map (y: "${a}:${x} and ${b}:${y}") (lib.filter (y: under x y || under y x) accounts.${b}.dirs))
      accounts.${a}.dirs)
    pairs;
  malformed =
    lib.filter
    (d: d == "" || lib.hasPrefix "/" d || lib.hasPrefix "~" d || lib.hasSuffix "/" d)
    (lib.concatMap (l: accounts.${l}.dirs) labels);
  hosts = map (l: accounts.${l}.host) others;
  badHosts = lib.filter (h: h == "github.com" || h == "ssh.github.com" || lib.count (x: x == h) hosts > 1) hosts;

  allowGuard = a: ''
    case "$PWD/" in
      ${lib.concatMapStrings (d: ''"$HOME/${d}/"*) ;;'' + "\n") a.dirs}  *)
        echo "${a.command}: refused in $PWD, not on its configured directory list" >&2
        exit 1
        ;;
    esac
  '';

  remoteGuard = l: let
    a = accounts.${l};
  in
    if l == cfg.main
    then
      lib.optionalString (others != []) ''
        if ${git} remote -v 2>/dev/null | grep -qE '${otherRemotes}'; then
          echo "${a.command}: refused in a repo of another account" >&2
          exit 1
        fi
      ''
    else ''
      if ${git} rev-parse --git-dir >/dev/null 2>&1 \
        && ! ${git} remote -v 2>/dev/null | grep -qE '${remoteOf l}'; then
        echo "${a.command}: refused outside a repo of ${l}" >&2
        exit 1
      fi
    '';

  ghFor = l: let
    a = accounts.${l};
  in
    pkgs.writeShellScriptBin a.command ''
      ${allowGuard a}
      ${remoteGuard l}
      if [ "$1" = auth ] && [ "$2" = setup-git ]; then
        echo "${a.command}: auth setup-git is refused, git uses SSH" >&2
        exit 1
      fi
      export GH_CONFIG_DIR="$HOME/.config/${a.command}"
      export GIT_SSH_COMMAND="ssh -i $HOME/${a.key} -o IdentitiesOnly=yes"
      exec ${gh} "$@"
    '';

  conditionsOf = l: let
    a = accounts.${l};
  in
    map (d: "gitdir:~/${d}/") a.dirs
    ++ ["hasconfig:remote.*.url:git@${a.host}:**"]
    ++ lib.concatMap (o: [
      "hasconfig:remote.*.url:git@github.com:${o}/**"
      "hasconfig:remote.*.url:https://github.com/${o}/**"
    ])
    a.orgs;

  includesOf = l:
    lib.concatMap (condition: [
      {
        inherit condition;
        contents = {
          user.name = l;
          user.email = "identity-missing@invalid";
          credential.helper = "";
        };
      }
      {
        inherit condition;
        path = "~/.config/git/identity-${l}";
      }
    ])
    (conditionsOf l);

  rewrites = lib.listToAttrs (lib.concatMap (l: let
      a = accounts.${l};
    in
      map (o:
        lib.nameValuePair "url \"git@${a.host}:${o}/\"" {
          insteadOf = [
            "git@github.com:${o}/"
            "ssh://git@github.com/${o}/"
            "https://github.com/${o}/"
          ];
        })
      a.orgs)
    others);
in {
  options.githubAccounts = lib.mkOption {
    type = lib.types.nullOr (lib.types.submodule {
      options = {
        main = lib.mkOption {
          type = lib.types.str;
          description = "Label of the account that owns github.com and the default identity.";
        };
        accounts = lib.mkOption {
          type = lib.types.attrsOf (lib.types.submodule ({name, ...}: {
            options = {
              key = lib.mkOption {type = lib.types.str;};
              dirs = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [];
              };
              orgs = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [];
              };
              host = lib.mkOption {
                type = lib.types.str;
                default = "github-${name}";
              };
              command = lib.mkOption {
                type = lib.types.str;
                default = "gh-${name}";
              };
            };
          }));
        };
      };
    });
    default = null;
    description = "GitHub accounts on this machine, by label, for Git, gh and SSH.";
  };

  config = {
    githubAccounts =
      if builtins.pathExists accountsFile
      then import accountsFile
      else null;

    assertions = lib.optionals (cfg != null) [
      {
        assertion = lib.hasAttr cfg.main accounts;
        message = "githubAccounts.main is ${cfg.main}, not one of: ${lib.concatStringsSep ", " labels}";
      }
      {
        assertion = overlaps == [];
        message = "directories overlap in githubAccounts: ${lib.concatStringsSep ", " overlaps}";
      }
      {
        assertion = malformed == [];
        message = "githubAccounts dirs are paths under $HOME without a leading / or ~ or a trailing /: ${lib.concatStringsSep ", " malformed}";
      }
      {
        assertion = badHosts == [];
        message = "githubAccounts hosts are github.com or repeated: ${lib.concatStringsSep ", " badHosts}";
      }
    ];

    home.packages = [pkgs.git-crypt] ++ (if cfg == null then [pkgs.github-cli] else map ghFor labels);

    programs.git = {
      enable = true;
      settings =
        {
          credential.helper =
            if pkgs.stdenvNoCC.hostPlatform.isDarwin
            then "osxkeychain"
            else "cache --timeout=1000000000";
          commit.verbose = true;
          fetch.prune = true;
          http.sslVerify = true;
          init.defaultBranch = "main";
          pull.rebase = true;
          push.followTags = true;
          push.autoSetupRemote = true;
          push.default = "current";
          push.useForceIfIncludes = true;

          "branch \"main\"".pushRemote = "PROTECTED_BRANCH_NO_PUSH";
          "branch \"master\"".pushRemote = "PROTECTED_BRANCH_NO_PUSH";
          "branch \"develop\"".pushRemote = "PROTECTED_BRANCH_NO_PUSH";
          "branch \"dev\"".pushRemote = "PROTECTED_BRANCH_NO_PUSH";
          "branch \"next\"".pushRemote = "PROTECTED_BRANCH_NO_PUSH";
          "branch \"staging\"".pushRemote = "PROTECTED_BRANCH_NO_PUSH";
          "branch \"production\"".pushRemote = "PROTECTED_BRANCH_NO_PUSH";
          "branch \"patch\"".pushRemote = "PROTECTED_BRANCH_NO_PUSH";
          "branch \"release\"".pushRemote = "PROTECTED_BRANCH_NO_PUSH";

          receive.denyNonFastForwards = true;

          alias = {
            wta = ''!f() { git worktree add -b "$1" "../$1" "''${2:-upstream/patch}"; }; f'';
            wtd = ''!f() { if [ -d "../$1" ]; then git worktree remove "../$1" && git branch -D "$1" 2>/dev/null || true; else echo "Worktree ../$1 does not exist"; fi; }; f'';
            wtl = "worktree list";
            wts = ''!f() { echo "cd ../$1"; }; f'';
          };
        }
        // lib.optionalAttrs (cfg != null) rewrites;

      includes =
        [{path = "~/.config/git/identity";}]
        ++ lib.optionals (cfg != null) (lib.concatMap includesOf others);

      lfs.enable = true;
    };

    programs.delta = {
      enable = false;
      options = {
        side-by-side = true;
        line-numbers = true;
      };
    };

    programs.difftastic = {
      enable = true;
      git.enable = true;
    };
  };
}
