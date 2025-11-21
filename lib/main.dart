import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

// ==========================================
// 1. MODEL (Camada de Domínio/Dados)
// ==========================================

/// Classe que representa uma Viagem (Objeto de Domínio)
/// Aplica Encapsulamento e POO.
class Viagem {
  final int? id;
  final String destino;
  final DateTime dataInicio;
  final DateTime dataFim;
  final double orcamento;
  final String notas;

  Viagem({
    this.id,
    required this.destino,
    required this.dataInicio,
    required this.dataFim,
    required this.orcamento,
    this.notas = '',
  });

  // Converte para Map para salvar no SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'destino': destino,
      'dataInicio': dataInicio.toIso8601String(),
      'dataFim': dataFim.toIso8601String(),
      'orcamento': orcamento,
      'notas': notas,
    };
  }

  // Construtor Factory para criar objeto a partir do Map do Banco
  factory Viagem.fromMap(Map<String, dynamic> map) {
    return Viagem(
      id: map['id'],
      destino: map['destino'],
      dataInicio: DateTime.parse(map['dataInicio']),
      dataFim: DateTime.parse(map['dataFim']),
      orcamento: map['orcamento'],
      notas: map['notas'] ?? '',
    );
  }
}

// ==========================================
// 2. INFRASTRUCTURE (Persistência - SQLite)
// ==========================================

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('viagens.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';

    await db.execute('''
      CREATE TABLE viagens ( 
        id $idType, 
        destino $textType,
        dataInicio $textType,
        dataFim $textType,
        orcamento $realType,
        notas TEXT
      )
    ''');
  }

  Future<int> create(Viagem viagem) async {
    final db = await instance.database;
    return await db.insert('viagens', viagem.toMap());
  }

  Future<Viagem> read(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'viagens',
      columns: ['id', 'destino', 'dataInicio', 'dataFim', 'orcamento', 'notas'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Viagem.fromMap(maps.first);
    } else {
      throw Exception('ID $id não encontrado');
    }
  }

  Future<List<Viagem>> readAll() async {
    final db = await instance.database;
    final result = await db.query('viagens', orderBy: 'dataInicio ASC');
    return result.map((json) => Viagem.fromMap(json)).toList();
  }

  Future<int> update(Viagem viagem) async {
    final db = await instance.database;
    return db.update(
      'viagens',
      viagem.toMap(),
      where: 'id = ?',
      whereArgs: [viagem.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'viagens',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

// ==========================================
// 3. VIEWMODEL (Gerenciamento de Estado)
// ==========================================

/// ViewModel responsável por conectar a View ao Model/Database.
/// Usa ChangeNotifier para notificar a UI sobre mudanças.
class ViagemViewModel extends ChangeNotifier {
  List<Viagem> _viagens = [];
  bool _isLoading = false;

  List<Viagem> get viagens => _viagens;
  bool get isLoading => _isLoading;

  // Simulação de Autenticação (Mock)
  bool _isLogged = false;
  bool get isLogged => _isLogged;

  Future<bool> login(String email, String senha) async {
    _isLoading = true;
    notifyListeners();
    
    // Simula delay de rede
    await Future.delayed(const Duration(seconds: 1));
    
    if (email.isNotEmpty && senha.length >= 6) {
      _isLogged = true;
      await carregarViagens(); // Carrega dados ao logar
      _isLoading = false;
      notifyListeners();
      return true;
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  void logout() {
    _isLogged = false;
    _viagens = [];
    notifyListeners();
  }

  // CRUD Operations
  Future<void> carregarViagens() async {
    _isLoading = true;
    notifyListeners();
    try {
      _viagens = await DatabaseHelper.instance.readAll();
    } catch (e) {
      debugPrint("Erro ao carregar viagens: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> adicionarViagem(Viagem viagem) async {
    await DatabaseHelper.instance.create(viagem);
    await carregarViagens();
  }

  Future<void> atualizarViagem(Viagem viagem) async {
    await DatabaseHelper.instance.update(viagem);
    await carregarViagens();
  }

  Future<void> deletarViagem(int id) async {
    await DatabaseHelper.instance.delete(id);
    await carregarViagens();
  }
}

// ==========================================
// 4. VIEW (Interface do Usuário)
// ==========================================

void main() {
  runApp(
    // Injeção de Dependência do ViewModel
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ViagemViewModel()),
      ],
      child: const TravelApp(),
    ),
  );
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.grey[100],
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/form': (context) => const ViagemFormScreen(),
      },
    );
  }
}

// --- TELA DE LOGIN ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<ViagemViewModel>(context);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.airplanemode_active, size: 80, color: Colors.teal),
                const SizedBox(height: 20),
                const Text(
                  "Travel Planner",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.email)),
                  validator: (value) => value!.isEmpty ? 'Informe o e-mail' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passController,
                  decoration: const InputDecoration(labelText: 'Senha', prefixIcon: Icon(Icons.lock)),
                  obscureText: true,
                  validator: (value) => value!.length < 6 ? 'Mínimo 6 caracteres' : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  onPressed: vm.isLoading
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            bool success = await vm.login(_emailController.text, _passController.text);
                            if (success && mounted) {
                              Navigator.pushReplacementNamed(context, '/home');
                            } else if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Credenciais inválidas (Use senha > 6)")),
                              );
                            }
                          }
                        },
                  child: vm.isLoading
                      ? const CircularProgressIndicator()
                      : const Text("ENTRAR", style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- TELA PRINCIPAL (HOME) ---
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<ViagemViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Minhas Viagens"),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
             const UserAccountsDrawerHeader(
              accountName: Text("Usuário Teste"),
              accountEmail: Text("usuario@travel.com"),
              currentAccountPicture: CircleAvatar(child: Icon(Icons.person)),
              decoration: BoxDecoration(color: Colors.teal),
            ),
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text("Sair"),
              onTap: () {
                vm.logout();
                Navigator.pushReplacementNamed(context, '/');
              },
            )
          ],
        ),
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.viagens.isEmpty
              ? const Center(
                  child: Text(
                    "Nenhuma viagem planejada.\nToque em + para adicionar.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: vm.viagens.length,
                  itemBuilder: (context, index) {
                    final viagem = vm.viagens[index];
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal.shade100,
                          child: const Icon(Icons.location_on, color: Colors.teal),
                        ),
                        title: Text(viagem.destino, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          "${DateFormat('dd/MM/yy').format(viagem.dataInicio)} - R\$ ${viagem.orcamento.toStringAsFixed(2)}",
                        ),
                        trailing: PopupMenuButton(
                          onSelected: (value) {
                            if (value == 'edit') {
                              Navigator.pushNamed(context, '/form', arguments: viagem);
                            } else if (value == 'delete') {
                              _confirmarExclusao(context, vm, viagem.id!);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'edit', child: Text("Editar")),
                            const PopupMenuItem(value: 'delete', child: Text("Excluir", style: TextStyle(color: Colors.red))),
                          ],
                        ),
                        onTap: () {
                          // Aqui poderia ir para uma tela de detalhes completa
                          Navigator.pushNamed(context, '/form', arguments: viagem);
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/form'),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmarExclusao(BuildContext context, ViagemViewModel vm, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Excluir Viagem?"),
        content: const Text("Esta ação não pode ser desfeita."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          TextButton(
            onPressed: () {
              vm.deletarViagem(id);
              Navigator.pop(ctx);
            },
            child: const Text("Excluir", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// --- TELA DE FORMULÁRIO (Cadastro/Edição) ---
class ViagemFormScreen extends StatefulWidget {
  const ViagemFormScreen({super.key});

  @override
  State<ViagemFormScreen> createState() => _ViagemFormScreenState();
}

class _ViagemFormScreenState extends State<ViagemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _destinoController = TextEditingController();
  final _orcamentoController = TextEditingController();
  final _notasController = TextEditingController();
  
  DateTime _dataInicio = DateTime.now();
  DateTime _dataFim = DateTime.now().add(const Duration(days: 7));
  
  int? _viagemId;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      // Verifica se veio uma viagem para edição
      final route = ModalRoute.of(this.context);
      if (route != null) {
        final viagem = route.settings.arguments as Viagem?;
        if (viagem != null) {
          _viagemId = viagem.id;
          _destinoController.text = viagem.destino;
          _orcamentoController.text = viagem.orcamento.toString();
          _notasController.text = viagem.notas;
          _dataInicio = viagem.dataInicio;
          _dataFim = viagem.dataFim;
        }
      }
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _destinoController.dispose();
    _orcamentoController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _selecionarData(bool isInicio) async {
    final pickedDate = await showDatePicker(
      context: this.context,
      initialDate: isInicio ? _dataInicio : _dataFim,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (pickedDate != null && mounted) {
      setState(() {
        if (isInicio) {
          _dataInicio = pickedDate;
        } else {
          _dataFim = pickedDate;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<ViagemViewModel>(context, listen: false);
    final isEditing = _viagemId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? "Editar Viagem" : "Nova Viagem")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _destinoController,
                decoration: const InputDecoration(labelText: 'Destino', prefixIcon: Icon(Icons.map)),
                validator: (v) => v!.isEmpty ? 'Informe o destino' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text("Data Início"),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(_dataInicio)),
                      leading: const Icon(Icons.calendar_today),
                      onTap: () => _selecionarData(true),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      title: const Text("Data Fim"),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(_dataFim)),
                      leading: const Icon(Icons.event),
                      onTap: () => _selecionarData(false),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _orcamentoController,
                decoration: const InputDecoration(labelText: 'Orçamento (R\$)', prefixIcon: Icon(Icons.attach_money)),
                keyboardType: TextInputType.number,
                validator: (v) => double.tryParse(v!) == null ? 'Valor inválido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notasController,
                decoration: const InputDecoration(labelText: 'Notas / Observações', prefixIcon: Icon(Icons.note)),
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                icon: const Icon(Icons.save),
                label: const Text("SALVAR VIAGEM"),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final viagem = Viagem(
                      id: _viagemId,
                      destino: _destinoController.text,
                      dataInicio: _dataInicio,
                      dataFim: _dataFim,
                      orcamento: double.parse(_orcamentoController.text),
                      notas: _notasController.text,
                    );

                    if (isEditing) {
                      await vm.atualizarViagem(viagem);
                    } else {
                      await vm.adicionarViagem(viagem);
                    }

                    if (mounted) Navigator.pop(context);
                  }
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}