# 0.2 alpha: `\gbtheader` regression

```bash
./tests/0.2/run-tests.sh
```

覆盖：

- `\gbtheader{orgs={...}, file-word=true, number={...}}` 的三机关联合红头：
  组织名逐行居中、“文件”在整组右侧上下居中、发文字号居中、红线通栏、正文正常开始；
- `\gbtsign{orgs={...}, date={...}}` 的不盖章落款：署名上下对齐、日期首字比署名首字右移二字；
- `\gbtbackmatter{...}`：主送/抄送/印发、粗细分隔线、末条线贴版心下边缘（第 2 页）。

当前 alpha 限制：

- 只支持下行文；`direction=up` 会 warning 并退回下行；
- 份号/密级/紧急、签发人两列、盖章/印章、附件/横排尚未接入；
- `seal=true` 目前只 warning，并回退到不盖章布局；
- 多行机关名的宽度均衡（应用指南图 12 的拉伸效果）还未做，目前是逐行居中。
