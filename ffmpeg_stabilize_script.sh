#!/bin/bash

# ==============================================================================
# SCRIPT: ffmpeg_stabilize.sh
# DESCRIPTION: A bash script to stabilize a shaky video using ffmpeg and the
#              vidstab filters in a two-pass process, with optional GPU
#              acceleration for the final encoding step. The script will skip
#              the first pass if the .trf analysis file already exists.
# AUTHOR: Gemini
# DATE: August 28, 2025
# USAGE: ./ffmpeg_stabilize.sh <input_video> [gpu_type]
# EXAMPLE: ./ffmpeg_stabilize.sh my_shaky_video.mov nvidia
# ==============================================================================

# ==============================================================================
#  1. INPUT VALIDATION AND VARIABLE SETUP
# ==============================================================================

# Check if an input file was provided as a command-line argument.
if [ -z "$1" ]; then
    echo "ERROR: No input file provided."
    echo "Usage: $0 <input_video_file> [gpu_type]"
    echo "Supported GPU types: 'nvidia', 'amd', 'intel', or 'cpu' for default."
    exit 1
fi

INPUT_FILE="$1"
GPU_TYPE=${2:-"cpu"} # Default to CPU if no GPU type is specified.
SMOOTHING_VALUE=${3:-"15"} # Default to 15 if no smoothing value is specified.

# Define the smoothing value. A higher value means more stabilization but
# can also cause more cropping (zooming in) on the video.

# Check if the input file exists.
if [ ! -f "$INPUT_FILE" ]; then
    echo "ERROR: Input file '$INPUT_FILE' not found."
    exit 1
fi

# Extract the filename without the extension to use for the output files.
# For example, "my_shaky_video.mov" becomes "my_shaky_video".
FILENAME=$(basename -- "$INPUT_FILE")
FILENAME_NO_EXT="${FILENAME%.*}"

# Define the output file names.
# The temporary file for stabilization data.
TRANSFORMS_FILE="${FILENAME_NO_EXT}_transforms.trf"

# Get a timestamp for the output file to avoid overwriting previous runs.
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
# The final stabilized video file with a timestamp.
OUTPUT_FILE="${FILENAME_NO_EXT}_${TIMESTAMP}_stabilized.mp4"

# ==============================================================================
#  2. FIRST PASS: DETECT SHAKINESS (CPU only)
# ==============================================================================

# Check if the temporary transforms file already exists.
if [ -f "$TRANSFORMS_FILE" ]; then
    echo "Existing analysis file '$TRANSFORMS_FILE' found. Skipping first pass."
else
    echo "Starting Pass 1: Detecting camera movement..."
    echo "  Input file: '$INPUT_FILE'"
    echo "  Creating analysis file: '$TRANSFORMS_FILE'"

    # Run the first ffmpeg command to analyze the video.
    # The `vidstabdetect` filter analyzes the motion and writes it to the `TRANSFORMS_FILE`.
    # `-f null -` tells ffmpeg to discard the video output, as we only need the analysis file.
    # We redirect stderr to stdout to see the progress and then filter out the noisy output.
    ffmpeg -i "$INPUT_FILE" -vf "vidstabdetect=result='$TRANSFORMS_FILE'" -f null - 2>&1 | \
        grep -v 'frame=' | \
        grep -v 'h264' | \
        grep -v 'vp9'

    # Check the exit status of the first ffmpeg command.
    if [ $? -ne 0 ]; then
        echo "ERROR: Pass 1 (vidstabdetect) failed. Check your ffmpeg installation and file permissions."
        exit 1
    fi
fi

# ==============================================================================
#  3. SECOND PASS: APPLY STABILIZATION WITH GPU ACCELERATION
# ==============================================================================

echo "Starting Pass 2: Applying stabilization..."
echo "  Analysis file: '$TRANSFORMS_FILE'"

# Define video and audio codecs based on the user's GPU type.
# Note: For GPU encoding to work, your ffmpeg must be compiled with the
#       appropriate hardware acceleration support (e.g., NVENC, VAAPI, AMF).
#       You also need the correct drivers installed on your system.
case "$GPU_TYPE" in
    nvidia)
        echo "  Using NVIDIA GPU acceleration (NVENC)."
        # h264_nvenc is NVIDIA's hardware encoder. It's much faster than libx264.
        VIDEO_ENCODER="h264_nvenc"
        # We also need to add a filter for the GPU to handle the stabilization output.
        # This copies the video frames to the GPU memory.
        VIDEO_FILTERS="vidstabtransform=input='$TRANSFORMS_FILE':smoothing=$SMOOTHING_VALUE,unsharp=5:5:0.8:3:3:0.4"
        # The '-preset' flag for h264_nvenc is a number from p1 (slowest) to p7 (fastest)
        # Using a simpler constant quality mode to avoid the 'two-pass' error.
        ENCODING_OPTIONS="-cq:v 23 -preset:v p5"
        ;;
    amd)
        echo "  Using AMD GPU acceleration (AMF)."
        # h264_amf is AMD's hardware encoder.
        VIDEO_ENCODER="h264_amf"
        # Video filters for AMD may require explicit format conversion to work correctly.
        VIDEO_FILTERS="vidstabtransform=input='$TRANSFORMS_FILE':smoothing=$SMOOTHING_VALUE,unsharp=5:5:0.8:3:3:0.4"
        ENCODING_OPTIONS="-quality balanced -vprofile main"
        ;;
    intel)
        echo "  Using Intel GPU acceleration (Quick Sync / VAAPI)."
        # h264_qsv or h264_vaapi are Intel's hardware encoders.
        # VAAPI is a common API for Linux and is often the best choice.
        VIDEO_ENCODER="h264_vaapi"
        # For Intel, we need to specify a hardware device and upload the frames to it.
        # Note: You may need to change `/dev/dri/renderD128` to the correct device path.
        FFMPEG_OPTIONS="-init_hw_device vaapi=myvaapi:/dev/dri/renderD128 -filter_hw_device myvaapi"
        VIDEO_FILTERS="vidstabtransform=input='$TRANSFORMS_FILE':smoothing=$SMOOTHING_VALUE,unsharp=5:5:0.8:3:3:0.4,format=nv12|vaapi,hwupload"
        ENCODING_OPTIONS="-quality balanced"
        ;;
    cpu)
        echo "  Using CPU encoding (libx264)."
        # libx264 is the standard CPU-based encoder.
        VIDEO_ENCODER="libx264"
        VIDEO_FILTERS="vidstabtransform=input='$TRANSFORMS_FILE':smoothing=$SMOOTHING_VALUE,unsharp=5:5:0.8:3:3:0.4"
        ENCODING_OPTIONS="-preset slow -crf 23"
        ;;
    *)
        echo "ERROR: Unsupported GPU type '$GPU_TYPE'."
        echo "Supported GPU types: 'nvidia', 'amd', 'intel', or 'cpu'."
        exit 1
esac

echo "  Output file: '$OUTPUT_FILE'"

# The main ffmpeg command for the second pass.
ffmpeg -i "$INPUT_FILE" \
    ${FFMPEG_OPTIONS:-} \
    -vf "$VIDEO_FILTERS" \
    -c:v "$VIDEO_ENCODER" \
    $ENCODING_OPTIONS \
    -c:a copy "$OUTPUT_FILE"

# Check the exit status of the second ffmpeg command.
if [ $? -ne 0 ]; then
    echo "ERROR: Pass 2 (vidstabtransform) failed."
    exit 1
fi

# ==============================================================================
#  4. CLEANUP AND SUCCESS MESSAGE
# ==============================================================================

# Note: The temporary transforms file is NOT removed automatically so you can
#       re-run the script with different smoothing values without re-analyzing.
echo "Temporary analysis file '$TRANSFORMS_FILE' has been kept for further tuning."

echo "=============================================================================="
echo "Stabilization complete!"
echo "Your new stabilized video is at: '$OUTPUT_FILE'"
echo "=============================================================================="
