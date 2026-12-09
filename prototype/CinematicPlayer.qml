import QtQuick
import QtQuick.Controls
ApplicationWindow {
 id: win
 flags: Qt.Window | Qt.FramelessWindowHint
 width: Math.min(1536, Screen.desktopAvailableWidth - 24); height: Math.min(864, Screen.desktopAvailableHeight - 64); visible: true
 minimumWidth: 960; minimumHeight: 540
 title: "Video Studio — prototipo"
 color: "#191619"
 property bool playlistVisible: true
 property bool demoMode: true
 property int selectedDemo: 0
 component IconButton: AbstractButton {
  id: b
  property string kind: "play"
  property bool round: false
  property bool accent: false
  width: 42; height: 42
  background: Item {
   Rectangle { visible: b.accent; anchors.centerIn: parent; width: parent.width+12; height: width; radius: width/2; color: "#18DB7687" }
   Rectangle { visible: b.accent; anchors.centerIn: parent; width: parent.width+6; height: width; radius: width/2; color: "#30DB7687" }
   Rectangle { anchors.fill: parent; radius: b.round ? width/2 : 8; color: b.accent ? "#DB7687" : b.hovered ? "#403139" : b.round ? "#282126" : "transparent"; border.width: b.round ? 1 : 0; border.color: b.accent ? "#F4A4B1" : "#DB7687"; gradient: b.accent ? playGradient : null
   Gradient { id: playGradient; GradientStop { position: 0; color: "#F39BA9" } GradientStop { position: 1; color: "#C45B70" } }
   }
  }
  contentItem: Canvas {
   onPaint: {
    var c=getContext("2d"); c.reset(); c.translate(width/2,height/2); c.scale(Math.min(width,height)/42,Math.min(width,height)/42)
    c.strokeStyle=b.accent?"#191619":"#F1EDF0"; c.fillStyle=c.strokeStyle; c.lineWidth=2.4; c.lineCap="round"; c.lineJoin="round"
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
 Rectangle {
  id: header; anchors.top: parent.top; width: parent.width; height: 69; color: "#282126"
  Rectangle {
   x: 24; anchors.verticalCenter: parent.verticalCenter; width: 42; height: 42; radius: 11; color: "#403139"
   Canvas { anchors.fill: parent; onPaint: {var c=getContext("2d");c.fillStyle="#DB7687";c.beginPath();c.moveTo(10,10);c.lineTo(23,21);c.lineTo(10,32);c.closePath();c.fill();c.strokeStyle="#F1EDF0";c.lineWidth=2.5;c.beginPath();c.moveTo(24,10);c.lineTo(35,21);c.lineTo(24,32);c.stroke()} }
  }
  Text { x: 80; anchors.verticalCenter: parent.verticalCenter; text: "Video Studio"; color: "#F1EDF0"; font.pixelSize: 24; font.weight: Font.DemiBold }
  Row { x: 270; anchors.verticalCenter: parent.verticalCenter; spacing: 12
   Repeater { model: [{label:"Apri file",glyph:"file"},{label:"Apri cartella",glyph:"folder"},{label:"Recenti",glyph:"recent"},{label:"Info",glyph:"info"}]; delegate: Row { required property var modelData; spacing: 2; IconButton { kind: modelData.glyph; width: 30; height: 32 } Text { visible: win.width >= 1150; anchors.verticalCenter: parent.verticalCenter; text: modelData.label; color: "#F1EDF0"; font.pixelSize: 14 } } }
  }
  Item { anchors.left: parent.left; anchors.leftMargin: 760; anchors.right: windowControls.left; anchors.top: parent.top; anchors.bottom: parent.bottom
 DragHandler { target: null; onActiveChanged: if(active) win.startSystemMove() }
 TapHandler { onDoubleTapped: win.visibility === Window.Maximized ? win.showNormal() : win.showMaximized() }
 }
 Row { id: windowControls; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 4
 IconButton { kind: "list"; onClicked: win.playlistVisible=!win.playlistVisible }
 IconButton { kind: "minimize"; onClicked: win.showMinimized() }
 IconButton { kind: "maximize"; onClicked: win.visibility === Window.Maximized ? win.showNormal() : win.showMaximized() }
 IconButton { kind: "close"; onClicked: win.close() }
 }
 }
 Rectangle {
  id: player; anchors.left: parent.left; anchors.leftMargin: 16; anchors.top: header.bottom; anchors.topMargin: 13; anchors.bottom: parent.bottom; anchors.bottomMargin: 26; anchors.right: win.playlistVisible ? playlist.left : parent.right; anchors.rightMargin: 15
  radius: 14; color: "#1C181C"; border.color: "#51404A"; clip: true
  gradient: Gradient { GradientStop { position: 0; color: "#292228" } GradientStop { position: 1; color: "#1C181C" } }
  Text { x: 24; y: 17; text: "Nessun video selezionato"; color: "#F1EDF0"; font.pixelSize: 17 }
  Rectangle {
   id: video
   property bool arrowsShown: true
   Timer { id: hideArrows; interval: 3000; running: true; repeat: false; onTriggered: video.arrowsShown = false }
   HoverHandler { onPointChanged: { video.arrowsShown = true; hideArrows.restart() } onHoveredChanged: { if (hovered) { video.arrowsShown = true; hideArrows.restart() } } }
   anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.topMargin: 55; anchors.bottom: transport.top; color: "#080708"
   IconButton { kind: "left"; round: true; opacity: video.arrowsShown ? (hovered ? 1 : 0.58) : 0; enabled: video.arrowsShown; Behavior on opacity { NumberAnimation { duration: 180 } } width: 76; height: width; anchors.left: parent.left; anchors.leftMargin: 24; anchors.verticalCenter: parent.verticalCenter }
   IconButton { kind: "right"; round: true; opacity: video.arrowsShown ? (hovered ? 1 : 0.58) : 0; enabled: video.arrowsShown; Behavior on opacity { NumberAnimation { duration: 180 } } width: 76; height: width; anchors.right: parent.right; anchors.rightMargin: 24; anchors.verticalCenter: parent.verticalCenter }
  }
  Item {
   id: transport; anchors.bottom: parent.bottom; width: parent.width; height: 132
   Text { x: 25; y: 19; text: "00:00:00"; color: "#BFB5BD"; font.pixelSize: 16 }
   Text { anchors.right: parent.right; anchors.rightMargin: 25; y: 19; text: "00:00:00"; color: "#BFB5BD"; font.pixelSize: 16 }
   Rectangle { x: 122; y: 27; width: parent.width-244; height: 5; radius: 2.5; color: "#403139" }
   Row { x: 18; y: 70; spacing: 6; IconButton { kind: "volume"; width: 32 } Slider { id: volumeSlider; width: player.width >= 950 ? 92 : 56; height: 32; from: 0; to: 100; value: 75; anchors.verticalCenter: parent.verticalCenter
 background: Rectangle { x: volumeSlider.leftPadding; y: (volumeSlider.height-height)/2; width: volumeSlider.availableWidth; height: 4; radius: 2; color: "#51404A"; Rectangle { width: volumeSlider.visualPosition*parent.width; height: parent.height; radius: 2; color: "#DB7687" } }
 handle: Rectangle { x: volumeSlider.leftPadding+volumeSlider.visualPosition*(volumeSlider.availableWidth-width); y: (volumeSlider.height-height)/2; width: 12; height: 12; radius: 6; color: "#F39BA9"; border.color: "#F4A4B1" }
 } }
   Row {
    anchors.horizontalCenter: parent.horizontalCenter; y: 44; spacing: player.width < 950 ? 4 : 12
    IconButton { kind: "prev"; anchors.verticalCenter: parent.verticalCenter }
    IconButton { kind: "back"; anchors.verticalCenter: parent.verticalCenter }
    IconButton { kind: "stop"; anchors.verticalCenter: parent.verticalCenter }
    IconButton { kind: "play"; round: true; accent: true; width: player.width < 950 ? 64 : 82; height: width }
    IconButton { kind: "pause"; anchors.verticalCenter: parent.verticalCenter }
    IconButton { kind: "forward"; anchors.verticalCenter: parent.verticalCenter }
    IconButton { kind: "next"; anchors.verticalCenter: parent.verticalCenter }
   }
   IconButton { kind: "full"; anchors.right: parent.right; anchors.rightMargin: 25; y: 70 }
  }
 }
 Rectangle {
  id: playlist; visible: win.playlistVisible; anchors.right: parent.right; anchors.rightMargin: 14; anchors.top: player.top; anchors.bottom: player.bottom; width: Math.min(320, win.width * 0.21); radius: 14; color: "#282126"; border.color: "#51404A"
  gradient: Gradient { GradientStop { position: 0; color: "#292228" } GradientStop { position: 1; color: "#1C181C" } }
  Text { x: 20; y: 18; text: "Playlist"; color: "#F1EDF0"; font.pixelSize: 18; font.weight: Font.DemiBold }
  Rectangle { x: 16; y: 55; width: parent.width-32; height: 1; color: "#403139" }
  Text { x: 20; y: 76; text: win.demoMode ? "Anteprima grafica · 5 esempi" : "Nessuna cartella selezionata"; color: "#BFB5BD"; font.pixelSize: 12 }
  ListView { visible: win.demoMode; anchors.top: parent.top; anchors.topMargin: 108; anchors.bottom: parent.bottom; anchors.bottomMargin: 12; anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 12; spacing: 6; clip: true
   model: [{name:"Paesaggio 01.mp4",duration:"04:32",tone:"#55434D"},{name:"Paesaggio 02.mkv",duration:"08:15",tone:"#38474D"},{name:"Paesaggio 03.mp4",duration:"03:48",tone:"#635044"},{name:"Paesaggio 04.mov",duration:"12:06",tone:"#444255"},{name:"Paesaggio 05.mp4",duration:"06:21",tone:"#4B5148"}]
   delegate: Rectangle { required property var modelData; required property int index; width: ListView.view.width; height: 62; radius: 8; color: win.selectedDemo===index ? "#403139" : "#211C20"; border.color: win.selectedDemo===index ? "#DB7687" : "#332A30"
    Rectangle { id: thumb; x: 8; y: 8; width: Math.min(88,parent.width*0.36); height: 46; radius: 5; color: modelData.tone; Text { anchors.centerIn: parent; text: "▶"; color: "#F1EDF0"; font.pixelSize: 18 } }
    Text { x: thumb.x+thumb.width+8; y: 12; width: parent.width-x-8; elide: Text.ElideRight; text: modelData.name; color: "#F1EDF0"; font.pixelSize: 12 }
    Text { x: thumb.x+thumb.width+8; y: 33; text: modelData.duration; color: "#BFB5BD"; font.pixelSize: 11 }
    TapHandler { onTapped: win.selectedDemo=index }
   }
  }
  Column { visible: !win.demoMode; anchors.centerIn: parent; spacing: 12; IconButton { kind: "list"; anchors.horizontalCenter: parent.horizontalCenter; enabled: false } Text { text: "Apri una cartella di video"; color: "#BFB5BD"; font.pixelSize: 14 } }
 }
}
