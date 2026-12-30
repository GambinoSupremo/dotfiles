-- Colors from Noctalia's neovim template (writes lua/matugen.lua, untracked).
-- Noctalia sends SIGUSR1 after a theme change; reload then.
local function apply()
  package.loaded.matugen = nil
  local ok, matugen = pcall(require, "matugen")
  if not ok then return vim.cmd.colorscheme("habamax") end
  matugen.setup()
  -- The template's comment grey is hard to read; go halfway to the second text color.
  local function fg(name) return vim.api.nvim_get_hl(0, { name = name, link = false }).fg end
  local grey, text = fg("TelescopeBorder"), fg("TelescopePromptCounter")
  local soft = 0
  for _, unit in ipairs({ 0x10000, 0x100, 1 }) do
    soft = soft + math.floor((math.floor(grey / unit) % 256 + math.floor(text / unit) % 256) / 2) * unit
  end
  for _, group in ipairs({ "Comment", "TSComment", "Folded" }) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    vim.api.nvim_set_hl(0, group, { fg = soft, bg = hl.bg, italic = hl.italic })
  end
end

return {
  { "RRethy/base16-nvim", lazy = false, priority = 1000 },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        apply()
        vim.api.nvim_create_autocmd("Signal", { pattern = "SIGUSR1", callback = function() vim.schedule(apply) end })
      end,
    },
  },
}
