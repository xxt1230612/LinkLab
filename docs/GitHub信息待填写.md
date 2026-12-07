# GitHub 提交信息（提交前必须完成）

评分标准：学习通答案处必须同时填写有效 GitHub 仓库链接和本人 GitHub 账号；缺少任意一项，整个期末大作业计 0 分。Word/纸质报告不能替代仓库核查。

- GitHub 仓库链接：`【待填写】`
- 本人 GitHub 账号：`【待填写】`

## 提交步骤

当前开发机未安装 Git，需在装有 Git 的电脑上执行：

```bash
cd LinkLab
git init
git add .
git commit -m "feat: LinkLab smart dorm automation"
git branch -M main
git remote add origin <你的仓库地址>
git push -u origin main
```

建议按报告 4.3 的五个提交说明分批提交，提交后把真实 commit hash 回填到报告表 4.1，并同步修改报告 1.1 的两处 GitHub 信息。

## 检查

- 仓库公开可访问，包含 README、docs、entry/src/main、entry/src/ohosTest。
- 至少 6 条测试（本项目 12 条），`docs/test-output.txt` 可见 Pass: 12。
- 录屏 `docs/LinkLab-demo.mp4` 为真实模拟器操作。
- 报告文件名：`鸿蒙高级应用开发工程师认证-20230313219-向雪桃-期末大作业报告.docx`。
- 纸质版双面打印，2026-12-31 前交现教中心 404 旁工程实践中心。
