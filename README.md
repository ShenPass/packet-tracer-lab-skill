# Packet Tracer Lab Skill

简体中文 · [English](README.en.md) · [MIT](LICENSE)

让支持 Skill 的 AI Agent 接手 Cisco Packet Tracer 网络实训。Agent 从现有工程和任务书开始，核对接线、配置设备、做对照测试，最后把实测证据和未完成项交给下一位操作者。

![四间教室、办公区、服务器区与实验机架的模拟拓扑](docs/topology.png)

## 快速开始

1. 下载仓库 ZIP 并解压，把含有 `SKILL.md` 的目录改名为 `packet-tracer-lab`，保留其子目录。
2. 将目录放进 Agent 的技能目录。例如使用 Codex 时可放入 `~/.codex/skills/packet-tracer-lab/`。重新打开会话。若 Agent 不支持技能发现，直接让它读取 [SKILL.md](SKILL.md) 和相对路径中的参考文件。
3. 在本机打开 Packet Tracer，提供任务书和工程副本。可直接发送下面的请求。

> 使用 $packet-tracer-lab 接手当前工程。先核对实际端口和地址，再验证学生机不能访问 OA、办公机可以访问 OA。保留原件，给出两端测试截图、ACL 计数及仍未验证的项目。

桌面操作需要 Agent 能控制实际运行模拟器的桌面。没有桌面权限时，可用导出文本核对配置。仓库不包含模拟器、账号或课程工程。

## 一次备用链路验收

上图的模拟网络包含 38 台设备和 41 条链路。关闭教室一第二台交换机的直连上联后，横向链路从阻塞转为转发，根路径开销从 19 变为 38。等待收敛后，学生机向另一间教室发出 4 个请求，收到 4 个回复。恢复上联后开销回到 19。此测试没有测量切换瞬间的丢包。

![生成树收敛后的四个回复](docs/failover.png)

## 工具与边界

| 入口 | 用法 |
| --- | --- |
| [配置与验收](references/lab.md) | VLAN、DHCP、路由、ACL、NAT、SSH、服务与冗余测试 |
| [Windows 操作指南](references/windows.md) | 原生 Windows 或 Mac 上的 Parallels，含焦点丢失与窗口恢复 |
| [Python 检查器](scripts/check_config.py) | 使用 Python 3.9+ 标准库，按文件逐行检查 IOS 导出文本 |
| [PowerShell 辅助函数](scripts/pt-ui.ps1) | 可选的窗口核对、截图和单击功能。需用户明确授权，当前版本尚未在 Windows 上独立验收 |

从仓库根目录运行以下命令。将导出文件放入 running-config，并根据自己的设备修改[示例规则](references/example.json)。

```sh
python3 scripts/check_config.py running-config references/example.json
python3 -m unittest discover -s tests
```

检查器返回 0 表示规则命中，1 表示文件或预期行缺失，2 表示输入错误。它不解析二进制工程，也不判断接口上下文和 ACL 顺序。只使用可信规则，分享截图前检查是否有个人信息或口令。

本项目仅面向模拟实验，与 Cisco 无隶属关系。原创代码与文档采用 MIT 许可证。截图中的第三方界面与商标归各自权利人所有。
