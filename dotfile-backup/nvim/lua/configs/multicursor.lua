local mc = require "multicursor-nvim"
mc.setup()

local set = vim.keymap.set

-- Add or skip cursor above/below the main cursor.
set({ "n", "x" }, "<C-Up>", function()
  mc.lineAddCursor(-1)
end, { desc = "Multicursor: add cursor above" })

set({ "n", "x" }, "<C-Down>", function()
  mc.lineAddCursor(1)
end, { desc = "Multicursor: add cursor below" })

set({ "n", "x" }, "<leader><Up>", function()
  mc.lineSkipCursor(-1)
end, { desc = "Multicursor: skip line above" })

set({ "n", "x" }, "<leader><Down>", function()
  mc.lineSkipCursor(1)
end, { desc = "Multicursor: skip line below" })

-- Add or skip adding a new cursor by matching word/selection.
set({ "n", "x" }, "<leader>mn", function()
  mc.matchAddCursor(1)
end, { desc = "Multicursor: add next match" })

set({ "n", "x" }, "<leader>ms", function()
  mc.matchSkipCursor(1)
end, { desc = "Multicursor: skip next match" })

set({ "n", "x" }, "<leader>mN", function()
  mc.matchAddCursor(-1)
end, { desc = "Multicursor: add prev match" })

set({ "n", "x" }, "<leader>mS", function()
  mc.matchSkipCursor(-1)
end, { desc = "Multicursor: skip prev match" })

set({ "n", "x" }, "<leader>mA", mc.matchAllAddCursors, { desc = "Multicursor: add all matches" })

-- Add and remove cursors with Ctrl + Left Click.
set("n", "<C-LeftMouse>", mc.handleMouse, { desc = "Multicursor: add/remove cursor with mouse" })
set("n", "<C-LeftDrag>", mc.handleMouseDrag, { desc = "Multicursor: drag cursor with mouse" })
set("n", "<C-LeftRelease>", mc.handleMouseRelease, { desc = "Multicursor: release mouse" })

-- Disable and enable cursors.
set({ "n", "x" }, "<C-q>", mc.toggleCursor, { desc = "Multicursor: toggle cursor" })

-- Mappings in this layer only apply when multiple cursors are active.
mc.addKeymapLayer(function(layerSet)
  layerSet({ "n", "x" }, "<left>", mc.prevCursor, { desc = "Multicursor: previous cursor" })
  layerSet({ "n", "x" }, "<right>", mc.nextCursor, { desc = "Multicursor: next cursor" })
  layerSet({ "n", "x" }, "<leader>x", mc.deleteCursor, { desc = "Multicursor: delete main cursor" })

  layerSet("n", "<esc>", function()
    if not mc.cursorsEnabled() then
      mc.enableCursors()
    else
      mc.clearCursors()
    end
  end, { desc = "Multicursor: enable or clear cursors" })
end)

-- Customize how cursors look.
local hl = vim.api.nvim_set_hl
hl(0, "MultiCursorCursor", { reverse = true })
hl(0, "MultiCursorVisual", { link = "Visual" })
hl(0, "MultiCursorSign", { link = "SignColumn" })
hl(0, "MultiCursorMatchPreview", { link = "Search" })
hl(0, "MultiCursorDisabledCursor", { reverse = true })
hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
