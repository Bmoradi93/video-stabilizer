#!/bin/bash

# ==============================================================================
# SCRIPT: install.sh
# DESCRIPTION: Automated installation script for Enhanced Video Stabilizer
# AUTHOR: Enhanced by AI Assistant
# DATE: 2025
# USAGE: ./install.sh
# ==============================================================================

set -e  # Exit on any error

echo "=================================================================="
echo "🚀 Enhanced Video Stabilizer Installation Script"
echo "=================================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to detect OS
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "linux"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
        echo "windows"
    else
        echo "unknown"
    fi
}

# Function to install FFmpeg
install_ffmpeg() {
    local os=$(detect_os)
    
    print_status "Installing FFmpeg..."
    
    case $os in
        "linux")
            if command_exists apt-get; then
                print_status "Using apt-get to install FFmpeg..."
                sudo apt-get update
                sudo apt-get install -y ffmpeg
            elif command_exists yum; then
                print_status "Using yum to install FFmpeg..."
                sudo yum install -y ffmpeg
            elif command_exists dnf; then
                print_status "Using dnf to install FFmpeg..."
                sudo dnf install -y ffmpeg
            elif command_exists pacman; then
                print_status "Using pacman to install FFmpeg..."
                sudo pacman -S --noconfirm ffmpeg
            else
                print_error "Could not find package manager. Please install FFmpeg manually."
                print_status "Visit: https://ffmpeg.org/download.html"
                return 1
            fi
            ;;
        "macos")
            if command_exists brew; then
                print_status "Using Homebrew to install FFmpeg..."
                brew install ffmpeg
            else
                print_error "Homebrew not found. Please install Homebrew first:"
                print_status "/bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
                return 1
            fi
            ;;
        "windows")
            print_warning "Windows detected. Please install FFmpeg manually:"
            print_status "1. Download from: https://ffmpeg.org/download.html#build-windows"
            print_status "2. Extract and add to PATH"
            print_status "3. Or use chocolatey: choco install ffmpeg"
            return 1
            ;;
        *)
            print_error "Unknown OS. Please install FFmpeg manually."
            return 1
            ;;
    esac
}

# Function to install Python dependencies
install_python_deps() {
    print_status "Installing Python dependencies..."
    
    # Check if python3 is available
    if ! command_exists python3; then
        print_error "Python 3 is required but not found. Please install Python 3.6+"
        return 1
    fi
    
    # Check if pip is available
    if ! command_exists pip3 && ! command_exists pip; then
        print_error "pip is required but not found. Please install pip."
        return 1
    fi
    
    # Determine pip command
    PIP_CMD="pip3"
    if ! command_exists pip3 && command_exists pip; then
        PIP_CMD="pip"
    fi
    
    # Install tkinterdnd2 for drag and drop support
    print_status "Installing tkinterdnd2 for drag & drop support..."
    $PIP_CMD install --user tkinterdnd2 || {
        print_warning "Failed to install tkinterdnd2. Drag & drop will not be available."
    }
    
    # Install psutil for resource monitoring (optional)
    print_status "Installing psutil for resource monitoring..."
    $PIP_CMD install --user psutil || {
        print_warning "Failed to install psutil. Resource monitoring will not be available."
    }
    
    print_success "Python dependencies installation completed!"
}

# Function to set up the application
setup_application() {
    print_status "Setting up Enhanced Video Stabilizer..."
    
    # Make scripts executable
    chmod +x ffmpeg_stabilize_script.sh 2>/dev/null || {
        print_warning "Could not make ffmpeg_stabilize_script.sh executable"
    }
    
    chmod +x stabilizer_gui.py 2>/dev/null || {
        print_warning "Could not make stabilizer_gui.py executable"
    }
    
    # Create desktop entry (Linux only)
    if [[ $(detect_os) == "linux" ]]; then
        create_desktop_entry
    fi
    
    # Create launch script
    create_launcher
    
    print_success "Application setup completed!"
}

# Function to create desktop entry (Linux)
create_desktop_entry() {
    print_status "Creating desktop entry..."
    
    local desktop_file="$HOME/.local/share/applications/video-stabilizer.desktop"
    local current_dir=$(pwd)
    
    mkdir -p "$HOME/.local/share/applications"
    
    cat > "$desktop_file" << EOF
[Desktop Entry]
Name=Enhanced Video Stabilizer
Comment=Stabilize shaky videos with FFmpeg
Exec=python3 "$current_dir/stabilizer_gui.py"
Icon=video-x-generic
Terminal=false
Type=Application
Categories=AudioVideo;Video;
EOF
    
    chmod +x "$desktop_file"
    print_success "Desktop entry created at $desktop_file"
}

# Function to create launcher script
create_launcher() {
    print_status "Creating launcher script..."
    
    local launcher_file="./run_stabilizer.sh"
    local current_dir=$(pwd)
    
    cat > "$launcher_file" << 'EOF'
#!/bin/bash
# Enhanced Video Stabilizer Launcher

# Get the directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Change to script directory
cd "$SCRIPT_DIR"

# Check if Python GUI exists
if [ ! -f "stabilizer_gui.py" ]; then
    echo "Error: stabilizer_gui.py not found in $SCRIPT_DIR"
    exit 1
fi

# Launch the GUI
echo "Starting Enhanced Video Stabilizer..."
python3 stabilizer_gui.py

EOF
    
    chmod +x "$launcher_file"
    print_success "Launcher script created: $launcher_file"
}

# Function to verify installation
verify_installation() {
    print_status "Verifying installation..."
    
    local all_good=true
    
    # Check FFmpeg
    if command_exists ffmpeg; then
        local ffmpeg_version=$(ffmpeg -version 2>&1 | head -1)
        print_success "FFmpeg is installed: $ffmpeg_version"
    else
        print_error "FFmpeg is not installed or not in PATH"
        all_good=false
    fi
    
    # Check Python
    if command_exists python3; then
        local python_version=$(python3 --version)
        print_success "Python is installed: $python_version"
    else
        print_error "Python 3 is not installed"
        all_good=false
    fi
    
    # Check tkinter
    if python3 -c "import tkinter" 2>/dev/null; then
        print_success "tkinter is available"
    else
        print_error "tkinter is not available. Install python3-tk package."
        all_good=false
    fi
    
    # Check optional dependencies
    if python3 -c "import tkinterdnd2" 2>/dev/null; then
        print_success "tkinterdnd2 is available (drag & drop enabled)"
    else
        print_warning "tkinterdnd2 is not available (drag & drop disabled)"
    fi
    
    if python3 -c "import psutil" 2>/dev/null; then
        print_success "psutil is available (resource monitoring enabled)"
    else
        print_warning "psutil is not available (resource monitoring disabled)"
    fi
    
    # Check script files
    if [ -f "stabilizer_gui.py" ]; then
        print_success "GUI application found"
    else
        print_error "GUI application (stabilizer_gui.py) not found"
        all_good=false
    fi
    
    if [ -f "ffmpeg_stabilize_script.sh" ]; then
        print_success "FFmpeg script found"
    else
        print_error "FFmpeg script (ffmpeg_stabilize_script.sh) not found"
        all_good=false
    fi
    
    if $all_good; then
        print_success "✅ Installation verification completed successfully!"
        return 0
    else
        print_error "❌ Installation verification failed. Please fix the issues above."
        return 1
    fi
}

# Function to show usage instructions
show_usage() {
    echo ""
    echo "=================================================================="
    echo "🎉 Installation Complete!"
    echo "=================================================================="
    echo ""
    echo "You can now run the Enhanced Video Stabilizer in several ways:"
    echo ""
    echo "1. 🖱️  Double-click the launcher:"
    echo "   ./run_stabilizer.sh"
    echo ""
    echo "2. 🐍 Run directly with Python:"
    echo "   python3 stabilizer_gui.py"
    echo ""
    echo "3. 📱 Use from applications menu (Linux only)"
    echo ""
    echo "4. ⌨️  Command line (for advanced users):"
    echo "   ./ffmpeg_stabilize_script.sh input_video.mp4 [gpu_type] [smoothing]"
    echo ""
    echo "💡 Tips:"
    echo "   • Drag & drop video files into the application"
    echo "   • Supports batch processing of multiple videos"
    echo "   • Try different GPU acceleration: nvidia, amd, intel, or cpu"
    echo "   • Adjust smoothing value: 1-100 (higher = more stable, more crop)"
    echo ""
    echo "🔧 For issues, check the log output in the application."
    echo "=================================================================="
}

# Main installation process
main() {
    echo "Starting installation process..."
    echo ""
    
    # Check if FFmpeg is already installed
    if command_exists ffmpeg; then
        print_success "FFmpeg is already installed"
    else
        print_status "FFmpeg not found. Installing..."
        if ! install_ffmpeg; then
            print_error "FFmpeg installation failed. Please install manually."
            exit 1
        fi
        print_success "FFmpeg installed successfully!"
    fi
    
    echo ""
    
    # Install Python dependencies
    install_python_deps
    
    echo ""
    
    # Setup application
    setup_application
    
    echo ""
    
    # Verify installation
    if verify_installation; then
        echo ""
        show_usage
    else
        print_error "Installation verification failed!"
        exit 1
    fi
}

# Handle script arguments
case "${1:-}" in
    --help|-h)
        echo "Enhanced Video Stabilizer Installation Script"
        echo ""
        echo "Usage: ./install.sh [options]"
        echo ""
        echo "Options:"
        echo "  --help, -h     Show this help message"
        echo "  --verify       Only verify installation"
        echo ""
        exit 0
        ;;
    --verify)
        verify_installation
        exit $?
        ;;
    *)
        main
        ;;
esac