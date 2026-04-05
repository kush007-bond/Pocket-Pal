# Screen Capture Setup Guide

## Overview

This guide covers setting up screen capture functionality for both Android and iOS platforms.

## Android Setup

### 1. Add Permissions

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Required for screen capture -->
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PROJECTION" />

    <application ...>
        <!-- Screen capture foreground service -->
        <service
            android:name=".services.ScreenCaptureService"
            android:enabled="true"
            android:exported="false"
            android:foregroundServiceType="mediaProjection" />
    </application>
</manifest>
```

### 2. Create Screen Capture Service

Create `android/app/src/main/kotlin/.../services/ScreenCaptureService.kt`:

```kotlin
package com.pocketpal.services

import android.app.*
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.PixelFormat
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

class ScreenCaptureService : Service() {
    companion object {
        const val NOTIFICATION_CHANNEL_ID = "screen_capture_channel"
        const val NOTIFICATION_ID = 1001
        const val ACTION_START = "START"
        const val ACTION_STOP = "STOP"
        const val EXTRA_RESULT_CODE = "RESULT_CODE"
        const val EXTRA_DATA = "DATA"

        private var instance: ScreenCaptureService? = null

        fun getInstance(): ScreenCaptureService? = instance
    }

    private var mediaProjection: MediaProjection? = null
    private var virtualDisplay: VirtualDisplay? = null
    private var imageReader: ImageReader? = null

    private var screenWidth = 0
    private var screenHeight = 0
    private var screenDensity = 0

    override fun onCreate() {
        super.onCreate()
        instance = this
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START -> {
                val resultCode = intent.getIntExtra(EXTRA_RESULT_CODE, Activity.RESULT_CANCELED)
                val data = intent.getParcelableExtra<Intent>(EXTRA_DATA)

                if (data != null) {
                    startForeground(NOTIFICATION_ID, createNotification())
                    startCapture(resultCode, data)
                }
            }
            ACTION_STOP -> {
                stopCapture()
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }

    private fun startCapture(resultCode: Int, data: Intent) {
        val metrics = resources.displayMetrics
        screenWidth = metrics.widthPixels
        screenHeight = metrics.heightPixels
        screenDensity = metrics.densityDpi

        val projectionManager = getSystemService(Context.MEDIA_PROJECTION_SERVICE)
            as MediaProjectionManager

        mediaProjection = projectionManager.getMediaProjection(resultCode, data)

        imageReader = ImageReader.newInstance(
            screenWidth,
            screenHeight,
            PixelFormat.RGBA_8888,
            2
        )

        virtualDisplay = mediaProjection?.createVirtualDisplay(
            "ScreenCapture",
            screenWidth,
            screenHeight,
            screenDensity,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            imageReader?.surface,
            null,
            null
        )
    }

    fun captureScreen(): Bitmap? {
        val image = imageReader?.acquireLatestImage() ?: return null

        return try {
            val planes = image.planes
            val buffer = planes[0].buffer
            val pixelStride = planes[0].pixelStride
            val rowStride = planes[0].rowStride
            val rowPadding = rowStride - pixelStride * screenWidth

            val bitmap = Bitmap.createBitmap(
                screenWidth + rowPadding / pixelStride,
                screenHeight,
                Bitmap.Config.ARGB_8888
            )
            bitmap.copyPixelsFromBuffer(buffer)

            // Crop to actual screen size
            Bitmap.createBitmap(bitmap, 0, 0, screenWidth, screenHeight)
        } finally {
            image.close()
        }
    }

    private fun stopCapture() {
        virtualDisplay?.release()
        virtualDisplay = null

        imageReader?.close()
        imageReader = null

        mediaProjection?.stop()
        mediaProjection = null
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                NOTIFICATION_CHANNEL_ID,
                "Screen Capture",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Shows when screen capture is active"
            }

            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(): Notification {
        return NotificationCompat.Builder(this, NOTIFICATION_CHANNEL_ID)
            .setContentTitle("Pocket Pal")
            .setContentText("Screen capture active")
            .setSmallIcon(R.drawable.ic_notification)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        stopCapture()
        instance = null
        super.onDestroy()
    }
}
```

### 3. Create Flutter Method Channel

Create `android/app/src/main/kotlin/.../ScreenCapturePlugin.kt`:

```kotlin
package com.pocketpal

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.media.projection.MediaProjectionManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import com.pocketpal.services.ScreenCaptureService
import java.io.ByteArrayOutputStream

class ScreenCapturePlugin : FlutterPlugin, MethodChannel.MethodCallHandler,
    ActivityAware, PluginRegistry.ActivityResultListener {

    private lateinit var channel: MethodChannel
    private var activity: Activity? = null
    private var pendingResult: MethodChannel.Result? = null

    companion object {
        const val REQUEST_CODE_SCREEN_CAPTURE = 1001
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "com.pocketpal/screen_capture")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "requestPermission" -> {
                requestScreenCapturePermission(result)
            }
            "captureScreen" -> {
                captureScreen(result)
            }
            "stopCapture" -> {
                stopCapture(result)
            }
            else -> result.notImplemented()
        }
    }

    private fun requestScreenCapturePermission(result: MethodChannel.Result) {
        val activity = this.activity ?: run {
            result.error("NO_ACTIVITY", "Activity not available", null)
            return
        }

        pendingResult = result

        val projectionManager = activity.getSystemService(Context.MEDIA_PROJECTION_SERVICE)
            as MediaProjectionManager

        activity.startActivityForResult(
            projectionManager.createScreenCaptureIntent(),
            REQUEST_CODE_SCREEN_CAPTURE
        )
    }

    private fun captureScreen(result: MethodChannel.Result) {
        val service = ScreenCaptureService.getInstance()
        if (service == null) {
            result.error("NOT_STARTED", "Screen capture not started", null)
            return
        }

        val bitmap = service.captureScreen()
        if (bitmap == null) {
            result.error("CAPTURE_FAILED", "Failed to capture screen", null)
            return
        }

        // Convert to PNG bytes
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
        result.success(stream.toByteArray())
    }

    private fun stopCapture(result: MethodChannel.Result) {
        val intent = Intent(activity, ScreenCaptureService::class.java).apply {
            action = ScreenCaptureService.ACTION_STOP
        }
        activity?.stopService(intent)
        result.success(null)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode == REQUEST_CODE_SCREEN_CAPTURE) {
            if (resultCode == Activity.RESULT_OK && data != null) {
                // Start foreground service
                val intent = Intent(activity, ScreenCaptureService::class.java).apply {
                    action = ScreenCaptureService.ACTION_START
                    putExtra(ScreenCaptureService.EXTRA_RESULT_CODE, resultCode)
                    putExtra(ScreenCaptureService.EXTRA_DATA, data)
                }
                activity?.startForegroundService(intent)
                pendingResult?.success(true)
            } else {
                pendingResult?.success(false)
            }
            pendingResult = null
            return true
        }
        return false
    }

    // Activity lifecycle methods
    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
```

## iOS Setup

### 1. Add Capabilities

In Xcode:
1. Select your target
2. Go to "Signing & Capabilities"
3. Add "App Groups" capability (for sharing data with broadcast extension)

### 2. Create Broadcast Upload Extension

This is needed for ReplayKit screen capture:

1. File > New > Target
2. Select "Broadcast Upload Extension"
3. Name it "ScreenCaptureBroadcast"

### 3. Implement Screen Capture

Create `ios/Runner/ScreenCaptureManager.swift`:

```swift
import Flutter
import ReplayKit
import UIKit

class ScreenCaptureManager: NSObject, FlutterPlugin {
    static let channelName = "com.pocketpal/screen_capture"

    private var lastCapturedImage: UIImage?
    private let recorder = RPScreenRecorder.shared()

    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: channelName,
            binaryMessenger: registrar.messenger()
        )
        let instance = ScreenCaptureManager()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "requestPermission":
            requestPermission(result: result)
        case "captureScreen":
            captureScreen(result: result)
        case "stopCapture":
            stopCapture(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func requestPermission(result: @escaping FlutterResult) {
        // ReplayKit doesn't require explicit permission request
        // Permission is requested when capture starts
        result(recorder.isAvailable)
    }

    private func captureScreen(result: @escaping FlutterResult) {
        guard recorder.isAvailable else {
            result(FlutterError(
                code: "UNAVAILABLE",
                message: "Screen recording not available",
                details: nil
            ))
            return
        }

        // Use startCapture for single frame capture
        recorder.startCapture { [weak self] sampleBuffer, bufferType, error in
            guard bufferType == .video, error == nil else { return }

            if let image = self?.imageFromSampleBuffer(sampleBuffer) {
                self?.lastCapturedImage = image

                // Stop capture after getting one frame
                self?.recorder.stopCapture { _ in
                    if let pngData = image.pngData() {
                        result(FlutterStandardTypedData(bytes: pngData))
                    } else {
                        result(FlutterError(
                            code: "CONVERSION_FAILED",
                            message: "Failed to convert image to PNG",
                            details: nil
                        ))
                    }
                }
            }
        } completionHandler: { error in
            if let error = error {
                result(FlutterError(
                    code: "START_FAILED",
                    message: error.localizedDescription,
                    details: nil
                ))
            }
        }
    }

    private func stopCapture(result: @escaping FlutterResult) {
        recorder.stopCapture { error in
            if let error = error {
                result(FlutterError(
                    code: "STOP_FAILED",
                    message: error.localizedDescription,
                    details: nil
                ))
            } else {
                result(nil)
            }
        }
    }

    private func imageFromSampleBuffer(_ sampleBuffer: CMSampleBuffer) -> UIImage? {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return nil
        }

        let ciImage = CIImage(cvPixelBuffer: imageBuffer)
        let context = CIContext()

        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else {
            return nil
        }

        return UIImage(cgImage: cgImage)
    }
}
```

### 4. Register Plugin

In `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let controller = window?.rootViewController as! FlutterViewController

        // Register screen capture plugin
        ScreenCaptureManager.register(
            with: self.registrar(forPlugin: "ScreenCaptureManager")!
        )

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
```

## Flutter Integration

### Screen Capture Service

```dart
// lib/infrastructure/platform/screen_capture_service.dart
import 'dart:typed_data';
import 'package:flutter/services.dart';

class ScreenCaptureService {
  static const _channel = MethodChannel('com.pocketpal/screen_capture');

  Future<bool> requestPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestPermission');
      return result ?? false;
    } on PlatformException catch (e) {
      throw ScreenCaptureException('Permission request failed: ${e.message}');
    }
  }

  Future<Uint8List> captureScreen() async {
    try {
      final result = await _channel.invokeMethod<Uint8List>('captureScreen');
      if (result == null) {
        throw ScreenCaptureException('Capture returned null');
      }
      return result;
    } on PlatformException catch (e) {
      throw ScreenCaptureException('Capture failed: ${e.message}');
    }
  }

  Future<void> stopCapture() async {
    try {
      await _channel.invokeMethod('stopCapture');
    } on PlatformException catch (e) {
      throw ScreenCaptureException('Stop failed: ${e.message}');
    }
  }
}

class ScreenCaptureException implements Exception {
  final String message;
  ScreenCaptureException(this.message);

  @override
  String toString() => 'ScreenCaptureException: $message';
}
```

## Testing

Use the `integration_test` package to test screen capture:

```dart
testWidgets('screen capture flow', (tester) async {
  final service = ScreenCaptureService();

  // Request permission
  final granted = await service.requestPermission();
  expect(granted, isTrue);

  // Capture screen
  final imageBytes = await service.captureScreen();
  expect(imageBytes, isNotEmpty);

  // Stop capture
  await service.stopCapture();
});
```
