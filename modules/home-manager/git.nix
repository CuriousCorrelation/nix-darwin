{
  pkgs,
  lib,
  config,
  ...
}: let
  gh = "${pkgs.github-cli}/bin/gh";
  git = "${pkgs.git}/bin/git";

  accounts = config.githubAccounts;
  personal = accounts.personal;
  work = accounts.work;
  workRemote = "(${work.host}|github\\.com[:/]${work.org}/)";
  accountsFile = "${config.home.homeDirectory}/.config/gh-allow/accounts.nix";

  under = a: b: a == b || lib.hasPrefix "${a}/" b;
  overlaps =
    lib.concatMap
    (p: map (w: "${p} and ${w}") (lib.filter (w: under p w || under w p) work.dirs))
    personal.dirs;
  personalUnderWork = lib.filter (p: under work.root p) personal.dirs;
  malformed =
    lib.filter
    (d: d == "" || lib.hasPrefix "/" d || lib.hasPrefix "~" d || lib.hasSuffix "/" d)
    (personal.dirs ++ work.dirs ++ [work.root]);

  allowGuard = name: dirs: ''
    case "$PWD/" in
      ${lib.concatMapStrings (d: ''"$HOME/${d}/"*) ;;'' + "\n") dirs}  *)
        echo "${name}: refused in $PWD, not on its configured directory list" >&2
        exit 1
        ;;
    esac
  '';

  setupGitGuard = name: ''
    if [ "$1" = auth ] && [ "$2" = setup-git ]; then
      echo "${name}: auth setup-git is refused, git uses SSH" >&2
      exit 1
    fi
  '';

  ghPersonal = pkgs.writeShellScriptBin personal.command ''
    ${allowGuard personal.command personal.dirs}
    case "$PWD/" in
      "$HOME/${work.root}/"*)
        echo "${personal.command}: refused under ~/${work.root}, use ${work.command}" >&2
        exit 1
        ;;
    esac
    if ${git} remote -v 2>/dev/null | grep -qE '${workRemote}'; then
      echo "${personal.command}: refused in a ${work.command} repo, use ${work.command}" >&2
      exit 1
    fi
    ${setupGitGuard personal.command}
    export GH_CONFIG_DIR="$HOME/.config/${personal.command}"
    exec ${gh} "$@"
  '';

  ghWork = pkgs.writeShellScriptBin work.command ''
    ${allowGuard work.command work.dirs}
    if ${git} rev-parse --git-dir >/dev/null 2>&1 \
      && ! ${git} remote -v 2>/dev/null | grep -qE '${workRemote}'; then
      echo "${work.command}: refused outside a ${work.org} repo, use ${personal.command}" >&2
      exit 1
    fi
    ${setupGitGuard work.command}
    export GH_CONFIG_DIR="$HOME/.config/${work.command}"
    export GIT_SSH_COMMAND="ssh -i $HOME/${work.key} -o IdentitiesOnly=yes"
    exec ${gh} "$@"
  '';

  workConditions = [
    "gitdir:~/${work.root}/"
    "hasconfig:remote.*.url:git@${work.host}:**"
    "hasconfig:remote.*.url:git@github.com:${work.org}/**"
    "hasconfig:remote.*.url:https://github.com/${work.org}/**"
  ];
in {
  options.githubAccounts = lib.mkOption {
    type = lib.types.nullOr (lib.types.submodule {
      options = let
        string = lib.mkOption {type = lib.types.str;};
        dirs = lib.mkOption {type = lib.types.listOf lib.types.str;};
        account = {
          command = string;
          key = string;
          inherit dirs;
        };
      in {
        personal = lib.mkOption {type = lib.types.submodule {options = account;};};
        work = lib.mkOption {
          type = lib.types.submodule {
            options = account // {
              host = string;
              org = string;
              root = string;
              name = string;
              identityFile = string;
            };
          };
        };
      };
    });
    default = null;
    description = "Personal and work GitHub accounts for Git, gh and SSH.";
  };

  config = {
    githubAccounts =
      if builtins.pathExists accountsFile
      then import accountsFile
      else null;

    assertions = lib.optionals (accounts != null) [
      {
        assertion = overlaps == [];
        message = "gh account lists overlap in githubAccounts: ${lib.concatStringsSep ", " overlaps}";
      }
      {
        assertion = personalUnderWork == [];
        message = "personal entries under work.root in githubAccounts: ${lib.concatStringsSep ", " personalUnderWork}";
      }
      {
        assertion = malformed == [];
        message = "entries in githubAccounts are paths under $HOME without a leading / or ~ or a trailing /: ${lib.concatStringsSep ", " malformed}";
      }
    ];

    home.packages = [pkgs.git-crypt] ++ (if accounts == null then [pkgs.github-cli] else [ghPersonal ghWork]);

    programs.git = {
      enable = true;
      settings = {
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
      } // lib.optionalAttrs (accounts != null) {
        "url \"git@${work.host}:${work.org}/\"".insteadOf = [
          "git@github.com:${work.org}/"
          "ssh://git@github.com/${work.org}/"
          "https://github.com/${work.org}/"
        ];
      };

      includes = [{path = "~/.config/git/identity";}] ++ lib.optionals (accounts != null) (
        builtins.concatMap (condition: [
          {
            inherit condition;
            contents = {
              user.name = work.name;
              user.email = "identity-missing@invalid";
              credential.helper = "";
            };
          }
          {
            inherit condition;
            path = "~/${work.identityFile}";
          }
        ])
        workConditions
      );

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
