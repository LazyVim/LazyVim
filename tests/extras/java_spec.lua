---@module 'luassert'

local Plugin = require("lazy.core.plugin")
_G.LazyVim = require("lazyvim.util")

local MODNAME = "lazyvim.plugins.extras.lang.java"

---@param lsp? string value for vim.g.lazyvim_java_lsp
local function resolve(lsp)
  vim.g.lazyvim_java_lsp = lsp
  package.loaded[MODNAME] = nil
  local spec = Plugin.Spec.new({ import = MODNAME }, { optional = true })
  vim.g.lazyvim_java_lsp = nil
  package.loaded[MODNAME] = nil
  return {
    servers = Plugin.values(spec.plugins["nvim-lspconfig"], "opts", false).servers,
    -- lazy.nvim moves disabled plugins from `spec.plugins` to `spec.disabled`
    jdtls = spec.plugins["nvim-jdtls"] ~= nil,
    intellij = spec.plugins["intellij-lsp.nvim"] ~= nil,
  }
end

describe("lang.java", function()
  it("defaults to jdtls", function()
    local s = resolve(nil)
    assert.is_true(s.servers.jdtls.enabled)
    assert.is_true(s.jdtls)
    assert.is_false(s.intellij)
  end)

  it("uses intellij-lsp.nvim when selected", function()
    local s = resolve("intellij")
    assert.is_false(s.servers.jdtls.enabled)
    assert.is_false(s.jdtls)
    assert.is_true(s.intellij)
  end)

  it("uses jdtls when selected", function()
    local s = resolve("jdtls")
    assert.is_true(s.servers.jdtls.enabled)
    assert.is_true(s.jdtls)
    assert.is_false(s.intellij)
  end)
end)
