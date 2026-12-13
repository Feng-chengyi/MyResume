# MyResume

一款纯前端的在线简历制作工具：6 套模板、实时预览、一键导出 PDF。打开浏览器就能用，不需要注册，数据不上传服务器。

在线体验：https://myresume12138.netlify.app/

## 功能

- **实时预览**：左侧编辑、右侧即时渲染
- **6 套模板**：经典黑白、商务蓝、设计师彩、学术风、现代简约、活力撞色
- **证件照上传**：JPG/PNG，≤5MB，只在本地处理
- **PDF 导出**：基于 html2pdf.js 生成 A4 PDF，也支持 Ctrl+P 打印
- **链接分享**：简历数据编码进 URL hash，复制链接即可分享（不含照片）
- **模块化编辑**：个人信息、简介、工作经历、教育背景、技能、项目经历
- **移动端适配**：编辑/预览双标签布局

## 隐私

编辑、照片、PDF 导出全部在浏览器本地完成，没有后端、没有遥测、没有第三方上报。分享链接把数据放在 URL 本身里，不经过服务器——也正因为如此，链接包含你的简历内容，请只发给信任的人，不要公开传播。

## 本地运行

```bash
git clone https://github.com/Feng-chengyi/MyResume.git
cd MyResume
# 直接用浏览器打开 index.html，或：
python3 -m http.server 8000
```

部署说明见 [SETUP.md](SETUP.md)。

## 技术实现

单文件架构（`index.html` 内含 HTML/CSS/JS），无构建步骤。外部依赖仅 Google Fonts 与 html2pdf.js（CDN）。

## 截图

截图待补充。

## License

[MIT](LICENSE)
