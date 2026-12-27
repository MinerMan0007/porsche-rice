// Five-dial instrument cluster showing live system values.
import QtQuick
import qs.styles
import qs.services

Item {
    implicitWidth: 930
    implicitHeight: 262
    readonly property int overlap: 14

    Dial {
        id: disk
        size: 164
        anchors.verticalCenter: parent.verticalCenter
        value: SystemStats.disk
        redline: 0.9
        reading: SystemStats.diskFree
        label: "Disk free"
        ticks: 8; majorEvery: 2
    }
    Dial {
        id: ram
        size: 200
        anchors { left: disk.right; leftMargin: -parent.overlap; verticalCenter: parent.verticalCenter }
        value: SystemStats.memory
        reading: SystemStats.memoryUsedGiB.toFixed(1)
        unit: "/" + Math.round(SystemStats.memoryTotalGiB) + "G"
        label: "Memory"
        ticks: 16; majorEvery: 4
    }
    Dial {
        id: load
        size: 200
        anchors { left: cpu.right; leftMargin: -parent.overlap; verticalCenter: parent.verticalCenter }
        // Without a temperature sensor, show the load average per core instead.
        value: SystemStats.hasTemperature ? SystemStats.temperature / 110 : SystemStats.load / SystemStats.cores
        reading: SystemStats.hasTemperature ? Math.round(SystemStats.temperature) : SystemStats.load.toFixed(2)
        unit: SystemStats.hasTemperature ? "°C" : ""
        label: SystemStats.hasTemperature ? "CPU temp" : "Load"
        ticks: 16; majorEvery: 4
        redline: 0.76
    }
    Dial {
        size: 164
        anchors { left: load.right; leftMargin: -parent.overlap; verticalCenter: parent.verticalCenter }
        clock: true
        time: Time.now
    }
    // Rev counter last, so it sits in front of its neighbours.
    Dial {
        id: cpu
        size: 258
        anchors { left: ram.right; leftMargin: -parent.overlap; verticalCenter: parent.verticalCenter }
        value: SystemStats.cpu
        reading: Math.round(SystemStats.cpu * 100)
        unit: "%"
        label: "CPU"
        numerals: [0, 2, 4, 6, 8, 10]
        ticks: 40; majorEvery: 8
        redline: 0.8
    }
}
