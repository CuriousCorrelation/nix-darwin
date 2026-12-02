{
  config,
  inputs,
  machine,
  pkgs,
  ...
}: let
  accountsFile = "${machine.homeDirectory}/.config/gh-allow/accounts.nix";
  schemes = config.programs.wezterm.colorSchemes;
  mkTheme = name: {palette, muted, error, caution, highlight, accent}:
  {
    name = "themes/${name}-theme.el";
    path = pkgs.writeText "${name}-theme.el" ''
      ;;; ${name}-theme.el -*- lexical-binding: t; -*-

      (deftheme ${name} "WezTerm's Adventure palette.")

      (custom-theme-set-faces
       '${name}
       '(default ((t (:background "${palette.background}" :foreground "${palette.foreground}"))))
       '(cursor ((t (:background "${palette.cursor_bg}"))))
       '(region ((t (:background "${palette.selection_bg}" :foreground "${palette.selection_fg}" :extend t))))
       '(fringe ((t (:inherit default))))
       '(line-number ((t (:inherit default :foreground "${muted}"))))
       '(line-number-current-line ((t (:inherit default :weight bold))))
       '(hl-line ((t (:background "${highlight}" :extend t))))
       '(highlight ((t (:background "${highlight}" :foreground "${palette.foreground}"))))
       '(mode-line ((t (:inherit default :underline "${muted}"))))
       '(mode-line-inactive ((t (:inherit default :foreground "${muted}"))))
       '(minibuffer-prompt ((t (:inherit default :weight bold))))
       '(font-lock-comment-face ((t (:foreground "${muted}"))))
       '(font-lock-doc-face ((t (:inherit font-lock-comment-face))))
       '(font-lock-keyword-face ((t (:inherit default :weight bold))))
       '(font-lock-function-name-face ((t (:foreground "${accent}"))))
       '(font-lock-string-face ((t (:inherit default))))
       '(font-lock-type-face ((t (:inherit default :weight bold))))
       '(font-lock-constant-face ((t (:inherit default))))
       '(font-lock-builtin-face ((t (:inherit default))))
       '(font-lock-variable-name-face ((t (:inherit default))))
       '(link ((t (:foreground "${accent}" :underline t))))
       '(error ((t (:foreground "${error}" :weight bold))))
       '(warning ((t (:foreground "${caution}" :weight bold))))
       '(flymake-error ((t (:underline (:color "${error}" :style wave)))))
       '(flymake-warning ((t (:underline (:color "${caution}" :style wave))))))

      (provide-theme '${name})
    '';
  };
in {
  imports = [inputs.doom-emacs.homeModule];

  githubAccounts =
    if builtins.pathExists accountsFile
    then import accountsFile
    else null;

  programs.doom-emacs = {
    enable = true;
    emacs = pkgs.emacs-nox;
    doomDir = pkgs.linkFarm "doom-config" ([
      {
        name = "init.el";
        path = pkgs.writeText "init.el" ''
          ;;; init.el -*- lexical-binding: t; -*-

          (doom! :completion
                 vertico

                 :ui
                 doom
                 modeline
                 (popup +defaults)

                 :editor
                 evil

                 :emacs
                 undo

                 :os
                 macos
                 (tty +osc)

                 :tools
                 direnv
                 (lsp +eglot)
                 tree-sitter

                 :lang
                 emacs-lisp
                 (javascript +lsp +tree-sitter)
                 (rust +lsp +tree-sitter)
                 (web +lsp +tree-sitter)

                 :config
                 (default +bindings +smartparens))
        '';
      }
      {
        name = "config.el";
        path = pkgs.writeText "config.el" ''
          ;;; config.el -*- lexical-binding: t; -*-

          (defun adventure-theme-for-appearance ()
            "Returns the Adventure theme for the macOS appearance."
            (with-temp-buffer
              (if (and (zerop (call-process "/usr/bin/defaults" nil '(t nil) nil
                                             "read" "-g" "AppleInterfaceStyle"))
                       (progn (goto-char (point-min)) (looking-at-p "Dark")))
                  'adventure-dark
                'adventure-light)))

          (defun adventure-refresh-theme ()
            "Sets the theme from the macOS appearance."
            (let ((theme (adventure-theme-for-appearance)))
              (unless (eq doom-theme theme)
                (when (memq doom-theme '(adventure-dark adventure-light))
                  (disable-theme doom-theme))
                (setq doom-theme theme)
                (doom-init-theme-h))))

          (setq doom-theme (if noninteractive 'adventure-light (adventure-theme-for-appearance)))
          (unless noninteractive
            (run-with-timer 5 5 #'adventure-refresh-theme))

          ;; Nix installs the grammars.
          (setq treesit-auto-install-grammar nil)

          (add-to-list 'auto-mode-alist '("\\.jsx\\'" . js-mode))

          (after! eglot
            (add-to-list 'eglot-server-programs
                         '(((web-mode :language-id "html")
                            (html-ts-mode :language-id "html")
                            (mhtml-ts-mode :language-id "html"))
                           . ("vscode-html-language-server" "--stdio"))))
        '';
      }
      {
        name = "packages.el";
        path = pkgs.writeText "packages.el" ''
          ;;; packages.el -*- no-byte-compile: t; -*-

          ;; Doom's modules declare the packages, Nix pins them.
        '';
      }
    ] ++ [
      (mkTheme "adventure-light" (with schemes.adventure_light; {
        palette = schemes.adventure_light;
        muted = builtins.elemAt ansi 0;
        error = builtins.elemAt ansi 1;
        caution = builtins.elemAt brights 5;
        highlight = builtins.elemAt brights 6;
        accent = selection_bg;
      }))
      (mkTheme "adventure-dark" (with schemes.adventure; {
        palette = schemes.adventure;
        muted = builtins.elemAt ansi 6;
        error = builtins.elemAt brights 1;
        caution = builtins.elemAt ansi 3;
        highlight = builtins.elemAt brights 0;
        accent = builtins.elemAt brights 4;
      }))
    ]);
    experimentalFetchTree = true;

    extraPackages = epkgs: [
      (epkgs.treesit-grammars.with-grammars (grammars: with grammars; [
        tree-sitter-css
        tree-sitter-html
        tree-sitter-javascript
        tree-sitter-jsdoc
        tree-sitter-json
        tree-sitter-rust
        tree-sitter-tsx
        tree-sitter-typescript
      ]))
    ];

    extraBinPackages = [
      config.programs.fd.package
      config.programs.git.package
      config.programs.ripgrep.package
    ] ++ (with pkgs; [
      cargo
      clippy
      devenv
      direnv
      nix
      nodejs
      rust-analyzer
      rustc
      rustfmt
      typescript-language-server
      vscode-langservers-extracted
    ]);
  };
}
