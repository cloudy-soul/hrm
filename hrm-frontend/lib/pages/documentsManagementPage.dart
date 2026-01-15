import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';
import 'package:hrm/services/api_service.dart';

class DocumentManagementPage extends StatefulWidget {
  final int employeeId;
  const DocumentManagementPage({super.key, required this.employeeId});

  @override
  State<DocumentManagementPage> createState() => _DocumentManagementPageState();
}

class _DocumentManagementPageState extends State<DocumentManagementPage> {
  List<DocumentItem> _documents = [];
  bool _isLoading = true;
  bool _isUploading = false;
  bool _hasResume = false;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() => _isLoading = true);

    try {
      // Check if resume exists by trying to fetch it
      // The API returns 404 if no resume exists
      final resumeData = await ApiService.getResumeData(widget.employeeId);
      
      setState(() {
        _hasResume = resumeData != null;
        _documents = [];
        
        if (_hasResume) {
          _documents.add(DocumentItem(
            id: 1,
            name: 'My_Resume.pdf',
            type: 'Resume',
            size: 'N/A',
            uploadDate: 'Uploaded',
            downloadUrl: '/api/employees/${widget.employeeId}/resume',
          ));
        }
        _isLoading = false;
      });
    } catch (e) {
      // No resume found or error fetching
      setState(() {
        _documents = [];
        _hasResume = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _uploadDocument() async {
    // Check storage permission
    if (!await _checkStoragePermission()) return;

    // Pick file
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final fileSize = file.size;

    // Check file size (50MB = 50 * 1024 * 1024 bytes)
    const maxSize = 50 * 1024 * 1024;
    if (fileSize > maxSize) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File size exceeds 50MB limit'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() => _isUploading = true);

    try {
      // Upload resume using actual API
      if (file.path != null) {
        await ApiService.uploadResume(widget.employeeId, file.path!);
      } else {
        throw Exception('File path is null');
      }

      setState(() {
        _isUploading = false;
      });

      // Refresh the documents list
      await _loadDocuments();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Resume uploaded successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _downloadDocument(DocumentItem document) async {
    // Check storage permission
    if (!await _checkStoragePermission()) return;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(width: 16),
              Expanded(
                child: Text('Downloading ${document.name}...'),
              ),
            ],
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }

    try {
      // Download resume from actual API
      final resumeData = await ApiService.getResumeData(widget.employeeId);
      
      if (resumeData == null) {
        throw Exception('No resume found');
      }

      // Get download directory
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/Resume_${widget.employeeId}.pdf';

      // Write the actual file data
      final file = File(filePath);
      await file.writeAsBytes(resumeData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded to: $filePath'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'OPEN',
              textColor: Colors.white,
              onPressed: () => _openFile(filePath),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<bool> _checkStoragePermission() async {
    final status = await Permission.storage.status;
    if (!status.isGranted) {
      final result = await Permission.storage.request();
      return result.isGranted;
    }
    return true;
  }

  Future<void> _openFile(String filePath) async {
    final result = await OpenFile.open(filePath);
    if (result.type != ResultType.done) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cannot open file: ${result.message}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  String _getFileType(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf': return 'PDF Document';
      case 'doc':
      case 'docx': return 'Word Document';
      case 'txt': return 'Text File';
      case 'jpg':
      case 'jpeg':
      case 'png': return 'Image';
      default: return 'Document';
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _refreshDocuments() async {
    await _loadDocuments();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Documents refreshed'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 24),
          Text(
            'No Resume Found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Upload your resume to get started',
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _uploadDocument,
            icon: const Icon(Icons.cloud_upload),
            label: const Text('Upload Resume'),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(DocumentItem doc) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _getFileIcon(doc.name),
            color: Colors.blue,
            size: 28,
          ),
        ),
        title: Text(
          doc.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Type: ${doc.type}'),
            Text('Size: ${doc.size} • Uploaded: ${doc.uploadDate}'),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.download, color: Colors.blue),
          onPressed: () => _downloadDocument(doc),
          tooltip: 'Download resume',
        ),
        onTap: () => _showDocumentDetails(doc),
      ),
    );
  }

  IconData _getFileIcon(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'pdf': return Icons.picture_as_pdf;
      case 'doc':
      case 'docx': return Icons.description;
      case 'txt': return Icons.text_snippet;
      case 'jpg':
      case 'jpeg':
      case 'png': return Icons.image;
      default: return Icons.insert_drive_file;
    }
  }

  void _showDocumentDetails(DocumentItem doc) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_getFileIcon(doc.name), size: 40, color: Colors.blue),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    doc.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailRow('Document Type:', doc.type),
            _buildDetailRow('File Size:', doc.size),
            _buildDetailRow('Upload Date:', doc.uploadDate),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _downloadDocument(doc),
                    icon: const Icon(Icons.download),
                    label: const Text('Download'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      // Add share functionality here
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshDocuments,
            tooltip: 'Refresh documents',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _uploadDocument,
            tooltip: 'Upload resume',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _documents.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
        onRefresh: _refreshDocuments,
        child: ListView(
          children: [
            if (_isUploading)
              const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Resume (${_documents.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ..._documents.map((doc) => _buildDocumentCard(doc)).toList(),
            const SizedBox(height: 32),
          ],
        ),
      ),
      floatingActionButton: _documents.isNotEmpty
          ? FloatingActionButton.extended(
        onPressed: _uploadDocument,
        icon: const Icon(Icons.cloud_upload),
        label: const Text('Upload'),
        backgroundColor: Colors.blue,
      )
          : null,
    );
  }
}

class DocumentItem {
  final int id;
  final String name;
  final String type;
  final String size;
  final String uploadDate;
  final String downloadUrl;

  DocumentItem({
    required this.id,
    required this.name,
    required this.type,
    required this.size,
    required this.uploadDate,
    required this.downloadUrl,
  });
}
