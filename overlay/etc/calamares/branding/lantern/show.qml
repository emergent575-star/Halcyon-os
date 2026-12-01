import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation
    function nextSlide() { presentation.goToNextSlide(); }
    Timer { id: advanceTimer; interval: 9000; running: presentation.activatedInCalamares; repeat: true; onTriggered: nextSlide() }

    Repeater {
        model: [
            { t: "Welcome to Lantern OS", s: "Sit back. In a few minutes this device will be running Lantern: a touch-first Linux built on Ubuntu 24.04 LTS." },
            { t: "Made for your fingers", s: "Swipe up for your apps, swipe down for quick settings. Every app adapts to phone, tablet or desktop screens." },
            { t: "Thousands of apps", s: "Open Lantern Hub and tap Get apps to unlock Flathub: browsers, chat, music, games and more." },
            { t: "Private and secure", s: "Automatic security updates, a firewall and optional full-disk encryption keep your device yours." },
            { t: "Make it glow", s: "Night mode, large text, wallpapers and display size are all one tap away in Lantern Hub." }
        ]
        delegate: Slide {
            anchors.fill: parent
            Image { anchors.fill: parent; source: "slide-bg.png"; fillMode: Image.PreserveAspectCrop }
            Column {
                anchors.centerIn: parent; width: parent.width * 0.8; spacing: 18
                Image { source: "logo.png"; width: 96; height: 96; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: modelData.t; color: "white"; font.pixelSize: 30; font.weight: Font.DemiBold; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
                Text { text: modelData.s; color: "#FED7AA"; font.pixelSize: 17; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
            }
        }
    }
    function onActivate() { presentation.currentSlide = 0; }
    function onLeave() { }
}
