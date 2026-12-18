<div align="center">
  <img src="https://user-images.githubusercontent.com/292349/213446185-2db63fd5-8c84-459c-9f04-e286382d6e80.png">
</div>

<hr>

<h4 align="center">
  <a href="https://lazyvim.github.io/installation">Усталяванне</a>
  ·
  <a href="https://lazyvim.github.io/configuration">Налада</a>
  ·
  <a href="https://lazyvim.github.io">Дакументацыя</a>
</h4>

<div align="center"><p>
    <a href="https://github.com/LazyVim/LazyVim/releases/latest">
      <img alt="Latest release" src="https://img.shields.io/github/v/release/LazyVim/LazyVim?style=for-the-badge&logo=starship&color=C9CBFF&logoColor=D9E0EE&labelColor=302D41&include_prerelease&sort=semver" />
    </a>
    <a href="https://github.com/LazyVim/LazyVim/pulse">
      <img alt="Last commit" src="https://img.shields.io/github/last-commit/LazyVim/LazyVim?style=for-the-badge&logo=starship&color=8bd5ca&logoColor=D9E0EE&labelColor=302D41"/>
    </a>
    <a href="https://github.com/LazyVim/LazyVim/blob/main/LICENSE">
      <img alt="License" src="https://img.shields.io/github/license/LazyVim/LazyVim?style=for-the-badge&logo=starship&color=ee999f&logoColor=D9E0EE&labelColor=302D41" />
    </a>
    <a href="https://github.com/LazyVim/LazyVim/stargazers">
      <img alt="Stars" src="https://img.shields.io/github/stars/LazyVim/LazyVim?style=for-the-badge&logo=starship&color=c69ff5&logoColor=D9E0EE&labelColor=302D41" />
    </a>
    <a href="https://github.com/LazyVim/LazyVim/issues">
      <img alt="Issues" src="https://img.shields.io/github/issues/LazyVim/LazyVim?style=for-the-badge&logo=bilibili&color=F5E0DC&logoColor=D9E0EE&labelColor=302D41" />
    </a>
    <a href="https://github.com/LazyVim/LazyVim">
      <img alt="Repo Size" src="https://img.shields.io/github/repo-size/LazyVim/LazyVim?color=%23DDB6F2&label=SIZE&logo=codesandbox&style=for-the-badge&logoColor=D9E0EE&labelColor=302D41" />
    </a>
    <a href="https://twitter.com/intent/follow?screen_name=folke">
      <img alt="follow on Twitter" src="https://img.shields.io/twitter/follow/folke?style=for-the-badge&logo=twitter&color=8aadf3&logoColor=D9E0EE&labelColor=302D41" />
    </a>
</div>

LazyVim — гэта канфігурацыя Neovim на аснове [💤 lazy.nvim](https://github.com/folke/lazy.nvim),
з якой вашы налады лёгка змяняць і пашыраць.
Не трэба выбіраць паміж пачаткам з нуля і гатовым
дыстрыбутывам: LazyVim спалучае лепшае з абодвух светаў — гнуткасць,
каб падладзіць канфігурацыю пад сябе, і зручнасць ужо наладжанага асяроддзя.

![image](https://user-images.githubusercontent.com/292349/211285846-0b7bb3bf-0462-4029-b64c-4ee1d037fc1c.png)

![image](https://user-images.githubusercontent.com/292349/213447056-92290767-ea16-430c-8727-ce994c93e9cc.png)

## ✨ Магчымасці

- 🔥 Ператварыце свой Neovim у паўнавартаснае IDE
- 💤 Лёгка змяняйце і пашырайце свае налады з дапамогай [lazy.nvim](https://github.com/folke/lazy.nvim)
- 🚀 Вельмі хуткі
- 🧹 Разумныя прадвызначаныя налады опцый, аўтакаманд і спалучэнняў клавіш
- 📦 Мноства загадзя наладжаных плагінаў, гатовых да працы

## ⚡️ Патрабаванні

- Neovim >= **0.11.2** (павінен быць сабраны з **LuaJIT**)
- Git >= **2.19.0** (для падтрымкі частковага кланавання)
- шрыфт [Nerd Font](https://www.nerdfonts.com/) **_(неабавязкова)_**
- кампілятар **C** для `nvim-treesitter`. Падрабязнасці [тут](https://github.com/nvim-treesitter/nvim-treesitter#requirements)

## 🚀 Пачатак працы

Стартавы шаблон для **LazyVim** можна знайсці [тут](https://github.com/LazyVim/starter)

<details><summary>Паспрабаваць у Docker</summary>

```sh
docker run -w /root -it --rm alpine:edge sh -uelic '
  apk add git lazygit fzf curl neovim ripgrep alpine-sdk --update
  git clone https://github.com/LazyVim/starter ~/.config/nvim
  cd ~/.config/nvim
  nvim
'
```

</details>

<details><summary>Усталяваць <a href="https://github.com/LazyVim/starter">LazyVim Starter</a></summary>

- Зрабіце рэзервовую копію бягучых файлаў Neovim:

  ```sh
  mv ~/.config/nvim ~/.config/nvim.bak
  mv ~/.local/share/nvim ~/.local/share/nvim.bak
  ```

- Скланіруйце стартавы шаблон

  ```sh
  git clone https://github.com/LazyVim/starter ~/.config/nvim
  ```

- Выдаліце каталог `.git`, каб пазней дадаць шаблон у свой уласны рэпазітарый

  ```sh
  rm -rf ~/.config/nvim/.git
  ```

- Запусціце Neovim!

  ```sh
  nvim
  ```

  Як наладзіць **LazyVim**, падкажуць каментарыі ў файлах.

</details>

---

[@dusty-phillips](https://github.com/dusty-phillips) напісаў падрабязную кнігу
[LazyVim for Ambitious Developers](https://lazyvim-ambitious-devs.phillips.codes),
якую можна бясплатна чытаць у інтэрнэце.

## 📂 Структура файлаў

Файлы ў каталогу config загружаюцца аўтаматычна ў патрэбны момант,
таму падключаць іх уручную не трэба.
**LazyVim** мае набор прадвызначаных файлаў канфігурацыі, якія загружаюцца
**_раней_** за вашы ўласныя. Падрабязнасці [тут](https://github.com/LazyVim/LazyVim/tree/main/lua/lazyvim/config)

Свае спецыфікацыі плагінаў можна дадаваць у `lua/plugins/`. Усе файлы адтуль
[lazy.nvim](https://github.com/folke/lazy.nvim) загрузіць аўтаматычна

<pre>
~/.config/nvim
├── lua
│   ├── config
│   │   ├── autocmds.lua
│   │   ├── keymaps.lua
│   │   ├── lazy.lua
│   │   └── options.lua
│   └── plugins
│       ├── spec1.lua
│       ├── **
│       └── spec2.lua
└── init.lua
</pre>

## ⚙️ Канфігурацыя

Глядзіце [дакументацыю](https://lazyvim.github.io)
