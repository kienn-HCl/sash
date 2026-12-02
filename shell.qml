// sash: a vertical bar and a launcher for winq.
import QtQuick
import Winq
import "bar"
import "launcher"

ShellRoot {
    Bar { onLauncherRequested: launcher.toggle() }
    Launcher { id: launcher }
}
