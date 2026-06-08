# LazyVim contributor guide

## Generated files and documentation

- Do not edit `CHANGELOG.md` by hand or add an `Unreleased` entry. Release Please generates the changelog and maintains release version metadata.
- Do not edit `doc/LazyVim.txt` by hand. CI generates and commits the Vim help with Panvimdoc. `doc/tags` is generated locally by Neovim and is ignored by Git.
- `NEWS.md` is maintained by hand for noteworthy user-facing changes, grouped by version. Changes can trigger a news popup when users start Neovim, so leave it alone for routine fixes and updates.
- User-facing configuration guides live in [LazyVim/lazyvim.github.io](https://github.com/LazyVim/lazyvim.github.io). Update the relevant source if documentation needs to change; do not patch generated help or churn translated READMEs for unrelated changes.

## Code and plugin specs

- Core Lua lives under `lua/lazyvim/`: `config/` for defaults, `plugins/` for plugin specs, and `util/` for shared helpers. Extras live under `lua/lazyvim/plugins/extras/`.
- Follow [CONTRIBUTING.md](CONTRIBUTING.md) when changing plugin specs or extras. Keep defaults overridable through lazy.nvim specs, mark integrations with plugins that might not be installed as `optional`, and lazy-load plugins introduced by extras. New language extras need a `recommended` section.
- Match nearby code and let `stylua.toml` govern formatting (two-space indentation, 120-column target, sorted `require` statements). Run `stylua` on the Lua files you edit; CI checks `stylua --check lua`.

## Tests

- Run `./scripts/test --offline` from the repository root for the headless MiniTest suite. Use `./scripts/test` to allow the normal plugin update step. `--offline` skips that update step; it does not prevent bootstrap or missing dependencies from using the network.
- Add regression cases under `tests/` in `*_spec.lua` files. Follow nearby `describe`/`it` and `assert.same` examples. For interactions between extras, test the resolved plugin options with the relevant extras enabled and disabled.
- Selene is not run by the shared CI workflow. Its local configuration does not recognize all LazyVim globals, so distinguish existing diagnostics from regressions if you run it.

## Pull requests

- Use a scoped Conventional Commit title with a lowercase subject, such as `fix(markdown): prefer oxfmt when oxc is enabled`. Squash merges use the PR title and releases use conventional commits.
- Follow the [PR template](.github/PULL_REQUEST_TEMPLATE.md). Explain the motivation, link related issues, and note user-visible changes and how you tested them.
