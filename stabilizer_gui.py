import tkinter as tk
from tkinter import filedialog, ttk, messagebox
import subprocess
import threading
import os
import sys
import time
import re
from pathlib import Path
try:
    from tkinterdnd2 import DND_FILES, TkinterDnD
    HAS_DND = True
except ImportError:
    HAS_DND = False
    print("TkinterDnD2 not available - drag & drop will not work. Install with: pip install tkinterdnd2")

class VideoStabilizerGUI:
    def __init__(self, master):
        self.master = master
        master.title("FFmpeg Video Stabilizer - Enhanced Edition")
        master.geometry("800x600")

        # Initialize variables
        self.video_files = []  # List for batch processing
        self.current_process = None
        self.is_processing = False
        
        # Basic settings
        self.smoothing_var = tk.StringVar(value="15")
        self.gpu_var = tk.StringVar(value="cpu")
        
        # Advanced settings
        self.stepsize_var = tk.StringVar(value="6")
        self.accuracy_var = tk.StringVar(value="15")
        self.shake_var = tk.StringVar(value="10")
        self.zoom_var = tk.StringVar(value="0")
        self.interpolate_var = tk.StringVar(value="linear")
        
        # Output settings
        self.output_format_var = tk.StringVar(value="mp4")
        self.quality_var = tk.StringVar(value="23")
        self.preset_var = tk.StringVar(value="medium")

        # Find script path intelligently
        self.script_path = self.find_script_path()

        # ==================================
        #  UI Elements (All UI must be created before any logic that might
        #                call a function that uses it)
        # ==================================
        main_frame = ttk.Frame(master, padding="20")
        main_frame.pack(fill=tk.BOTH, expand=True)

        # File selection section with batch support
        file_frame = ttk.LabelFrame(main_frame, text="📁 Video Files (Drag & Drop or Browse)", padding="10")
        file_frame.pack(fill=tk.X, pady=(0, 10))
        
        # File list box
        self.file_listbox = tk.Listbox(file_frame, height=4, selectmode=tk.EXTENDED)
        self.file_listbox.pack(fill=tk.X, pady=(0, 5))
        
        # File management buttons
        file_buttons_frame = ttk.Frame(file_frame)
        file_buttons_frame.pack(fill=tk.X)
        
        self.browse_button = ttk.Button(file_buttons_frame, text="📂 Add Files", command=self.browse_file)
        self.browse_button.pack(side=tk.LEFT, padx=(0, 5))
        
        ttk.Button(file_buttons_frame, text="🗑️ Remove", command=self.remove_selected_files).pack(side=tk.LEFT, padx=(0, 5))
        ttk.Button(file_buttons_frame, text="🧹 Clear All", command=self.clear_all_files).pack(side=tk.LEFT)
        
        # Tip label
        if HAS_DND:
            tip_text = "💡 Tip: Drag & drop video files here or use the Add Files button"
        else:
            tip_text = "💡 Tip: Use Add Files button (drag & drop not available - install tkinterdnd2)"
        ttk.Label(file_frame, text=tip_text, foreground="gray", font=("Arial", 9, "italic")).pack(pady=(5, 0))
        
        # Enable drag and drop if available
        if HAS_DND:
            file_frame.drop_target_register(DND_FILES)
            file_frame.dnd_bind('<<Drop>>', self.on_drop)

        # Settings section
        settings_frame = ttk.LabelFrame(main_frame, text="2. Stabilization Settings", padding="10")
        settings_frame.pack(fill=tk.X, pady=(0, 10))
        
        # Smoothing value
        smoothing_label = ttk.Label(settings_frame, text="Smoothing Value:")
        smoothing_label.pack(side=tk.LEFT, padx=(0, 5))
        self.smoothing_entry = ttk.Entry(settings_frame, textvariable=self.smoothing_var, width=5)
        self.smoothing_entry.pack(side=tk.LEFT)
        
        # GPU selection dropdown
        gpu_label = ttk.Label(settings_frame, text="  GPU Type:")
        gpu_label.pack(side=tk.LEFT, padx=(10, 5))
        gpu_options = ["cpu", "nvidia", "amd", "intel"]
        self.gpu_menu = ttk.Combobox(settings_frame, textvariable=self.gpu_var, values=gpu_options, state="readonly", width=8)
        self.gpu_menu.pack(side=tk.LEFT)
        
        # Output format
        format_label = ttk.Label(settings_frame, text="  Output Format:")
        format_label.pack(side=tk.LEFT, padx=(10, 5))
        format_options = ["mp4", "mov", "avi", "mkv"]
        self.format_menu = ttk.Combobox(settings_frame, textvariable=self.output_format_var, values=format_options, state="readonly", width=8)
        self.format_menu.pack(side=tk.LEFT)
        
        # Progress section
        progress_frame = ttk.LabelFrame(main_frame, text="📊 Progress", padding="10")
        progress_frame.pack(fill=tk.X, pady=(0, 10))
        
        # Overall progress
        ttk.Label(progress_frame, text="Overall Progress:").pack(anchor=tk.W)
        self.overall_progress = ttk.Progressbar(progress_frame, mode='determinate')
        self.overall_progress.pack(fill=tk.X, pady=(2, 5))
        
        # Current file progress  
        ttk.Label(progress_frame, text="Current File:").pack(anchor=tk.W)
        self.current_progress = ttk.Progressbar(progress_frame, mode='determinate')
        self.current_progress.pack(fill=tk.X, pady=(2, 5))
        
        self.progress_label = ttk.Label(progress_frame, text="Ready to process videos")
        self.progress_label.pack(anchor=tk.W)
        
        # Control buttons
        button_frame = ttk.Frame(main_frame)
        button_frame.pack(fill=tk.X, pady=(0, 10))
        
        self.stabilize_button = ttk.Button(button_frame, text="🚀 Start Stabilization", command=self.run_stabilizer)
        self.stabilize_button.pack(side=tk.LEFT, padx=(0, 10))
        
        self.stop_button = ttk.Button(button_frame, text="⏹️ Stop", command=self.stop_processing, state=tk.DISABLED)
        self.stop_button.pack(side=tk.LEFT)

        # Log and status section
        log_frame = ttk.LabelFrame(main_frame, text="Log Output", padding="10")
        log_frame.pack(fill=tk.BOTH, expand=True, pady=(0, 10))
        
        self.log_text = tk.Text(log_frame, wrap=tk.WORD, height=15, width=60, state='disabled')
        self.log_text.pack(fill=tk.BOTH, expand=True)
        
        # Status bar
        self.status_bar = ttk.Label(master, text="Ready.", relief=tk.SUNKEN, anchor=tk.W)
        self.status_bar.pack(side=tk.BOTTOM, fill=tk.X)
        
        # ==================================
        #  Initial Script Check (Now that all UI is created)
        # ==================================
        if not self.script_path or not os.path.exists(self.script_path) or not os.access(self.script_path, os.X_OK):
            self.show_error("The 'ffmpeg_stabilize_script' was not found or is not executable. "
                            "Please ensure it is in the same directory and has executable permissions (chmod +x).")
            # If the script is not found/executable, we disable the main button
            self.stabilize_button.config(state=tk.DISABLED)
            
    def find_script_path(self):
        """Intelligently find the stabilization script"""
        possible_names = [
            "ffmpeg_stabilize_script.sh",
            "ffmpeg_stabilize.sh", 
            "stabilize.sh"
        ]
        
        possible_locations = [
            os.path.dirname(os.path.abspath(__file__)),  # Same directory as GUI
            os.getcwd(),  # Current working directory
            os.path.expanduser("~/bin"),  # User's bin directory
            "/usr/local/bin",  # System bin
        ]
        
        for location in possible_locations:
            for name in possible_names:
                path = os.path.join(location, name)
                if os.path.exists(path) and os.access(path, os.X_OK):
                    return path
                    
        return None

    def browse_file(self):
        """Opens a file dialog to select video files."""
        file_paths = filedialog.askopenfilenames(
            title="Select video files", 
            filetypes=[
                ("Video files", "*.mp4 *.mov *.avi *.mkv *.wmv *.flv *.webm *.m4v"), 
                ("All files", "*.*")
            ]
        )
        if file_paths:
            added_files = 0
            for file_path in file_paths:
                if file_path not in [f["path"] for f in self.video_files]:
                    self.video_files.append({
                        "path": file_path,
                        "status": "Ready", 
                        "size": self.get_file_size(file_path)
                    })
                    added_files += 1
            
            if added_files > 0:
                self.update_file_list()
                self.update_status(f"Added {added_files} video file(s). Ready to stabilize.")
            else:
                self.update_status("Files already in list.")
                
    def get_file_size(self, file_path):
        """Get human-readable file size"""
        try:
            size = os.path.getsize(file_path)
            for unit in ['B', 'KB', 'MB', 'GB']:
                if size < 1024.0:
                    return f"{size:.1f} {unit}"
                size /= 1024.0
            return f"{size:.1f} TB"
        except:
            return "Unknown"
            
    def update_file_list(self):
        """Update the display of selected files"""
        # Clear and repopulate the file listbox if it exists
        if hasattr(self, 'file_listbox'):
            self.file_listbox.delete(0, tk.END)
            for i, file_info in enumerate(self.video_files):
                filename = os.path.basename(file_info["path"])
                status = file_info["status"]
                size = file_info["size"]
                display_text = f"[{status}] {filename} ({size})"
                self.file_listbox.insert(tk.END, display_text)
                
                # Color code by status
                if status == "Completed":
                    self.file_listbox.itemconfig(i, foreground="green")
                elif status == "Failed":
                    self.file_listbox.itemconfig(i, foreground="red")
                elif status == "Processing":
                    self.file_listbox.itemconfig(i, foreground="blue")
                    
    def remove_selected_files(self):
        """Remove selected files from the list"""
        if hasattr(self, 'file_listbox'):
            selected_indices = self.file_listbox.curselection()
            if selected_indices:
                # Remove in reverse order to maintain indices
                for i in reversed(selected_indices):
                    if i < len(self.video_files):
                        del self.video_files[i]
                self.update_file_list()
                self.update_status(f"Removed {len(selected_indices)} file(s)")
                
    def clear_all_files(self):
        """Clear all files from the list"""
        self.video_files.clear()
        self.update_file_list()
        self.update_status("Cleared all files")
        
    def on_drop(self, event):
        """Handle drag and drop files"""
        try:
            files = self.master.tk.splitlist(event.data)
            video_extensions = {'.mp4', '.mov', '.avi', '.mkv', '.wmv', '.flv', '.webm', '.m4v'}
            
            added_files = 0
            for file_path in files:
                if os.path.isfile(file_path):
                    _, ext = os.path.splitext(file_path.lower())
                    if ext in video_extensions:
                        if file_path not in [f["path"] for f in self.video_files]:
                            self.video_files.append({
                                "path": file_path,
                                "status": "Ready",
                                "size": self.get_file_size(file_path)
                            })
                            added_files += 1
                            
            if added_files > 0:
                self.update_file_list()
                self.update_status(f"Added {added_files} video file(s) via drag & drop")
            else:
                self.update_status("No valid video files found in drop")
        except Exception as e:
            self.update_status(f"Error processing dropped files: {str(e)}")
        
    def stop_processing(self):
        """Stop the current processing"""
        self.is_processing = False
        self.update_status("Stopping processing...")
            
    def run_stabilizer(self):
        """Runs the bash script in a separate thread."""
        if not self.video_files:
            self.show_error("Please select video files first.")
            return
            
        if not self.script_path:
            self.show_error("FFmpeg stabilization script not found.")
            return
            
        # Start batch processing
        self.is_processing = True
        self.set_ui_state(False)
        self.clear_log()
        self.update_status("Starting batch stabilization...")
        
        # Run the batch processing in a new thread
        self.process_thread = threading.Thread(target=self.process_all_files)
        self.process_thread.daemon = True
        self.process_thread.start()
        
    def process_all_files(self):
        """Process all video files in the batch"""
        total_files = len(self.video_files)
        
        for i, file_info in enumerate(self.video_files):
            if not self.is_processing:
                break
                
            # Update file status
            file_info["status"] = "Processing"
            self.master.after(0, self.update_file_list)
            
            # Update progress
            progress = (i / total_files) * 100
            self.update_progress(progress, f"Processing file {i+1}/{total_files}")
            
            # Process the file
            success = self.execute_script(file_info["path"])
            
            # Update status
            file_info["status"] = "Completed" if success else "Failed"
            self.master.after(0, self.update_file_list)
            
        # Final update
        final_status = "All files processed!" if self.is_processing else "Processing stopped by user"
        self.master.after(0, lambda: self.update_status(final_status))
        self.is_processing = False
        self.master.after(0, lambda: self.set_ui_state(True))
        
    def update_progress(self, percent, message=""):
        """Update progress bar and message"""
        if hasattr(self, 'overall_progress'):
            self.master.after(0, lambda: self.overall_progress.config(value=percent))
        if hasattr(self, 'progress_label') and message:
            self.master.after(0, lambda: self.progress_label.config(text=message))
        if message:
            self.master.after(0, lambda: self.update_status(message))

    def execute_script(self, video_path):
        """Executes the bash script and updates the log."""
        try:
            # Get current settings
            gpu_type = self.gpu_var.get()
            smoothing_value = self.smoothing_var.get()
            
            # Build the command with all parameters
            command = ["/bin/bash", self.script_path, video_path, gpu_type, smoothing_value]
            
            # Start the subprocess
            process = subprocess.Popen(
                command, 
                stdout=subprocess.PIPE, 
                stderr=subprocess.STDOUT, 
                text=True, 
                bufsize=1
            )
            
            # Read and display the output in real-time
            for line in iter(process.stdout.readline, ''):
                if not self.is_processing:  # Check if user stopped processing
                    process.terminate()
                    return False
                    
                # Parse FFmpeg output for better progress tracking
                self.parse_ffmpeg_output(line.strip())
                
                # Log output
                self.master.after(0, lambda l=line: self.log_message(l.strip()))
            
            process.stdout.close()
            return_code = process.wait()

            success = return_code == 0
            if success:
                self.master.after(0, lambda: self.update_status("File stabilization complete!", color="green"))
            else:
                self.master.after(0, lambda: self.update_status("File stabilization failed!", color="red"))
                
            return success

        except Exception as e:
            self.master.after(0, lambda: self.show_error(f"An unexpected error occurred: {e}"))
            return False
            
    def parse_ffmpeg_output(self, output):
        """Parse FFmpeg output for progress information"""
        # Look for frame progress indicators
        if "frame=" in output:
            # Extract frame information for progress tracking
            frame_match = re.search(r'frame=\s*(\d+)', output)
            if frame_match:
                frame_num = int(frame_match.group(1))
                # This gives a rough progress indication
                # In a real implementation, you'd want to get total frames first
                
        # Look for pass indicators
        if "Pass 1:" in output:
            self.master.after(0, lambda: self.update_status("Pass 1: Analyzing motion..."))
        elif "Pass 2:" in output:
            self.master.after(0, lambda: self.update_status("Pass 2: Applying stabilization..."))
            
    def log_message(self, message):
        """Add message to log safely from any thread"""
        if message.strip():  # Only log non-empty messages
            self.log_text.configure(state='normal')
            self.log_text.insert(tk.END, message + "\n")
            self.log_text.see(tk.END)
            self.log_text.configure(state='disabled')
            
    def update_status(self, message, color="black"):
        """Updates the status bar message and color."""
        # This check prevents the AttributeError during the __init__ call
        if hasattr(self, 'status_bar'):
            self.status_bar.config(text=message, foreground=color)

    def show_error(self, message):
        """Displays an error message in the status bar and log."""
        self.update_status(f"Error: {message}", color="red")
        self.log_text.configure(state='normal')
        self.log_text.insert(tk.END, f"\n{message}\n")
        self.log_text.configure(state='disabled')
        
    def clear_log(self):
        """Clears the log text area."""
        self.log_text.configure(state='normal')
        self.log_text.delete(1.0, tk.END)
        self.log_text.configure(state='disabled')

    def set_ui_state(self, enabled):
        """Enables or disables UI elements during processing."""
        state = tk.NORMAL if enabled else tk.DISABLED
        readonly_state = "readonly" if enabled else tk.DISABLED
        
        # File management
        if hasattr(self, 'browse_button'):
            self.browse_button.config(state=state)
        if hasattr(self, 'file_listbox'):
            self.file_listbox.config(state=state)
            
        # Main controls
        if hasattr(self, 'stabilize_button'):
            self.stabilize_button.config(state=state)
        if hasattr(self, 'stop_button'):
            self.stop_button.config(state=tk.NORMAL if not enabled else tk.DISABLED)
            
        # Settings
        if hasattr(self, 'smoothing_entry'):
            self.smoothing_entry.config(state=state)
        if hasattr(self, 'gpu_menu'):
            self.gpu_menu.config(state=readonly_state)
        if hasattr(self, 'format_menu'):
            self.format_menu.config(state=readonly_state)


# ==================================
#  Run the application
# ==================================
def main():
    """Main application entry point"""
    try:
        if HAS_DND:
            root = TkinterDnD.Tk()
        else:
            root = tk.Tk()
    except Exception as e:
        # Fallback to regular tkinter if TkinterDnD fails
        root = tk.Tk()
        print(f"TkinterDnD initialization failed: {e}")
        
    app = VideoStabilizerGUI(root)
    
    # Center window on screen
    root.update_idletasks()
    x = (root.winfo_screenwidth() // 2) - (400)
    y = (root.winfo_screenheight() // 2) - (300)
    root.geometry(f"800x600+{x}+{y}")
    
    # Handle window closing gracefully
    def on_closing():
        if app.is_processing:
            if tk.messagebox.askokcancel("Quit", "Processing is in progress. Stop and quit?"):
                app.is_processing = False
                root.destroy()
        else:
            root.destroy()
    
    root.protocol("WM_DELETE_WINDOW", on_closing)
    
    try:
        root.mainloop()
    except KeyboardInterrupt:
        print("\nApplication interrupted by user")
        app.is_processing = False
        root.destroy()

if __name__ == "__main__":
    main()
