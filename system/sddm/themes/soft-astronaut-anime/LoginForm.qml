// Config created by Keyitdev https://github.com/Keyitdev/sddm-astronaut-theme
// Copyright (C) 2022-2025 Keyitdev
// Based on https://github.com/MarianArlt/sddm-sugar-dark
// Distributed under the GPLv3+ License https://www.gnu.org/licenses/gpl-3.0.html

import QtQuick 2.15
import QtQuick.Layouts 1.15
import SddmComponents 2.0 as SDDM

ColumnLayout {
    id: formContainer
    SDDM.TextConstants { id: textConstants }

    property int p: config.ScreenPadding == "" ? 0 : config.ScreenPadding
    property string a: config.FormPosition
    spacing: root.height / 42

    Clock {
        id: clock

        Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom
        Layout.preferredHeight: root.height / 4.2
        Layout.leftMargin: p != "0" ? a == "left" ? -p : a == "right" ? p : 0 : 0
    }

    Input {
        id: input

        Layout.alignment: Qt.AlignVCenter
        Layout.preferredHeight: root.height / 8.6
        Layout.leftMargin: p != "0" ? a == "left" ? -p : a == "right" ? p : 0 : 0
        Layout.topMargin:  0
    }

    SessionButton {
        id: sessionSelect

        Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom
        Layout.preferredHeight: root.height / 28
        Layout.maximumHeight: root.height / 28
        Layout.topMargin: root.height / 50
        Layout.leftMargin: p != "0" ? a == "left" ? -p : a == "right" ? p : 0 : 0
    }

    SystemButtons {
        id: systemButtons

        visible: config.HideSystemButtons != "true"
        Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom
        Layout.preferredHeight: visible ? root.height / 8.8 : 0
        Layout.maximumHeight: visible ? root.height / 8.8 : 0
        Layout.bottomMargin: visible ? root.height / 28 : 0
        Layout.leftMargin: p != "0" ? a == "left" ? -p : a == "right" ? p : 0 : 0

        exposedSession: input.exposeSession
    }

    VirtualKeyboardButton {
        id: virtualKeyboardButton

        visible: config.HideVirtualKeyboard != "true"
        Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
        Layout.preferredHeight: visible ? root.height / 30 : 0
        Layout.maximumHeight: visible ? root.height / 30 : 0
        Layout.leftMargin: p != "0" ? a == "left" ? -p : a == "right" ? p : 0 : 0
    }
}
