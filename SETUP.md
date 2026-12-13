# 部署与分享配置指南

MyResume 编辑、照片处理、PDF 导出都在浏览器本地完成。
「分享链接」有两种模式：

- **短链接模式（推荐）**：配置 Supabase 后，简历（含压缩后的照片）上传到
  `shared_resumes` 表，生成 `?s=<随机ID>` 短链接，30 天自动过期，
  创建者可在页面底部「删除我的分享」随时删除。
- **本地链接模式（降级）**：未配置 Supabase 时自动使用，数据编码进 URL
  hash，不经过服务器，但不含照片、链接很长。

## 安全设计（为什么这次是对的）

- 前端只放 **publishable key**（`sb_publishable_` 开头），它本来就是给
  浏览器公开用的；**绝不要把 secret / service role 密钥写进前端**。
- 表开启 RLS 且**没有任何策略**，并撤销了 anon 的直接表权限：
  拿着 publishable key 也无法列表、遍历或直接读写表。
- 所有访问只走三个 RPC：`create_share` / `get_share` / `delete_share`。
  ID 是服务端生成的 128-bit 随机数，无法猜测；删除需要创建时返回的
  token（数据库只存它的 SHA-256 hash）。
- 服务端校验数据大小（约 300KB 上限，含压缩照片），分享 30 天过期。

## 配置步骤（项目维护者操作一次）

1. **确认 publishable key**：打开 Supabase 控制台
   Project Settings → API Keys，确认有一把 `sb_publishable_` 开头的
   publishable key（没有就新建）。只复制这一把。
   直达：https://supabase.com/dashboard/project/rsqtrpaoszdudseromdn/settings/api-keys
2. **运行建表脚本**：打开 SQL Editor
   （https://supabase.com/dashboard/project/rsqtrpaoszdudseromdn/sql/new），
   粘贴本仓库 `setup.sql` 全文运行。脚本可重复执行；末尾两条验证查询
   应显示：策略 0 行、三个函数存在。
3. **填入配置**：把 publishable key 填进 `index.html` 顶部配置区的
   `SUPABASE_PUBLISHABLE_KEY`（替换占位符）。也可以把 key 发给维护者代填
   ——publishable key 不是秘密，可以公开。
4. **重新部署**：Netlify 连接仓库自动部署，或手动把最新 `index.html`
   拖进 Deploys 区。https://app.netlify.com
5. **自测清单**：
   - 上传证件照 → 点「分享链接」→ 确认上传提示 → 得到短链接；
   - 无痕窗口打开短链接 → 简历与照片正常载入；
   - 回到原页面底部点「删除我的分享」→ 再打开链接应提示不存在/已过期；
   - 查看页面源码，确认只有 `sb_publishable_`，没有任何服务端密钥。

## 本地运行

直接用浏览器打开 `index.html` 即可，或起静态服务：

```bash
python3 -m http.server 8000
# 打开 http://localhost:8000
```

未填 publishable key 时分享自动降级为本地 Hash 链接，功能不受影响。
