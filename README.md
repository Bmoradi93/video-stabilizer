# 📹 Enhanced Video Stabilizer

A powerful, user-friendly video stabilization tool that combines the robust capabilities of FFmpeg with an intuitive GUI. Perfect for fixing shaky footage from handheld cameras, drones, or action cameras.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Python](https://img.shields.io/badge/python-3.6%2B-blue.svg)
![FFmpeg](https://img.shields.io/badge/FFmpeg-required-red.svg)

## ✨ Features

### 🚀 **Enhanced Stabilization**
- **Two-pass stabilization** using FFmpeg's advanced vidstab filters
- **GPU acceleration** support for NVIDIA, AMD, and Intel
- **Smart caching** - reuses analysis files for multiple runs
- **Configurable smoothing** levels (1-100)

### 🎯 **User-Friendly Interface**
- **Drag & drop** video file support
- **Batch processing** - stabilize multiple videos at once
- **Real-time progress** tracking with progress bars
- **Live log output** from FFmpeg
- **Visual status indicators** for each file

### ⚙️ **Advanced Settings**
- **Multiple output formats**: MP4, MOV, AVI, MKV
- **GPU type selection**: CPU, NVIDIA, AMD, Intel
- **Quality presets**: ultrafast to veryslow
- **Advanced vidstab parameters** (coming soon)

### 🔧 **Intelligent Features**
- **Auto-detection** of stabilization script location
- **Smart file management** with remove/clear options
- **Resource monitoring** (CPU/RAM usage)
- **Error handling** and recovery
- **Cross-platform** compatibility

## 🛠️ Quick Installation

### Automated Installation (Recommended)

```bash
# Clone the repository
git clone https://github.com/yourusername/video-stabilizer.git
cd video-stabilizer

# Run the automated installer
./install.sh
```

The installer will:
- ✅ Install FFmpeg automatically
- ✅ Install Python dependencies  
- ✅ Set up desktop shortcuts (Linux)
- ✅ Create launcher scripts
- ✅ Verify installation

### Manual Installation

1. **Install FFmpeg**:
   ```bash
   # Ubuntu/Debian
   sudo apt install ffmpeg
   
   # macOS
   brew install ffmpeg
   
   # Windows
   # Download from https://ffmpeg.org/download.html
   ```

2. **Install Python dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

3. **Make scripts executable**:
   ```bash
   chmod +x ffmpeg_stabilize_script.sh
   chmod +x stabilizer_gui.py
   ```

## 🚀 Usage

### GUI Application

Launch the graphical interface:

```bash
# Using the launcher
./run_stabilizer.sh

# Or directly
python3 stabilizer_gui.py
```

#### GUI Workflow:
1. **📁 Add Videos**: Drag & drop or click "Add Files"
2. **⚙️ Configure Settings**: Choose GPU type, smoothing, output format
3. **🚀 Start Processing**: Click "Start Stabilization"
4. **📊 Monitor Progress**: Watch real-time progress and logs
5. **✅ Get Results**: Stabilized videos saved with timestamps

### Command Line

For advanced users or automation:

```bash
# Basic usage
./ffmpeg_stabilize_script.sh input_video.mp4

# With GPU acceleration
./ffmpeg_stabilize_script.sh input_video.mp4 nvidia

# Custom smoothing
./ffmpeg_stabilize_script.sh input_video.mp4 nvidia 25
```

#### Parameters:
- `input_video`: Path to your shaky video file
- `gpu_type`: `cpu`, `nvidia`, `amd`, or `intel` (default: `cpu`)
- `smoothing`: 1-100, higher = more stable but more crop (default: `15`)

## 📊 Supported Formats

### Input Formats
- MP4, MOV, AVI, MKV, WMV, FLV, WebM, M4V
- Most formats supported by FFmpeg

### Output Formats  
- **MP4** (recommended) - Best compatibility
- **MOV** - Apple ecosystem
- **AVI** - Legacy compatibility
- **MKV** - Open source, feature-rich

### GPU Acceleration
- **NVIDIA**: h264_nvenc (requires NVENC support)
- **AMD**: h264_amf (requires AMF support)
- **Intel**: h264_vaapi (requires VAAPI support)
- **CPU**: libx264 (universal fallback)

## 🔧 Configuration

### Smoothing Levels
- **1-10**: Light stabilization, minimal cropping
- **10-20**: Balanced stabilization (recommended)
- **20-50**: Strong stabilization, noticeable cropping
- **50-100**: Maximum stabilization, significant cropping

### Quality Presets
- **ultrafast/superfast**: Fast processing, larger files
- **fast/medium**: Balanced speed/quality (recommended)
- **slow/slower**: Better quality, slower processing
- **veryslow**: Best quality, very slow processing

## 📁 Project Structure

```
video-stabilizer/
├── stabilizer_gui.py              # Enhanced GUI application
├── ffmpeg_stabilize_script.sh     # Core stabilization script
├── install.sh                     # Automated installer
├── run_stabilizer.sh             # Launcher script (created by installer)
├── requirements.txt               # Python dependencies
├── README.md                      # This file
└── LICENSE                        # MIT license
```

## 🐛 Troubleshooting

### Common Issues

**❌ "FFmpeg not found"**
- Install FFmpeg: `sudo apt install ffmpeg` (Linux) or `brew install ffmpeg` (macOS)
- Ensure FFmpeg is in your PATH

**❌ "Drag & drop not working"**
- Install tkinterdnd2: `pip install tkinterdnd2`
- Use "Add Files" button as alternative

**❌ "GPU acceleration failed"**
- Check if your GPU supports hardware encoding
- Fall back to CPU mode
- Update GPU drivers

**❌ "Processing hangs"**
- Large files take time - check log for progress
- Try lower quality preset for faster processing
- Check available disk space

**❌ "Script not found"**
- Ensure `ffmpeg_stabilize_script.sh` is executable
- Run `chmod +x ffmpeg_stabilize_script.sh`

### Getting Help

1. **Check the logs** in the GUI application
2. **Verify installation** with `./install.sh --verify`
3. **Test FFmpeg directly**: `ffmpeg -version`
4. **Open an issue** with log output and system info

## 🎯 Performance Tips

### For Best Results:
- **Use GPU acceleration** when available
- **Higher smoothing** = more stable but more cropping
- **Lower resolution** videos process faster
- **SSD storage** improves processing speed

### Batch Processing:
- Add multiple files for efficient batch processing
- Files process sequentially with progress tracking
- Stop/resume capability for long operations

## 🔄 Version History

### v2.0 (Enhanced Edition)
- ✨ Complete GUI redesign with modern interface
- 🔄 Batch processing support
- 📱 Drag & drop functionality
- 📊 Real-time progress tracking
- 🎯 Advanced settings and presets
- 🛠️ Automated installer
- 🔧 Intelligent script detection
- 📈 Resource monitoring

### v1.0 (Original)
- Basic video stabilization
- Simple GUI interface
- Single file processing

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development Setup:
```bash
git clone https://github.com/yourusername/video-stabilizer.git
cd video-stabilizer
./install.sh
```

### Areas for Contribution:
- 🎥 Video preview functionality
- ⚙️ More advanced settings
- 🎨 UI/UX improvements
- 🐛 Bug fixes and optimizations
- 📚 Documentation improvements

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **FFmpeg Team** - For the powerful video processing framework
- **vidstab** - For the excellent stabilization algorithms
- **Python/Tkinter** - For the GUI framework
- **Community** - For feedback and contributions

---

<div align="center">

**[⭐ Star this repo](https://github.com/yourusername/video-stabilizer)** | **[🐛 Report Issues](https://github.com/yourusername/video-stabilizer/issues)** | **[💡 Request Features](https://github.com/yourusername/video-stabilizer/issues)**

Made with ❤️ for the video editing community

</div>