-- With no `paths`, LuaSnip loads every `luasnippets/` dir on the runtimepath,
-- which includes this repo (added via --cmd in neovim.nix). Put snippets in ./luasnippets/<ft>.lua
require("luasnip.loaders.from_lua").lazy_load()
