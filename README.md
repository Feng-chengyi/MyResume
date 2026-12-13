# MyResume

一款在线简历制作工具：6 套模板、实时预览、一键导出 PDF。打开浏览器就能用，不需要注册。

在线体验：https://myresume12138.netlify.app/

## 功能

- **实时预览**：左侧编辑、右侧即时渲染
- **6 套模板**：经典黑白、商务蓝、设计师彩、学术风、现代简约、活力撞色
- **证件照上传**：JPG/PNG，≤5MB，本地处理
- **PDF 导出**：基于 html2pdf.js 生成 A4 PDF，也支持 Ctrl+P 打印
- **短链接分享**：生成带照片的分享链接，30 天过期，可随时删除
- **模块化编辑**：个人信息、简介、工作经历、教育背景、技能、项目经历
- **移动端适配**：编辑/预览双标签布局

## 隐私

编辑、照片处理、PDF 导出全部在浏览器本地完成，没有遥测、没有第三方上报。

只有点击「分享链接」时，简历（含压缩后的照片）才会上传到服务器生成短链接：
链接 ID 为 128-bit 随机数、无法遍历，30 天后自动过期，创建者可随时删除。
任何拿到链接的人都能查看，请只发给信任的人。分享链接打开后为只读查看模式，访客无法编辑（可导出 PDF 副本），也不会覆盖其本地草稿。未配置分享服务时，
分享自动降级为本地 Hash 链接（数据只在链接里，不含照片）。

分享后端的安全设计与配置步骤见 [SETUP.md](SETUP.md)。

## 本地运行

```bash
git clone https://github.com/Feng-chengyi/MyResume.git
cd MyResume
# 直接用浏览器打开 index.html，或：
python3 -m http.server 8000
```

## 技术实现

单文件架构（`index.html` 内含 HTML/CSS/JS），无构建步骤。外部依赖仅
Google Fonts 与 html2pdf.js（CDN）；分享后端为 Supabase
（RLS 全封闭 + 三个 RPC，前端仅持有 publishable key）。

## 截图

截图待补充。

## License

[MIT](LICENSE)
