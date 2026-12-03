{
  pkgs,
  lib,
  ...
}: {
  config.vim = {
    package = pkgs.neovim-unwrapped;
    extraPackages = with pkgs; [
      ripgrep
      fd
      fzf
      imagemagick
      lsof
    ];

    viAlias = true;
    vimAlias = true;
    debugMode = {
      enable = false;
      level = 16;
      logFile = "/tmp/nvim.log";
    };

    globals = {
      mapleader = " ";
      maplocalleader = " ";
      editorconfig = true;
    };

    clipboard = {
      enable = true;
      registers = "unnamedplus";
    };

    luaConfigPost = ''
      vim.g.clipboard = {
        name = "OSC 52",
        copy = {
          ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
          ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
        },
        paste = {
          ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
          ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
        },
      }
    '';

    undoFile.enable = true;
    searchCase = "smart";

    options = {
      wrap = false;
      autoread = true;
      updatetime = 250;
      scrolloff = 15;
      colorcolumn = "80";
      timeoutlen = 400;
      hlsearch = true;
    };

    keymaps = [
      {
        key = "<Esc>";
        mode = "n";
        action = "<cmd>nohlsearch<CR>";
        desc = "Clear highlight on search";
      }
      {
        key = "gd";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.lsp_definitions()<CR>";
        desc = "Goto definition";
      }
      {
        key = "gr";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.lsp_references()<CR>";
        desc = "Goto references";
      }
      {
        key = "gi";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.lsp_implementations()<CR>";
        desc = "Goto implementations";
      }
      {
        key = "gt";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.lsp_type_definitions()<CR>";
        desc = "Goto type definitions";
      }
      {
        key = "<C-h>";
        mode = "n";
        action = "<C-w><C-h>";
        desc = "Move focus to the left window";
      }
      {
        key = "<C-l>";
        mode = "n";
        action = "<C-w><C-l>";
        desc = "Move focus to the right window";
      }
      {
        key = "<C-k>";
        mode = "n";
        action = "<C-w><C-k>";
        desc = "Move focus to the upper window";
      }
      {
        key = "<C-j>";
        mode = "n";
        action = "<C-w><C-j>";
        desc = "Move focus to the lower window";
      }
      {
        key = "<F1>";
        mode = "n";
        action = "<nop>";
      }
      {
        key = "<leader>fk";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.keymaps()<CR>";
        desc = "Search keymaps";
      }
      {
        key = "<leader>ft";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.todo_comments()<CR>";
        desc = "Find todo comments";
      }
      {
        key = "<leader>ff";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.files()<CR>";
        desc = "Find files";
      }
      {
        key = "<leader>fg";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.grep()<CR>";
        desc = "Grep files";
      }
      {
        key = "<leader>f.";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.recent()<CR>";
        desc = "Find recent files";
      }
      {
        key = "<leader>fr";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.resume()<CR>";
        desc = "Resume find";
      }
      {
        key = "<leader>gc";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.git_log()<CR>";
        desc = "Find git commits";
      }
      {
        key = "<leader>gb";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.git_branches()<CR>";
        desc = "Find git branches";
      }
      {
        key = "<leader>gs";
        mode = "n";
        unique = true;
        action = "<cmd>lua Snacks.picker.git_stash()<CR>";
        desc = "Find git stashes";
      }
      {
        key = "-";
        mode = "n";
        action = "<CMD>Oil<CR>";
        desc = "Open parent directiory";
      }
      {
        key = "<leader>go";
        mode = "n";
        action = "<CMD>lua Snacks.gitbrowse()<CR>";
        desc = "Open this file in github/gitlab";
      }
      {
        key = "<leader>tu";
        mode = "n";
        action = "<CMD>UndotreeToggle<CR>";
        desc = "Toggle undo tree";
      }
      {
        key = "<leader>tw";
        mode = "n";
        lua = true;
        action =
          /*
          lua
          */
          ''
            function()
              vim.wo.wrap = not vim.wo.wrap
            end
          '';
        desc = "Toggle line wrapping";
      }
      {
        key = "<leader>tl";
        mode = "n";
        lua = true;
        action =
          /*
          lua
          */
          ''
            function()
              if (vim.diagnostic.config().virtual_lines) then
                vim.diagnostic.config({ virtual_lines = false })
              else
                vim.diagnostic.config({ virtual_lines = true })
              end
            end
          '';
        desc = "Toggle diagnostic virtual lines";
      }
      {
        key = "<leader>tb";
        mode = "n";
        lua = true;
        action =
          /*
          lua
          */
          ''
            function()
              local closed = false
              for _, win in ipairs(vim.api.nvim_list_wins()) do
                local buf = vim.api.nvim_win_get_buf(win)
                if vim.bo[buf].filetype == "fugitiveblame" then
                  vim.api.nvim_win_close(win, true)
                  closed = true
                end
              end

              if not closed then
                vim.cmd("Git blame")
              end
            end
          '';
        desc = "Toggle git blame";
      }
      {
        key = "<leader>tg";
        mode = "n";
        lua = true;
        action =
          /*
          lua
          */
          ''
            function()
              local closed = false
                for _, win in ipairs(vim.api.nvim_list_wins()) do
                  local buf = vim.api.nvim_win_get_buf(win)
                  if vim.bo[buf].filetype == "fugitive" then
                    vim.api.nvim_win_close(win, true)
                    closed = true
                  end
                end

                if not closed then
                  vim.cmd("Git")
                end
              end
          '';
        desc = "Toggle git fugitive";
      }
      {
        key = "<leader>gp";
        mode = [
          "n"
          "v"
        ];
        lua = true;
        action =
          /*
          lua
          */
          ''
            function()
              local bufname = vim.api.nvim_buf_get_name(0)
              if bufname == "" then
                vim.notify("Buffer has no file path", vim.log.levels.WARN)
                return
              end
              local absolute_path = vim.fn.fnamemodify(bufname, ":p")
              local mode = vim.fn.mode()
              local start_line, end_line
              if mode == "v" or mode == "V" or mode == "\22" then
                -- In visual mode: use the current visual selection bounds
                start_line = vim.fn.line("v")
                end_line = vim.fn.line(".")
                if start_line > end_line then
                  start_line, end_line = end_line, start_line
                end
                -- Exit visual mode so the selection marks settle
                vim.api.nvim_feedkeys(
                  vim.api.nvim_replace_termcodes("<Esc>", true, false, true),
                  "n",
                  false
                )
              else
                start_line = vim.fn.line(".")
                end_line = start_line
              end
              local suffix
              if start_line == end_line then
                suffix = ":L" .. start_line
              else
                suffix = ":L" .. start_line .. "-" .. end_line
              end
              local result = absolute_path .. suffix
              vim.fn.setreg("+", result)
              vim.notify("Copied: " .. result, vim.log.levels.INFO)
            end
          '';
        desc = "Copy absolute buffer path with line numbers";
      }
    ];

    theme = {
      enable = true;
      name = "catppuccin";
      style = "macchiato";
    };

    visuals = {
      nvim-web-devicons.enable = true;
      highlight-undo.enable = true;
      indent-blankline.enable = true;

      nvim-scrollbar = {
        enable = true;
        setupOpts = {
          hide_if_all_visible = true;
          handlers = {
            cursor = false;
            gitsigns = true;
          };
          excluded_filetypes = [
            "dropbar_menu"
            "dropbar_menu_fzf"
            "DressingInput"
            "cmp_docs"
            "cmp_menu"
            "noice"
            "prompt"
            "snacks_picker_list"
            "snacks_picker_input"
          ];
        };
      };

      nvim-cursorline = {
        enable = true;
        setupOpts = {
          cursorline = {
            enable = true;
            timeout = 0;
            number = false;
          };
        };
      };
    };

    autocmds = [
      {
        event = ["VimResized"];
        pattern = ["*"];
        command = "wincmd =";
      }
      {
        # autoread only reloads when checktime runs, which neovim does not do
        # on its own for background changes (e.g. files edited by an agent
        # while the buffer is idle). Hammer it on these frequent events so
        # on-disk edits show up within a beat of returning to the buffer.
        event = ["FocusGained" "BufEnter" "CursorHold" "CursorHoldI"];
        pattern = ["*"];
        command = "checktime";
      }
      {
        # checktime (CursorHold/FocusGained) detects files changed on disk and
        # autoread reloads them; this surfaces that as a visible notification
        # instead of a silent reload, so edits by e.g. an agent are noticed.
        # Only fires for buffers actually reloaded — buffers with local
        # unsaved changes are untouched and keep the usual conflict prompt.
        event = ["FileChangedShellPost"];
        pattern = ["*"];
        callback =
          lib.mkLuaInline
          /*
          lua
          */
          ''
            function(args)
              vim.notify(
                "File changed on disk — buffer reloaded: " .. args.file,
                vim.log.levels.WARN
              )
            end
          '';
      }
      {
        # https://github.com/folke/snacks.nvim/issues/1155#issuecomment-2658383937
        event = ["FileType"];
        pattern = ["oil"];
        callback =
          lib.mkLuaInline
          /*
          lua
          */
          ''
            function()
              vim.b.snacks_main = true
            end
          '';
      }
    ];

    binds.whichKey.enable = true;
    git.enable = true;
    notes.todo-comments.enable = true;

    ui = {
      noice.enable = true;
      colorizer.enable = true;
    };

    utility = {
      undotree.enable = true;
      sleuth.enable = true;
      snacks-nvim = {
        enable = true;
        setupOpts = {
          bigfile.enable = true;
          scope.enable = true;
          quickfile.enable = true;
          image.enable = true;
          picker = {
            enable = true;
            layouts = {
              default.layout = {
                width = 0.9;
                height = 0.9;
              };
              vertical.layout = {
                width = 0.9;
                height = 0.9;
              };
            };
            sources = {
              files = {
                exclude = ["specs"];
              };
              grep = {
                exclude = ["specs"];
              };
            };
          };
          input.enable = true;
          gitbrowse.enable = true;
          notify.enable = true;
          notifier.enable = true;
          styles = {
            float = {
              backdrop = 60;
              height = 0.9;
              width = 0.9;
            };
          };
        };
      };
      oil-nvim = {
        enable = true;
        setupOpts = {
          default_file_explorer = true;
          use_default_keymaps = false;
          keymaps = {
            "gh" = "actions.show_help";
            "<CR>" = "actions.select";
            "gp" = "actions.preview";
            "-" = "actions.parent";
            "_" = "actions.open_cwd";
            "gs" = "actions.change_sort";
            "g." = "actions.toggle_hidden";
          };
          view_options = {
            show_hidden = true;
          };
        };
      };
    };

    statusline = {
      lualine = {
        enable = true;
        setupOpts = {
          options = {
            theme = "auto";
          };
        };
        integrations = {
          breadcrumbs = {
            nvim-navic = {
              enable = true;
            };
          };
        };
      };
    };

    lsp = {
      enable = true;
      formatOnSave = true;
      mappings.toggleFormatOnSave = "<leader>tf";
      otter-nvim.enable = true;
      presets.tailwindcss-language-server.enable = true;
    };

    autocomplete.blink-cmp = {
      enable = true;
      mappings = {
        complete = "<C-Space>";
        close = "<C-e>";
        confirm = "<CR>";
        next = "<C-n>";
        previous = "<C-p>";
      };
      setupOpts = {
        completion = {
          accept = {
            auto_brackets = {
              enabled = false;
            };
          };
        };
      };
    };

    diagnostics = {
      enable = true;
      config = {
        underline = true;
        virtual_lines = true;
        virtual_text = false;
      };
      nvim-lint = {
        enable = true;
        lint_after_save = true;
      };
    };

    formatter = {
      conform-nvim = {
        enable = true;
      };
    };

    languages = {
      enableFormat = true;
      enableTreesitter = true;
      enableExtraDiagnostics = true;

      clang.enable = true;
      nix.enable = true;
      markdown = {
        enable = true;
        extensions.render-markdown-nvim.enable = true;
      };
      bash.enable = true;
      css.enable = true;
      html.enable = true;
      typescript.enable = true;
      tsx.enable = true;
      go.enable = true;
      yaml.enable = true;
      rust.enable = true;
      python.enable = true;
      # SQL was broken on latest
      # sql.enable = true;
      json.enable = true;
      vue = {
        enable = true;
        format.type = ["prettier"];
      };
      openscad.enable = true;
    };
  };
}
