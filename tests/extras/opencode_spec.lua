---@module 'luassert'

describe("opencode extra", function()
  it("uses the 2.x main HEAD API and gates on the opencode binary", function()
    local mod = require("lazyvim.plugins.extras.ai.opencode")
    local plugin = mod[1]
    assert.same("nickjvandyke/opencode.nvim", plugin[1])
    assert(vim.tbl_isempty(plugin.dependencies or {}), "plenary.nvim dependency still present")

    local keys = vim.tbl_map(function(key)
      return key[1]
    end, plugin.keys)
    for _, key in ipairs({
      "gO",
      "go",
      "goo",
      "<C-.>",
      "<leader>a",
      "<leader>ag",
      "<leader>aa",
      "<leader>aq",
      "<leader>ai",
      "<leader>aI",
      "<leader>ab",
      "<leader>aB",
      "<leader>av",
      "<leader>ax",
      "<leader>agd",
      "<leader>am",
      "<leader>ad",
      "<leader>ay",
      "<leader>as",
      "<leader>an",
      "<leader>ac",
    }) do
      assert(vim.tbl_contains(keys, key), "missing keymap " .. key)
    end
    assert(not vim.tbl_contains(keys, "<leader>ap"), "removed <leader>ap* family still present")

    for _, key in ipairs(plugin.keys) do
      if type(key[2]) == "string" then
        assert(not key[2]:find("opencode %-%-port", 1, true), "removed --port flag still present")
      end
    end

    assert.is_function(plugin.init)
    assert.is_function(plugin.config)
  end)
end)
