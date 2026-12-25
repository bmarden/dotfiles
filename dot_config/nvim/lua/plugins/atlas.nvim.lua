---@module "atlas"
return {
  'emrearmagan/atlas.nvim',
  -- dir = '/Users/bmarden/repos/atlas.nvim/',
  dependencies = {
    'nvim-tree/nvim-web-devicons', -- optional but recommended
    'MeanderingProgrammer/render-markdown.nvim', -- optional but recommended
  },
  keys = {
    { '<leader>gp', '<cmd>Atlas pulls<CR>', desc = 'Atlas - Open pull requests' },
    { '<leader>gc', '<cmd>Atlas create pr<CR>', desc = 'Atlas - Create PR' },
    { '<leader>gi', '<cmd>Atlas issues<CR>', desc = 'Atlas - Open issues' },
  },
  -- See Configuration below
  ---@type AtlasConfig
  opts = {
    providers = {
      ---@type AtlasGitHubConfig
      github = {
        enabled = true,
        username = 'bmarden',
      },
      linear = { token = vim.env.LINEAR_TOKEN, cache_ttl = 300 },
    },
    pulls = {
      worktree = {
        link = {
          'node_modules',
          '.venv',
        },
      },
      -- delete_notes = false, -- Delete local PR notes after approval or merge.
      default_merge_method = 'squash',
      default_delete_branch = true,
      git_transport = 'ssh', -- "https" or "ssh" for Atlas-managed Git remotes.

      description = {
        include_summary = true,
        include_commit_hashes = true,
        include_related = true,
        include_diffstat = false,
      },
      -- Replaces the built-in Conventional Comments templates.
      comment_templates = {
        insert_mode = true, -- Enter Insert mode after applying a template.
        items = {
          { label = 'L1', text = 'L1: ' },
          { label = 'L2', text = 'L2: ' },
          { label = 'L3', text = 'L3: ' },
        },
      },

      diff = {
        -- Any command that accepts explicit <base>...<head> Git revisions.
        comment_display = 'virtual_lines', -- "virtual_lines" or compact "virtual_text" hints.
        review_panel = {
          hidden = true, -- Set false to show the review panel when a diff opens.
          height = 10,
        },
        open_cmd = 'AtlasDiff',

        -- AtlasDiff options; external viewers use their own configuration.
        layout = 'inline', -- "inline" or "side-by-side".
        compact = false, -- Start with only changed hunks and surrounding context visible.
        compact_context_lines = 3, -- Context lines shown around hunks in compact mode.
        lsp = {
          enabled = true,
        },
        explorer = {
          grouped = true, -- Group changed files by directory.
          hidden = false,
          show_commits = false, -- Set true to show commits below changed files initially.
          width = 40,
          initial_focus = 'explorer', -- "explorer" or "diff".
          preview = false, -- Show a file as soon as the explorer cursor moves onto it.
          ignore = { '.git/**', '.jj/**' },
        },
      },
      repo_config = {
        -- Maps `workspace/repo` to local paths. Used for checkout, diffs, and custom actions.
        paths = {
          ['Amenity-Health/*'] = '~/code/*',
        },
      },
      ---@type AtlasGitHubPullsConfig
      github = {
        ---@type AtlasGitHubViewConfig[]
        views = {
          {
            name = 'Repo',
            key = '1',
            layout = 'grouped',
            current_repo = true,
          },
          {
            name = 'Review requested',
            key = '2',
            layout = 'compact',
            search = 'is:pr team-review-requested-user:@me state:open archived:false sort:updated-desc',
          },
          {
            name = 'Team',
            key = '3',
            layout = 'compact',
            search = 'org:amenity-health sort:updated-desc',
          },
          {
            name = 'My PRs',
            key = '4',
            layout = 'compact', -- "compact", "grouped", or "plain"
            search = 'author:@me sort:updated-desc',
          },
          {
            name = 'Recently merged',
            key = '5',
            layout = 'compact',
            search = 'is:pr is:merged sort:updated-desc',
            current_repo = true,
          },
        },
        bookmarks = {
          key = 'S', -- default
          label = 'Search', -- default
          items = {
            ['Drafts'] = 'is:pr is:draft',
            ['Review requested'] = 'is:pr team-review-requested-user:@me state:open archived:false sort:updated-desc',
            ['Recently merged'] = 'is:pr is:merged sort:updated-desc',
          },
        },
      },
    },
    issues = {
      linear = {
        views = {
          {
            name = 'Assigned',
            key = '1',
            layout = 'compact',
            filter = {
              assignee = { isMe = { eq = true } },
              state = { type = { nin = { 'completed', 'canceled', 'duplicate' } } },
            },
          },
          {
            name = 'Created',
            key = '2',
            layout = 'compact',
            filter = { creator = { isMe = { eq = true } } },
          },
          {
            name = 'Team',
            key = '3',
            filter = { team = { key = { eq = 'MEMB' } } },
            -- search = "login", -- Optional text search within the filter.
          },
        },
      },
    },
    keymaps = {
      ui = {

        refresh_view = '<C-r>',
      },
      pulls = {
        review = {
          show_details = '<localleader>k',
          diff = {
            add_note = '<localleader>n',
            toggle_detail_panel = 'gS',
          },
        },
      },
    },
  },
}
