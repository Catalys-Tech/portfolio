// lib/cred_page_supabase.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:potfolio_mine/pages/supbase_utilities.dart';

void _showSnack(BuildContext context, String msg, {bool error = false}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red : null,
    ),
  );
}

class AdminPanelSupabase extends StatefulWidget {
  const AdminPanelSupabase({super.key});

  @override
  State<AdminPanelSupabase> createState() => _AdminPanelSupabaseState();
}

class _AdminPanelSupabaseState extends State<AdminPanelSupabase> {
  final _keyController = TextEditingController();
  bool _isAuthenticated = false;
  bool _obscure = true;

  static const _adminKey = '506546';

  void _login() {
    if (_keyController.text.trim() == _adminKey) {
      setState(() => _isAuthenticated = true);
      _showSnack(context, 'Login successful');
    } else {
      _showSnack(context, 'Invalid admin key', error: true);
    }
    _keyController.clear();
  }

  void _logout() {
    setState(() => _isAuthenticated = false);
    _showSnack(context, 'Logged out');
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text("Admin Login")),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.admin_panel_settings,
                  size: 80, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              TextFormField(
                controller: _keyController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: "Admin Key",
                  suffixIcon: IconButton(
                    icon:
                    Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _login,
                icon: const Icon(Icons.login),
                label: const Text("Login"),
              ),
            ]),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Panel"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          ListTile(
            leading: const Icon(Icons.folder),
            title: const Text("Manage Projects"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ManageProjectsSupabase(),
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.badge),
            title: const Text("Manage Certificates"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ManageCertificatesSupabase(),
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.psychology),
            title: const Text("Manage Skills"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ManageSkillsSupabase(),
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text("Manage CV"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ManageCVSupabase(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/////////////////////////////////////////////////////////////////////
// PROJECTS SECTION
/////////////////////////////////////////////////////////////////////

class ManageProjectsSupabase extends StatelessWidget {
  const ManageProjectsSupabase({super.key});

  Future<void> _delete(BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Delete?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text("Delete")),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await supabase.from("projects").delete().eq("id", id);
      _showSnack(context, "Deleted");
    } catch (e) {
      _showSnack(context, "Delete failed: $e", error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = supabase
        .from("projects")
        .stream(primaryKey: ["id"])
        .order("created_at", ascending: false);

    return Scaffold(
      appBar: AppBar(title: const Text("Manage Projects")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EditProjectSupabase()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());

          final rows = snap.data!;
          if (rows.isEmpty) return const Center(child: Text("No projects"));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final r = rows[i];
              final id = r['id'].toString();
              final title = r['title'] ?? '';
              final overview = r['overview'] ?? '';
              final img = r['image_url'] ?? '';

              return Card(
                child: ListTile(
                  leading: img.isNotEmpty
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(img,
                        width: 56, height: 56, fit: BoxFit.cover),
                  )
                      : const Icon(Icons.apps),
                  title: Text(title),
                  subtitle: Text(overview),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProjectSupabase(docId: id),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _delete(context, id),
                    ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class EditProjectSupabase extends StatefulWidget {
  final String? docId;
  const EditProjectSupabase({super.key, this.docId});

  @override
  State<EditProjectSupabase> createState() => _EditProjectSupabaseState();
}

class _EditProjectSupabaseState extends State<EditProjectSupabase> {
  final form = GlobalKey<FormState>();

  final titleCtrl = TextEditingController();
  final overviewCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final toolsCtrl = TextEditingController();
  final gitCtrl = TextEditingController();

  Uint8List? _webBytes;
  File? _file;
  String? _initialImage;
  bool _loading = false;

  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.docId != null) _load();
  }

  Future<void> _load() async {
    try {
      final res = await supabase
          .from("projects")
          .select()
          .eq("id", widget.docId!)
          .single();

      final m = Map<String, dynamic>.from(res);

      titleCtrl.text = m['title'] ?? '';
      overviewCtrl.text = m['overview'] ?? '';
      descCtrl.text = m['description'] ?? '';
      toolsCtrl.text = (m['tools_used'] as List?)?.join(', ') ?? '';
      gitCtrl.text = m['github_link'] ?? '';
      _initialImage = m['image_url'] ?? '';

      setState(() {});
    } catch (e) {
      _showSnack(context, "Failed to load: $e", error: true);
    }
  }

  Future<void> _pick() async {
    final img = await picker.pickImage(source: ImageSource.gallery);
    if (img == null) return;

    if (kIsWeb) {
      _webBytes = await img.readAsBytes();
    } else {
      _file = File(img.path);
    }

    setState(() {});
  }

  Future<void> _save() async {
    if (!form.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      String imageUrl = _initialImage ?? '';

      if (_webBytes != null) {
        imageUrl = await uploadBytesToSupabase(_webBytes!, 'projects', 'project.jpg');
      } else if (_file != null) {
        imageUrl = await uploadFileToSupabase(_file!, 'projects', 'project');
      }

      final data = {
        'title': titleCtrl.text.trim(),
        'overview': overviewCtrl.text.trim(),
        'description': descCtrl.text.trim(),
        'tools_used': toolsCtrl.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'github_link': gitCtrl.text.trim(),
        'image_url': imageUrl,
        'created_at': DateTime.now().toIso8601String(),
      };

      if (widget.docId == null) {
        await supabase.from("projects").insert(data);
        _showSnack(context, "Project added");
      } else {
        await supabase.from("projects").update(data).eq("id", widget.docId!);
        _showSnack(context, "Project updated");
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showSnack(context, "Save failed: $e", error: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.docId != null;

    return Scaffold(
      appBar: AppBar(title: Text(editing ? "Edit Project" : "Add Project")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: form,
          child: Column(
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (v) =>
                v == null || v.trim().isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: overviewCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText: "Short overview"),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: descCtrl,
                maxLines: 6,
                decoration:
                const InputDecoration(labelText: "Detailed description"),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: toolsCtrl,
                decoration: const InputDecoration(
                    labelText: "Tools (comma separated)"),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: gitCtrl,
                decoration:
                const InputDecoration(labelText: "GitHub link"),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pick,
                    icon: const Icon(Icons.photo),
                    label: const Text("Pick image"),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _file != null || _webBytes != null
                          ? "New image selected"
                          : (_initialImage != null
                          ? "Using existing image"
                          : "No image"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(editing ? "Update" : "Add"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/////////////////////////////////////////////////////////////////////
// CERTIFICATES SECTION
/////////////////////////////////////////////////////////////////////

class ManageCertificatesSupabase extends StatelessWidget {
  const ManageCertificatesSupabase({super.key});

  Future<void> _delete(BuildContext context, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Delete?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text("Delete")),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await supabase.from("certificates").delete().eq("id", id);
      _showSnack(context, "Deleted");
    } catch (e) {
      _showSnack(context, "Delete failed: $e", error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = supabase
        .from("certificates")
        .stream(primaryKey: ["id"])
        .order("created_at", ascending: false);

    return Scaffold(
      appBar: AppBar(title: const Text("Manage Certificates")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EditCertificateSupabase()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final rows = snap.data!;
          if (rows.isEmpty) return const Center(child: Text("No certificates"));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final r = rows[i];
              final id = r['id'].toString();
              final title = r['title'] ?? '';
              final issuer = r['issuer'] ?? '';
              final img = r['image_url'] ?? '';

              return Card(
                child: ListTile(
                  leading: img.isNotEmpty
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(img,
                        width: 56, height: 56, fit: BoxFit.cover),
                  )
                      : const Icon(Icons.badge),
                  title: Text(title),
                  subtitle: Text(issuer),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditCertificateSupabase(docId: id),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _delete(context, id),
                    ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class EditCertificateSupabase extends StatefulWidget {
  final String? docId;
  const EditCertificateSupabase({super.key, this.docId});

  @override
  State<EditCertificateSupabase> createState() =>
      _EditCertificateSupabaseState();
}

class _EditCertificateSupabaseState extends State<EditCertificateSupabase> {
  final form = GlobalKey<FormState>();

  final titleCtrl = TextEditingController();
  final issuerCtrl = TextEditingController();
  final urlCtrl = TextEditingController();

  Uint8List? _webBytes;
  File? _file;
  String? _initialImg;
  bool _loading = false;

  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.docId != null) _load();
  }

  Future<void> _load() async {
    try {
      final res = await supabase
          .from("certificates")
          .select()
          .eq("id", widget.docId!)
          .single();

      final m = Map<String, dynamic>.from(res);

      titleCtrl.text = m['title'] ?? '';
      issuerCtrl.text = m['issuer'] ?? '';
      urlCtrl.text = m['verification_url'] ?? '';
      _initialImg = m['image_url'] ?? '';

      setState(() {});
    } catch (e) {
      _showSnack(context, "Failed to load: $e", error: true);
    }
  }

  Future<void> _pick() async {
    final img = await picker.pickImage(source: ImageSource.gallery);
    if (img == null) return;

    if (kIsWeb) {
      _webBytes = await img.readAsBytes();
    } else {
      _file = File(img.path);
    }

    setState(() {});
  }

  Future<void> _save() async {
    if (!form.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      String imageUrl = _initialImg ?? '';

      if (_webBytes != null) {
        imageUrl = await uploadBytesToSupabase(_webBytes!, 'certificates', 'cert.jpg');
      } else if (_file != null) {
        imageUrl = await uploadFileToSupabase(_file!, 'certificates', 'cert');
      }

      final data = {
        'title': titleCtrl.text.trim(),
        'issuer': issuerCtrl.text.trim(),
        'verification_url': urlCtrl.text.trim(),
        'image_url': imageUrl,
        'created_at': DateTime.now().toIso8601String(),
      };

      if (widget.docId == null) {
        await supabase.from("certificates").insert(data);
        _showSnack(context, "Certificate added");
      } else {
        await supabase.from("certificates").update(data).eq("id", widget.docId!);
        _showSnack(context, "Certificate updated");
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showSnack(context, "Failed: $e", error: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.docId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? "Edit Certificate" : "Add Certificate"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: form,
          child: Column(
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (v) =>
                v == null || v.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: issuerCtrl,
                decoration: const InputDecoration(labelText: "Issuer"),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: urlCtrl,
                decoration:
                const InputDecoration(labelText: "Verification URL"),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pick,
                    icon: const Icon(Icons.photo),
                    label: const Text("Pick Image"),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _file != null || _webBytes != null
                          ? "New image selected"
                          : (_initialImg != null
                          ? "Using existing image"
                          : "No image"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(editing ? "Update" : "Add"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/////////////////////////////////////////////////////////////////////
// SKILLS SECTION
/////////////////////////////////////////////////////////////////////

class ManageSkillsSupabase extends StatefulWidget {
  const ManageSkillsSupabase({super.key});

  @override
  State<ManageSkillsSupabase> createState() => _ManageSkillsSupabaseState();
}

class _ManageSkillsSupabaseState extends State<ManageSkillsSupabase> {
  final ctrl = TextEditingController();

  Future<void> _add() async {
    final text = ctrl.text.trim();
    if (text.isEmpty) return;

    try {
      await supabase.from("skills").insert({
        "name": text,
        "created_at": DateTime.now().toIso8601String(),
      });

      ctrl.clear();
      _showSnack(context, "Skill added");
    } catch (e) {
      _showSnack(context, "Add failed: $e", error: true);
    }
  }

  Future<void> _delete(String id) async {
    try {
      await supabase.from("skills").delete().eq("id", id);
      _showSnack(context, "Deleted");
    } catch (e) {
      _showSnack(context, "Delete failed: $e", error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream = supabase
        .from("skills")
        .stream(primaryKey: ["id"])
        .order("created_at", ascending: false);

    return Scaffold(
      appBar: AppBar(title: const Text("Manage Skills")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    decoration:
                    const InputDecoration(labelText: "New skill"),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _add, child: const Text("Add")),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: stream,
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snap.data!;
                if (docs.isEmpty) return const Center(child: Text("No skills"));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final id = docs[i]['id'].toString();
                    final name = docs[i]['name'] ?? '';

                    return ListTile(
                      title: Text(name),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _delete(id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =============================
//        MANAGE CV PAGE
// =============================

class ManageCVSupabase extends StatefulWidget {
  const ManageCVSupabase({super.key});

  @override
  State<ManageCVSupabase> createState() => _ManageCVSupabaseState();
}

class _ManageCVSupabaseState extends State<ManageCVSupabase> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  Uint8List? _imgBytes;
  File? _imgFile;
  String? _imgName;
  bool _loading = false;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadExistingCVData();
  }

  Future<void> _loadExistingCVData() async {
    try {
      final res = await supabase
          .from('cv')
          .select()
          .eq('id', 'main_cv_file')
          .maybeSingle();

      if (res != null) {
        _urlController.text = res['cv_url'] ?? "";
      }
    } catch (e) {
      if (kDebugMode) print("CV Load Error: $e");
    }
  }

  Future<void> _pickImage() async {
    final x = await picker.pickImage(source: ImageSource.gallery);
    if (x == null) return;

    _imgName = x.name;

    if (kIsWeb) {
      _imgBytes = await x.readAsBytes();
      _imgFile = null;
    } else {
      _imgFile = File(x.path);
      _imgBytes = null;
    }

    setState(() {});
  }

  Future<void> _updateCV() async {
    if (!_formKey.currentState!.validate()) {
      _showSnack(context, "Enter valid URL.", error: true);
      return;
    }

    setState(() => _loading = true);

    try {
      String url = _urlController.text.trim();
      String imageUrl = "";

      // Upload Image if present
      if (_imgBytes != null) {
        imageUrl = await uploadBytesToSupabase(
          _imgBytes!,
          "cv",
          "preview.jpg",
        );
      } else if (_imgFile != null) {
        imageUrl = await uploadFileToSupabase(
          _imgFile!,
          "cv",
          "preview.jpg",
        );
      } else {
        // get existing image if no new selected
        final existing = await supabase
            .from('cv')
            .select('image_url')
            .eq('id', 'main_cv_file')
            .maybeSingle();

        imageUrl = existing?['image_url'] ?? "";
      }

      // Update single fixed row
      await supabase.from('cv').upsert({
        'id': 'main_cv_file',
        'cv_url': url,
        'image_url': imageUrl,
        'updated_at': DateTime.now().toIso8601String()
      });

      _showSnack(context, "CV Updated Successfully!");

      _imgBytes = null;
      _imgFile = null;
      _imgName = null;

    } catch (e) {
      _showSnack(context, "Update failed: $e", error: true);
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage CV")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _urlController,
                decoration: const InputDecoration(
                  labelText: "CV Document URL",
                  prefixIcon: Icon(Icons.link),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Enter valid URL";
                  if (!v.startsWith("http")) return "Must start with http/https";
                  return null;
                },
              ),

              const SizedBox(height: 20),
              const Divider(),

              Text("Preview Image",
                  style: Theme.of(context).textTheme.titleLarge),

              Card(
                child: ListTile(
                  leading: Icon(Icons.photo,
                      color: Theme.of(context).colorScheme.primary),
                  title: Text(_imgName ?? "Pick an image"),
                  onTap: _pickImage,
                ),
              ),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: _loading ? null : _updateCV,
                icon: _loading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.save),
                label: Text(_loading ? "SAVING..." : "SAVE"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
