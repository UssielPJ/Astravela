package com.astravela.astravela

import android.content.Context
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.SystemClock
import android.view.Surface
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity(), EventChannel.StreamHandler, SensorEventListener {
    private lateinit var sensorManager: SensorManager
    private var orientationSensor: Sensor? = null
    private var eventSink: EventChannel.EventSink? = null
    private var sensorAccuracy = SensorManager.SENSOR_STATUS_UNRELIABLE

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        orientationSensor = sensorManager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
            ?: sensorManager.getDefaultSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "astravela/orientation_events")
            .setStreamHandler(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "astravela/orientation_methods")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getCapabilities" -> result.success(capabilities())
                    "geomagneticDeclination" -> {
                        val latitude = call.argument<Double>("latitude")
                        val longitude = call.argument<Double>("longitude")
                        val altitude = call.argument<Double>("altitude")
                        val timestamp = call.argument<Number>("timestampMillis")?.toLong()
                        if (latitude == null || longitude == null || altitude == null || timestamp == null) {
                            result.error("invalid_arguments", "Missing geomagnetic field arguments", null)
                        } else {
                            result.success(
                                GeomagneticField(
                                    latitude.toFloat(), longitude.toFloat(), altitude.toFloat(), timestamp,
                                ).declination.toDouble(),
                            )
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun capabilities(): Map<String, Boolean> = mapOf(
        "rotationVector" to hasSensor(Sensor.TYPE_ROTATION_VECTOR),
        "geomagneticRotationVector" to hasSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR),
        "gyroscope" to hasSensor(Sensor.TYPE_GYROSCOPE),
        "accelerometer" to hasSensor(Sensor.TYPE_ACCELEROMETER),
        "magnetometer" to hasSensor(Sensor.TYPE_MAGNETIC_FIELD),
        "gravity" to hasSensor(Sensor.TYPE_GRAVITY),
    )

    private fun hasSensor(type: Int): Boolean = sensorManager.getDefaultSensor(type) != null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        val sensor = orientationSensor
        if (sensor == null) {
            events?.error("insufficient_sensors", "No absolute orientation sensor is available", capabilities())
            return
        }
        sensorAccuracy = SensorManager.SENSOR_STATUS_UNRELIABLE
        sensorManager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_GAME)
    }

    override fun onCancel(arguments: Any?) {
        sensorManager.unregisterListener(this)
        eventSink = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        val rotation = FloatArray(9)
        SensorManager.getRotationMatrixFromVector(rotation, event.values)
        // The matrix maps device axes into east, magnetic-north, up. The rear
        // camera is device -Z; display rotation does not change that sight line.
        val eventAgeNanos = SystemClock.elapsedRealtimeNanos() - event.timestamp
        val timestampMillis = System.currentTimeMillis() - eventAgeNanos / 1_000_000L
        val screenUpDevice = when (windowManager.defaultDisplay.rotation) {
            Surface.ROTATION_90 -> floatArrayOf(-1f, 0f, 0f)
            Surface.ROTATION_180 -> floatArrayOf(0f, -1f, 0f)
            Surface.ROTATION_270 -> floatArrayOf(1f, 0f, 0f)
            else -> floatArrayOf(0f, 1f, 0f)
        }
        val screenUpEast = rotation[0] * screenUpDevice[0] +
            rotation[1] * screenUpDevice[1] + rotation[2] * screenUpDevice[2]
        val screenUpNorth = rotation[3] * screenUpDevice[0] +
            rotation[4] * screenUpDevice[1] + rotation[5] * screenUpDevice[2]
        val screenUpUp = rotation[6] * screenUpDevice[0] +
            rotation[7] * screenUpDevice[1] + rotation[8] * screenUpDevice[2]
        eventSink?.success(
            mapOf(
                "east" to -rotation[2].toDouble(),
                "north" to -rotation[5].toDouble(),
                "up" to -rotation[8].toDouble(),
                "screenUpEast" to screenUpEast.toDouble(),
                "screenUpNorth" to screenUpNorth.toDouble(),
                "screenUpUp" to screenUpUp.toDouble(),
                "timestampMillis" to timestampMillis,
                "accuracy" to sensorAccuracy,
                "source" to if (event.sensor.type == Sensor.TYPE_ROTATION_VECTOR) {
                    "android-rotation-vector"
                } else {
                    "android-geomagnetic-rotation-vector"
                },
            ),
        )
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        sensorAccuracy = accuracy
    }

    override fun onPause() {
        sensorManager.unregisterListener(this)
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        if (eventSink != null && orientationSensor != null) {
            sensorManager.registerListener(this, orientationSensor, SensorManager.SENSOR_DELAY_GAME)
        }
    }
}
