# Voice AI Setup और Testing Guide

## 🚀 Setup Instructions

### Step 1: Install Dependencies

```powershell
cd D:\AI\nexus-buddy-backend
pip install -r requirements-voice.txt
```

**Note**: यह पहली बार 2-3 GB models download करेगा (Whisper + Coqui TTS)

### Step 2: Install FFmpeg (Required for audio processing)

**Windows:**
```powershell
# Using Chocolatey
choco install ffmpeg

# Or download from: https://ffmpeg.org/download.html
# Extract and add to PATH
```

### Step 3: Restart Backend

```powershell
cd D:\AI\nexus-buddy-backend
python main.py
```

### Step 4: Test APIs

## 📝 API Endpoints

### 1. Health Check
```powershell
curl http://localhost:8000/api/v1/voice/health
```

### 2. Transcribe Audio (Speech-to-Text)
```powershell
# Record audio first, then:
curl -X POST "http://localhost:8000/api/v1/voice/transcribe" `
  -H "Authorization: Bearer YOUR_TOKEN" `
  -F "audio=@recording.wav" `
  -F "language=auto"
```

### 3. Synthesize Speech (Text-to-Speech)
```powershell
curl -X POST "http://localhost:8000/api/v1/voice/synthesize" `
  -H "Authorization: Bearer YOUR_TOKEN" `
  -F "text=नमस्ते, मैं आपकी सहायता कैसे कर सकता हूं?" `
  -F "language=hi" `
  --output response.wav

# Play the audio
start response.wav
```

### 4. Complete Voice Chat
```powershell
curl -X POST "http://localhost:8000/api/v1/voice/chat" `
  -H "Authorization: Bearer YOUR_TOKEN" `
  -F "audio=@recording.wav" `
  -F "language=auto"
```

### 5. Supported Languages
```powershell
curl http://localhost:8000/api/v1/voice/supported-languages
```

## 🧪 Testing Script (PowerShell)

```powershell
# test_voice.ps1

# 1. Health Check
Write-Host "Testing Voice AI Health..." -ForegroundColor Cyan
$health = Invoke-RestMethod -Uri "http://localhost:8000/api/v1/voice/health"
Write-Host "Status: $($health.status)" -ForegroundColor Green
Write-Host ""

# 2. Synthesize Hindi Speech
Write-Host "Testing Hindi Speech Synthesis..." -ForegroundColor Cyan
$token = "YOUR_AUTH_TOKEN"  # Replace with actual token
$body = @{
    text = "नमस्ते, मैं आपकी आवाज़ सहायक हूं। मैं हिंदी और अंग्रेजी दोनों भाषाओं में बात कर सकता हूं।"
    language = "hi"
}

$headers = @{
    "Authorization" = "Bearer $token"
}

Invoke-WebRequest -Uri "http://localhost:8000/api/v1/voice/synthesize" `
    -Method POST `
    -Headers $headers `
    -Form $body `
    -OutFile "hindi_speech.wav"

Write-Host "Hindi audio saved to: hindi_speech.wav" -ForegroundColor Green
Start-Process "hindi_speech.wav"
Write-Host ""

# 3. Synthesize English Speech
Write-Host "Testing English Speech Synthesis..." -ForegroundColor Cyan
$body = @{
    text = "Hello, I am your voice assistant. I can understand and speak in multiple languages."
    language = "en"
}

Invoke-WebRequest -Uri "http://localhost:8000/api/v1/voice/synthesize" `
    -Method POST `
    -Headers $headers `
    -Form $body `
    -OutFile "english_speech.wav"

Write-Host "English audio saved to: english_speech.wav" -ForegroundColor Green
Start-Process "english_speech.wav"
```

## 🎤 Frontend Integration

### Step 1: Add Voice Chat Component to Your App

```jsx
// In your main App.jsx or wherever you want voice chat
import VoiceChat from './components/VoiceChat';

function App() {
  return (
    <div>
      {/* Your existing components */}
      <VoiceChat />
    </div>
  );
}
```

### Step 2: Add Route (if using React Router)

```jsx
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import VoiceChat from './components/VoiceChat';

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/voice" element={<VoiceChat />} />
        {/* Other routes */}
      </Routes>
    </BrowserRouter>
  );
}
```

## 🔧 Configuration Options

### Whisper Model Selection

Edit `app/agents/voice_agent.py`:

```python
# For faster but less accurate:
self.whisper_model = whisper.load_model("tiny")  # ~39 MB

# For balanced (current):
self.whisper_model = whisper.load_model("base")  # ~74 MB

# For better accuracy:
self.whisper_model = whisper.load_model("small")  # ~244 MB
self.whisper_model = whisper.load_model("medium")  # ~769 MB

# For best accuracy (requires GPU):
self.whisper_model = whisper.load_model("large")  # ~1550 MB
```

### TTS Voice Selection

```python
# Hindi voices
model_name = "tts_models/hi/coqui/vits"

# English voices
model_name = "tts_models/en/ljspeech/tacotron2-DDC"
model_name = "tts_models/en/ljspeech/glow-tts"
model_name = "tts_models/en/vctk/vits"  # Multiple speakers

# List all available models:
from TTS.api import TTS
print(TTS().list_models())
```

## 📊 Performance Optimization

### 1. Use GPU for faster processing:

```python
# Install CUDA-enabled PyTorch:
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
```

### 2. Enable Model Caching:

Models are cached after first load, so subsequent requests are faster.

### 3. Batch Processing:

For multiple requests, models stay in memory.

## 🐛 Troubleshooting

### Issue: "FFmpeg not found"
**Solution:** Install FFmpeg and add to PATH

### Issue: "CUDA out of memory"
**Solution:** Use smaller Whisper model or CPU-only

### Issue: "Microphone not accessible"
**Solution:** Grant browser microphone permission

### Issue: "Models downloading slowly"
**Solution:** First run takes time (2-3 GB download)

## 📱 Test Queries (Hindi & English)

### Hindi:
- "Taj brand के लिए 150 rooms का BOQ बनाओ"
- "मुझे होटल के suppliers की list दिखाओ"
- "RFQ कैसे बनाएं?"

### English:
- "Generate BOQ for Taj brand with 150 rooms"
- "Show me list of suppliers"
- "How do I create an RFQ?"

## 🎯 Next Steps

1. **Install dependencies**: `pip install -r requirements-voice.txt`
2. **Test with curl**: Run health check
3. **Test synthesis**: Generate Hindi/English audio
4. **Test frontend**: Open browser to /voice route
5. **Test full flow**: Record → Transcribe → Chat → Synthesize

## 🆘 Support

Models की जानकारी:
- **Whisper**: OpenAI का open source model (100+ languages)
- **Coqui TTS**: Mozilla का open source TTS engine
- **दोनों completely free** और self-hosted हैं

अगर कोई problem आए तो:
1. Check logs: `python main.py` में errors देखें
2. Check browser console: F12 → Console
3. Test API directly: Use curl commands above

बताइए अगर कोई issue आए! 🚀
