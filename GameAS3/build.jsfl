// Run in Animate from this folder. Use a fresh filename when an FLA already exists.
var folder = fl.scriptURI.replace(/[^\/]+$/, "");
var artRoot = folder.replace(/GameAS3\/$/, "") + "art/";
var output = folder + "NightShiftV2.fla";
if (FLfile.exists(output)) {
    throw new Error("NightShiftV2.fla exists. Move your edited file before rebuilding.");
}
var doc = fl.createDocument();
doc.width = 1280;
doc.height = 720;
doc.frameRate = 24;
doc.backgroundColor = "#0B191C";
var timeline = doc.getTimeline();
timeline.layers[0].name = "AS3 · Investigation";
var lib = doc.library;
var folders = ["01_characters", "02_scenes", "03_props", "04_vhs", "props", "skins"];
for (var i=0; i<folders.length; i++) {
    var dir = (folders[i] == "props" || folders[i] == "skins" ? folder : artRoot) + folders[i] + "/";
    var files = FLfile.listFolder(dir + "*.png", "files");
    for (var j=0; j<files.length; j++) {
        doc.importFile(dir + files[j], true);
        if (!lib.selectItem(files[j])) throw new Error(files[j]);
        var item = lib.getSelectedItems()[0];
        item.allowSmoothing = false;
        item.compressionType = "lossless";
        item.linkageExportForAS = true;
        item.linkageExportInFirstFrame = true;
        item.linkageClassName = "Pic_" + files[j].replace(".png", "");
        item.linkageBaseClass = "flash.display.BitmapData";
    }
}
// Editable composition references in non-exporting guide layers.
function guide(name, bitmap, x, y, scale) {
    timeline.addNewLayer(name, "guide", true);
    lib.addItemToDocument({x:0,y:0}, bitmap + ".png");
    var element = timeline.layers[timeline.currentLayer].frames[0].elements[0];
    element.scaleX = element.scaleY = scale;
    element.x = x;
    element.y = y;
    timeline.layers[timeline.currentLayer].locked = true;
}
guide("店内透视", "scene_store_interior", 0, 0, 1);
guide("主角", "char_protagonist_idle", 343, 289, 0.48);
guide("阿宁", "char_aning_smile", 867, 217, 0.46);
guide("柜台前景", "store_counter_foreground", 0, 0, 1);
doc.docClass = "Investigation";
fl.saveDocument(doc, output);
fl.trace("Build complete " + lib.items.length);
