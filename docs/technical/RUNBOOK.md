# 运行手册 · 从仓库根目录使用 PowerShell

先看 git status -sb 和 git rev-parse HEAD。以下为复测 3cdb10c 的隔离步骤，使用有对应 Git 历史的项目和已安装的 4.7.2 控制台。单独开 PowerShell 窗口，结束关闭，避免影响其他程序。只测试已提交内容。

```powershell
$g = 'D:/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe'
$run = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
New-Item -ItemType Directory $run | Out-Null
git archive --format=zip -o "$run/game.zip" 3cdb10c
Expand-Archive "$run/game.zip" "$run/game"
$env:APPDATA = "$run/profile"
$env:LOCALAPPDATA = $env:APPDATA
New-Item -ItemType Directory $env:APPDATA | Out-Null
& $g --version
& $g --headless --path "$run/game" --import *> "$run/import.log"
$LASTEXITCODE
& $g --headless --path "$run/game" --quit-after 5 *> "$run/start.log"
$LASTEXITCODE
& $g --headless --path "$run/game" --script res://tests/breakwater.gd *> "$run/run.log"
$LASTEXITCODE
Select-String -Path "$run/*.log" -Pattern 'ERROR|WARNING|PASS|FAIL'
```

核对首错、PASS 与实际退出码。要测新提交替换提交号并新建隔离目录。人工从编辑器导入副本 project.godot 后 F5，检查首屏、窗口、输入、暂停、收竿、重新开始和退出。异常时记录完整首错、版本、种子和最短操作。性能记录机器、分辨率、同一负载的帧耗时分布与峰值，优化后同条件复测。

尚无确认的导出预设。发布时在编辑器安装匹配模板，项目 → 导出 → 添加目标平台 → 检查资源过滤与发布模式 → 导出到工程外新目录。核验包后登记实际预设与命令。当前没有完成发行构建。

重大更新先核对远端和工作区，从已验证基线建 docs/、feature/ 或 fix/ 主题分支。只暂存任务文件，检查 git diff --cached --check 和实际差异。提交推送后核对远端哈希。未合并切回稳定版，已合并用独立撤销提交评审，已发包按发布流程回退。
