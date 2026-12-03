# 用 GitHub Actions 编 K2P 固件

不需要本地装任何东西。GitHub 的机器是 Ubuntu 22.04 / 4 核 16GB，免费额度够用（公开仓库不限额，私有仓库每月 2000 分钟，一次编译约 50 分钟）。

## 仓库里需要这两个文件

```
你的仓库/
├── .github/
│   └── workflows/
│       └── build-k2p.yml     ← 编译流程
└── k2p.seed                  ← 固件配置
```

## 操作步骤

### 1. 建仓库

GitHub 右上角 `+` → **New repository** → 名字随便（比如 `k2p-firmware`）→ **Public**（公开仓库不消耗额度）→ **Create repository**。

### 2. 传 `k2p.seed`

仓库页面 → **Add file** → **Upload files** → 把 `k2p.seed` 拖进去 → **Commit changes**。

### 3. 传 workflow（这步要在网页上建目录）

仓库页面 → **Add file** → **Create new file** → 文件名框里**直接输入**：

```
.github/workflows/build-k2p.yml
```

输入斜杠时 GitHub 会自动建目录。然后把本地 `build-k2p.yml` 的全部内容粘进去 → **Commit changes**。

> 想省事也可以装 GitHub Desktop，直接把整个文件夹拖进去提交，但网页版 3 分钟能搞定。

### 4. 跑起来

仓库顶部 **Actions** 标签 → 左侧点 **Build K2P Firmware** → 右边 **Run workflow** 按钮 → 保持 `master` → **Run workflow**。

等 40–60 分钟。页面会实时滚动日志，你能看到 `目标设备 phicomm_k2p 已选中`、`✓ 体积合规` 这些校验点。

### 5. 下载固件

编译完成后，点进那次运行 → 页面最下方 **Artifacts** → 下载 `k2p-firmware.zip` → 解压得到：

```
openwrt-ramips-mt7621-phicomm_k2p-squashfs-sysupgrade.bin   ← 刷这个
openwrt-ramips-mt7621-phicomm_k2p-squashfs-factory.bin
```

## 改配置

改 `k2p.seed` 后重新 push，或到 Actions 页面再点一次 Run workflow。源码和 feeds 每次都会重新拉，不会用旧缓存。

## 说明

- **为什么公开仓库**：Actions 在公开仓库上完全免费且不限时长；私有仓库按分钟计费。
- **源码风险**：`coolsnowwolf/lede` 的 master 随时在变。如果某天编译挂了，在 Run workflow 时的 `lede_ref` 输入框里填一个已知可用的 tag 即可。
- **体积红线**：workflow 里硬校验了 15744k 上限，超了会直接标红失败，不会让你拿到一个刷进去变砖的固件。
