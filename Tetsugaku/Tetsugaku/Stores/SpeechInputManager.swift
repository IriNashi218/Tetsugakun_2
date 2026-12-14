import Foundation
import Combine
import Speech
import AVFoundation

//音声入力
@MainActor
final class SpeechInputManager: ObservableObject {
    @Published private(set) var recognizedText = ""
    @Published private(set) var isRecording = false
    @Published private(set) var authorizationStatus = SFSpeechRecognizer.authorizationStatus()
    @Published private(set) var errorMessage: String?
    
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "ja-JP"))
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var hasInstalledTap = false
    
    func startRecording() {
        errorMessage = nil
        recognizedText = ""
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                self?.authorizationStatus = status
                guard status == .authorized else {
                    self?.errorMessage = "音声認識の許可が必要です。"
                    return
                }
                self?.requestMicrophoneAndStart()
            }
        }
    }
    
    func stopRecording() {
        audioEngine.stop()
        if hasInstalledTap {
            audioEngine.inputNode.removeTap(onBus: 0)
            hasInstalledTap = false
        }
        request?.endAudio()
        task?.cancel()
        task = nil
        request = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
    
    func reset() {
        if isRecording { stopRecording() }
        recognizedText = ""
        errorMessage = nil
    }
    
    private func requestMicrophoneAndStart() {
        AVAudioApplication.requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                guard granted else {
                    self?.errorMessage = "マイクの許可が必要です。"
                    return
                }
                self?.beginAudioRecognition()
            }
        }
    }
    
    private func beginAudioRecognition() {
        stopRecording()
        guard let recognizer, recognizer.isAvailable else {
            errorMessage = "現在、音声入力を利用できません。"
            return
        }
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            self.request = request
            
            let inputNode = audioEngine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                request.append(buffer)
            }
            hasInstalledTap = true
            
            task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                DispatchQueue.main.async {
                    if let result { self?.recognizedText = result.bestTranscription.formattedString }
                    if error != nil || result?.isFinal == true { self?.stopRecording() }
                }
            }
            audioEngine.prepare()
            try audioEngine.start()
            isRecording = true
        } catch {
            stopRecording()
            errorMessage = "音声入力を開始できませんでした。"
        }
    }
}
