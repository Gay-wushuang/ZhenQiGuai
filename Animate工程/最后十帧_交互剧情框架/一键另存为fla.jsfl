// 一键把本目录的 XFL 工程另存为 .fla
// 用法：在 Adobe Animate 中 → 命令 > 运行命令 → 选择本文件
// 前提：Animate 与 "最后十帧_交互剧情框架.xfl" 在同一目录

var scriptPath = FLfile.uriToPlatformPath(fl.scriptURI);
var dirPath = scriptPath.substring(0, scriptPath.lastIndexOf("\\"));
var xflDirPath = dirPath + "\\最后十帧_交互剧情框架.xfl";
var flaPath = dirPath + "\\最后十帧_交互剧情框架.fla";

var doc = fl.openDocument(FLfile.platformPathToURI(xflDirPath));
if (!doc) {
	doc = fl.openDocument(FLfile.platformPathToURI(xflDirPath + "\\DOMDocument.xml"));
}
if (!doc) {
	// 再退一步：XFL 标记文件
	doc = fl.openDocument(FLfile.platformPathToURI(xflDirPath + "\\最后十帧_交互剧情框架.xfl"));
}

if (!doc) {
	alert("自动打开失败。\n请手动：文件 > 打开，选中文件夹\n" + xflDirPath + "\n然后再 文件 > 另存为 .fla");
} else {
	var ok = fl.saveDocument(doc, FLfile.platformPathToURI(flaPath));
	if (ok) {
		alert("已另存为：\n" + flaPath);
	} else {
		alert("另存失败，请手动执行 文件 > 另存为，类型选 Flash (*.fla)。");
	}
}
