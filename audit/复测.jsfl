// Temporary sibling files are copied only to a new test directory.
var dir = fl.scriptURI.replace(/[^\/]+$/, "");
var source = dir.replace(/audit\/$/, "GameAS3/");
var temp = fl.configURI + "Frame14Test_" + new Date().getTime() + "/";
if (!FLfile.createFolder(temp)) throw new Error("Cannot make test directory");
function copyFile(from, to) {
    if (!FLfile.copy(from, temp + to)) throw new Error(from);
}
copyFile(source+"NightShiftV2.fla", "Review.fla");
copyFile(source+"StageView.as", "StageView.as");
copyFile(source+"SaveBook.as", "SaveBook.as");
copyFile(source+"Investigation.as", "Investigation.as");
copyFile(dir+"Playback.as", "Playback.as");
var d = fl.openDocument(temp+"Review.fla");
fl.outputPanel.clear();
d.docClass = "Playback";
d.testMovie();
