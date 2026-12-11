# MOLO 车控 2.0 · 云编译仓库

这个仓库的唯一用途：**用 GitHub 自带的云端 macOS 机器，把你的 iOS App 编译成 `.ipa`**。
你不需要 Mac、不需要装 Xcode、不需要签名配置。

---

## 三步拿到 ipa（全程网页操作，约 5 分钟）

### 1. 建一个空仓库

打开 https://github.com/new

- `Repository name`：随便填，比如 `molo-ios`
- 可见性选 **Public**（公开仓库的 macOS 编译额度免费且不限量；私有仓库每月只有约 200 分钟）
- 不要勾选任何 README / .gitignore
- 点 `Create repository`

### 2. 把本目录的文件传上去

在新仓库页面点 **`uploading an existing file`**（蓝色小字），

- 把本目录里的**全部内容**（`molo_ios` 文件夹、`.github` 文件夹、`build_ipa.sh`、本 README）一起拖进虚线框；
- ⚠️ 网页拖拽可能漏掉以 `.` 开头的 `.github` 文件夹。漏了就手动补：`Add file → Create new file`，
  文件名填 `.github/workflows/ios-build.yml`，把本目录里同名文件的内容粘进去；
- 底部点 `Commit changes`。

### 3. 等它编译，下载 ipa

- 打开仓库顶部 **`Actions`** 标签；
- 左侧点 `iOS build` → 右侧 `Run workflow` 按钮 → 再点一次绿色的 `Run workflow`；
- 等 3–6 分钟，出现绿色对勾；
- 点进这次运行 → 页面底部 `Artifacts` → 下载 **`MoloCar-unsigned-ipa`**；
- 解压得到 `MoloCar-unsigned.ipa`。

---

## 拿到 ipa 之后

未签名的 ipa **不能**直接装进没越狱的 iPhone，必须用你自己的 Apple ID 重签一次：

| 工具 | 平台 | 说明 |
| --- | --- | --- |
| **Sideloadly** | Windows / macOS | 最省事，插上手机、登录 Apple ID、拖入 ipa 即可，免费账号 7 天有效 |
| **AltStore** | Windows / macOS | 装上后自动续签，需要同一 Wi-Fi |
| **Xcode** | macOS | `Window → Devices and Simulators` → 拖入 ipa，用免费账号签名 |

这一步就是你说的「签名不用你管」的部分，由你的 Apple ID 完成，我这边不接触你的账号和证书。

---

## 常见问题

**编译报错 `No such file or directory: molo_ios/MoloCar.xcodeproj`**
仓库里的目录层级不对。仓库根目录必须能直接看到 `molo_ios/` 和 `.github/`，不能多套一层文件夹。

**报错 `requires a provisioning profile`**
`buildSettings` 里 `CODE_SIGNING_ALLOWED=NO` 没生效，检查 workflow 文件是否被完整粘贴（尤其是这几行）。

**Actions 页面看不到 `Run workflow` 按钮**
workflow 文件路径必须是 `.github/workflows/ios-build.yml`，且仓库默认分支是 `main`。

**想把 ipa 直接发到自己手机上**
公开仓库的 Artifacts 需要登录 GitHub 才能下载，别人拿到链接也下不了，安全性没问题。

---

## 工程说明

- `molo_ios/`：SwiftUI + WKWebView 工程，页面与车图全部内置，离线可跑；
- `build_ipa.sh`：有 Mac 时也可以本地一条命令出包（`bash build_ipa.sh`）；
- 车辆数据目前是模拟的，真正控车需要后端，接口契约见工程内页面的「我的 → 连接设置」。