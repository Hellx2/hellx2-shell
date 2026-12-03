// qmllint disable import
// qmllint disable uncreatable-type

// NOTE: Reason for the below is constant warnings about AuthFlow being a missing dependency on flow properties.

// qmllint disable unresolved-type
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.core

PanelWindow {
    id: root
    // Will be Exclusive when keybinds added
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    implicitWidth: 500
    implicitHeight: (resultText.visible ? 125 : 100) + message.height
    color: "transparent"
    visible: agent.flow && !agent.flow?.isCompleted && !agent.flow?.isCancelled
    Rectangle {
        anchors.fill: parent
        color: Globals.theme.bgcol
        radius: 12
        border {
            width: 1
            color: Globals.theme.border
        }
    }

    property bool isAuthenticating: false

    PolkitAgent {
        id: agent
        onFlowChanged: {
            //root.visible = true
            if (flow) {
                message.text = flow.message;
            } else {
                passwordInput.text = "";
            }
            //flow.cancelAuthenticationRequest()
        }
    }

    Text {
        id: message
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        width: parent.width - 20
        anchors.top: parent.top
        anchors.topMargin: 10
        color: Globals.theme.text_fg
        wrapMode: Text.WordWrap
    }
    NCombo {
        id: userPicker
        anchors.top: message.bottom
        anchors.topMargin: 10
        anchors.left: parent.left
        anchors.leftMargin: 10
        haveNA: false
        label: "User: "
        model: agent.flow && agent.flow.identities.map(x => x.string)
    }
    Connections {
        target: agent.flow
        function onIsResponseRequiredChanged() {
            if (root.isAuthenticating)
                root.isAuthenticating = false;
            if (agent.flow.isResponseRequired && agent.flow.failed) {
                passwordInput.text = "";
            }
        }
    }

    NInput {
        id: passwordInput
        focus: true
        anchors.top: userPicker.bottom
        anchors.topMargin: 10
        leftPadding: 10
        rightPadding: 10
        topPadding: 2.5
        bottomPadding: 2.5
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 20
        bgcolor: (Globals.theme.dark ? Qt.lighter : Qt.darker)(Globals.theme.bgcol, 1.2)
        readOnly: agent.flow && !agent.flow.isResponseRequired
        horizontalAlignment: TextInput.AlignHCenter
        onAccepted: {
            agent.flow.submit(text);
            root.isAuthenticating = true;
        }
        echoMode: agent.flow && agent.flow.responseVisible ? TextInput.Normal : TextInput.Password
        font.letterSpacing: 2.5
        Keys.onEscapePressed: agent.flow.cancelAuthenticationRequest()
    }
    NText {
        id: resultText
        anchors.top: passwordInput.bottom
        anchors.topMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.isAuthenticating ? "..." : "Invalid password!"
        color: root.isAuthenticating ? Globals.theme.success : Globals.theme.fail
        visible: root.isAuthenticating || (agent.flow && agent.flow.failed && !agent.flow.isCompleted)
    }
}
