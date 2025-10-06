import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'file_handler.dart';
import 'ocr_processor.dart';
import 'about_page.dart';
import 'crop_screen.dart';
class OCRPage extends StatefulWidget {
  const OCRPage({super.key});

  @override
  State<OCRPage> createState() => _OCRPageState();
}

class _OCRPageState extends State<OCRPage> {
  File? _image;
  String _result = "No text recognized yet.";
  bool _isProcessing = false;
  double _progress = 0.0; // Added
  bool _showScanButton = false;
  bool _isFullScreen = false;
  bool _isEditing = false;
  bool _showSaveButtons = false;
  bool _hasScannedText = false;
  String _progressMessage = "Recognized Text:";
  final TextEditingController _textEditingController = TextEditingController();
  List<String> _scanHistory = [];

  final OCRProcessor _ocrProcessor = OCRProcessor();
  final FileHandler _fileHandler = FileHandler();

  @override
  void initState() {
    super.initState();
    _initializeModels();
    _loadScanHistory();
  }

  Future<void> _initializeModels() async {
    _setProgress(true, 0.0);
    try {
      await _ocrProcessor.initialize();
    } catch (e) {
      _result = "Error initializing models: ${e.toString()}";
    } finally {
      _setProgress(false);
    }
  }

  void _setProgress(bool isProcessing, [double progress = 0.0]) {
    setState(() {
      _isProcessing = isProcessing;
      _progress = progress;
    });
  }

  Future<void> _loadScanHistory() async {
    _scanHistory = await _fileHandler.loadScanHistory();
    setState(() {});
  }

  Future<void> pickImage(ImageSource source) async {
  try {
    final image = await _fileHandler.pickImage(source);
    if (image != null) {
      final croppedFile = await Navigator.push<File?>(
        context,
        MaterialPageRoute(
          builder: (_) => CropYourImageScreen(imageFile: image),
        ),
      );

      if (croppedFile != null) {
        setState(() {
          _image = croppedFile;
          _showScanButton = true;
          _showSaveButtons = false;
          _result = "Image cropped and ready for scanning.";
        });
      }
    }
  } catch (e) {
    setState(() => _result = "Error picking or cropping image: ${e.toString()}");
  }
}


  Future<void> startScanning() async {
    if (_image == null) return;

    _setProgress(true, 0.1);
    _showScanButton = false;
    _result = "";
    _hasScannedText = false;

    try {
      // Show initial progress
      _setProgress(true, 0.2);

      final recognizedText = await _ocrProcessor.recognizeText(_image!);

      _setProgress(true, 0.9);
      await Future.delayed(Duration(milliseconds: 200)); // Give UI time to catch up

      setState(() {
        _result = recognizedText;
        _showSaveButtons = true;
        _hasScannedText = true;
      });

      await _fileHandler.saveToHistory(recognizedText, _scanHistory);
      await _loadScanHistory();

    } catch (e) {
      setState(() => _result = "Error: ${e.toString()}");
    } finally {
      await Future.delayed(Duration(milliseconds: 300));
      _setProgress(false);
    }
  }

  void _toggleFullScreen() {
    setState(() => _isFullScreen = !_isFullScreen);
  }

  void _startEditing() {
    setState(() {
      _isEditing = true;
      _textEditingController.text = _result;
    });
  }

  void _saveEditedText() {
    setState(() {
      _result = _textEditingController.text;
      _isEditing = false;
    });
    _fileHandler.saveToHistory(_result, _scanHistory);
    Fluttertoast.showToast(msg: "Changes saved!");
  }

  void _cancelEditing() {
    setState(() => _isEditing = false);
  }

  Future<void> _saveFile(String type) async {
    setState(() => _isProcessing = true);
    try {
      if (await Permission.storage.request().isGranted) {
        // First save the file
        final file = type == 'pdf'
            ? await _fileHandler.savePDF(_result)
            : await _fileHandler.saveTextFile(_result);
        
        // Then ask if user wants to share
        final shouldShare = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("${type.toUpperCase()} Saved Successfully"),
            content: const Text("Would you like to share the file now?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("No"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Share"),
              ),
            ],
          ),
        );

        if (shouldShare == true) {
          await Share.shareXFiles([XFile(file.path)],
            subject: 'Amharic OCR ${type.toUpperCase()} Result',
          );
        }

        Fluttertoast.showToast(
          msg: "File saved to Downloads!",
          toastLength: Toast.LENGTH_SHORT,
        );
      } else {
        Fluttertoast.showToast(
          msg: "Storage permission required",
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Error saving file: ${e.toString()}",
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _copyToClipboard() async {
    await _fileHandler.copyToClipboard(_result);
    Fluttertoast.showToast(msg: "Text copied to clipboard!");
  }

  Future<void> _showHistory() async {
    await _loadScanHistory();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Scan History"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _scanHistory.length,
            itemBuilder: (context, index) => ListTile(
              title: Text(_scanHistory[index].first50Chars),
              onTap: () {
                setState(() {
                  _result = _scanHistory[index];
                  _showSaveButtons = true; // Show save buttons when selecting from history
                });
                Navigator.pop(context);
              },
              trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Delete?"),
                    content: const Text("Are you sure you want to delete this entry?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text("Delete"),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                _scanHistory.removeAt(index);
                await _fileHandler.saveHistory(_scanHistory);
                Navigator.pop(context); // Close the history dialog
                _showHistory(); // Reopen updated history
              }
            },
          ),

            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  Widget _buildEditView() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Expanded(
            child: TextField(
              controller: _textEditingController,
              maxLines: null,
              expands: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Edit your recognized text here...",
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: _cancelEditing,
                style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 171, 164, 164)),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: _saveEditedText,
                child: const Text("Save Changes"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFileExportButtons() {
    if (!_showSaveButtons) return const SizedBox.shrink(); // Only show when there's scanned text
    
    return Column(
      children: [
        const SizedBox(height: 20),
        ElevatedButton.icon(
          icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
          label: const Text("Save as PDF", style: TextStyle(color: Colors.white )),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 76, 99, 121),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: () => _saveFile('pdf'),
        ),
        const SizedBox(height: 15),
        ElevatedButton.icon(
          icon: const Icon(Icons.text_snippet, color: Colors.white ),
          label: const Text("Save as Text", style: TextStyle(color: Colors.white )),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 76, 99, 121),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: () => _saveFile('txt'),
        ),
      ],
    );
  }
  Widget _buildProgressBar() {
    return Column(
      children: [
        LinearProgressIndicator(value: _progress > 0 ? _progress : null),
        const SizedBox(height: 8),
        Text(
          _progress > 0
              ? "Scanning... ${(_progress * 100).round()}%"
              : "Processing...",
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
  Widget _buildMainContent() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Pick Image buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _isProcessing ? null : () => pickImage(ImageSource.gallery),
                  child: const Text("Gallery", style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _isProcessing ? null : () => pickImage(ImageSource.camera),
                  child: const Text("Camera", style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Image preview
            if (_image != null)
              Column(
                children: [
                  GestureDetector(
                    onTap: _toggleFullScreen,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(_image!, height: 200),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_showScanButton)
                    ElevatedButton(
                      onPressed: startScanning,
                      
                      style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 76, 99, 121),),
                      child: const Text("Scan", style: TextStyle(fontSize: 18, color: Colors.white) ),
                    ),
                ],
              ),

            const SizedBox(height: 20),

            // Progress bar
            if (_isProcessing) _buildProgressBar(),

            // Result display
            if (!_isProcessing && _result.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_progressMessage,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          if (_hasScannedText)
                            IconButton(
                              icon: const Icon(Icons.content_copy),
                              onPressed: _copyToClipboard,
                              tooltip: 'Copy text',
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        _result,
                        style: const TextStyle(fontSize: 12, fontFamily: "AbyssinicaSIL"),
                      ),
                    ],
                  ),
                ),
              ),

            _buildFileExportButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildFullScreenImage() {
    return Stack(
      children: [
        GestureDetector(
          onTap: _toggleFullScreen,
          child: InteractiveViewer(
            panEnabled: true,
            minScale: 1,
            maxScale: 4,
            child: Center(child: Image.file(_image!))),
        ),
        Positioned(
          top: 40,
          left: 20,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
            onPressed: _toggleFullScreen,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isFullScreen ? null : AppBar(
        title: const Text("Amharic OCR"),
        centerTitle: true,
        leading: Navigator.canPop(context) 
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        actions: [
            PopupMenuButton<String>(
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text("Edit Text")),
                const PopupMenuItem(value: 'history', child: Text("View History")),
                const PopupMenuItem(value: 'copy', child: Text("Copy to Clipboard")),
                const PopupMenuItem(value: 'about', child: Text("About")),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'edit': _startEditing(); break;
                  case 'history': _showHistory(); break;
                  case 'copy': _copyToClipboard(); break;
                  case 'about': 
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AboutPage()),
                    );
                    break;
                }
              },
            ),
        ],
      ),
      body: _isFullScreen 
          ? _buildFullScreenImage() 
          : _isEditing 
              ? _buildEditView() 
              : _buildMainContent(),
    );
  }
}