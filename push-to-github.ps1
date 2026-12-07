# 在 LinkLab 根目录运行：创建 GitHub 空仓库后自动推送
$git = 'C:\Program Files\Git\cmd\git.exe'
$repo = 'https://github.com/xxt1230612/LinkLab.git'
Set-Location $PSScriptRoot
& $git remote remove origin 2>$null
& $git remote add origin $repo
& $git branch -M master
Write-Host "检查远程仓库 $repo ..."
$remote = & $git ls-remote $repo 2>&1
if ($LASTEXITCODE -ne 0) {
  Write-Host "远程仓库尚不存在或未登录。已打开 GitHub 新建仓库页面：" -ForegroundColor Yellow
  Start-Process "https://github.com/new?name=LinkLab&visibility=public"
  Write-Host "请创建空仓库 LinkLab（不要勾选 README/.gitignore），然后重新运行本脚本。" -ForegroundColor Yellow
  exit 1
}
& $git push -u origin master
if ($LASTEXITCODE -eq 0) {
  Write-Host "推送成功：$repo" -ForegroundColor Green
  Write-Host "请把仓库链接和账号 xxt1230612 填入学习通答案。" -ForegroundColor Green
}
