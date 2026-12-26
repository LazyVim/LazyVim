local Config = require("lazy.core.config")
local Plugin = require("lazy.core.plugin")

local markdown = "lazyvim.plugins.extras.lang.markdown"
local oxc = "lazyvim.plugins.extras.lang.typescript.oxc"
local prettier = "lazyvim.plugins.extras.formatting.prettier"

describe("Markdown formatting", function()
  local original_spec

  before_each(function()
    original_spec = Config.spec
  end)

  after_each(function()
    Config.spec = original_spec
  end)

  local function check(extras, expected)
    local specs = { { "stevearc/conform.nvim" } }
    for _, extra in ipairs(extras) do
      specs[#specs + 1] = { import = extra }
    end
    Config.spec = Plugin.Spec.new(specs, { pkg = false })

    local opts = Plugin.values(Config.spec.plugins["conform.nvim"], "opts", false)
    assert.same(expected, opts.formatters_by_ft.markdown)
    assert.same(expected, opts.formatters_by_ft["markdown.mdx"])
  end

  it("uses Prettier when Oxc is not enabled", function()
    local expected = { "prettier", "markdownlint-cli2", "markdown-toc" }
    check({ markdown }, expected)
    check({ markdown, prettier }, expected)
  end)

  it("uses Oxfmt when Oxc is enabled", function()
    check({ markdown, oxc }, { "oxfmt", "markdownlint-cli2", "markdown-toc" })
  end)

  it("does not run Prettier after Oxfmt regardless of import order", function()
    local expected = { "oxfmt", "markdownlint-cli2", "markdown-toc" }
    check({ prettier, markdown, oxc }, expected)
    check({ oxc, markdown, prettier }, expected)
  end)

  it("lets the Prettier extra handle Markdown on its own", function()
    check({ prettier }, { "prettier" })
  end)
end)
