{
  config,
  inputs,
  machine,
  pkgs,
  ...
}: let
  accountsFile = "${machine.homeDirectory}/.config/gh-allow/accounts.nix";
in {
  imports = [inputs.doom-emacs.homeModule];

  githubAccounts =
    if builtins.pathExists accountsFile
    then import accountsFile
    else null;

  programs.doom-emacs = {
    enable = true;
    emacs = pkgs.emacs-nox;
    doomDir = pkgs.linkFarm "doom-config" [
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
                 (evil +everywhere)

                 :emacs
                 undo

                 :os
                 macos
                 (tty +osc)

                 :tools
                 direnv
                 (lsp +eglot)
                 magit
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

          (defun doom-one-theme-for-appearance ()
            "Returns the Doom One theme for the macOS appearance."
            (with-temp-buffer
              (if (and (zerop (call-process "/usr/bin/defaults" nil '(t nil) nil
                                             "read" "-g" "AppleInterfaceStyle"))
                       (progn (goto-char (point-min)) (looking-at-p "Dark")))
                  'doom-one
                'doom-one-light)))

          (defun doom-one-refresh-theme ()
            "Sets the theme from the macOS appearance."
            (let ((theme (doom-one-theme-for-appearance)))
              (unless (eq doom-theme theme)
                (when (memq doom-theme '(doom-one doom-one-light))
                  (disable-theme doom-theme))
                (setq doom-theme theme)
                ;; Reloads Doom's palette with the theme
                (load-theme theme t))))

          (setq doom-theme (if noninteractive 'doom-one-light (doom-one-theme-for-appearance)))
          (unless noninteractive
            (run-with-timer 5 5 #'doom-one-refresh-theme))

          ;; Nix installs the grammars.
          (setq treesit-auto-install-grammar nil)

          (add-to-list 'auto-mode-alist '("\\.jsx\\'" . js-mode))

          (setq evil-collection-magit-want-horizontal-movement t)

          (after! vertico
            (map! :map vertico-map
                  "C-h" (cmds! (eq 'file (vertico--metadata-get 'category))
                               #'vertico-directory-up
                               #'backward-char)
                  "C-j" #'vertico-next
                  "C-k" #'vertico-previous
                  "C-l" (cmds! (eq 'file (vertico--metadata-get 'category))
                               #'+vertico/enter-or-preview
                               #'forward-char)))

          (after! eglot
            (add-to-list 'eglot-server-programs
                         '(((web-mode :language-id "html")
                            (html-ts-mode :language-id "html")
                            (mhtml-ts-mode :language-id "html"))
                           . ("vscode-html-language-server" "--stdio")))
            ;; rust-analyzer and cargo in a terminal wait for each other's lock
            ;; in a shared target dir
            (setq-default eglot-workspace-configuration
                          '(:rust-analyzer (:cargo (:targetDir t)
                                            :check (:command "check")
                                            :inlayHints (:chainingHints (:enable :json-false)
                                                         :closingBraceHints (:enable :json-false)))))
            ;; A multi-line echo area jitters in the terminal
            (setq eldoc-echo-area-use-multiline-p nil))

          ;; M-x eglot-inlay-hints-mode turns inlay hints on
          (add-hook 'eglot-managed-mode-hook
                    (lambda () (eglot-inlay-hints-mode -1)))
        '';
      }
      {
        name = "packages.el";
        path = pkgs.writeText "packages.el" ''
          ;;; packages.el -*- no-byte-compile: t; -*-

          ;; Doom's modules declare the packages, Nix pins them.
        '';
      }
    ];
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
