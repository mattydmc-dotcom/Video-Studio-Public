import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import VideoStudio 1.0
ApplicationWindow {
 id: win
 flags: Qt.Window | Qt.FramelessWindowHint
 width: Math.min(1536, Screen.desktopAvailableWidth - 24); height: Math.min(864, Screen.desktopAvailableHeight - 64); visible: true
 minimumWidth: 960; minimumHeight: 540
 title: "Video Studio"
 color: "#111111"
 property bool playlistVisible: false
 property bool fullMode: false
 property bool wasMaximized: false
 function toggleFull() {
  if(fullMode) { fullMode=false; if(wasMaximized) showMaximized(); else showNormal() }
  else { wasMaximized=visibility===Window.Maximized; fullMode=true; player.revealControls(); showFullScreen() }
 }
 Shortcut { sequence: "Escape"; enabled: win.fullMode; onActivated: win.toggleFull() }
 Shortcut { sequence: "F11"; onActivated: win.toggleFull() }
 Dialog { id: infoDialog; title: "Informazioni su Video Studio"; modal: true; anchors.centerIn: parent; width: Math.min(480,win.width-40); standardButtons: Dialog.Close
  palette.window: "#1D1D1D"; palette.windowText: "#F1F1F1"; palette.button: "#333333"; palette.buttonText: "#F1F1F1"
  contentItem: Column { spacing: 16; BrandMark { anchors.horizontalCenter: parent.horizontalCenter; width: 72; height: 72 } Label { width: parent.width; wrapMode: Text.WordWrap; color: "#F1F1F1"; text: "Video Studio — 1.0.0\n\nLettore multimediale per Windows.\n\nComponenti: Qt 6 / Qt Quick, libmpv, FFmpeg e FFprobe.\n\nLe licenze dei componenti sono disponibili nella cartella licenses del pacchetto." } }
 }
 DropArea { anchors.fill: parent; z: 100
  onEntered: function(drag) { if(!drag.hasUrls) drag.accepted=false }
  onDropped: function(drop) { if(drop.hasUrls && drop.urls.length>0) { playback.openMultiple(drop.urls); drop.acceptProposedAction() } }
 }
 property bool demoMode: false
 property string currentName: "Nessun video selezionato"
 FileDialog { id: picker; title: "Apri video"; fileMode: FileDialog.OpenFiles; onAccepted: playback.openMultiple(selectedFiles) }
 FolderDialog { id: folderPicker; title: "Apri cartella"; onAccepted: playback.openFolder(selectedFolder) }
 property int selectedDemo: 0
 function timeLabel(seconds) { var n=Math.max(0,Math.floor(seconds)); return String(Math.floor(n/3600)).padStart(2,"0")+":"+String(Math.floor(n/60)%60).padStart(2,"0")+":"+String(n%60).padStart(2,"0") }
 component IconButton: AbstractButton {
  id: b
  property string kind: "play"
  property bool round: false
  property bool accent: false
  width: 30; height: 30
  background: Item {
   Rectangle { anchors.fill: parent; radius: b.round ? width/2 : 8; color: b.hovered ? "#333333" : b.round ? "#1D1D1D" : "transparent"; border.width: b.round ? 1 : 0; border.color: b.accent ? "#D7DCE2" : "#B5BEC9"; gradient: null
   Gradient { id: playGradient; GradientStop { position: 0; color: "#B5BEC9" } GradientStop { position: 1; color: "#B5BEC9" } }
   }
  }
  onKindChanged: glyphCanvas.requestPaint()
  contentItem: Canvas {
   id: glyphCanvas
   onPaint: {
    var c=getContext("2d"); c.reset(); c.translate(width/2,height/2); c.scale(Math.min(width,height)/42,Math.min(width,height)/42)
    c.strokeStyle=b.accent?"#B5BEC9":"#F1F1F1"; c.fillStyle=c.strokeStyle; c.lineWidth=1.6; c.lineCap="round"; c.lineJoin="round"
    function line(x,y,a,d){c.beginPath();c.moveTo(x,y);c.lineTo(a,d);c.stroke()}
    function tri(x,d){c.beginPath();c.moveTo(x,-7);c.lineTo(x+d*12,0);c.lineTo(x,7);c.closePath();c.fill()}
    switch(b.kind){
    case "file":c.strokeRect(-7,-10,14,20);line(-3,-3,3,-3);line(-3,2,3,2);break;
    case "folder":c.beginPath();c.moveTo(-11,8);c.lineTo(-11,-8);c.lineTo(-3,-8);c.lineTo(0,-4);c.lineTo(11,-4);c.lineTo(11,8);c.closePath();c.stroke();break;
    case "recent":c.beginPath();c.arc(0,0,9,0,Math.PI*2);c.stroke();line(0,-5,0,0);line(0,0,5,3);break;
    case "info":c.beginPath();c.arc(0,0,9,0,Math.PI*2);c.stroke();line(0,-1,0,5);line(0,-5,0,-5);break;
    case "minimize":line(-8,0,8,0);break;
    case "maximize":c.strokeRect(-7,-7,14,14);break;
    case "close":line(-7,-7,7,7);line(-7,7,7,-7);break;
    case "play":tri(-5,1);break;
    case "pause":line(-4,-7,-4,7);line(4,-7,4,7);break;
    case "stop":c.fillRect(-6,-6,12,12);break;
    case "prev":line(-9,-8,-9,8);tri(6,-1);break;
    case "next":line(9,-8,9,8);tri(-6,1);break;
    case "left":line(4,-8,-4,0);line(-4,0,4,8);break;
    case "right":line(-4,-8,4,0);line(4,0,-4,8);break;
    case "back":case "forward":
     var d=b.kind==="back"?-1:1;c.save();c.scale(d,1);c.beginPath();c.arc(0,1,10,-Math.PI/2,Math.PI*1.12);c.stroke();line(0,-9,-5,-9);line(0,-9,-4,-14);c.restore();c.font="9px Segoe UI";c.textAlign="center";c.fillText("10",0,3);break;
    case "full":for(var x of [-1,1])for(var y of [-1,1]){line(x*10,y*10,x*5,y*10);line(x*10,y*10,x*10,y*5)}break;
    case "list":for(var i=-7;i<=7;i+=7){line(-4,i,10,i);line(-10,i,-9,i)}break;
    case "volume":c.beginPath();c.moveTo(-10,-4);c.lineTo(-5,-4);c.lineTo(1,-9);c.lineTo(1,9);c.lineTo(-5,4);c.lineTo(-10,4);c.closePath();c.stroke();c.beginPath();c.arc(0,0,7,-0.8,0.8);c.stroke();break;
    }
   }
  }
 }
 component BrandMark: Rectangle {
  radius: width/4; color: "#403139"
  Canvas { anchors.fill: parent; onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
   onPaint: { var c=getContext("2d"); c.reset(); c.scale(width/40,height/40); c.fillStyle="#DB7687"; c.beginPath(); c.moveTo(9,10); c.lineTo(21,20); c.lineTo(9,30); c.closePath(); c.fill(); c.strokeStyle="#F1EDF0"; c.lineWidth=2.6; c.lineCap="round"; c.lineJoin="round"; c.beginPath(); c.moveTo(23,10); c.lineTo(33,20); c.lineTo(23,30); c.stroke() }
  }
 }
 Rectangle {
  id: header; visible: !win.fullMode; anchors.top: parent.top; width: parent.width; height: win.fullMode ? 0 : 44; color: "#1D1D1D"
  BrandMark { x: 15; anchors.verticalCenter: parent.verticalCenter; width: 32; height: 32 }
  Text { x: 56; anchors.verticalCenter: parent.verticalCenter; text: "Video Studio"; color: "#F1EDF0"; font.family: "Segoe UI"; font.pixelSize: 19; font.weight: Font.Bold }
  Row { id: menuRow; x: 220; anchors.verticalCenter: parent.verticalCenter; spacing: 12
   Repeater { model: [{label:"Apri file",glyph:"file"},{label:"Apri cartella",glyph:"folder"},{label:"Info",glyph:"info"}]; delegate: AbstractButton { id: menuButton; required property var modelData; width: menuContent.implicitWidth; height: 32; padding: 0; background: Rectangle { radius: 8; color: menuButton.hovered ? "#333333" : "transparent" } contentItem: Row { id: menuContent; spacing: 2; IconButton { kind: menuButton.modelData.glyph; width: 30; height: 32; enabled: false } Text { visible: win.width >= 1150; anchors.verticalCenter: parent.verticalCenter; text: menuButton.modelData.label; color: "#F1F1F1"; font.pixelSize: 14 } } onClicked: { if(modelData.glyph==="file") picker.open(); else if(modelData.glyph==="folder") folderPicker.open(); else if(modelData.glyph==="info") infoDialog.open() } } }
  }
  Text { anchors.horizontalCenter: parent.horizontalCenter; width: Math.max(0, 2*Math.min(parent.width/2-menuRow.x-menuRow.width-16, windowControls.x-parent.width/2-16)); anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideMiddle; text: playback.error.length ? playback.error : playback.currentName; color: "#A7A7A7"; font.pixelSize: 13 }
  Item { visible: width > 0; anchors.left: menuRow.right; anchors.leftMargin: 8; anchors.right: windowControls.left; anchors.top: parent.top; anchors.bottom: parent.bottom
 DragHandler { target: null; onActiveChanged: if(active) win.startSystemMove() }
 TapHandler { onDoubleTapped: win.visibility === Window.Maximized ? win.showNormal() : win.showMaximized() }
 }
 Row { id: windowControls; z: 2; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 4
 IconButton { kind: "minimize"; onClicked: win.showMinimized() }
 IconButton { kind: "maximize"; onClicked: win.visibility === Window.Maximized ? win.showNormal() : win.showMaximized() }
 IconButton { kind: "close"; onClicked: win.close() }
 }
 }
 Rectangle {
  id: player; anchors.left: parent.left; anchors.leftMargin: win.fullMode ? 0 : 16; anchors.top: header.bottom; anchors.topMargin: win.fullMode ? 0 : 13; anchors.bottom: parent.bottom; anchors.bottomMargin: win.fullMode ? 0 : 26; anchors.right: win.playlistVisible && !win.fullMode ? playlist.left : parent.right; anchors.rightMargin: win.fullMode ? 0 : 15
  property bool controlsShown: true
  property point lastPointer: Qt.point(-1,-1)
  function trackPointer(p) { if(p.x !== lastPointer.x || p.y !== lastPointer.y) { lastPointer=p; revealControls() } }
  function revealControls() { controlsShown=true; hideControls.restart() }
  Timer { id: hideControls; interval: 3000; repeat: false; onTriggered: { if (timeline.pressed || volumeSlider.pressed) restart(); else player.controlsShown=false } }
  HoverHandler { id: fullscreenPointer; onPointChanged: if(win.fullMode && point.position !== undefined) player.trackPointer(point.position) }
  radius: 14; color: "#151515"; border.color: "#333333"; clip: true
  gradient: Gradient { GradientStop { position: 0; color: "#1D1D1D" } GradientStop { position: 1; color: "#151515" } }
  Rectangle {
   id: video
   property bool arrowsShown: true
   Timer { id: hideArrows; interval: 3000; running: true; repeat: false; onTriggered: video.arrowsShown = false }
   HoverHandler { enabled: !win.fullMode; onPointChanged: { video.arrowsShown = true; hideArrows.restart() } onHoveredChanged: { if (hovered) { video.arrowsShown = true; hideArrows.restart() } } }
   anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.topMargin: 0; anchors.bottom: win.fullMode ? parent.bottom : transport.top; color: "#050505"
   PlaybackSurface { id: playback; anchors.fill: parent }
   TapHandler { onDoubleTapped: win.toggleFull() }
   IconButton { kind: "left"; onClicked: playback.previous(); round: true; opacity: (win.fullMode ? player.controlsShown : video.arrowsShown) ? (hovered ? 1 : 0.58) : 0; enabled: (win.fullMode ? player.controlsShown : video.arrowsShown) && playback.currentIndex > 0; Behavior on opacity { NumberAnimation { duration: 180 } } width: 44; height: width; anchors.left: parent.left; anchors.leftMargin: 24; anchors.verticalCenter: parent.verticalCenter }
   IconButton { kind: "right"; onClicked: playback.next(); round: true; opacity: (win.fullMode ? player.controlsShown : video.arrowsShown) ? (hovered ? 1 : 0.58) : 0; enabled: (win.fullMode ? player.controlsShown : video.arrowsShown) && playback.currentIndex+1 < playback.files.length; Behavior on opacity { NumberAnimation { duration: 180 } } width: 44; height: width; anchors.right: parent.right; anchors.rightMargin: 24; anchors.verticalCenter: parent.verticalCenter }
  }
  Item {
   id: transport; objectName: "transport"; visible: !win.fullMode || player.controlsShown; anchors.bottom: parent.bottom; width: parent.width; height: 76; z: 5
   Rectangle { anchors.fill: parent; color: "#1D1D1D"; visible: win.fullMode; z: -1 }
   Text { x: 25; y: 7; text: win.timeLabel(playback.position); color: "#A7A7A7"; font.pixelSize: 16 }
   Text { anchors.right: parent.right; anchors.rightMargin: 25; y: 7; text: win.timeLabel(playback.duration); color: "#A7A7A7"; font.pixelSize: 16 }
   Slider { id: timeline; x: 122; y: 3; width: parent.width-244; height: 29; padding: 0; from: 0; to: Math.max(0,playback.duration); enabled: playback.duration>0; live: false
    Binding { target: timeline; property: "value"; value: playback.position; when: !timeline.pressed }
    onMoved: { if(!pressed) playback.seek(value) }
    onPressedChanged: { if(!pressed && enabled) playback.seek(value) }
    background: Rectangle { x: 0; y: (timeline.height-height)/2; width: timeline.width; height: 5; radius: 2.5; color: "#333333"; Rectangle { height: parent.height; radius: parent.radius; color: "#B5BEC9"; width: timeline.visualPosition*parent.width } }
    handle: Rectangle { x: timeline.visualPosition*(timeline.width-width); y: (timeline.height-height)/2; width: 12; height: 12; radius: 6; color: "#B5BEC9"; border.color: "#D7DCE2" }
   }
   Row { x: 18; y: 35; spacing: 6; IconButton { kind: "volume"; width: 32 } Slider { id: volumeSlider; width: player.width >= 950 ? 92 : 56; height: 32; from: 0; to: 100; value: 75; onMoved: playback.volume(value); anchors.verticalCenter: parent.verticalCenter
 background: Rectangle { x: volumeSlider.leftPadding; y: (volumeSlider.height-height)/2; width: volumeSlider.availableWidth; height: 4; radius: 2; color: "#333333"; Rectangle { width: volumeSlider.visualPosition*parent.width; height: parent.height; radius: 2; color: "#B5BEC9" } }
 handle: Rectangle { x: volumeSlider.leftPadding+volumeSlider.visualPosition*(volumeSlider.availableWidth-width); y: (volumeSlider.height-height)/2; width: 12; height: 12; radius: 6; color: "#B5BEC9"; border.color: "#D7DCE2" }
 } }
   Row {
    anchors.horizontalCenter: parent.horizontalCenter; y: 30; spacing: player.width < 950 ? 4 : 12
    IconButton { kind: "prev"; onClicked: playback.previous(); enabled: playback.currentIndex>0; anchors.verticalCenter: parent.verticalCenter }
    IconButton { kind: "back"; onClicked: playback.seek(Math.max(0,playback.position-10)); anchors.verticalCenter: parent.verticalCenter }
    IconButton { kind: "stop"; onClicked: playback.stop(); anchors.verticalCenter: parent.verticalCenter }
    IconButton { kind: playback.playing ? "pause" : "play"; onClicked: playback.togglePlayback(); enabled: playback.currentIndex>=0; round: false; accent: true; width: 38; height: width }
    IconButton { kind: "forward"; onClicked: playback.seek(Math.min(playback.duration,playback.position+10)); anchors.verticalCenter: parent.verticalCenter }
    IconButton { kind: "next"; onClicked: playback.next(); enabled: playback.currentIndex+1<playback.files.length; anchors.verticalCenter: parent.verticalCenter }
   }
   Row { anchors.right: parent.right; anchors.rightMargin: 16; y: 35; spacing: 8
    IconButton { kind: "list"; visible: !win.fullMode; onClicked: win.playlistVisible = !win.playlistVisible; ToolTip.visible: hovered; ToolTip.text: win.playlistVisible ? "Nascondi playlist" : "Mostra playlist" }
    IconButton { kind: "full"; onClicked: win.toggleFull() }
   }
  }
 }
 Rectangle {
  id: playlist; visible: win.playlistVisible && !win.fullMode; anchors.right: parent.right; anchors.rightMargin: 14; anchors.top: player.top; anchors.bottom: player.bottom; width: Math.min(320, win.width * 0.21); radius: 14; color: "#1D1D1D"; border.color: "#333333"
  gradient: Gradient { GradientStop { position: 0; color: "#1D1D1D" } GradientStop { position: 1; color: "#151515" } }
  Text { x: 20; y: 18; text: "Playlist"; color: "#F1F1F1"; font.pixelSize: 18; font.weight: Font.DemiBold }
  Rectangle { x: 16; y: 55; width: parent.width-32; height: 1; color: "#333333" }
  Text { x: 20; y: 76; text: playback.files.length ? playback.files.length+" video" : "Nessuna cartella selezionata"; color: "#A7A7A7"; font.pixelSize: 12 }
  ListView { visible: win.demoMode; anchors.top: parent.top; anchors.topMargin: 108; anchors.bottom: parent.bottom; anchors.bottomMargin: 12; anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 12; spacing: 6; clip: true
   model: [{name:"Paesaggio 01.mp4",duration:"04:32",tone:"#55434D"},{name:"Paesaggio 02.mkv",duration:"08:15",tone:"#38474D"},{name:"Paesaggio 03.mp4",duration:"03:48",tone:"#635044"},{name:"Paesaggio 04.mov",duration:"12:06",tone:"#444255"},{name:"Paesaggio 05.mp4",duration:"06:21",tone:"#4B5148"}]
   delegate: Rectangle { required property var modelData; required property int index; width: ListView.view.width; height: 62; radius: 8; color: win.selectedDemo===index ? "#333333" : "#191919"; border.color: win.selectedDemo===index ? "#B5BEC9" : "#292929"
    Rectangle { id: thumb; x: 8; y: 8; width: Math.min(88,parent.width*0.36); height: 46; radius: 5; color: modelData.tone; Text { anchors.centerIn: parent; text: "▶"; color: "#F1F1F1"; font.pixelSize: 18 } }
    Text { x: thumb.x+thumb.width+8; y: 12; width: parent.width-x-8; elide: Text.ElideRight; text: modelData.name; color: "#F1F1F1"; font.pixelSize: 12 }
    Text { x: thumb.x+thumb.width+8; y: 33; text: modelData.duration; color: "#A7A7A7"; font.pixelSize: 11 }
    TapHandler { onTapped: win.selectedDemo=index }
   }
  }
  ListView { visible: playback.files.length>0; anchors.fill: parent; anchors.topMargin: 108; anchors.leftMargin: 12; anchors.rightMargin: 12; anchors.bottomMargin: 12; clip: true; spacing: 6; model: playback.files
 delegate: Rectangle { required property string modelData; required property int index; width: ListView.view.width; height: 62; radius: 8; color: playback.currentIndex===index ? "#333333" : "#191919"; border.color: playback.currentIndex===index ? "#B5BEC9" : "#292929"; id: realRow
 property string previewUrl: ""
 property string durationText: "—"
 function refreshPreview(){previewUrl=playback.thumbnail(index);durationText=playback.lengthLabel(index)}
 Component.onCompleted: { playback.requestPreview(index); refreshPreview() }
 onModelDataChanged: { playback.requestPreview(index); refreshPreview() }
 Connections { target: playback; function onPreviewChanged(){realRow.refreshPreview()} }
 Rectangle { id: realThumb; x: 8; y: 8; width: Math.min(88,parent.width*0.36); height: 46; radius: 5; color: "#333333"; clip: true
 Text { anchors.centerIn: parent; text: "▶"; color: "#A7A7A7"; visible: realImage.status!==Image.Ready }
 Image { id: realImage; anchors.fill: parent; source: realRow.previewUrl; asynchronous: true; fillMode: Image.PreserveAspectFit }
 }
 Text { x: realThumb.x+realThumb.width+8; y: 12; width: parent.width-x-8; elide: Text.ElideRight; text: modelData; color: "#F1F1F1"; font.pixelSize: 12 }
 Text { x: realThumb.x+realThumb.width+8; y: 33; text: realRow.durationText; color: "#A7A7A7"; font.pixelSize: 11 }
 TapHandler { onTapped: playback.select(index) } }
 }
 Column { visible: !win.demoMode && playback.files.length===0; anchors.centerIn: parent; spacing: 12; IconButton { kind: "list"; anchors.horizontalCenter: parent.horizontalCenter; enabled: false } Text { text: "Apri una cartella di video"; color: "#A7A7A7"; font.pixelSize: 14 } }
 }
}
