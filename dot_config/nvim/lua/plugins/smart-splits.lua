return {
  'smart-splits-nvim/smart-splits.nvim',
  lazy = false,
  dependencies = {
    {
      'smart-splits-nvim/backend-kitty',
      module = 'smart-splits-backend-kitty',
      init = function()
        if vim.fn.has('mac') == 1 then
          local ffi = require('ffi')
          local load = ffi.load
          local brew = '/opt/homebrew/opt/openssl@3/lib/libcrypto.3.dylib'
          local unsafe = { crypto = true, ['libcrypto.dylib'] = true, ['/usr/lib/libcrypto.dylib'] = true }
          ffi.load = function(name, global)
            -- backend-kitty probes bare libcrypto first; on macOS that hits Apple's abort() stub
            return load(unsafe[name] and brew or name, global)
          end
        end

        -- backend-kitty's ns timestamp exceeds 2^53 so vim.json emits 1.79e+18; kitty silently drops
        -- the command unless it's an integer
        local crypto = require('smart-splits-backend-kitty.crypto')
        local encrypt = crypto.encrypt
        crypto.encrypt = function(command)
          local json_encode = vim.json.encode
          vim.json.encode = function(value, ...)
            local s = json_encode(value, ...)
            if type(value) == 'table' and type(value.timestamp) == 'number' then
              s = s:gsub('"timestamp":[%d%.e%+]+', string.format('"timestamp":%d', value.timestamp))
            end
            return s
          end
          local ok, res = pcall(encrypt, command)
          vim.json.encode = json_encode
          if not ok then
            error(res, 0)
          end
          return res
        end
      end,
      opts = {
        password = (function()
          local file = io.open(vim.fn.expand('~/.config/kitty/rc-pass'))
          if not file then
            return nil
          end
          local pw = file:read('*a'):gsub('%s+$', '')
          file:close()
          return pw
        end)(),
        -- password = vim.env.KITTY_REMOTE_PASSWORD,
      },
    },
  },
  opts = {
    mux = {
      backend = 'smart-splits-backend-kitty',
    },
  },
}
