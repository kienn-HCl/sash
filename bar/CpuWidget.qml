// CPU usage.
import QtQuick
import Winq.Services.SystemStats
import "../common"

BarButton {
    icon: Icons.cpu
    label: Math.round(SystemStats.cpu * 100) + "%"
}
