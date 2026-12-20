# christmas-tree-v17.6

一枚纯前端、零依赖的粒子圣诞树：一道流星划过夜空炸开，尘埃聚拢成发光的杉树，螺旋光带自下而上点亮，顶星亮起。

A dependency-free, single-file particle Christmas tree. A comet falls, bursts, and its dust gathers into a glowing fir; a spiral ribbon of light ignites from bottom to top, then the star lights up.

## 效果 / What it does

- 约 9000 个粒子构成的体积感尘埃树，分层"枝裙" + 螺旋光带 + 顶部星芒
- 低分辨率泛光层 + 高清锐利层双层渲染，得到接近实拍的柔光质感
- 完整开场编舞：流星坠落 → 爆散 → 尘埃汇聚 → 光带点亮 → 顶星 → 标题浮现
- 星空、飘雪、暗角、漂浮微尘
- 自动旋转，可拖拽旋转、滚轮缩放、双击重播
- 自适应画质：帧率不足时先降渲染分辨率，再抽稀粒子

## 使用 / Usage

直接用浏览器打开 `index.html` 即可（纯静态，无构建、无外链、无网络请求）。
也可以丢到任意静态托管：GitHub Pages / Vercel / Netlify / 自己的服务器。

```bash
# 本地起一个静态服务
python3 -m http.server 8000
# 打开 http://localhost:8000
```

## 部署到 GitHub Pages

```bash
# 1) 新建仓库并推送（需 GitHub Token，scope: repo）
GH_TOKEN=ghp_xxxxxxxx ./deploy.sh

# 2) 也可以手动：
git remote add origin https://github.com/<you>/christmas-tree-v17.6.git
git push -u origin main
# 然后在仓库 Settings → Pages 选择 main 分支 / root 目录
```

上线地址形如 `https://<you>.github.io/christmas-tree-v17.6/`。

## 交互 / Controls

| 操作 | 效果 |
| --- | --- |
| 拖拽 | 旋转视角（松手后带惯性） |
| 滚轮 / 双指 | 缩放 |
| 双击 / 按 R | 重播开场动画 |
| 自动 | 缓慢自转 |

## 说明

- 单文件自包含：CSS / JS 全部内联，无第三方库，无字体与图片外链
- 结构：`radiusAt()` 定义锥体与分层轮廓，`buildTree()` 生成粒子，`render()` 逐帧叠加
- 兼容：现代 Chrome / Edge / Safari / Firefox；移动端竖屏已适配
