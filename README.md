# Second Brain · 云同步版

基于 PARA 方法的第二大脑应用。数据存于 **Supabase**（免费、7×24 在线），不再依赖会休眠的临时沙箱。

## 它的两种模式

| 模式 | 数据存哪 | 是否需要配置 | 适合 |
|---|---|---|---|
| **本地单机**（默认） | 当前浏览器 localStorage | 否 | 打开就能用、单设备 |
| **云同步** | Supabase 数据库 | 填一次 URL + anon key | 多设备、永不掉线、注册登录 |

**没配置 Supabase 时应用照样能打开**——自动进本地模式，不会白屏。

---

## 开启云同步（只需一次，约 5 分钟）

### 第 1 步：注册 Supabase

1. 打开 https://supabase.com ，点 **Start your project**
2. 用 **GitHub 账号**登录（就是 `kafar88`）
3. 新建一个项目：Organization 随便选，Name 填 `second-brain`，Database Password 随便设一个并记下来，Region 选 **Southeast Asia (Singapore)**（离你最近，最快）
4. 等约 2 分钟，项目创建完成

### 第 2 步：建表

1. 左侧菜单点 **SQL Editor** → **New query**
2. 打开本仓库的 `supabase-setup.sql`，把全文复制粘贴进去
3. 点右下角 **Run**。看到 `Success. No rows returned` 即成功

### 第 3 步：拿到两个值

在 Supabase 项目里，左下角 **Project Settings**（齿轮图标）→ **API**，记下：
- **Project URL**：形如 `https://abcdefgh.supabase.co`
- **anon public** key：一长串 `eyJhbGciOi...` 开头的字符串（**只复制 anon public 这一行，不要复制 service_role**）

> 顺手关闭邮箱验证（可选但推荐）：左侧 **Authentication** → **Providers** → **Email** → 关掉 **Confirm email** → Save。这样注册后能直接登录，不用去邮箱点链接。

### 第 4 步：在应用里连接

1. 打开应用链接，点左下角的 **云同步设置** 按钮（星形图标 ✦）
2. 填入第 3 步的 Project URL 和 anon key
3. 点 **保存并连接**，页面会刷新
4. 现在登录框变成「邮箱 + 密码」，注册一个账号即可

完成。以后任何设备打开这个链接，用同一个账号登录，数据都在。

---

## 迁移旧数据（你已有的 18 条记录）

1. 先用邮箱在云模式注册并登录（上面第 4 步）
2. 点左下角 **导入备份** 按钮（盒子图标）
3. 选择本仓库的 `backup-from-old-app.json`
4. 导入后，你的 18 条记录（7 项目 / 5 领域 / 4 资源 / 2 归档）就全部恢复了

---

## 安全性说明

- **RLS 行级隔离**：数据库里开了行级安全策略，每个用户只能读写自己的数据，A 账号绝对看不到 B 账号的内容
- **anon key 是公开密钥**：设计上就可以放在前端，不是秘密；真正的访问控制由 RLS + Auth 保证
- **不要填 service_role key**：那个是管理员密钥，填进去会绕过 RLS

## 文件说明

- `index.html` — 应用主体（单文件，含全部 UI）
- `vendor/supabase.js` — Supabase JS SDK（本地化，不依赖 CDN）
- `supabase-setup.sql` — 建表 + RLS 脚本，在 Supabase SQL Editor 执行
- `backup-from-old-app.json` — 旧应用数据备份（18 条），用于迁移导入
