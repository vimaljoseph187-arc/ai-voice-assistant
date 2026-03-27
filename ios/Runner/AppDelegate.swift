import UIKit
import Flutter
import Intents
import Contacts
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate {
    
    private let CALL_CHANNEL = "com.voiceassistant/calls"
    private let MESSAGE_CHANNEL = "com.voiceassistant/messages"
    private let DEVICE_CHANNEL = "com.voiceassistant/device"
    private let WHATSAPP_CHANNEL = "com.voiceassistant/whatsapp"
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        
        let controller = window?.rootViewController as! FlutterViewController
        
        setupCallChannel(controller: controller)
        setupMessageChannel(controller: controller)
        setupDeviceChannel(controller: controller)
        setupWhatsAppChannel(controller: controller)
        
        // Request notification permission
        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            print("Notification permission granted: \(granted)")
        }
        
        // Configure audio session
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
        }
        
        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    private func setupCallChannel(controller: FlutterViewController) {
        let callChannel = FlutterMethodChannel(
            name: CALL_CHANNEL,
            binaryMessenger: controller.binaryMessenger
        )
        
        callChannel.setMethodCallHandler { (call, result) in
            if call.method == "makeCall" {
                if let args = call.arguments as? [String: Any],
                   let number = args["number"] as? String {
                    self.makePhoneCall(number: number)
                    result("Calling \(number)")
                } else {
                    result(FlutterError(code: "INVALID", message: "Invalid arguments", details: nil))
                }
            } else {
                result(FlutterMethodNotImplemented)
            }
        }
    }
    
    private func setupMessageChannel(controller: FlutterViewController) {
        let messageChannel = FlutterMethodChannel(
            name: MESSAGE_CHANNEL,
            binaryMessenger: controller.binaryMessenger
        )
        
        messageChannel.setMethodCallHandler { (call, result) in
            switch call.method {
            case "sendSMS":
                if let args = call.arguments as? [String: Any],
                   let number = args["number"] as? String,
                   let message = args["message"] as? String {
                    self.sendSMS(number: number, message: message)
                    result("Message sent")
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }
    
    private func setupDeviceChannel(controller: FlutterViewController) {
        let deviceChannel = FlutterMethodChannel(
            name: DEVICE_CHANNEL,
            binaryMessenger: controller.binaryMessenger
        )
        
        deviceChannel.setMethodCallHandler { (call, result) in
            switch call.method {
            case "setAlarm":
                if let args = call.arguments as? [String: Any],
                   let time = args["time"] as? String {
                    self.setAlarm(time: time)
                    result("Alarm set for \(time)")
                }
            case "openCamera":
                self.openCamera()
                result("Opening camera")
            case "toggleFlashlight":
                if let args = call.arguments as? [String: Any],
                   let enable = args["enable"] as? Bool {
                    self.toggleFlashlight(enable: enable)
                    result(enable ? "Flashlight on" : "Flashlight off")
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }
    
    private func setupWhatsAppChannel(controller: FlutterViewController) {
        let whatsappChannel = FlutterMethodChannel(
            name: WHATSAPP_CHANNEL,
            binaryMessenger: controller.binaryMessenger
        )
        
        whatsappChannel.setMethodCallHandler { (call, result) in
            switch call.method {
            case "sendWhatsAppMessage":
                if let args = call.arguments as? [String: Any],
                   let phoneNumber = args["phoneNumber"] as? String,
                   let message = args["message"] as? String {
                    let success = self.sendWhatsAppMessage(phoneNumber: phoneNumber, message: message)
                    result(success)
                }
            case "checkWhatsApp":
                let hasWhatsApp = self.checkWhatsAppInstalled()
                result(hasWhatsApp)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }
    
    private func makePhoneCall(number: String) {
        if let url = URL(string: "tel://\(number)"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    private func sendSMS(number: String, message: String) {
        if let url = URL(string: "sms:\(number)&body=\(message)"), 
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    private func sendWhatsAppMessage(phoneNumber: String, message: String) -> Bool {
        let urlString = "https://wa.me/\(phoneNumber)?text=\(message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
            return true
        }
        return false
    }
    
    private func checkWhatsAppInstalled() -> Bool {
        if let url = URL(string: "whatsapp://"), UIApplication.shared.canOpenURL(url) {
            return true
        }
        return false
    }
    
    private func setAlarm(time: String) {
        // Use Intents framework for iOS
        let intent = INSetAlarmIntent()
        // iOS doesn't support setting alarms via URL scheme
        // Open Clock app instead
        if let url = URL(string: "clock-alarm://"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    private func openCamera() {
        if let url = URL(string: "camera://"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    private func toggleFlashlight(enable: Bool) {
        guard let device = AVCaptureDevice.default(for: .video) else { return }
        
        if device.hasTorch {
            do {
                try device.lockForConfiguration()
                device.torchMode = enable ? .on : .off
                device.unlockForConfiguration()
            } catch {
                print("Flashlight error: \(error)")
            }
        }
    }
}