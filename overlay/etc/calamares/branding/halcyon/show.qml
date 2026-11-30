import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation
    function nextSlide() { presentation.goToNextSlide(); }
    Timer { id: advanceTimer; interval: 9000; running: presentation.activatedInCalamares; repeat: true; onTriggered: nextSlide() }

    Repeater {
        model: [
            { t: "Welcome to Halcyon OS", s: "Sit back. In a few minutes your computer will be running a fast, secure and beautiful system built on Ubuntu 24.04 LTS." },
            { t: "Everything you need, already here", s: "LibreOffice, a web browser, music and video players, photo viewer, backups and system snapshots come installed and ready." },
            { t: "Thousands of apps, one click away", s: "Open Software to install apps. Enable Flathub from the Welcome screen for Spotify, Discord, Steam, OBS and more." },
            { t: "Safe by default", s: "Automatic security updates, a firewall and optional disk encryption keep your data yours." },
            { t: "Make it yours", s: "Light or dark, dock on the bottom or the side, extensions and themes. Halcyon adapts to how you work." }
        ]
        delegate: Slide {
            anchors.fill: parent
            Image { anchors.fill: parent; source: "slide-bg.png"; fillMode: Image.PreserveAspectCrop }
            Column {
                anchors.centerIn: parent; width: parent.width * 0.8; spacing: 18
                Image { source: "logo.png"; width: 96; height: 96; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: modelData.t; color: "white"; font.pixelSize: 30; font.weight: Font.DemiBold; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
                Text { text: modelData.s; color: "#C7D2FE"; font.pixelSize: 17; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
            }
        }
    }
    function onActivate() { presentation.currentSlide = 0; }
    function onLeave() { }
}
