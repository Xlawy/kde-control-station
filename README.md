# KDE Control Station (Personal Fork)

个人自用的 KDE Plasma 6 控制中心分支，基于 [EliverLara/kde-control-station](https://github.com/EliverLara/kde-control-station)（`plasma6` 分支）定制维护。

## 自定义改动

* **AirPods 原生融合卡片**（`AirPods.qml`）：
  * 常驻显示在默认布局的音量条下方，风格与 Control Station 原生卡片保持一致。
  * **未连接时**：显示 `未连接` 徽章，点击直接跳转至蓝牙设备页。
  * **已连接时**：显示左耳 (`L`) / 右耳 (`R`) / 充电盒 (`盒`) 实时电量与充电状态，并提供 **关闭 / 降噪 / 通透 / 自适应** 一键切换。
* **顶部栏与布局修复**：包含 `CompactRepresentation.qml` 与 `main.qml` 的本地自定义与 bug 修复。
* **一键安装脚本**：新增 `install.sh`，方便重装系统后快速恢复。

## 依赖项

* **KDE Plasma >= 6.0**
* 系统包：`plasma-nm`、`kdeplasma-addons`、`plasma-pa`、`kdeconnect`（可选）
* **AirPods 功能依赖**：[**kAirPods**](https://github.com/can1357/kAirPods)（后台 D-Bus 服务 `kairpodsd`，提供 AirPods 电量与降噪模式控制）

## 安装与恢复

### 1. 安装 kAirPods 后台服务

```bash
curl -fsSL https://raw.githubusercontent.com/can1357/kAirPods/master/scripts/get.sh | bash
```

> 如仅需后台服务（不安装独立小组件），可克隆 `kAirPods` 后执行 `./scripts/install.sh --no-widget`，或手动将 `kairpodsd` 安装至 `~/.local/bin` 并启用用户级 systemd 服务 `kairpodsd.service`。

### 2. 安装本仓库 Control Station

```bash
git clone git@github.com:Xlawy/kde-control-station.git
cd kde-control-station
./install.sh
```

`install.sh` 会自动编译翻译文件、通过 `kpackagetool6` 安装/升级小组件，并重启 `plasma-plasmashell.service` 使更改生效。

### 3. 添加到面板

1. 右键点击桌面或顶部面板，选择 **添加小组件**（Add Widgets）。
2. 搜索 **KDE 控制中心**（KDE Control Station）并拖放到面板即可。

## License

[GPLv3](https://www.gnu.org/licenses/gpl-3.0.en.html)
