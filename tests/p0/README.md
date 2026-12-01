# P0 regression tests (0.1.15)

```bash
./tests/p0/run-tests.sh
```

覆盖：

1. `names.tex`：`\contentsname` / `\figurename` / `\tablename` 为中文；
2. `minimal.tex`：`layout.def` 的 catcode 泄漏、`\definecolor` model 展开不再报错；
3. `fallback`：把 `Sarasa Mono SC` 替换成不存在的字体后仍能编译（回退链生效）。

脚本会：

- 使用 `tests/p0/.texmf-var` 作为可写字体缓存；
- 若本机存在 `$HOME/NutstoreFiles/fonts/office/zhfonts`，把它写进临时
  `XDG_CONFIG_HOME/fontconfig/fonts.conf`，让 TinyTeX 的 luaotfload 也能找到
  FangSong/SimHei；
- 把 `hyperref` 目录加入 `TEXINPUTS`，绕过 TinyTeX 偶发的 `nameref` 索引缺失。

完整 TeX Live + 正常中文字体环境下，不需要这些 workaround，脚本仍可直接跑。
