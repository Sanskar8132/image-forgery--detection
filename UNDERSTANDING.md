# Image Manipulation Detection System - Complete Project Understanding

## 📋 Table of Contents
1. [Project Overview](#project-overview)
2. [Core Concept & Purpose](#core-concept--purpose)
3. [System Architecture](#system-architecture)
4. [File-by-File Breakdown](#file-by-file-breakdown)
5. [Forensic Detection Methods](#forensic-detection-methods)
6. [How to Run](#how-to-run)

---

## 🎯 Project Overview

### What is Image Manipulation Detection?
The **Image Manipulation (Forgery) Detection System** is a digital forensics tool designed to detect various types of tampering, manipulation, and forgery in digital images. It uses advanced image processing and machine learning techniques to identify evidence that an image has been altered or manipulated.

### Real-World Applications
- **Digital Forensics**: Investigating whether images used as evidence have been tampered with
- **Social Media Verification**: Detecting doctored images shared on platforms
- **Insurance Claims**: Validating authenticity of images submitted for claims
- **News Authentication**: Verifying if images used in news articles are genuine
- **Intellectual Property Protection**: Detecting unauthorized modifications of copyrighted images

### Problem Statement
With the availability of sophisticated image editing software (Photoshop, GIMP, etc.), it's increasingly difficult to distinguish between original and forged images by visual inspection alone. This tool aims to provide **scientific, objective methods** to detect these manipulations through digital forensics techniques.

---

## 🔍 Core Concept & Purpose

### The Challenge
1. **Copy-Move Forgery**: A region from the image is copied and pasted elsewhere in the same image
2. **Double JPEG Compression**: An image is saved twice in JPEG format, leaving artifacts
3. **Metadata Manipulation**: EXIF data can be altered to hide camera/timestamp information
4. **Noise Inconsistency**: Original and forged regions have different noise characteristics
5. **CFA Artifacts**: Color Filter Array artifacts differ between original and manipulated areas
6. **Error-Level Analysis**: Compression artifacts at different quality levels expose edits
7. **Steganography**: Hidden data embedded within images

### The Solution
This system implements multiple independent forensic techniques that can work together or separately to:
- Identify suspicious regions in images
- Detect compression patterns and artifacts
- Extract and analyze metadata
- Perform statistical noise analysis
- Display visual evidence of manipulation

---

## 🏗️ System Architecture

```
Image Manipulation Detection System
│
├── GUI Interface (GUI.py)
│   ├── File Upload & Display
│   ├── Multiple Detection Algorithm Buttons
│   ├── Progress Tracking
│   └── Result Visualization
│
├── Core Detection Modules
│   ├── Copy-Move Detection (ForgeryDetection.py)
│   ├── Double JPEG Compression (double_jpeg_compression.py)
│   ├── Noise Variance Analysis (noise_variance.py)
│   ├── CFA Artifact Detection (copy_move_cfa.py)
│   ├── Error-Level Analysis (GUI.py - ela_analysis function)
│   ├── Image Extraction (GUI.py - image_decode function)
│   └── String/Hex Analysis (GUI.py - string_analysis function)
│
├── Utility Scripts (Not actively used but available)
│   ├── hex.py (Hex viewer standalone)
│   ├── encode_image.py (Image encryption example)
│   ├── encode_text_hex.py (Text embedding example)
│   └── main.py (Command-line interface)
│
└── Dependencies
    ├── OpenCV (cv2) - Image processing
    ├── PIL/Pillow - Image manipulation
    ├── NumPy - Numerical computations
    ├── SciPy - Signal processing
    ├── Scikit-learn - Machine learning (DBSCAN, KMeans)
    ├── Matplotlib - Visualization
    └── Tkinter - GUI framework
```

---

## 📁 File-by-File Breakdown

### 1. **GUI.py** - Main User Interface
**Purpose**: Provides the interactive graphical interface for the entire system

**Key Components**:

#### Functions (Detection Methods):
- **`browseFile()`**: Opens file dialog to select image
  - Accepts: .jpeg, .png, .jpg files
  - Displays image in left panel (400x400 px)
  - Resets progress bar and output panel

- **`copy_move_forgery()`**: Detects copy-move forgeries
  - Uses SIFT (Scale-Invariant Feature Transform) algorithm
  - Applies DBSCAN clustering to find duplicate regions
  - Draws green lines connecting suspicious matched keypoints
  - Returns "ORIGINAL IMAGE" or "Image Forged" verdict

- **`metadata_analysis()`**: Extracts EXIF data
  - Reads image metadata (camera model, GPS, timestamp, etc.)
  - Saves to "Metadata_analysis.txt"
  - Detects if metadata has been stripped or modified
  - Opens the metadata file automatically

- **`noise_variance_inconsistency()`**: Statistical noise analysis
  - Divides image into 32x32 blocks
  - Calculates noise variance in each block
  - Uses KMeans clustering with k=2
  - If variance clusters differ significantly (> 0.4), detects manipulation
  - Rationale: Original photos have uniform noise; forged regions have different noise

- **`cfa_artifact()`**: Detects Color Filter Array artifacts
  - Analyzes block-based characteristics
  - Compares similar regions using clustering
  - Identifies regions that don't match expected CFA patterns
  - Returns count of suspicious artifacts

- **`ela_analysis()`**: Error-Level Analysis
  - Saves image at 90% JPEG quality as temporary file
  - Compares original and recompressed image pixel-by-pixel
  - Scales differences by factor of 10 for visibility
  - Edited regions show higher error levels (brighter areas)
  - Displays result using PIL

- **`jpeg_Compression()`**: Double JPEG compression detection
  - Analyzes DCT (Discrete Cosine Transform) coefficients
  - Detects telltale artifacts of multiple JPEG compressions
  - Returns True if double-compressed, False if single-compressed

- **`image_decode()`**: Image Extraction/Steganography Decoding
  - Extracts hidden data from images using MSB (Most Significant Bit) analysis
  - Creates two output images from MSBs and LSBs (Least Significant Bits)
  - Useful for revealing embedded or hidden information
  - Saves output to "output.png"

- **`string_analysis()`**: Hex/String Analysis
  - Reads image file as binary
  - Displays hex dump in readable table format
  - Shows ASCII representation of bytes
  - Saves to "hex_viewer.txt"
  - Useful for finding embedded text or signatures

#### GUI Layout:
- **Title**: "IMAGE FORGERY DETECTOR" (centered, large font)
- **Left Panel**: Input image display (400x400)
- **Center Panel**: Middle indicator image
- **Right Panel**: Analysis result display (400x400)
- **File Label**: Shows selected file path
- **Progress Bar**: Visual feedback (0-100%)
- **Buttons**:
  - Upload Image
  - Compression-Detection
  - Metadata-Analysis
  - CFA-artifact detection
  - noise-inconsistency
  - Copy-Move
  - Error-Level Analysis
  - Image-Extraction
  - String Extraction
  - Exit program

**Global Variables**:
- `IMG_WIDTH, IMG_HEIGHT = 400`: Image display dimensions
- `uploaded_image = None`: Stores path of selected image
- `opt, args`: Copy-move detection parameters

---

### 2. **ForgeryDetection.py** - Copy-Move Forgery Detection Engine
**Purpose**: Implements the SIFT-based copy-move forgery detection algorithm

**Key Algorithm Details**:

#### Class: `Detect`
```python
def __init__(self, input):
    - Loads image from file path
```

**Methods**:

- **`siftDetector()`**: Extracts SIFT Features
  - SIFT = Scale-Invariant Feature Transform
  - Detects distinctive keypoints that are invariant to scaling, rotation, and translation
  - Returns: `key_points` (coordinates of features) and `descriptors` (feature descriptions)
  - Why SIFT? Copy-moved regions have identical SIFT features

- **`showSiftFeatures()`**: Visualization helper
  - Draws red circles on detected keypoints
  - Useful for debugging and understanding algorithm

- **`locateForgery(eps=40, min_sample=2)`**: Clustering & Detection
  - **DBSCAN Clustering**: Groups similar descriptors together
    - `eps`: Maximum distance between descriptors in a cluster (default: 40)
    - `min_samples`: Minimum descriptors per cluster (default: 2)
  - **Logic**:
    - If a descriptor is found multiple times in the same image, it indicates a copy-moved region
    - DBSCAN identifies clusters of matching features
    - Multiple points clustering at different image locations = forgery detected
  - **Output**:
    - Draws green lines connecting suspected duplicate keypoints
    - Returns modified image with green lines or None if no forgery found
  - **Why it Works**: Copy-moved regions have identical features; original regions don't repeat

**Parameters** (Tunable):
- `eps`: Smaller value = stricter matching (fewer false positives, may miss real forgeries)
- `min_sample`: Higher value = requires more matches (reduces false positives)

---

### 3. **double_jpeg_compression.py** - JPEG Compression Detection
**Purpose**: Detects if an image has been saved multiple times in JPEG format

**Technical Background**:
- JPEG compression uses DCT (Discrete Cosine Transform)
- When an image is compressed multiple times, artifacts accumulate
- Double compression leaves distinctive patterns in DCT coefficient histograms

**How It Works**:

1. **Image Preparation**:
   - Reads image via OpenCV
   - Pads image dimensions to multiples of 8 (JPEG block size)

2. **DCT Transform**:
   - Converts image to YCrCb color space
   - Extracts Y (luminance) channel
   - Reshapes into 8×8 blocks (standard JPEG block size)
   - Applies Discrete Cosine Transform to each block
   - Centers the DCT coefficients

3. **Histogram Analysis**:
   - For each DCT coefficient position (8×8 = 64 positions):
     - Creates histogram of coefficient values across all blocks
     - Performs FFT (Fast Fourier Transform) on histogram
     - Detects peaks in the FFT output

4. **Detection Logic**:
   - Single JPEG compression: Smooth histogram (few peaks)
   - Double JPEG compression: Periodic peaks in histogram (characteristic pattern)
   - Counts peaks above threshold (0.5)
   - **Result**: Returns `True` if peak_count >= 20, else `False`

**Why It Works**:
- First compression: Creates random DCT coefficient distribution
- Second compression: Forces coefficients to quantization multiples, creating peaks
- These peaks are telltale signs of double compression

**Parameters**:
- `firstq = 30`: First quantization quality
- `secondq = 40`: Second quantization quality  
- `thres = 0.5`: Peak detection threshold

---

### 4. **noise_variance.py** - Noise Inconsistency Detection
**Purpose**: Detects image regions with inconsistent noise patterns

**Scientific Principle**:
- Original photos have consistent noise characteristics across the entire image (from the camera sensor)
- Forged regions (copied from elsewhere) or newly added regions have different noise levels
- Statistical variance analysis can reveal these inconsistencies

**Algorithm**:

1. **Block Division**:
   - Divides image into 32×32 pixel blocks
   - Converts to grayscale for analysis

2. **Noise Estimation** (for each block):
   - Applies Laplacian filter (derivative-based edge detection):
     ```
     [1, -2, 1]
     [-2, 4, -2]
     [1, -2, 1]
     ```
   - Calculates sigma (noise standard deviation):
     ```
     sigma = sum(|convolved_values|) * sqrt(0.5π) / (6 * width * height)
     ```
   - This formula estimates local noise level

3. **Clustering**:
   - Applies KMeans clustering with k=2
   - Groups blocks into 2 noise level categories
   - Calculates cluster centers: `center1`, `center2`

4. **Decision**:
   - If difference between cluster centers > 0.4: **Forgery detected** (True)
   - Else: **Original image** (False)

**Why It Works**:
- Original images: All blocks have similar noise (one cluster)
- Forged images: Forged region + original region have different noise (two distinct clusters)
- Threshold of 0.4 distinguishes between natural variation and genuine manipulation

---

### 5. **copy_move_cfa.py** - CFA Artifact Detection
**Purpose**: Detects Color Filter Array (CFA) artifacts left by digital cameras

**Technical Background**:
- Digital cameras use CFA (Bayer filter): Each pixel captures only one color (R, G, or B)
- Missing color channels are interpolated
- Forged regions don't have proper CFA patterns

**Key Functions**:

- **`Dist(p1, p2)`**: Euclidean distance between two points

- **`intersectarea(p1, p2, size)`**: Calculates intersection area of two blocks

- **`Hausdorff_distance(clust1, clust2, forward, dir)`**: 
  - Measures dissimilarity between two clusters
  - Used to match similar regions

- **`getparts(image, block_len, opt)`**:
  - Converts image to grayscale
  - Applies multiple blur filters to remove details
  - Reduces color palette (quantization)
  - Extracts 15×15 blocks and their coordinates
  - Returns sorted list of block features

- **`similarparts(imagparts, opt)`**:
  - Finds blocks with similar color properties
  - Compares pixel values using color deviation threshold
  - Returns duplicate or near-duplicate blocks

- **`clusterparts(parts, block_len, opt)`**:
  - Groups related blocks into spatial clusters
  - Filters out small or isolated clusters
  - Keeps only clusters with matching "twin" clusters
  - Returns list of suspected copy-move clusters

- **`marksimilar(image, clust, size, opt)`**:
  - Visually marks detected regions
  - Overlays semi-transparent cyan on suspicious blocks
  - Draws magenta rectangles around clusters

- **`detect(path, opt, args)`**:
  - Main entry point
  - Orchestrates the detection pipeline
  - Returns count of detected identical regions

**Parameters**:
- `--imauto`: Auto-search mode (default: 1)
- `--imblev`: Blur level (default: 8)
- `--impalred`: Palette reduction (default: 15)
- `--rgsim`: Region similarity threshold (default: 5)
- `--rgsize`: Region size threshold (default: 1.5)
- `--blsim`: Block similarity (default: 200)
- `--blcoldev`: Color deviation (default: 0.2)
- `--blint`: Block intersection (default: 0.2)

---

### 6. **main.py** - Command-Line Interface
**Purpose**: Alternative CLI for running detections without GUI

**What It Does**:
- Accepts image filename as command-line argument
- Runs all detection methods sequentially
- Outputs results to terminal
- Displays detected forgeries in OpenCV windows

**Usage**:
```bash
python main.py image.jpg [eps] [min_samples]
```

**Parameters**:
- `image.jpg`: Required - image file in input/ directory
- `eps`: Optional - DBSCAN epsilon parameter (default: 60)
- `min_samples`: Optional - DBSCAN min samples (default: 2)

**Flow**:
1. Double JPEG compression detection
2. Metadata analysis (prints EXIF data)
3. Noise variance inconsistency detection
4. Copy-move forgery detection with visualization
5. Prompts user to save results (press 's') or exit (press 'q')

**Advantages over GUI**:
- Simple terminal-based workflow
- Good for batch processing scripts
- Useful for debugging individual algorithms

---

### 7. **hex.py** - Hex Viewer Utility (Standalone)
**Purpose**: Displays binary file content in hexadecimal format

**What It Does**:
- Reads image file as binary data
- Converts to hexadecimal representation
- Displays in a GUI table with 3 columns:
  - **Bytes**: Starting byte offset
  - **8-bit**: Hex representation of 16 bytes
  - **string**: ASCII representation of bytes

**Use Cases**:
- Analyzing file structure
- Finding embedded metadata
- Detecting file corruption
- Verifying file signatures/magic numbers

**Note**: This is a standalone utility, not actively called by GUI or main

---

### 8. **encode_image.py** - Image Encryption/Encoding
**Purpose**: Demonstrates image steganography using bit-plane separation

**What It Does**:
1. Reads two images (1.jpg and 2.jpg)
2. For each pixel in both images:
   - Extracts 4 Most Significant Bits (MSBs) from image 1
   - Extracts 4 MSBs from image 2
   - Combines into single 8-bit value
3. Creates encrypted image with combined data
4. Saves as "3.png"

**Concept**:
- MSBs contain main image data (visible)
- LSBs (Least Significant Bits) contain noise
- Can hide information in LSBs without visible change

**Security Note**: This is very basic encryption, not cryptographically secure

---

### 9. **encode_text_hex.py** - Text Embedding
**Purpose**: Demonstrates steganography by embedding text in image files

**What It Does**:
- Opens binary image file in append mode
- Encodes text message as UTF-8 bytes
- Appends to image file
- File now contains both image data and hidden text

**Example**:
```python
message = "iss baar Paper presentation bhi karna hai"
# Appends this message to the end of temp.jpg
```

**Extraction**: Can be extracted by reading beyond the image data

**Limitations**: 
- Text is at end of file, not hidden within image
- Easily detectable by file size or hex analysis
- Not true steganography

---

## 🔬 Forensic Detection Methods

### Method 1: Copy-Move Forgery Detection ✓
**Algorithm**: SIFT + DBSCAN Clustering
**Detects**: When a region is copied and pasted elsewhere in the same image
**Accuracy**: High for significant copy-moves, lower for small regions
**False Positive Rate**: Low with proper parameter tuning

### Method 2: Double JPEG Compression ✓
**Algorithm**: DCT Coefficient Histogram Analysis
**Detects**: Images saved multiple times in JPEG format
**Indicator**: Periodic peaks in DCT coefficient distributions
**Why It Matters**: Compressed images often edited and re-saved

### Method 3: Metadata Analysis ✓
**Data Extracted**: EXIF tags including:
- Camera make/model
- GPS coordinates
- Timestamp
- ISO, aperture, shutter speed
- Software used to create image
**Indicates**: Image origin and editing history
**Manipulations**: Metadata stripping, timestamp falsification

### Method 4: Noise Variance Inconsistency ✓
**Algorithm**: Statistical noise estimation + KMeans clustering
**Detects**: Regions with different noise characteristics
**Scientific Basis**: Camera sensors produce consistent noise; forged regions don't
**Sensitivity**: Good for detecting copy-move within same image

### Method 5: CFA Artifact Detection ✓
**Algorithm**: Block-based pattern matching with Hausdorff distance
**Detects**: Regions lacking proper Color Filter Array patterns
**Specificity**: Good for detecting copy-move between different images
**Complexity**: Requires manual parameter tuning

### Method 6: Error-Level Analysis ✓
**Algorithm**: Re-compression comparison
**Principle**: Lossy compression differences reveal editing
**Process**: Save at lower quality, compare pixel differences
**Visual Result**: Edited regions show as brighter areas
**Limitation**: Only detects lossy compression artifacts

### Method 7: Image Extraction (Steganography) ✓
**Algorithm**: Bit-plane decomposition
**Detects**: Hidden data in LSBs of image
**Method**: Extracts MSBs and LSBs separately
**Use Case**: Finding embedded information or hidden images

### Method 8: String/Hex Analysis ✓
**Algorithm**: Binary file analysis
**Displays**: Hexadecimal dump with ASCII representation
**Detects**: Embedded text, file headers, metadata
**Use Case**: Finding signatures, hidden comments, or suspicious data

---

## 🚀 How to Run

### Prerequisites
Ensure all requirements are installed:
```bash
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

**Note**: If requirements.txt has version conflicts with Python 3.13, run:
```bash
python -m pip install --upgrade pip setuptools wheel
```

### Method 1: GUI (Recommended for Users)
```powershell
# Activate virtual environment and set Tcl/Tk paths
.\.venv\Scripts\Activate.ps1
$env:TCL_LIBRARY="C:\Users\Sanskar\AppData\Local\Programs\Python\Python313\tcl\tcl8.6"
$env:TK_LIBRARY="C:\Users\Sanskar\AppData\Local\Programs\Python\Python313\tcl\tk8.6"
python GUI.py
```

**Or use the wrapper script** (easier):
```powershell
.\run_gui.ps1
```

**GUI Workflow**:
1. Click "Upload Image" button
2. Select .jpg or .png file
3. Click desired detection method button
4. View results in right panel
5. For Copy-Move detection, OpenCV window opens showing matched regions
   - Press 's' to save result image
   - Press 'q' to close window
6. For Metadata/String analysis, text file opens automatically

### Method 2: Command Line (For Advanced Users)
```powershell
.\.venv\Scripts\Activate.ps1
python main.py image.jpg 60 2
```

**Parameters**:
- `image.jpg`: Image file (must be in `input/` directory)
- `60`: DBSCAN eps parameter (optional)
- `2`: DBSCAN min_samples parameter (optional)

**Output**:
- Double JPEG compression result (terminal)
- Metadata dump (terminal)
- Noise variance result (terminal)
- Copy-move visualization (OpenCV window)
- Detected image saved (if 's' pressed)

### Method 3: Individual Algorithm Testing
```python
# Python interactive mode
from ForgeryDetection import Detect
from double_jpeg_compression import detect as detect_compression
from noise_variance import detect as detect_noise

# Test copy-move
d = Detect('input/image.jpg')
keypoints, descriptors = d.siftDetector()
forgery = d.locateForgery(eps=60, min_samples=2)

# Test compression
is_double_compressed = detect_compression('input/image.jpg')

# Test noise
has_noise_inconsistency = detect_noise('input/image.jpg')
```

---

## 📊 Typical Workflow Example

### Scenario: Investigating a Suspicious Image

1. **Load Image**: Click "Upload Image", select suspicious.jpg

2. **Run All Detections** (in suggested order):
   - **Metadata-Analysis**: Check if data has been stripped
   - **Compression-Detection**: See if it's been re-saved
   - **Copy-Move**: Check for obvious duplicated regions
   - **noise-inconsistency**: Look for statistically different regions
   - **Error-Level Analysis**: Highlight subtle edited areas
   - **String Extraction**: Check for embedded metadata
   - **CFA-artifact**: Look for color filter anomalies

3. **Interpret Results**:
   - Green lines = Copy-move detected
   - Red text = Forgery indicators found
   - Bright areas in ELA = Edited regions
   - Multiple positive results = Strong evidence of manipulation

4. **Generate Report**:
   - Save detected forgery image (press 's' during display)
   - Export metadata analysis text
   - Export hex dump

---

## 🎓 Learning Points

### Image Processing Concepts Used
- **SIFT (Scale-Invariant Feature Transform)**: Robust feature detection
- **DBSCAN Clustering**: Unsupervised density-based clustering
- **DCT (Discrete Cosine Transform)**: Frequency domain analysis
- **FFT (Fast Fourier Transform)**: Signal frequency analysis
- **KMeans Clustering**: Unsupervised classification
- **Laplacian Filter**: Edge detection and noise estimation
- **Color spaces**: BGR, YCrCb, grayscale conversion

### Forensic Principles
- **Digital forensics**: Scientific analysis of digital evidence
- **Artifact analysis**: Looking for byproducts of compression/editing
- **Statistical analysis**: Noise, variance, distribution analysis
- **Pattern recognition**: Finding duplicated patterns
- **Metadata forensics**: Extracting creation/editing history

### Machine Learning Concepts
- Feature extraction and matching
- Clustering algorithms
- Unsupervised learning
- Distance metrics (Euclidean, Hausdorff)

---

## 📝 File Structure

```
Image_Manipulation_Detection_System_Python/
├── GUI.py                           # Main GUI application
├── ForgeryDetection.py             # Copy-move detection engine
├── double_jpeg_compression.py      # JPEG compression analysis
├── noise_variance.py               # Noise inconsistency detection
├── copy_move_cfa.py                # CFA artifact detection
├── main.py                         # CLI interface
├── hex.py                          # Hex viewer utility
├── encode_image.py                 # Image encoding example
├── encode_text_hex.py              # Text embedding example
├── requirements.txt                # Python dependencies
├── run_gui.ps1                     # PowerShell launcher
├── UNDERSTANDING.md                # This file
├── README.md                       # Project README
├── images/                         # UI images
│   ├── favicon.ico
│   ├── input.png
│   ├── middle.png
│   ├── output.png
│   ├── copy_move.png
│   ├── no_copy_move.png
│   ├── double_compression.png
│   ├── single_compression.png
│   ├── metadata.png
│   ├── no_metadata.png
│   ├── varience.png
│   ├── no_varience.png
│   ├── cfa.png
│   └── no_cfa.png
├── input/                          # Directory for input images
│   ├── Copy-Move/
│   ├── Compression Detection/
│   ├── CFA-Artifact Detection/
│   ├── Error-Level Analysis/
│   ├── Image Extraction/
│   ├── Metadata Analysis/
│   ├── Noise Inconsistency/
│   └── String Extraction/
└── Screenshot/                     # UI screenshots
```

---

## 🛠️ Troubleshooting

### Common Issues

**Issue**: "Can't find usable init.tcl" error
```
Solution: Set Tcl environment variables before running:
$env:TCL_LIBRARY="C:\Users\Sanskar\AppData\Local\Programs\Python\Python313\tcl\tcl8.6"
$env:TK_LIBRARY="C:\Users\Sanskar\AppData\Local\Programs\Python\Python313\tcl\tk8.6"
```

**Issue**: "AttributeError: module 'PIL.Image' has no attribute 'ANTIALIAS'"
```
Solution: Update Pillow. The ANTIALIAS constant was removed in Pillow 10.0.0+
Use Image.Resampling.LANCZOS instead (already fixed in this version)
```

**Issue**: "No module named 'tkinter'"
```
Solution: Reinstall Python with Tcl/Tk support or install: pip install tk
```

**Issue**: OpenCV window doesn't display
```
Solution: Make sure you have display server. In WSL, install X server.
Alternatively, use GUI mode which handles display better.
```

---

## 📚 Technical References

### Papers & Research
- **SIFT**: Lowe, D. G. (2004). "Distinctive Image Features from Scale-Invariant Keypoints"
- **Copy-Move Detection**: Fridrich, J., Kodovský, J., Rui, M. (2012). "Detection of Copy-Move Forgery in Digital Images"
- **JPEG Forgery Detection**: Huang et al. (2007). "Detection of Double-Compression in JPEG Images"

### Documentation
- OpenCV: https://docs.opencv.org/
- Scikit-learn: https://scikit-learn.org/
- PIL/Pillow: https://pillow.readthedocs.io/
- SciPy: https://docs.scipy.org/

---

## ✅ Testing Recommendations

### Test Cases
1. **Original Image**: Run all detections - should show mostly green/no forgery
2. **Copy-Move Forged**: Copy a region within same image - should detect with green lines
3. **Double-Compressed JPEG**: Save image twice in JPEG - should detect compression
4. **Noise Inconsistency**: Paste region from different image - should detect noise variance
5. **Metadata Modified**: Strip EXIF data - should show no metadata
6. **Embedded Text**: Use encode_text_hex to embed message - should detect in hex analysis

### Performance Metrics
- **Copy-Move Detection**: O(n²) worst case, where n = number of keypoints
- **Noise Analysis**: O(n) where n = number of image blocks
- **Compression Detection**: O(n) DCT computation
- **Typical Runtime**: 2-10 seconds depending on image size

---

## 🚀 Future Enhancements

Possible improvements to the system:
1. Add splicing detection (content from multiple images)
2. Implement deep learning models (CNN-based detection)
3. Batch processing for multiple images
4. Export comprehensive PDF reports
5. Support for video frame analysis
6. GPU acceleration for large images
7. Improved CFA pattern database
8. Integration with law enforcement databases
9. Blockchain integration for image authentication
10. Real-time camera feed analysis

---

## 📞 Contact & References

**Project Repository**: https://github.com/aman05382/Image_Manipulation_Detection_System_Python

**Research Paper**: https://journals.grdpublications.com/index.php/ijprse/article/view/537/507

---

## ⚡ Quick Start Command

```powershell
# One-line command to run the GUI:
.\.venv\Scripts\Activate.ps1; $env:TCL_LIBRARY="C:\Users\Sanskar\AppData\Local\Programs\Python\Python313\tcl\tcl8.6"; $env:TK_LIBRARY="C:\Users\Sanskar\AppData\Local\Programs\Python\Python313\tcl\tk8.6"; python GUI.py
```

Or use the wrapper (easier):
```powershell
.\run_gui.ps1
```

---

**Last Updated**: May 5, 2026  
**Python Version**: 3.13.0  
**Status**: Fully Functional ✓
