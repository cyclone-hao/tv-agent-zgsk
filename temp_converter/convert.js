const ImageTracer = require('imagetracerjs');
const fs = require('fs');
const path = require('path');

// 输入和输出路径 - 使用绝对路径
const inputFile = 'F:/1MyDify/广电 logo.png';
const outputFile = 'F:/1MyDify/tv-agent-web/public/china-broadnet-logo.svg';

console.log('开始转换 PNG 到 SVG...');
console.log('输入文件:', inputFile);

// 检查文件是否存在
if (!fs.existsSync(inputFile)) {
  console.error('错误：文件不存在:', inputFile);
  // 列出当前目录下的所有 png 文件
  const dir = path.dirname(inputFile);
  console.log('目录内容:', fs.readdirSync(dir).filter(f => f.toLowerCase().includes('.png')));
  process.exit(1);
}

// 转换配置 - 高质量
const options = {
  ltres: 0.1,       // 线性误差
  qtres: 0.1,       // 二次误差
  pathomit: 8,      // 忽略小路径
  rightangleenhance: false,
  colorsampling: 2, // 颜色采样
  numberofcolors: 16, // 颜色数量
  mincolorratio: 0,
  colorquantcycles: 3,
  strokewidth: 0,
  viewbox: true
};

// 执行转换
ImageTracer.imageToSVG(inputFile, (svgString) => {
  fs.writeFileSync(outputFile, svgString, 'utf8');
  console.log('✓ 转换完成!');
  console.log('输出文件:', outputFile);
}, options);
