return {
  "folke/which-key.nvim",
  opts = function()
    -- Nvim nightly raises "Keyboard interrupt" from getcharstr() on <C-c>, which
    -- which-key treats as abort, so the 2nd key of neogit's <C-c><C-c> is lost
    local state = require("which-key.state")
    state.getchar = function()
      local ok, char = pcall(vim.fn.getcharstr)
      if not ok and tostring(char):find("Keyboard interrupt") then
        return true, vim.keycode("<C-c>")
      end
      return ok, char
    end
  end,
}
