# GitHub 提交信息（提交前必须完成）

评分标准：学习通答案处必须同时填写有效 GitHub 仓库链接和本人 GitHub 账号；缺少任意一项，整个期末大作业计 0 分。Word/纸质报告不能替代仓库核查。

- GitHub 仓库链接：`https://github.com/xxt1230612/LinkLab`
- 本人 GitHub 账号：`xxt1230612`

## 提交步骤

本地 Git 仓库已创建（`master` 分支，已含真实提交历史）：

- `02d2593` chore: 初始化 LinkLab 工程与数据模型
- `b5ef470` feat: 实现规则引擎与优先级冲突裁决
- `3b40871` feat: RDB 持久化、默认规则与执行日志
- `a3247ea` feat: 控制台、规则编辑与执行日志页面
- `ac7e1b4` test: 12 条 Hypium 用例、需求文档与运行录屏
- `5584f6f` chore: 清理模板残留文件
- `d8cd5c4` docs: 回填真实 commit 记录与最终报告

远程仓库已创建并推送：https://github.com/xxt1230612/LinkLab （master）。后续更新执行：

```bash
cd LinkLab
git remote add origin <你的仓库地址>
git push -u origin master
```

推送后把仓库链接与 GitHub 账号填入报告 1.1，并同步更新学习通答案。

## 检查

- 仓库公开可访问，包含 README、docs、entry/src/main、entry/src/ohosTest。
- 至少 6 条测试（本项目 12 条），`docs/test-output.txt` 可见 Pass: 12。
- 录屏 `docs/LinkLab-demo.mp4` 为真实模拟器操作。
- 报告文件名：`鸿蒙高级应用开发工程师认证-20230313219-向雪桃-期末大作业报告.docx`。
- 纸质版双面打印，2026-12-31 前交现教中心 404 旁工程实践中心。
