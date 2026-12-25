import 'package:pesums/pesums_color.dart';
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:pesums/main.dart';
import 'package:pesums/password_manager/pm_db_md.dart';
import 'package:pesums/password_manager/pm_db_sc.dart';
import 'package:pesums/password_manager/pm_lock_c.dart';

// ignore_for_file: use_build_context_synchronously

// ─────────────────────────────────────────────
// Entry point widget — decides what to show
// ─────────────────────────────────────────────

void buis() {
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.white.pt,
      systemNavigationBarIconBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.dark,
      statusBarColor: Colors.white.pt,
    ),
  );
}

final nav = Get.find<NavController>();
// Timer? _uiLockChecker;

class PasswordManagerScreen extends StatefulWidget {
  const PasswordManagerScreen({super.key});

  @override
  State<PasswordManagerScreen> createState() => _PasswordManagerScreenState();
}

class _PasswordManagerScreenState extends State<PasswordManagerScreen>
    with WidgetsBindingObserver {
  final PinLockController _lock = PinLockController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    buis();

    // _uiLockChecker = Timer.periodic(const Duration(seconds: 2), (_) {
    //   if (mounted) setState(() {});
    // });
  }

  @override
  void dispose() {
    // _uiLockChecker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Re-check auto-lock whenever app comes back to foreground
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _lock.checkAutoLock();

      setState(() {});
    }
  }

// Remove _uiLockChecker Timer entirely from initState and dispose

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _lock.lockState,
      builder: (context, isLocked, _) {
        return FutureBuilder<bool>(
          future: _lock.hasPinSet(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return Scaffold(
                backgroundColor: Colors.white.pt,
                body: Center(
                    child: CircularProgressIndicator(color: Colors.black.pt)),
              );
            }
            if (!snap.data!) {
              return _PinSetupScreen(
                  onPinSet: () => _lock.lockState.notifyListeners());
            }
            if (!_lock.isUnlocked) {
              return _PinEntryScreen(
                  lock: _lock,
                  onUnlocked: () => _lock.lockState.notifyListeners());
            }
            return _VaultScreen(
                lock: _lock, onLocked: () => _lock.lockState.notifyListeners());
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// PIN Setup (first time only)
// ─────────────────────────────────────────────
class _PinSetupScreen extends StatefulWidget {
  final VoidCallback onPinSet;
  const _PinSetupScreen({required this.onPinSet});

  @override
  State<_PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<_PinSetupScreen> {
  final PinLockController _lock = PinLockController();
  String _pin = '';
  String _confirm = '';
  bool _confirming = false;
  String _error = '';

  void _onDigit(String d) {
    setState(() {
      _error = '';
      if (!_confirming) {
        if (_pin.length < 4) {
          _pin += d;
          if (_pin.length == 4) _confirming = true;
        }
      } else {
        if (_confirm.length < 4) {
          _confirm += d;
          if (_confirm.length == 4) _checkMatch();
        }
      }
    });
  }

  void _onDelete() {
    setState(() {
      _error = '';
      if (_confirming) {
        if (_confirm.isNotEmpty) {
          _confirm = _confirm.substring(0, _confirm.length - 1);
        }
      } else {
        if (_pin.isNotEmpty) {
          _pin = _pin.substring(0, _pin.length - 1);
        }
      }
    });
  }

  Future<void> _checkMatch() async {
    if (_pin == _confirm) {
      await _lock.setPin(_pin);
      widget.onPinSet();
    } else {
      setState(() {
        _error = 'PINs do not match';
        _confirm = '';
        _pin = '';
        _confirming = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    buis();

    final String displayPin = _confirming ? _confirm : _pin;
    return Scaffold(
      backgroundColor: Colors.white.pt,
      appBar: AppBar(
        backgroundColor: Colors.white.pt,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          color: const Color(0xFFF3F3F3).pt,
          icon: SvgPicture.asset(
            'img/arrow-back-basic-svgrepo-com.svg',
            height: 33,
            // ignore: deprecated_member_use
            color: Colors.black.pt,
            // ignore: deprecated_member_use
            // color: Color.fromARGB(33, 68, 137, 255),
          ),
        ),
        title: Text(
          _confirming ? 'Confirm PIN' : 'Create PIN',
          style: TextStyle(
            color: Color(0xFF1B1B1B).pt,
            fontSize: 20,
            fontFamily: 'OCRF',
            fontWeight: FontWeight.normal,
            letterSpacing: -1,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 60),
          Text(
            _confirming ? 'Confirm your PIN' : 'Choose a 4-digit PIN',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'OCRF',
              color: Color(0xFF5A5A5A).pt,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 36),
          _PinDots(filled: displayPin.length),
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              _error,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 14,
                fontFamily: 'OCRF',
              ),
            ),
          ],
          const Spacer(),
          _Numpad(onDigit: _onDigit, onDelete: _onDelete),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PIN Entry (locked state)
// ─────────────────────────────────────────────
class _PinEntryScreen extends StatefulWidget {
  final PinLockController lock;
  final VoidCallback onUnlocked;
  const _PinEntryScreen({required this.lock, required this.onUnlocked});

  @override
  State<_PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<_PinEntryScreen> {
  String _pin = '';
  String _error = '';
  int _attempts = 0;

  void _onDigit(String d) {
    if (_pin.length >= 4) return;
    setState(() {
      _error = '';
      _pin += d;
    });
    if (_pin.length == 4) _verify();
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() {
      _error = '';
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _verify() async {
    final ok = await widget.lock.verifyPin(_pin);
    if (ok) {
      widget.onUnlocked();
    } else {
      _attempts++;
      setState(() {
        _error =
            _attempts >= 3 ? 'Wrong PIN ($_attempts attempts)' : 'Wrong PIN';
        _pin = '';
      });
    }
  }

  @override
  initState() {
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    buis();

    return Scaffold(
      backgroundColor: Colors.white.pt,
      appBar: AppBar(
        backgroundColor: Colors.white.pt,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          color: const Color(0xFFF3F3F3).pt,
          icon: SvgPicture.asset(
            'img/arrow-back-basic-svgrepo-com.svg',
            height: 33,
            // ignore: deprecated_member_use
            color: Colors.black.pt,
            // ignore: deprecated_member_use
            // color: Color.fromARGB(33, 68, 137, 255),
          ),
        ),
        title: Text(
          'Pesums Vault',
          style: TextStyle(
            color: Color(0xFF1B1B1B).pt,
            fontSize: 20,
            fontFamily: 'OCRF',
            fontWeight: FontWeight.normal,
            letterSpacing: -1,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 60),
          Text(
            'Enter PIN to unlock',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'OCRF',
              color: Color(0xFF5A5A5A).pt,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 36),
          _PinDots(filled: _pin.length),
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              _error,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 14,
                fontFamily: 'OCRF',
              ),
            ),
          ],
          const Spacer(),
          _Numpad(onDigit: _onDigit, onDelete: _onDelete),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Vault — main credential list screen
// ─────────────────────────────────────────────
class _VaultScreen extends StatefulWidget {
  final PinLockController lock;
  final VoidCallback onLocked;
  const _VaultScreen({required this.lock, required this.onLocked});

  @override
  State<_VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<_VaultScreen> {
  final CredentialDb _db = CredentialDb();
  List<CredentialEntry> _entries = [];
  bool _loading = true;

  // Which entry is currently showing password in plain text
  int? _revealedId;

  // Which entry is being edited inline
  int? _editingId;
  final TextEditingController _editEmail = TextEditingController();
  final TextEditingController _editPassword = TextEditingController();
  final TextEditingController _editDomain = TextEditingController();

  @override
  void initState() {
    super.initState();
    buis();
    // _uiLockChecker = Timer.periodic(const Duration(seconds: 3), (_) {
    //   if (!mounted) return;
    //   if (_editingId != null) return; // user is editing, keyboard open, skip
    //   setState(() {});
    // });
    _load();
  }

  @override
  void dispose() {
    _editEmail.dispose();
    _editPassword.dispose();
    _editDomain.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await _db.init();
    final entries = await _db.getAll();
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  Future<void> _delete(CredentialEntry entry) async {
    final confirm = await _showConfirmDialog(
      'Delete',
      'Remove credentials for ${entry.domain}?',
    );
    if (!confirm) return;
    await _db.delete(entry.id!);
    await _load();
  }

  Future<void> _deleteAll() async {
    final confirm = await _showConfirmDialog(
      'Delete All',
      'This will permanently remove all saved credentials.\nThis cannot be undone.',
    );
    if (!confirm) return;
    await _db.deleteAll();
    await _load();
  }

  Future<bool> _showConfirmDialog(String title, String content) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white.pt,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'BBQ',
                  fontSize: 18,
                  letterSpacing: -4,
                  wordSpacing: 4,
                  color: Colors.black.pt,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                content,
                style: TextStyle(
                  fontFamily: 'OCRF',
                  fontSize: 16,
                  color: Colors.black.pt,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: Text(
                      'No',
                      style: TextStyle(
                        fontFamily: 'BBQ',
                        letterSpacing: -2,
                        color: Colors.black.pt,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: const Text(
                      'Yes',
                      style: TextStyle(
                        fontFamily: 'BBQ',
                        letterSpacing: -2,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return result ?? false;
  }

  void _startEdit(CredentialEntry entry) {
    setState(() {
      _editingId = entry.id;
      _editEmail.text = entry.email;
      _editPassword.text = entry.password;
      _editDomain.text = entry.domain;
      _revealedId = null;
    });
  }

  Future<void> _saveEdit(CredentialEntry entry) async {
    final updated = CredentialEntry(
      id: entry.id,
      email: _editEmail.text.trim(),
      password: _editPassword.text.trim(),
      domain: _editDomain.text.trim(),
    );
    await _db.update(updated);
    setState(() => _editingId = null);
    await _load();
  }

  void _cancelEdit() {
    setState(() => _editingId = null);
  }

  void _copyToClipboard(CredentialEntry entry) {
    Clipboard.setData(ClipboardData(text: '${entry.email}\n${entry.password}'));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 60),
        content: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E2E2).pt,
              borderRadius: BorderRadius.circular(33),
            ),
            child: Text(
              'Copied',
              style: TextStyle(
                color: Color(0xFF131313).pt,
                fontFamily: 'OCRF',
                fontSize: 13,
                letterSpacing: -1,
              ),
            ),
          ),
        ),
        width: 80,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    buis();

    return Scaffold(
      backgroundColor: Colors.white.pt,
      appBar: AppBar(
        backgroundColor: Colors.white.pt,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 46, sigmaY: 64),
            child: Container(color: Colors.transparent),
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          color: const Color(0xFFF3F3F3).pt,
          icon: SvgPicture.asset(
            'img/arrow-back-basic-svgrepo-com.svg',
            height: 33,
            // ignore: deprecated_member_use
            color: Colors.black.pt,
            // ignore: deprecated_member_use
            // color: Color.fromARGB(33, 68, 137, 255),
          ),
        ),
        title: Text(
          'Pesums Vault',
          style: TextStyle(
            fontSize: 22,
            fontFamily: 'OCRF',
            fontWeight: FontWeight.normal,
            color: Color(0xFF343434).pt,
            letterSpacing: -1,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: '',
            color: Colors.white.pt,
            shadowColor: const Color.fromARGB(116, 0, 0, 0).sh,
            icon: Icon(Icons.more_vert, color: Colors.black.pt),
            splashRadius: 4,
            elevation: 0.6,
            borderRadius: BorderRadius.circular(4),
            onSelected: (v) {
              if (v == 'lock') {
                widget.lock.forceLock();
                widget.onLocked();
              } else if (v == 'deleteall') {
                _deleteAll();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'lock',
                child: Text(
                  'Lock now',
                  style: TextStyle(fontFamily: 'OCRF', fontSize: 16),
                ),
              ),
              if (_entries.isNotEmpty)
                PopupMenuItem(
                  value: 'deleteall',
                  child: Text(
                    'Delete all',
                    style: TextStyle(
                        fontFamily: 'OCRF', fontSize: 16, color: Colors.red),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: Colors.black.pt))
          : _entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Your saved passwords\nwill appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontFamily: 'OCRF',
                        color: Colors.black.pt,
                        letterSpacing: -0.6,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(top: 8, bottom: 40),
                  itemCount: _entries.length,
                  separatorBuilder: (_, __) => Divider(
                    color: Color(0xFFF0F0F0).pt,
                    indent: 16,
                    endIndent: 16,
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final entry = _entries[index];
                    final isEditing = _editingId == entry.id;
                    final isRevealed = _revealedId == entry.id;

                    if (isEditing) {
                      return _EditTile(
                        emailController: _editEmail,
                        passwordController: _editPassword,
                        domainController: _editDomain,
                        onSave: () => _saveEdit(entry),
                        onCancel: _cancelEdit,
                      );
                    }

                    return _CredentialTile(
                      entry: entry,
                      isRevealed: isRevealed,
                      onRevealToggle: () {
                        setState(() {
                          _revealedId = isRevealed ? null : entry.id;
                        });
                      },
                      onCopy: () => _copyToClipboard(entry),
                      onEdit: () => _startEdit(entry),
                      onDelete: () => _delete(entry),
                    );
                  },
                ),
    );
  }
}

// ─────────────────────────────────────────────
// Single credential row
// ─────────────────────────────────────────────
class _CredentialTile extends StatelessWidget {
  final CredentialEntry entry;
  final bool isRevealed;
  final VoidCallback onRevealToggle;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CredentialTile({
    required this.entry,
    required this.isRevealed,
    required this.onRevealToggle,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    buis();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Domain label
          if (entry.domain.isNotEmpty)
            ListTile(
              contentPadding: EdgeInsets.all(0),
              leading: SvgPicture.asset(
                'img/globe-2-svgrepo-com.svg',
                height: 22,
                color: const Color.fromARGB(255, 0, 0, 0).pt,
              ),
              title: Text(
                entry.domain,
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'OCRF',
                  color: Color.fromARGB(255, 20, 20, 20).pt,
                ),
              ),
            ),

          const SizedBox(height: 4),
          // Email row
          ListTile(
            contentPadding: EdgeInsets.all(0),
            leading: Icon(Icons.mail_outline),
            title: Text(
              entry.email,
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'OCRF',
                color: Color.fromARGB(255, 20, 20, 20).pt,
              ),
            ),
          ),
          const SizedBox(height: 2),
          // Password row with reveal + actions
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onRevealToggle,
                  child: Text(
                    isRevealed ? entry.password : '••••••••••••',
                    maxLines: 3,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      fontSize: isRevealed ? 14 : 12,
                      fontFamily: 'OCRF',
                      color: const Color.fromARGB(255, 27, 27, 27).pt,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
              // Reveal toggle
              IconButton(
                onPressed: onRevealToggle,
                icon: Icon(
                  isRevealed ? Icons.visibility_off : Icons.visibility,
                  size: 20,
                  color: const Color(0xFF909090).pt,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              // Copy
              IconButton(
                onPressed: onCopy,
                icon:
                    Icon(Icons.copy, size: 18, color: Color(0xFF909090).pt),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              // Edit
              IconButton(
                onPressed: onEdit,
                icon: Icon(Icons.edit_outlined,
                    size: 18, color: Color(0xFF909090).pt),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              // Delete
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline,
                    size: 18, color: Color(0xFFE05555)),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Inline edit tile
// ─────────────────────────────────────────────
class _EditTile extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController domainController;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const _EditTile({
    required this.emailController,
    required this.passwordController,
    required this.domainController,
    required this.onSave,
    required this.onCancel,
  });

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: 'OCRF',
          fontSize: 14,
          color: Color(0xFFAAAAAA).pt,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF5487FF), width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF5487FF), width: 1.5),
        ),
      );

  @override
  Widget build(BuildContext context) {
    buis();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: domainController,
            style: const TextStyle(
              fontFamily: 'OCRF',
              fontSize: 14,
              color: Color(0xFF5487FF),
            ),
            decoration: _dec('Domain'),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: emailController,
            style: TextStyle(
              fontFamily: 'OCRF',
              fontSize: 15,
              color: Color(0xFF1B1B1B).pt,
            ),
            decoration: _dec('Email / Username'),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: passwordController,
            style: TextStyle(
              fontFamily: 'OCRF',
              fontSize: 15,
              color: Color(0xFF1B1B1B).pt,
            ),
            decoration: _dec('Password'),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onCancel,
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    fontFamily: 'OCRF',
                    fontSize: 15,
                    color: Colors.black.pt,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onSave,
                child: const Text(
                  'Save',
                  style: TextStyle(
                    fontFamily: 'OCRF',
                    fontSize: 15,
                    color: Color(0xFF5487FF),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PIN dots indicator
// ─────────────────────────────────────────────
class _PinDots extends StatelessWidget {
  final int filled;
  const _PinDots({required this.filled});

  @override
  Widget build(BuildContext context) {
    buis();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < filled ? Colors.black.pt : Colors.transparent,
            border: Border.all(color: Colors.black.pt, width: 1.5),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────
// Numpad
// ─────────────────────────────────────────────
class _Numpad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onDelete;

  const _Numpad({required this.onDigit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    buis();
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '<'],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((k) {
            if (k.isEmpty) return const SizedBox(width: 88, height: 72);
            return GestureDetector(
              onTap: () {
                if (k == '<') {
                  onDelete();
                } else {
                  onDigit(k);
                }
              },
              child: Container(
                width: 88,
                height: 72,
                alignment: Alignment.center,
                child: k == '<'
                    ? Icon(Icons.backspace_outlined,
                        size: 22, color: Color(0xFF1B1B1B).pt)
                    : Text(
                        k,
                        style: TextStyle(
                          fontSize: 28,
                          fontFamily: 'BBQ',
                          color: Color(0xFF1B1B1B).pt,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
