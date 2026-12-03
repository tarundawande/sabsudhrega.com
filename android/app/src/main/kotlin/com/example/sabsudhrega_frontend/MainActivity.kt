package com.example.sabsudhrega_frontend

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.Manifest
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private val handler = Handler(Looper.getMainLooper())
    private val timeout = Runnable { finishLocation(null) }
    private val manager get() = getSystemService(LOCATION_SERVICE) as LocationManager
    private val listener = object : LocationListener {
        override fun onLocationChanged(fix: Location) = finishLocation(listOf(fix.latitude, fix.longitude))
        override fun onProviderDisabled(provider: String) = finishLocation(null)
        override fun onProviderEnabled(provider: String) {}
        @Deprecated("Legacy Android callback") override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
    }
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "sabsudhrega/service_area").setMethodCallHandler { call, result ->
            if (call.method != "locate") result.notImplemented()
            else if (pending != null) result.error("busy", null, null)
            else {
                pending = result
                if (checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED) locate()
                else requestPermissions(arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION), 7031)
            }
        }
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 7031) {
            if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) locate() else finishLocation(null)
        }
    }
    @Suppress("MissingPermission", "DEPRECATION") private fun locate() {
        try {
            if (!manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) { finishLocation(null); return }
            manager.requestSingleUpdate(LocationManager.NETWORK_PROVIDER, listener, Looper.getMainLooper())
            handler.postDelayed(timeout, 12000)
        } catch (_: RuntimeException) { finishLocation(null) }
    }
    private fun finishLocation(point: List<Double>?) {
        handler.removeCallbacks(timeout)
        try { manager.removeUpdates(listener) } catch (_: RuntimeException) {}
        pending?.success(point); pending = null
    }
    override fun onDestroy() { if (pending != null) finishLocation(null); super.onDestroy() }
}
