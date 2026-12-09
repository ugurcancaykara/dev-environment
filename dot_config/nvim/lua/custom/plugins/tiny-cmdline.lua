-- Shows `:` as a box in the middle of the screen. Needs ui2 and cmdheight=0 (init.lua), and has to
-- load at startup. neorex uses lua/custom/neorex_cmdline.lua instead.
return {
  'rachartier/tiny-cmdline.nvim',
  cond = not vim.g.neorex,
}
