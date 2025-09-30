//
//  ViewController.swift
//  TestKeyboard
//
//  Created by Will Wei on 2025/9/29.
//  Demo for testing keyboard notification behavior differences between iOS versions
//

import UIKit

class ViewController: UIViewController {
    
    // UI Elements - Programmatically created, no Storyboard dependencies
    private var textField1: UITextField!
    private var textField2: UITextField!
    private var versionLabel: UILabel!
    private var eventCountLabel: UILabel!
    private var logTextView: UITextView!
    
    // Counter for keyboard events
    private var keyboardWillShowCount = 0
    private var keyboardDidShowCount = 0
    private var keyboardWillHideCount = 0
    private var keyboardDidHideCount = 0
    private var keyboardWillChangeFrameCount = 0
    private var keyboardDidChangeFrameCount = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupKeyboardNotifications()
        updateVersionLabel()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground
        
        // Add tap gesture to dismiss keyboard when tapping background
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
        
        // iOS version label
        versionLabel = UILabel()
        versionLabel.textAlignment = .center
        versionLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        versionLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(versionLabel)
        
        // Event counter label
        eventCountLabel = UILabel()
        eventCountLabel.textAlignment = .center
        eventCountLabel.font = UIFont.systemFont(ofSize: 12)
        eventCountLabel.numberOfLines = 0
        eventCountLabel.text = "WillShow: 0, DidShow: 0\nWillHide: 0, DidHide: 0\nWillChange: 0, DidChange: 0"
        eventCountLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(eventCountLabel)
        
        // First text field
        textField1 = UITextField()
        textField1.borderStyle = .roundedRect
        textField1.placeholder = "Text Field 1"
        textField1.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textField1)
        
        // Second text field
        textField2 = UITextField()
        textField2.borderStyle = .roundedRect
        textField2.placeholder = "Text Field 2"
        textField2.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textField2)
        
        // Scrollable log text view
        logTextView = UITextView()
        logTextView.isEditable = false
        logTextView.isScrollEnabled = true
        logTextView.showsVerticalScrollIndicator = true
        logTextView.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        logTextView.backgroundColor = UIColor.systemGray6
        logTextView.layer.cornerRadius = 8
        logTextView.layer.borderWidth = 1
        logTextView.layer.borderColor = UIColor.systemGray4.cgColor
        logTextView.text = "=== Keyboard Event Log ===\nTap background to dismiss keyboard\n\n"
        logTextView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(logTextView)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            // Version label
            versionLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            versionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            versionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Event counter label
            eventCountLabel.topAnchor.constraint(equalTo: versionLabel.bottomAnchor, constant: 10),
            eventCountLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            eventCountLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // First text field
            textField1.topAnchor.constraint(equalTo: eventCountLabel.bottomAnchor, constant: 30),
            textField1.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            textField1.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            textField1.heightAnchor.constraint(equalToConstant: 44),
            
            // Second text field
            textField2.topAnchor.constraint(equalTo: textField1.bottomAnchor, constant: 20),
            textField2.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            textField2.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            textField2.heightAnchor.constraint(equalToConstant: 44),
            
            // Log text view
            logTextView.topAnchor.constraint(equalTo: textField2.bottomAnchor, constant: 20),
            logTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            logTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            logTextView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupKeyboardNotifications() {
        // Keyboard will show
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        
        // Keyboard did show
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardDidShow(_:)),
            name: UIResponder.keyboardDidShowNotification,
            object: nil
        )
        
        // Keyboard will hide
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
        
        // Keyboard did hide
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardDidHide(_:)),
            name: UIResponder.keyboardDidHideNotification,
            object: nil
        )
        
        // Keyboard will change frame
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        
        // Keyboard did change frame
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardDidChangeFrame(_:)),
            name: UIResponder.keyboardDidChangeFrameNotification,
            object: nil
        )
    }
    
    private func updateVersionLabel() {
        let version = UIDevice.current.systemVersion
        versionLabel.text = "iOS \(version) - Keyboard Switching Test"
    }
    
    private func updateEventCountLabel() {
        eventCountLabel.text = "WillShow: \(keyboardWillShowCount), DidShow: \(keyboardDidShowCount)\nWillHide: \(keyboardWillHideCount), DidHide: \(keyboardDidHideCount)\nWillChange: \(keyboardWillChangeFrameCount), DidChange: \(keyboardDidChangeFrameCount)"
    }
    
    private func addLog(_ message: String) {
        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        let logMessage = "[\(timestamp)] \(message)\n"
        logTextView.text += logMessage
        
        // 自动滚动到底部
        DispatchQueue.main.async {
            if self.logTextView.text.count > 0 {
                let bottom = NSRange(location: self.logTextView.text.count - 1, length: 1)
                self.logTextView.scrollRangeToVisible(bottom)
            }
        }
    }
    
    @objc private func backgroundTapped() {
        // Dismiss keyboard
        view.endEditing(true)
        addLog("👆 Background tapped, keyboard dismissed")
    }
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        keyboardWillShowCount += 1
        updateEventCountLabel()
        
        var logMessage = "🔼 keyboardWillShow called"
        logMessage += getKeyboardInfo(notification)
        logMessage += getCurrentResponderInfo()
        
        addLog(logMessage)
    }
    
    @objc private func keyboardDidShow(_ notification: Notification) {
        keyboardDidShowCount += 1
        updateEventCountLabel()
        
        var logMessage = "✅ keyboardDidShow called"
        logMessage += getKeyboardInfo(notification)
        logMessage += getCurrentResponderInfo()
        
        addLog(logMessage)
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        keyboardWillHideCount += 1
        updateEventCountLabel()
        
        var logMessage = "🔽 keyboardWillHide called"
        logMessage += getKeyboardInfo(notification)
        
        addLog(logMessage)
    }
    
    @objc private func keyboardDidHide(_ notification: Notification) {
        keyboardDidHideCount += 1
        updateEventCountLabel()
        
        var logMessage = "❌ keyboardDidHide called"
        logMessage += getKeyboardInfo(notification)
        
        addLog(logMessage)
    }
    
    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        keyboardWillChangeFrameCount += 1
        updateEventCountLabel()
        
        var logMessage = "📐 keyboardWillChangeFrame called"
        logMessage += getKeyboardInfo(notification)
        logMessage += getCurrentResponderInfo()
        
        addLog(logMessage)
    }
    
    @objc private func keyboardDidChangeFrame(_ notification: Notification) {
        keyboardDidChangeFrameCount += 1
        updateEventCountLabel()
        
        var logMessage = "📏 keyboardDidChangeFrame called"
        logMessage += getKeyboardInfo(notification)
        logMessage += getCurrentResponderInfo()
        
        addLog(logMessage)
    }
    
    // Helper method: Get keyboard information
    private func getKeyboardInfo(_ notification: Notification) -> String {
        var info = ""
        
        if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
            info += " (height: \(Int(keyboardFrame.height)))"
        }
        
        if let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double {
            info += " duration: \(animationDuration)s"
        }
        
        return info
    }
    
    // Helper method: Get current first responder information
    private func getCurrentResponderInfo() -> String {
        if textField1.isFirstResponder {
            return " - Focus: TextField1"
        } else if textField2.isFirstResponder {
            return " - Focus: TextField2"
        } else {
            return " - No focus"
        }
    }
}

