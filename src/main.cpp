#include <QApplication>
#include <QPixmap>
#include <QPainter>
#include <QPainterPath>
#include <QPaintEvent>
#include <QFrame>
#include <QWidget>
#include <QVBoxLayout>
#include <QPushButton>
#include <QFileDialog>
#include <QMessageBox>
#include <QTimer>
#include <QLabel>
#include <mpv/client.h>
#include <memory>
#include <QHBoxLayout>
#include <QListWidget>
#include <QSlider>
#include <QDir>
#include <QFileInfo>
#include <QCollator>
#include <QSignalBlocker>
#include <algorithm>
#include <QSettings>
#include <QShortcut>
#include <QKeySequence>
#include <QStyle>
#include <QStandardPaths>
#include <QCursor>
#include <QToolButton>

static QIcon glyph(const QString &name, QColor color=QColor("#F1EDF0")) {
    QPixmap pix(48,48); pix.fill(Qt::transparent);
    QPainter p(&pix); p.setRenderHint(QPainter::Antialiasing); p.scale(2,2);
    p.setPen(QPen(color,1.7,Qt::SolidLine,Qt::RoundCap,Qt::RoundJoin));
    if(name=="play"){QPainterPath a;a.moveTo(8,5);a.lineTo(19,12);a.lineTo(8,19);a.closeSubpath();p.fillPath(a,color);}
    else if(name=="stop"){p.fillRect(QRectF(6,6,12,12),color);}
    else if(name=="previous" || name=="next"){bool back=name=="previous";p.drawLine(back?5:19,5,back?5:19,19);QPainterPath a;a.moveTo(back?18:6,5);a.lineTo(back?7:17,12);a.lineTo(back?18:6,19);a.closeSubpath();p.fillPath(a,color);}
    else if(name=="back10" || name=="forward10"){bool back=name=="back10";p.drawArc(QRectF(4,4,16,16),back?35*16:145*16,285*16);p.drawLine(back?4:20,4,back?4:20,10);p.drawLine(back?4:20,10,back?10:14,10);}
    else if(name=="pause"){p.drawLine(9,5,9,19);p.drawLine(15,5,15,19);}
    else if(name=="folder"){p.drawRoundedRect(QRectF(3,7,18,13),2,2);p.drawLine(4,7,4,4);p.drawLine(4,4,10,4);p.drawLine(10,4,13,7);}
    else if(name=="list"){for(int y:{6,12,18}){p.drawLine(8,y,21,y);p.drawPoint(3,y);}}
    else if(name=="volume"){p.drawLine(3,9,7,9);p.drawLine(7,9,12,5);p.drawLine(12,5,12,19);p.drawLine(12,19,7,15);p.drawLine(7,15,3,15);p.drawLine(3,15,3,9);p.drawArc(QRectF(9,5,12,14),-55*16,110*16);}
    else if(name=="full"){for(int x:{4,20})for(int y:{4,20}){p.drawLine(x,y,x+(x==4?5:-5),y);p.drawLine(x,y,x,y+(y==4?5:-5));}}
    else if(name=="cinema"){p.drawRoundedRect(QRectF(3,6,18,12),2,2);}
    else if(name=="file"){p.drawRoundedRect(QRectF(5,3,14,18),2,2);p.drawLine(9,9,15,12);p.drawLine(15,12,9,15);}
    return QIcon(pix);
}
class RoundPlayButton final : public QPushButton {
public:
    explicit RoundPlayButton(QWidget *parent): QPushButton(parent) {
        setFixedSize(52,52); setCursor(Qt::PointingHandCursor);
        setAccessibleName("Riproduci"); setToolTip("Riproduci");
    }
protected:
    void paintEvent(QPaintEvent *) override {
        QPainter p(this); p.setRenderHint(QPainter::Antialiasing);
        p.setPen(Qt::NoPen);
        p.setBrush(QColor(isDown()?"#BF5C70":underMouse()?"#E99AAA":"#DB7687"));
        p.drawEllipse(QRectF(2,2,width()-4,height()-4));
        QPainterPath triangle; triangle.moveTo(21,16); triangle.lineTo(36,26); triangle.lineTo(21,36); triangle.closeSubpath();
        p.fillPath(triangle,QColor("#191619"));
        if(hasFocus()){p.setBrush(Qt::NoBrush);p.setPen(QPen(QColor("#F1EDF0"),1.5));p.drawEllipse(QRectF(4,4,width()-8,height()-8));}
    }
    bool hitButton(const QPoint &pos) const override {
        const QPoint d=pos-rect().center();return d.x()*d.x()+d.y()*d.y()<=24*24;
    }
};
int main(int argc, char **argv) {
    QApplication app(argc, argv);
    QWidget window;
    window.setWindowTitle("Video Studio");
    window.setStyleSheet(QString::fromUtf8(R"STUDIO(QWidget { background: #191619; color: #F1EDF0; font-family: "Segoe UI"; font-size: 14px; }
QPushButton, QToolButton { background: #30272D; border: 1px solid #403139; border-radius: 8px; padding: 8px 14px; min-height: 24px; }
QPushButton:hover, QToolButton:hover { background: #493039; border-color: #BFB5BD; }
QPushButton:checked, QPushButton#primary { background: #DB7687; color: #191619; border-color: #DB7687; }
QPushButton:disabled { color: #887C85; background: #282126; }
QPushButton:focus, QToolButton:focus { border: 1px solid #DB7687; }
QLabel#brand { font-size: 20px; font-weight: 600; }
QPushButton#transport { background: transparent; border: 1px solid transparent; padding: 3px; }
QPushButton#transport:hover { background: #403139; }
QPushButton#playMain { background: #DB7687; border: 0; border-radius: 24px; padding: 0; }
QPushButton#playMain:hover { background: #E99AAA; }
QLabel#status { color: #BFB5BD; font-size: 12px; }
QListWidget { background: #282126; border: 1px solid #403139; border-radius: 8px; outline: 0; padding: 8px; }
QListWidget::item { padding: 12px 8px; border-radius: 6px; }
QListWidget::item:selected { background: #493039; color: #DB7687; }
QListWidget::item:hover:!selected { background: #30272D; }
QSlider::groove:horizontal { height: 4px; background: #403139; border-radius: 2px; }
QSlider::sub-page:horizontal { background: #DB7687; border-radius: 2px; }
QSlider::handle:horizontal { background: #DB7687; width: 12px; margin: -4px 0; border-radius: 6px; }
QScrollBar:vertical { background: #282126; width: 8px; }
QScrollBar::handle:vertical { background: #403139; border-radius: 4px; min-height: 24px; }
QScrollBar::add-line:vertical, QScrollBar::sub-line:vertical { height: 0px; }
)STUDIO"));
    QSettings settings(QCoreApplication::applicationDirPath()+"/VideoStudio.ini", QSettings::IniFormat);
    window.resize(1100, 680);
    window.restoreGeometry(settings.value("geometry").toByteArray());
    auto *layout = new QVBoxLayout(&window);
    layout->setContentsMargins(12,10,12,10); layout->setSpacing(8);
    auto *surface = new QWidget(&window);
    surface->setAttribute(Qt::WA_NativeWindow);
    surface->setStyleSheet("background: black;");
    auto *header = new QHBoxLayout;
    auto *brand = new QLabel("Video Studio", &window);
    auto *mark = new QLabel(&window); mark->setPixmap(glyph("play",QColor("#DB7687")).pixmap(32,32)); mark->setFixedSize(40,40); mark->setAlignment(Qt::AlignCenter); mark->setStyleSheet("background:#493039;border-radius:10px;");
    brand->setObjectName("brand");
    auto *folder = new QPushButton(glyph("folder")," Apri cartella", &window);
    auto *toggle = new QPushButton(glyph("list"),"", &window); toggle->setToolTip("Mostra o nascondi playlist");
    toggle->setCheckable(true); toggle->setChecked(settings.value("playlist",true).toBool());
    header->addWidget(mark); header->addWidget(brand); header->addStretch(); header->addWidget(folder); header->addWidget(toggle);
    layout->addLayout(header);
    auto *body = new QHBoxLayout; body->setSpacing(12);
    auto *prev = new QPushButton("‹", &window);
    auto *next = new QPushButton("›", &window);
    auto *list = new QListWidget(&window);
    list->setFixedWidth(280);
    prev->setFixedWidth(40); next->setFixedWidth(40);
    prev->setToolTip("Video precedente"); next->setToolTip("Video successivo");
    prev->setStyleSheet("font-size:30px;"); next->setStyleSheet("font-size:30px;");
    auto *panel=new QWidget(&window); panel->setFixedWidth(280); panel->setStyleSheet("QWidget#playlistPanel{background:#282126;border-radius:10px;}"); panel->setObjectName("playlistPanel");
    auto *panelLayout=new QVBoxLayout(panel); panelLayout->setContentsMargins(12,16,12,12);
    auto *panelTitle=new QLabel("Playlist",panel); panelTitle->setStyleSheet("font-size:17px;font-weight:600;background:transparent;");
    auto *panelHint=new QLabel("Nessuna cartella selezionata",panel); panelHint->setWordWrap(true); panelHint->setStyleSheet("color:#BFB5BD;font-size:12px;background:transparent;");
    list->setMinimumWidth(0); list->setMaximumWidth(QWIDGETSIZE_MAX); list->setStyleSheet("QListWidget{border:0;background:#282126;}");
    list->setIconSize(QSize(32,32)); panelLayout->setSpacing(10); panelLayout->addWidget(panelTitle); panelLayout->addWidget(panelHint); panelLayout->addWidget(list,1);
    body->addWidget(surface,1); body->addWidget(panel);
    for(auto *arrow : {prev,next}) {
        arrow->setWindowFlags(Qt::Tool | Qt::FramelessWindowHint | Qt::WindowDoesNotAcceptFocus);
        arrow->setAttribute(Qt::WA_ShowWithoutActivating);
        arrow->setFixedSize(44,64);
        arrow->setWindowOpacity(0.82);
        arrow->setStyleSheet("QPushButton { background:#493039; color:#ffffff; font-size:32px; border-radius:8px; } QPushButton:hover { background:#DB7687; color:#191619; } QPushButton:disabled { color:#887C85; }");
    }
    panel->setVisible(toggle->isChecked());
    layout->addLayout(body,1);
    QObject::connect(toggle,&QPushButton::toggled,panel,&QWidget::setVisible);
    auto *status = new QLabel("Nessun video selezionato", &window); status->setObjectName("status");
    auto *open = new QPushButton(glyph("file")," Apri video", &window); open->setObjectName("transport");
    status->setStyleSheet("font-size:15px;font-weight:600;color:#F1EDF0; padding: 4px 2px;"); layout->addWidget(status);
    auto *controls = new QHBoxLayout;
    auto *play = new RoundPlayButton(&window);
    auto *pause = new QPushButton(glyph("pause"),"", &window); pause->setToolTip("Pausa");
    auto *stop = new QPushButton(glyph("stop"),"", &window); stop->setToolTip("Stop");
    auto *back10 = new QPushButton(glyph("back10"),"10", &window); back10->setToolTip("Indietro 10 secondi");
    auto *forward10 = new QPushButton(glyph("forward10"),"10", &window); forward10->setToolTip("Avanti 10 secondi");
    auto *barPrev = new QPushButton(glyph("previous"),"", &window); barPrev->setToolTip("Video precedente");
    auto *barNext = new QPushButton(glyph("next"),"", &window); barNext->setToolTip("Video successivo");
    for(auto *b:{pause,stop,barPrev,barNext}) { b->setFixedSize(38,38); b->setObjectName("transport"); b->setIconSize(QSize(22,22)); }
    for(auto *b:{back10,forward10}) { b->setFixedSize(58,38); b->setObjectName("transport"); } play->setIconSize(QSize(26,26));
    auto *full = new QPushButton(glyph("full"),"", &window); full->setToolTip("Schermo intero");
    auto *cinema = new QPushButton(glyph("cinema"),"", &window); cinema->setToolTip("Cinema"); cinema->setCheckable(true);
    auto *volume = new QSlider(Qt::Horizontal,&window);
    volume->setRange(0,100); volume->setValue(settings.value("volume",100).toInt());
    volume->setFixedWidth(90);
    auto *volIcon=new QLabel(&window);volIcon->setPixmap(glyph("volume").pixmap(22,22));
    auto *leftControls=new QWidget(&window); auto *leftLayout=new QHBoxLayout(leftControls); leftLayout->setContentsMargins(0,0,0,0); leftLayout->addWidget(open); leftLayout->addStretch(); leftControls->setFixedWidth(250); controls->addWidget(leftControls); controls->addStretch(1); controls->addWidget(barPrev); controls->addWidget(back10); controls->addWidget(stop); controls->addWidget(play); controls->addWidget(pause); controls->addWidget(forward10); controls->addWidget(barNext); controls->addStretch(1); auto *rightControls=new QWidget(&window); auto *rightLayout=new QHBoxLayout(rightControls); rightLayout->setContentsMargins(0,0,0,0); rightLayout->setSpacing(6); rightLayout->addStretch(); rightLayout->addWidget(volIcon); rightLayout->addWidget(volume); rightLayout->addWidget(cinema); rightLayout->addWidget(full); rightControls->setFixedWidth(250); controls->addWidget(rightControls); for(auto *b:{cinema,full}){b->setObjectName("transport");b->setFixedSize(34,34);}
    auto *seek = new QSlider(Qt::Horizontal,&window);
    seek->setRange(0,1000);
    auto *elapsed=new QLabel("00:00", &window); auto *duration=new QLabel("00:00", &window);
    elapsed->setObjectName("status"); duration->setObjectName("status");
    auto *timeline=new QHBoxLayout; timeline->addWidget(elapsed); timeline->addWidget(seek,1); timeline->addWidget(duration); layout->addLayout(timeline); layout->addLayout(controls);
    std::unique_ptr<mpv_handle, decltype(&mpv_terminate_destroy)> player(mpv_create(), &mpv_terminate_destroy);
    if (!player) return 1;
    int64_t wid = static_cast<int64_t>(surface->winId());
    if (mpv_set_option(player.get(), "wid", MPV_FORMAT_INT64, &wid) < 0 ||
        mpv_set_option_string(player.get(), "hwdec", "auto-safe") < 0 ||
        mpv_set_option_string(player.get(), "config", "no") < 0 ||
        mpv_initialize(player.get()) < 0) {
        QMessageBox::critical(&window, "Video Studio", "Inizializzazione motore non riuscita.");
        return 1;
    }
    double initialVolume=volume->value();
    mpv_set_property_async(player.get(),0,"volume",MPV_FORMAT_DOUBLE,&initialVolume);
    QStringList paths;
    bool stopped=false;
    auto load = [&](int row) {
        if(row<0 || row>=paths.size()) return;
        stopped=false;
        auto utf8=paths.at(row).toUtf8();
        const char *args[]={"loadfile",utf8.constData(),"replace",nullptr};
        if(mpv_command_async(player.get(),1,args)<0) status->setText("Errore apertura");
        else status->setText(QFileInfo(paths.at(row)).fileName());
        QSignalBlocker block(list); list->setCurrentRow(row);
        prev->setEnabled(row>0); next->setEnabled(row+1<paths.size()); barPrev->setEnabled(row>0); barNext->setEnabled(row+1<paths.size());
    };
    auto scan = [&](const QString &dir, const QString &selected) {
        QDir d(dir); panelHint->setText(d.dirName());
        auto entries=d.entryInfoList(QDir::Files|QDir::Readable);
        QCollator collator; collator.setNumericMode(true);
        std::sort(entries.begin(),entries.end(),[&](const QFileInfo&a,const QFileInfo&b){return collator.compare(a.fileName(),b.fileName())<0;});
        const QStringList extensions={"mp4","mkv","avi","mov","wmv","webm","m4v","flv","mpeg","mpg","ts","m2ts","3gp"};
        QSignalBlocker block(list); list->clear(); paths.clear();
        for(const auto &entry:entries) if(extensions.contains(entry.suffix().toLower()) || entry.absoluteFilePath()==selected) { paths.append(entry.absoluteFilePath()); auto *item=new QListWidgetItem(glyph("file",QColor("#DB7687")),entry.fileName()); item->setSizeHint(QSize(0,54)); item->setToolTip(entry.absoluteFilePath()); list->addItem(item); }
        if(paths.isEmpty()) { status->setText("Nessun video nella cartella"); return; }
        int index=paths.indexOf(selected); load(index<0?0:index);
    };
    QObject::connect(open,&QPushButton::clicked,&window,[&]{auto p=QFileDialog::getOpenFileName(&window,"Apri video"); if(!p.isEmpty()) scan(QFileInfo(p).absolutePath(),QFileInfo(p).absoluteFilePath());});
    QObject::connect(folder,&QPushButton::clicked,&window,[&]{auto d=QFileDialog::getExistingDirectory(&window,"Apri cartella"); if(!d.isEmpty()) scan(d,QString());});
    QObject::connect(list,&QListWidget::currentRowChanged,&window,load);
    QObject::connect(prev,&QPushButton::clicked,&window,[&]{load(list->currentRow()-1);});
    QObject::connect(next,&QPushButton::clicked,&window,[&]{load(list->currentRow()+1);});
    QObject::connect(barPrev,&QPushButton::clicked,&window,[&]{load(list->currentRow()-1);});
    QObject::connect(barNext,&QPushButton::clicked,&window,[&]{load(list->currentRow()+1);});
    QObject::connect(play,&QPushButton::clicked,&window,[&]{if(stopped && list->currentRow()>=0){load(list->currentRow());stopped=false;}int flag=0;mpv_set_property_async(player.get(),0,"pause",MPV_FORMAT_FLAG,&flag);});
    QObject::connect(pause,&QPushButton::clicked,&window,[&]{int flag=1;mpv_set_property_async(player.get(),0,"pause",MPV_FORMAT_FLAG,&flag);});
    QObject::connect(stop,&QPushButton::clicked,&window,[&]{const char *a[]={"stop",nullptr};mpv_command_async(player.get(),0,a);stopped=true;seek->setValue(0);});
    QObject::connect(back10,&QPushButton::clicked,&window,[&]{const char *a[]={"seek","-10","relative+exact",nullptr};mpv_command_async(player.get(),0,a);});
    QObject::connect(forward10,&QPushButton::clicked,&window,[&]{const char *a[]={"seek","10","relative+exact",nullptr};mpv_command_async(player.get(),0,a);});
    QObject::connect(full,&QPushButton::clicked,&window,[&]{if(window.isFullScreen()) window.showNormal(); else window.showFullScreen();});
    QObject::connect(volume,&QSlider::valueChanged,&window,[&](int v){double n=v;mpv_set_property_async(player.get(),0,"volume",MPV_FORMAT_DOUBLE,&n);});
    QObject::connect(seek,&QSlider::sliderReleased,&window,[&]{double n=seek->value()/10.0;mpv_set_property_async(player.get(),0,"percent-pos",MPV_FORMAT_DOUBLE,&n);});
    mpv_observe_property(player.get(),2,"percent-pos",MPV_FORMAT_DOUBLE);
    mpv_observe_property(player.get(),4,"time-pos",MPV_FORMAT_DOUBLE);
    mpv_observe_property(player.get(),5,"duration",MPV_FORMAT_DOUBLE);
    auto formatTime=[](double seconds){int n=static_cast<int>(std::max(0.0,seconds));return QString("%1:%2:%3").arg(n/3600,2,10,QChar('0')).arg(n/60%60,2,10,QChar('0')).arg(n%60,2,10,QChar('0'));};
    
    prev->setEnabled(false); next->setEnabled(false); barPrev->setEnabled(false); barNext->setEnabled(false);
    auto *escape = new QShortcut(QKeySequence(Qt::Key_Escape),&window);
    QObject::connect(escape,&QShortcut::activated,&window,[&]{if(window.isFullScreen()) window.showNormal();});
    auto *space = new QShortcut(QKeySequence(Qt::Key_Space),&window);
    QObject::connect(space,&QShortcut::activated,&window,[&]{if(stopped){play->click();return;}const char *a[]={"cycle","pause",nullptr};mpv_command_async(player.get(),0,a);});
    QObject::connect(&app,&QCoreApplication::aboutToQuit,&window,[&]{settings.setValue("geometry",window.saveGeometry()); settings.setValue("playlist",toggle->isChecked()); settings.setValue("volume",volume->value()); settings.sync();});
    QObject::connect(cinema,&QPushButton::toggled,&window,[&](bool enabled){panel->setVisible(!enabled && toggle->isChecked()); mark->setVisible(!enabled); brand->setVisible(!enabled); folder->setVisible(!enabled); toggle->setVisible(!enabled);});
    QPoint lastCursor=QCursor::pos();
    int idleTicks=0;
    QTimer overlayTimer;
    QObject::connect(&overlayTimer,&QTimer::timeout,&window,[&]{
        QPoint cursor=QCursor::pos();
        if(cursor!=lastCursor){lastCursor=cursor;idleTicks=0;} else ++idleTicks;
        QRect videoRect(surface->mapToGlobal(QPoint(0,0)),surface->size());
        bool hover=videoRect.contains(cursor) || prev->underMouse() || next->underMouse();
        bool visible=window.isVisible() && !window.isMinimized() && (window.isActiveWindow() || prev->isActiveWindow() || next->isActiveWindow()) && hover && idleTicks<30 && !paths.isEmpty();
        if(visible){
            prev->move(videoRect.left()+12,videoRect.center().y()-32);
            next->move(videoRect.right()-55,videoRect.center().y()-32);
        }
        prev->setVisible(visible); next->setVisible(visible);
    });
    overlayTimer.start(100);
    QTimer timer;
    QObject::connect(&timer, &QTimer::timeout, &window, [&] {
        for (int i=0; i<64; ++i) {
            auto *event = mpv_wait_event(player.get(), 0);
            if (event->event_id == MPV_EVENT_NONE) break;
            if(event->event_id==MPV_EVENT_PROPERTY_CHANGE && event->reply_userdata==2) { auto *p=static_cast<mpv_event_property*>(event->data); if(p && p->format==MPV_FORMAT_DOUBLE && p->data && !seek->isSliderDown()) seek->setValue(static_cast<int>(*static_cast<double*>(p->data)*10)); }
            
            if(event->event_id==MPV_EVENT_PROPERTY_CHANGE && (event->reply_userdata==4 || event->reply_userdata==5)){auto *p=static_cast<mpv_event_property*>(event->data);auto *label=event->reply_userdata==4?elapsed:duration;label->setText(p && p->format==MPV_FORMAT_DOUBLE && p->data?formatTime(*static_cast<double*>(p->data)):QString("00:00"));}
            if (event->event_id == MPV_EVENT_FILE_LOADED) status->setText(list->currentRow()>=0 && list->currentRow()<paths.size()?QFileInfo(paths.at(list->currentRow())).fileName():QString("Video caricato"));
            if (event->event_id == MPV_EVENT_COMMAND_REPLY && event->error < 0)
                status->setText(QString::fromUtf8(mpv_error_string(event->error)));
            if (event->event_id == MPV_EVENT_END_FILE) {
                auto *end = static_cast<mpv_event_end_file*>(event->data);
                status->setText(end && end->error < 0 ? QString::fromUtf8(mpv_error_string(end->error)) : QString("Riproduzione terminata"));
            }
        }
    });
    timer.start(30);
    window.show();
    const auto arguments=app.arguments();
    int captureIndex=arguments.indexOf("--capture-ui");
    if(captureIndex>=0 && captureIndex+1<arguments.size()){
        window.resize(1280,720);
        QTimer::singleShot(1500,&window,[&]{
            bool ok=window.grab().save(arguments.at(captureIndex+1),"PNG");
            app.exit(ok?0:2);
        });
    }
    return app.exec();
}
