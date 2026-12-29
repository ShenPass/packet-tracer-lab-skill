# Windows 与 Parallels 实操

## 先测控制路径

- 记录当前模式、软件版本、主窗口标题和活动设备。原生 Windows 直接用应用窗口。Mac 上先用 Computer Use 查 Parallels 和独立 Windows 窗口。融合模式下，模拟器和 PowerShell ISE 可能分别显示成两个 Mac 应用。
- 先在无副作用的位置检查点击和输入，例如切换设备类别、在空白搜索框输入短文本再清除。独立窗口能看见画面不代表客户机收到按键。若仅键盘有效，优先用菜单和快捷键。用户限定只用 Computer Use 时，不自行换成系统脚本。
- 如需切换融合模式，按当次操作许可处理。记录原模式和目标结束模式。通过 Parallels 的查看菜单进入或退出融合。菜单索引每次重新读。结束时核对独立 Windows 11 标准窗口或用户指定的目标状态，保留工程打开。
- 只在用户明确允许的情况下用 Windows PowerShell 辅助鼠标。若同一任务已获准不用重复询问。新 Agent 无可用授权记录时可问“虚拟机收不到点击，能否在 Win11 内用 PowerShell 辅助操作本次仿真，并在需要时临时开启融合模式，结束后恢复？”不改系统安全策略、时间、证书或网络设置。
- 使用已有共享文件夹。核实 Windows 文件和宿主机文件的名字、大小、时间是否一致。共享路径可能是映射盘或 Mac Home，不能直接推定。确认同步完成再读取。跨会话不能依赖旧的窗口句柄、变量或内存中函数。

## 使用辅助函数

在 Win11 交互式桌面上打开普通 Windows PowerShell 或 ISE，先阅读脚本。仅在允许执行本地脚本时按实际路径点加载。若执行受限，用已允许的桌面控制方式继续，不降低限制。加载仅定义函数。示例中的标题、进程号和坐标必须换成本次观察值。

```powershell
. .\scripts\pt-ui.ps1
Get-Process -Name '*PacketTracer*' | Select-Object Id,ProcessName,MainWindowTitle
Get-PTWindow -ProcessId 1234
```

Get-PTWindow 检查前台，因此从 ISE 直接调用可能报告焦点不符。可先提交带短延迟的只读探测，再切到目标窗口。探测会输出客户区宽高。控制台和模拟器切换不稳时可用同一进程主窗口的激活方式，随后仍要检查标题。不能可靠切换就回到直接操作。

```powershell
Start-Sleep -Seconds 5
Get-PTWindow -ProcessId 1234
```

用当前准确标题和宽高绑定窗口。先截图，审阅后再单次点击。坐标以客户区左上角为原点，截图文件不能已存在。先核对截图尺寸、目标位置和 DPI，遮挡、重叠、屏幕缩放或最大化变化都要重新测量。

```powershell
Start-Sleep -Seconds 5
$w = Get-PTWindow -ProcessId 1234
if ($w.Title -ne 'C1-PC1') { throw 'Unexpected device' }
Save-PTView -Window $w -Path (Join-Path $env:TEMP 'pt-check-01.png')
```

另一次执行前重新聚焦已绑定窗口。例子中的坐标仅示意。点击后重新观察，弹窗会产生新句柄。

```powershell
Start-Sleep -Seconds 5
Invoke-PTClick -Window $w -X 120 -Y 80
```

## 本次实训中有效的排错顺序

- 在 ISE 控制台输入多行命令，先看清粘贴内容和选区，再单独执行。执行期间不要抢焦点。看输出截图时间和控制台提示符确认完成。若停在其他设备或出现 Lost PacketTracer，先确认是否有弹窗或未完成的恢复步骤，切回目标后只重做缺项。
- 放置设备可试选中型号再点画布。接线时核对两端端口，自动选线后查实际接口。设备窗口最大化后再定位，Config、CLI 与 Desktop 的坐标不通用。PC Software 可选模块若报证书问题，使用内置 Config 或 Desktop 中可用功能。
- IOS 多行配置优先用 CLI 页的 Paste，先看 >、#、(config)# 或 (config-if)#。PC 命令行逐条输入，等 PC> 返回。SSH 密码提示可能很快过期，过期后重新建立会话。不要把口令发进 PC>，避免在报告、日志或截图中保留明文。默认只使用本次模拟专用凭据。
- 保存时区分设备 write memory、工程 File → Save 和导出 Running Config。导出需在 Config → Settings 找到 Running Config 的 Export，避开 Erase。核验文件内容和时间，不能用截图存在代替验收。
