{pkgs}:
with pkgs.vimPlugins; [
  # --- Themes ---
  {
    plugins = [
      catppuccin-nvim
      github-nvim-theme
      kanagawa-nvim
      cyberdream-nvim
      gruber-darker-nvim
      gruvbox-material
      onedark-nvim
      noctis-nvim
      sonokai
      no-clown-fiesta-nvim
    ];
    deps = [lush-nvim]; # makes some themes better or something
  }

  # --- Core ---
  {plugin = blink-cmp;}
  {plugin = nvim-colorizer-lua;}
  {
    # Not in nixpkgs, built from GitHub
    plugin = pkgs.vimUtils.buildVimPlugin {
      pname = "compile-mode.nvim";
      version = "unstable-2026-12-30";
      src = pkgs.fetchFromGitHub {
        owner = "ej-shafran";
        repo = "compile-mode.nvim";
        rev = "a4a7135d3cf44f77a9c8daf4a786427120005cbd";
        hash = "sha256-KoIZw9VIGGBJneC+kqLg73w7X7faLVEhol1ckUWuUEg=";
      };
      dependencies = [plenary-nvim];
      doCheck = false;
    };
    deps = [plenary-nvim baleia-nvim];
  }
  {plugin = fidget-nvim;}
  {plugin = grug-far-nvim;}
  {plugin = lualine-nvim;}
  {plugin = luasnip;}
  {plugin = mini-pairs;}
  {plugin = mini-surround;}
  # {plugin = noice-nvim;}
  {
    plugin = startup-nvim;
    deps = [telescope-nvim plenary-nvim telescope-file-browser-nvim];
  }
  {
    plugin = text-case-nvim;
    deps = [telescope-nvim];
  }
  {
    plugin = todo-comments-nvim;
    deps = [plenary-nvim];
  }
  {plugin = toggleterm-nvim;}
  {plugin = transparent-nvim;}
  {plugin = vim-better-whitespace;}
  {plugin = vim-move;}
  {plugin = vim-visual-multi;}

  {plugin = nvim-notify;}
  {plugin = vim-easy-align;}
  {plugin = nvim-web-devicons;}
  {plugin = which-key-nvim;}
  {plugin = gitsigns-nvim;}
  {
    plugin = conform-nvim;
    runtimeDeps = [pkgs.alejandra pkgs.stylua pkgs.ruff pkgs.prettierd];
  }

  # --- Telescope shite ---
  {
    plugin = telescope-nvim;
    deps = [plenary-nvim];
  }
  {
    plugin = telescope-file-browser-nvim;
    deps = [telescope-nvim plenary-nvim];
    runtimeDeps = [pkgs.fd];
  }

  # =======================================================================
  # ==================== LSP (and some language stuff) ====================
  # =======================================================================
  # --- Nix ---
  {
    plugin = nvim-lspconfig;
    runtimeDeps = [pkgs.nil];
    grammars = ["nix"];
  }

  # --- Python ---
  {
    plugin = nvim-lspconfig;
    runtimeDeps = [pkgs.pyright];
    grammars = ["python"];
  }
  {
    plugin = venv-selector-nvim;
    deps = [nvim-lspconfig telescope-nvim];
    runtimeDeps = [pkgs.fd pkgs.python3];
  }

  # --- Rust ---
  {
    plugin = nvim-lspconfig;
    runtimeDeps = [pkgs.rust-analyzer];
    grammars = ["rust" "toml"];
  }

  # --- Web stuff ---
  {
    # Typescript / Javascript
    plugin = nvim-lspconfig;
    runtimeDeps = [pkgs.typescript-language-server];
    grammars = ["typescript" "javascript"];
  }
  {
    # HTML/CSS/JSON
    plugin = nvim-lspconfig;
    runtimeDeps = [pkgs.vscode-langservers-extracted];
    grammars = ["html" "css" "json"];
  }
  {
    # Svelte
    plugin = nvim-lspconfig;
    runtimeDeps = [pkgs.svelte-language-server];
    grammars = ["svelte" "html" "css" "javascript" "typescript"];
  }

  # --- Clangd ---
  {
    plugin = nvim-lspconfig;
    runtimeDeps = [pkgs.clang-tools];
    grammars = ["c" "cpp"];
  }

  # --- Lua ---
  {
    plugin = nvim-lspconfig;
    runtimeDeps = [pkgs.lua-language-server];
    grammars = ["lua"];
  }
]
