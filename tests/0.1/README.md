# 0.1.15 P1 regression tests

```bash
./tests/0.1/run-tests.sh
```

覆盖：

- `twoside.tex`：双面页码，奇数页右、偶数页左（第 2 页 `— 2 —` 在左）；
- `notes.tex`：附注左空二字（7.3.6）；
- `toc.tex`：`\gongwentoc` 独立成页、标题居中、页码用 `gongwen` 页脚；需要编译两遍才有条目。

脚本的字体缓存/`XDG_CONFIG_HOME` 处理与 `tests/p0/run-tests.sh` 相同：本机 TinyTeX
会临时把 `$HOME/NutstoreFiles/fonts/office/zhfonts` 加入 fontconfig；完整 TeX Live 可跳过。
