package com.hooshaban.ava.platform

import android.app.ActivityManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.PowerManager

class AndroidHardwareBridge(private val context: Context) {
    fun getHardwareSnapshot(): Map<String, Any> {
        val am = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memInfo = ActivityManager.MemoryInfo()
        am.getMemoryInfo(memInfo)

        val totalRamMb = (memInfo.totalMem / (1024 * 1024)).toInt()
        val availRamMb = (memInfo.availMem / (1024 * 1024)).toInt()
        val supportsVulkan = context.packageManager.hasSystemFeature(PackageManager.FEATURE_VULKAN_HARDWARE_VERSION)

        val thermalState = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
            when (pm.currentThermalStatus) {
                PowerManager.THERMAL_STATUS_NONE, PowerManager.THERMAL_STATUS_LIGHT -> "nominal"
                PowerManager.THERMAL_STATUS_MODERATE -> "fair"
                PowerManager.THERMAL_STATUS_SEVERE -> "serious"
                else -> "critical"
            }
        } else {
            "nominal"
        }

        val socName = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            Build.SOC_MODEL
        } else {
            Build.HARDWARE
        }

        return mapOf(
            "modelName" to "${Build.MANUFACTURER} ${Build.MODEL}",
            "socName" to socName,
            "totalRamMb" to totalRamMb,
            "availableRamMb" to availRamMb,
            "thermalState" to thermalState,
            "supportsVulkan" to supportsVulkan,
            // QNN is never blindly assumed on Snapdragon 778G; enabled only after runtime verification.
            "supportsQnn" to false,
            "supportsMetal" to false,
            "supportsCoreMl" to false
        )
    }
}
