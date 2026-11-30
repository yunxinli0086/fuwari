# Fuwari 博客部署到 Vercel（方法一）

Vercel 免费、自带 HTTPS 和全球 CDN，每次 push 代码自动重新部署。整个流程只需在网页上点几下。

---

## 第 0 步：改域名配置（必做，否则分享链接会指向作者的网址）

打开 `astro.config.mjs`，找到第 29 行，把 `site` 改成你的 Vercel 地址：

```js
site: "https://fuwari.vercel.app/",   // 改成 Vercel 部署后给你的域名
base: "/",
```

> Vercel 域名要等第 2 步部署完才知道。可以先随便填一个，部署完后拿到真实域名再回来改、重新 push 一次即可。

---

## 第 1 步：把代码传到 GitHub

Vercel 从 GitHub 拉取代码，所以先要把项目传上去。

**1.1 在 GitHub 网页上新建一个空仓库**
- 打开 https://github.com/new
- Repository name 填 `fuwari`（或任意名字）
- 选 **Public**（免费版私有仓库 Vercel 也能用，但 Public 更省事）
- **不要**勾选 README / .gitignore / License（保持空仓库）
- 点 Create repository

**1.2 在本机把代码推上去**

在终端执行（把 `你的用户名` 换成你的 GitHub 用户名）：

```bash
cd ~/fuwari

# 去掉作者的远程地址，改成你自己的仓库
git remote remove origin
git remote add origin https://github.com/你的用户名/fuwari.git

# 提交本地改动（部署配置文件）
git add -A
git commit -m "add deploy config"

# 推送
git branch -M main
git push -u origin main
```

> 如果 push 时要求登录：GitHub 已不支持账号密码，需要用 **Personal Access Token**。
> 生成方法：GitHub 右上角头像 → Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token，勾选 `repo` 权限，生成后把 token 当密码粘贴（用户名还是你的 GitHub 用户名）。

---

## 第 2 步：在 Vercel 导入仓库

1. 打开 https://vercel.com，用 GitHub 账号登录（点 "Continue with GitHub" 授权）
2. 进入 Dashboard，点 **Add New... → Project**
3. 在 Import Git Repository 列表里找到刚才的 `fuwari` 仓库，点 **Import**
   - 如果列表里没有，点 "Adjust GitHub App Permissions" 把仓库权限给 Vercel
4. 配置页面（项目已自带 `vercel.json`，一般自动填好，核对一下）：
   - **Framework Preset**: Astro
   - **Build Command**: `pnpm build`
   - **Output Directory**: `dist`
   - **Install Command**: `pnpm install --frozen-lockfile`
   - **Node.js Version**: 22.x（在 Environment Variables 里加 `NODE_VERSION=22` 更保险）
5. 点 **Deploy**，等待 1-3 分钟

部署成功后会显示一个 `https://fuwari-xxx.vercel.app` 的地址，点开就能看到博客了。

---

## 第 3 步：把域名填回配置（重要）

拿到第 2 步的真实域名后，改 `astro.config.mjs` 第 29 行：

```js
site: "https://fuwari-xxx.vercel.app/",   // 填你的真实域名
```

然后提交并 push，Vercel 会自动重新部署：

```bash
cd ~/fuwari
git add -A
git commit -m "update site url"
git push
```

---

## 后续：如何更新博客内容

以后每次写完新文章、改了配置，只需：

```bash
cd ~/fuwari
git add -A
git commit -m "更新文章"
git push
```

Vercel 会自动构建并发布，通常 1 分钟内生效。

---

## 自定义域名（可选）

如果你有自己的域名：
1. Vercel 项目 → Settings → Domains → Add 输入你的域名
2. 按提示到域名注册商处添加一条 CNAME 记录（指向 `cname.vercel-dns.com`）
3. 生效后把 `astro.config.mjs` 的 `site` 改成你的自定义域名，重新 push
4. Vercel 自动签发免费 SSL 证书

---

## 常见问题

| 问题 | 解决 |
|------|------|
| 构建失败，提示 pnpm 版本不对 | 在 Vercel 项目 Settings → Environment Variables 添加 `NODE_VERSION=22`，重新部署 |
| 页面能开但样式/图片 404 | 检查 `astro.config.mjs` 的 `base` 是否为 `/`，`site` 是否填了真实域名 |
| push 要密码但输密码失败 | 用 Personal Access Token 代替密码（见第 1 步说明） |
| GitHub 访问慢/推不上去 | 可先把仓库建在 Gitee，Vercel 也支持从 Gitee 导入（Import 时选 Gitee） |
| 中文文章乱码 | 正常不会出现；若出现检查文件编码是否为 UTF-8 |
