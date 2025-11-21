import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

// ==========================================
// 1. MODELS (Domínio)
// ==========================================

class User {
  final int? id;
  final String nome;
  final String email;
  final String senha;
  final int isAdmin;

  User({this.id, required this.nome, required this.email, required this.senha, this.isAdmin = 0});

  Map<String, dynamic> toMap() => {'id': id, 'nome': nome, 'email': email, 'senha': senha, 'isAdmin': isAdmin};
  factory User.fromMap(Map<String, dynamic> map) => User(
      id: map['id'], nome: map['nome'], email: map['email'], senha: map['senha'], isAdmin: map['isAdmin']);
}

class Cidade {
  final int? id;
  final String nome;
  final String siglaAeroporto;
  final String pais;

  Cidade({this.id, required this.nome, required this.siglaAeroporto, required this.pais});

  Map<String, dynamic> toMap() => {'id': id, 'nome': nome, 'siglaAeroporto': siglaAeroporto, 'pais': pais};
  factory Cidade.fromMap(Map<String, dynamic> map) => 
    Cidade(id: map['id'], nome: map['nome'], siglaAeroporto: map['siglaAeroporto'], pais: map['pais']);
}

class Voo {
  final int? id;
  final int cidadeOrigemId;
  final int cidadeDestinoId;
  final String data;
  final String horario;
  final double preco;
  final String companhia;
  final String classeVoo; // Econômica, Executiva

  // Para JOIN
  final String? nomeOrigem;
  final String? nomeDestino;
  final String? siglaOrigem;
  final String? siglaDestino;

  Voo({
    this.id,
    required this.cidadeOrigemId,
    required this.cidadeDestinoId,
    required this.data,
    required this.horario,
    required this.preco,
    required this.companhia,
    this.classeVoo = 'Econômica',
    this.nomeOrigem,
    this.nomeDestino,
    this.siglaOrigem,
    this.siglaDestino,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'cidadeOrigemId': cidadeOrigemId,
        'cidadeDestinoId': cidadeDestinoId,
        'data': data,
        'horario': horario,
        'preco': preco,
        'companhia': companhia,
        'classeVoo': classeVoo,
      };

  factory Voo.fromMap(Map<String, dynamic> map) => Voo(
        id: map['id'],
        cidadeOrigemId: map['cidadeOrigemId'],
        cidadeDestinoId: map['cidadeDestinoId'],
        data: map['data'],
        horario: map['horario'],
        preco: map['preco'],
        companhia: map['companhia'],
        classeVoo: map['classeVoo'] ?? 'Econômica',
        nomeOrigem: map['nomeOrigem'],
        nomeDestino: map['nomeDestino'],
        siglaOrigem: map['siglaOrigem'],
        siglaDestino: map['siglaDestino'],
      );
}

class Reserva {
  final int? id;
  final int userId;
  
  // Dados do Voo de IDA (armazenados diretamente)
  final String origemNome;
  final String destinoNome;
  final String dataIda;
  final String horarioIda;
  final double precoIda;
  final String companhiaIda;
  
  // Dados do Voo de VOLTA (opcionais)
  final String? dataVolta;
  final String? horarioVolta;
  final double? precoVolta;
  final String? companhiaVolta;
  
  final String dataReserva;
  final String status;

  // Campos auxiliares JOIN (para admin dashboard)
  final String? userName;

  Reserva({
    this.id,
    required this.userId,
    required this.origemNome,
    required this.destinoNome,
    required this.dataIda,
    required this.horarioIda,
    required this.precoIda,
    required this.companhiaIda,
    this.dataVolta,
    this.horarioVolta,
    this.precoVolta,
    this.companhiaVolta,
    required this.dataReserva,
    this.status = 'Confirmado',
    this.userName,
  });

  double get precoTotal => precoIda + (precoVolta ?? 0);

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'origemNome': origemNome,
        'destinoNome': destinoNome,
        'dataIda': dataIda,
        'horarioIda': horarioIda,
        'precoIda': precoIda,
        'companhiaIda': companhiaIda,
        'dataVolta': dataVolta,
        'horarioVolta': horarioVolta,
        'precoVolta': precoVolta,
        'companhiaVolta': companhiaVolta,
        'dataReserva': dataReserva,
        'status': status,
      };

  factory Reserva.fromMap(Map<String, dynamic> map) => Reserva(
        id: map['id'],
        userId: map['userId'],
        origemNome: map['origemNome'],
        destinoNome: map['destinoNome'],
        dataIda: map['dataIda'],
        horarioIda: map['horarioIda'],
        precoIda: map['precoIda'],
        companhiaIda: map['companhiaIda'],
        dataVolta: map['dataVolta'],
        horarioVolta: map['horarioVolta'],
        precoVolta: map['precoVolta'],
        companhiaVolta: map['companhiaVolta'],
        dataReserva: map['dataReserva'],
        status: map['status'],
        userName: map['userName'],
      );
}

// ==========================================
// 2. DATABASE (SQLite) - VERSÃO COMPLETA
// ==========================================

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('travel_pro_v6_mockado.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Users
    await db.execute(
        'CREATE TABLE users (id INTEGER PRIMARY KEY AUTOINCREMENT, nome TEXT, email TEXT, senha TEXT, isAdmin INTEGER)');

    // 2. Cidades (apenas para referência - voos serão mockados)
    await db.execute(
        'CREATE TABLE cidades (id INTEGER PRIMARY KEY AUTOINCREMENT, nome TEXT, siglaAeroporto TEXT, pais TEXT)');
    
    // 3. Reservas (salvamos apenas as reservas reais do usuário)
    await db.execute(
        'CREATE TABLE reservas (id INTEGER PRIMARY KEY AUTOINCREMENT, userId INTEGER, origemNome TEXT, destinoNome TEXT, dataIda TEXT, horarioIda TEXT, precoIda REAL, companhiaIda TEXT, dataVolta TEXT, horarioVolta TEXT, precoVolta REAL, companhiaVolta TEXT, dataReserva TEXT, status TEXT)');

    print("✅ Tabelas criadas: users, cidades, reservas");
    
    // === SEED DATA ===
    print("🔄 Iniciando população do banco de dados...");
    
    // Admin
    await db.insert('users', {'nome': 'Admin Master', 'email': 'admin@admin.com', 'senha': 'admin', 'isAdmin': 1});

    // 100 Cidades Brasileiras
    final cidadesBR = [
      ['São Paulo', 'GRU', 'Brasil'], ['Rio de Janeiro', 'GIG', 'Brasil'], ['Brasília', 'BSB', 'Brasil'],
      ['Salvador', 'SSA', 'Brasil'], ['Fortaleza', 'FOR', 'Brasil'], ['Belo Horizonte', 'CNF', 'Brasil'],
      ['Manaus', 'MAO', 'Brasil'], ['Curitiba', 'CWB', 'Brasil'], ['Recife', 'REC', 'Brasil'],
      ['Porto Alegre', 'POA', 'Brasil'], ['Belém', 'BEL', 'Brasil'], ['Goiânia', 'GYN', 'Brasil'],
      ['Guarulhos', 'GRU', 'Brasil'], ['Campinas', 'VCP', 'Brasil'], ['São Luís', 'SLZ', 'Brasil'],
      ['Maceió', 'MCZ', 'Brasil'], ['Natal', 'NAT', 'Brasil'], ['João Pessoa', 'JPA', 'Brasil'],
      ['Teresina', 'THE', 'Brasil'], ['Aracaju', 'AJU', 'Brasil'], ['Florianópolis', 'FLN', 'Brasil'],
      ['Vitória', 'VIX', 'Brasil'], ['Cuiabá', 'CGB', 'Brasil'], ['Campo Grande', 'CGR', 'Brasil'],
      ['Porto Velho', 'PVH', 'Brasil'], ['Rio Branco', 'RBR', 'Brasil'], ['Palmas', 'PMW', 'Brasil'],
      ['Boa Vista', 'BVB', 'Brasil'], ['Macapá', 'MCP', 'Brasil'], ['Uberlândia', 'UDI', 'Brasil'],
      ['Ribeirão Preto', 'RAO', 'Brasil'], ['Londrina', 'LDB', 'Brasil'], ['Joinville', 'JOI', 'Brasil'],
      ['Juiz de Fora', 'JDF', 'Brasil'], ['Sorocaba', 'SOD', 'Brasil'], ['Niterói', 'QNT', 'Brasil'],
      ['Santos', 'SSZ', 'Brasil'], ['São José dos Campos', 'SJK', 'Brasil'], ['Foz do Iguaçu', 'IGU', 'Brasil'],
      ['Ilhéus', 'IOS', 'Brasil'], ['Navegantes', 'NVT', 'Brasil'], ['Imperatriz', 'IMP', 'Brasil'],
      ['Cabo Frio', 'CFB', 'Brasil'], ['Maringá', 'MGF', 'Brasil'], ['Cascavel', 'CAC', 'Brasil'],
      ['Petrolina', 'PNZ', 'Brasil'], ['Juazeiro do Norte', 'JDO', 'Brasil'], ['Caruaru', 'CAU', 'Brasil'],
      ['Chapecó', 'XAP', 'Brasil'], ['Pelotas', 'PET', 'Brasil'], ['Blumenau', 'BNU', 'Brasil'],
      ['Caxias do Sul', 'CXJ', 'Brasil'], ['Campos dos Goytacazes', 'CAW', 'Brasil'], ['Piracicaba', 'QPS', 'Brasil'],
      ['Bauru', 'BAU', 'Brasil'], ['Ponta Grossa', 'PGZ', 'Brasil'], ['Várzea Grande', 'VGD', 'Brasil'],
      ['Jundiaí', 'QDV', 'Brasil'], ['Santarém', 'STM', 'Brasil'], ['Dourados', 'DOU', 'Brasil'],
      ['Montes Claros', 'MOC', 'Brasil'], ['Uberaba', 'UBA', 'Brasil'], ['Vitória da Conquista', 'VDC', 'Brasil'],
      ['Araçatuba', 'ARU', 'Brasil'], ['Presidente Prudente', 'PPB', 'Brasil'], ['Taubaté', 'QHP', 'Brasil'],
      ['Limeira', 'LIP', 'Brasil'], ['Suzano', 'SZO', 'Brasil'], ['Passo Fundo', 'PFB', 'Brasil'],
      ['Parnaíba', 'PHB', 'Brasil'], ['Mossoró', 'MVF', 'Brasil'], ['Criciúma', 'CCM', 'Brasil'],
      ['Lages', 'LAJ', 'Brasil'], ['Araraquara', 'AQA', 'Brasil'], ['Itabuna', 'ITA', 'Brasil'],
      ['Divinópolis', 'DIQ', 'Brasil'], ['Americana', 'AMA', 'Brasil'], ['Governador Valadares', 'GVR', 'Brasil'],
      ['Volta Redonda', 'VRD', 'Brasil'], ['Santa Maria', 'RIA', 'Brasil'], ['Poços de Caldas', 'POO', 'Brasil'],
      ['Sinop', 'OPS', 'Brasil'], ['Ji-Paraná', 'JPR', 'Brasil'], ['Marília', 'MII', 'Brasil'],
      ['Franca', 'FRC', 'Brasil'], ['São Carlos', 'QSC', 'Brasil'], ['Araras', 'ARS', 'Brasil'],
      ['Altamira', 'ATM', 'Brasil'], ['Parauapebas', 'CKS', 'Brasil'], ['Marabá', 'MAB', 'Brasil'],
      ['Rondonópolis', 'ROO', 'Brasil'], ['Cacoal', 'OAL', 'Brasil'],
      ['Araguaína', 'AUX', 'Brasil'], ['Guarapuava', 'GPB', 'Brasil'], ['Apucarana', 'APU', 'Brasil'],
      ['Toledo', 'TOW', 'Brasil'], ['Varginha', 'VAG', 'Brasil'], ['Pouso Alegre', 'PPY', 'Brasil'],
    ];

    // 100 Cidades Internacionais
    final cidadesINT = [
      ['Nova York', 'JFK', 'Estados Unidos'], ['Los Angeles', 'LAX', 'Estados Unidos'],
      ['Miami', 'MIA', 'Estados Unidos'], ['Orlando', 'MCO', 'Estados Unidos'],
      ['Las Vegas', 'LAS', 'Estados Unidos'], ['Chicago', 'ORD', 'Estados Unidos'],
      ['São Francisco', 'SFO', 'Estados Unidos'], ['Boston', 'BOS', 'Estados Unidos'],
      ['Washington', 'IAD', 'Estados Unidos'], ['Atlanta', 'ATL', 'Estados Unidos'],
      ['Paris', 'CDG', 'França'], ['Londres', 'LHR', 'Reino Unido'], ['Roma', 'FCO', 'Itália'],
      ['Madri', 'MAD', 'Espanha'], ['Barcelona', 'BCN', 'Espanha'], ['Lisboa', 'LIS', 'Portugal'],
      ['Amsterdã', 'AMS', 'Holanda'], ['Berlim', 'BER', 'Alemanha'], ['Frankfurt', 'FRA', 'Alemanha'],
      ['Munique', 'MUC', 'Alemanha'], ['Zurique', 'ZRH', 'Suíça'], ['Viena', 'VIE', 'Áustria'],
      ['Praga', 'PRG', 'República Tcheca'], ['Budapeste', 'BUD', 'Hungria'], ['Varsóvia', 'WAW', 'Polônia'],
      ['Atenas', 'ATH', 'Grécia'], ['Istambul', 'IST', 'Turquia'], ['Dubai', 'DXB', 'Emirados Árabes'],
      ['Abu Dhabi', 'AUH', 'Emirados Árabes'], ['Doha', 'DOH', 'Catar'], ['Riad', 'RUH', 'Arábia Saudita'],
      ['Tel Aviv', 'TLV', 'Israel'], ['Cairo', 'CAI', 'Egito'], ['Joanesburgo', 'JNB', 'África do Sul'],
      ['Cidade do Cabo', 'CPT', 'África do Sul'], ['Nairóbi', 'NBO', 'Quênia'], ['Lagos', 'LOS', 'Nigéria'],
      ['Tóquio', 'NRT', 'Japão'], ['Osaka', 'KIX', 'Japão'], ['Seul', 'ICN', 'Coreia do Sul'],
      ['Pequim', 'PEK', 'China'], ['Xangai', 'PVG', 'China'], ['Hong Kong', 'HKG', 'China'],
      ['Cingapura', 'SIN', 'Cingapura'], ['Bangkok', 'BKK', 'Tailândia'], ['Kuala Lumpur', 'KUL', 'Malásia'],
      ['Manila', 'MNL', 'Filipinas'], ['Jacarta', 'CGK', 'Indonésia'], ['Bali', 'DPS', 'Indonésia'],
      ['Sydney', 'SYD', 'Austrália'], ['Melbourne', 'MEL', 'Austrália'], ['Brisbane', 'BNE', 'Austrália'],
      ['Auckland', 'AKL', 'Nova Zelândia'], ['Buenos Aires', 'EZE', 'Argentina'], ['Santiago', 'SCL', 'Chile'],
      ['Lima', 'LIM', 'Peru'], ['Bogotá', 'BOG', 'Colômbia'], ['Cidade do México', 'MEX', 'México'],
      ['Cancún', 'CUN', 'México'], ['Havana', 'HAV', 'Cuba'], ['Toronto', 'YYZ', 'Canadá'],
      ['Vancouver', 'YVR', 'Canadá'], ['Montreal', 'YUL', 'Canadá'], ['Montevidéu', 'MVD', 'Uruguai'],
      ['Caracas', 'CCS', 'Venezuela'], ['Quito', 'UIO', 'Equador'], ['La Paz', 'LPB', 'Bolívia'],
      ['Assunção', 'ASU', 'Paraguai'], ['Panamá', 'PTY', 'Panamá'], ['San José', 'SJO', 'Costa Rica'],
      ['Cartagena', 'CTG', 'Colômbia'], ['Medellín', 'MDE', 'Colômbia'], ['Punta Cana', 'PUJ', 'Rep. Dominicana'],
      ['Nassau', 'NAS', 'Bahamas'], ['Kingston', 'KIN', 'Jamaica'], ['Bridgetown', 'BGI', 'Barbados'],
      ['Dublim', 'DUB', 'Irlanda'], ['Edimburgo', 'EDI', 'Escócia'], ['Copenhague', 'CPH', 'Dinamarca'],
      ['Estocolmo', 'ARN', 'Suécia'], ['Oslo', 'OSL', 'Noruega'], ['Helsinque', 'HEL', 'Finlândia'],
      ['Reykjavik', 'KEF', 'Islândia'], ['Milão', 'MXP', 'Itália'], ['Veneza', 'VCE', 'Itália'],
      ['Florença', 'FLR', 'Itália'], ['Nápoles', 'NAP', 'Itália'], ['Nice', 'NCE', 'França'],
      ['Lyon', 'LYS', 'França'], ['Marselha', 'MRS', 'França'], ['Bruxelas', 'BRU', 'Bélgica'],
      ['Luxemburgo', 'LUX', 'Luxemburgo'], ['Genebra', 'GVA', 'Suíça'], ['Casablanca', 'CMN', 'Marrocos'],
      ['Marrakech', 'RAK', 'Marrocos'], ['Tunis', 'TUN', 'Tunísia'], ['Acra', 'ACC', 'Gana'],
      ['Adis Abeba', 'ADD', 'Etiópia'], ['Mumbai', 'BOM', 'Índia'], ['Nova Déli', 'DEL', 'Índia'],
      ['Bangalore', 'BLR', 'Índia'], ['Colombo', 'CMB', 'Sri Lanka'], ['Hanói', 'HAN', 'Vietnã'],
    ];

    // Inserir Cidades usando Batch (mais rápido)
    var batch = db.batch();
    for (var c in cidadesBR) {
      batch.insert('cidades', {'nome': c[0], 'siglaAeroporto': c[1], 'pais': c[2]});
    }
    for (var c in cidadesINT) {
      batch.insert('cidades', {'nome': c[0], 'siglaAeroporto': c[1], 'pais': c[2]});
    }
    await batch.commit(noResult: true);

    print("✅ ${cidadesBR.length + cidadesINT.length} cidades cadastradas!");
    print("🎉 Banco de dados pronto! (Voos serão gerados sob demanda)");
  }  // CRUD Users
  Future<int> createUser(User user) async {
    final db = await instance.database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUser(String email, String senha) async {
    final db = await instance.database;
    final maps = await db.query('users', where: 'email = ? AND senha = ?', whereArgs: [email, senha]);
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  // 🎭 BUSCAR VOOS MOCKADOS (Gerados em tempo real com horários aleatórios)
  Future<List<Voo>> buscarVoos({String? origem, String? destino, String? data}) async {
    final db = await instance.database;
    
    // Buscar se as cidades existem no banco
    List<Map<String, dynamic>> cidadeOrigem = [];
    List<Map<String, dynamic>> cidadeDestino = [];

    if (origem != null && origem.isNotEmpty) {
      cidadeOrigem = await db.rawQuery('''
        SELECT * FROM cidades 
        WHERE nome LIKE ? OR siglaAeroporto LIKE ?
        LIMIT 1
      ''', ['%$origem%', '%$origem%']);
    }

    if (destino != null && destino.isNotEmpty) {
      cidadeDestino = await db.rawQuery('''
        SELECT * FROM cidades 
        WHERE nome LIKE ? OR siglaAeroporto LIKE ?
        LIMIT 1
      ''', ['%$destino%', '%$destino%']);
    }

    // Se não encontrou origem ou destino, retorna vazio
    if (cidadeOrigem.isEmpty || cidadeDestino.isEmpty) {
      return [];
    }

    // 🎭 GERAR 10 VOOS MOCKADOS COM HORÁRIOS ALEATÓRIOS
    final random = Random();
    final cias = ['Latam', 'Gol', 'Azul', 'Copa Airlines', 'American Airlines', 'Emirates', 'Air France', 'TAP'];
    
    List<Voo> voosMockados = [];
    Set<String> horariosUsados = {}; // Para não repetir horários
    
    for (int i = 0; i < 10; i++) {
      // Gerar horário único
      String horario;
      do {
        int hora = 5 + random.nextInt(18); // 05:00 a 22:59
        int minuto = random.nextInt(4) * 15; // 00, 15, 30, 45
        horario = '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';
      } while (horariosUsados.contains(horario));
      horariosUsados.add(horario);
      
      // Preço aleatório (internacional = mais caro)
      bool isInternacional = cidadeOrigem[0]['pais'] != cidadeDestino[0]['pais'];
      double precoBase = isInternacional ? 1500.0 : 500.0;
      double preco = precoBase + random.nextInt(2500).toDouble();
      
      // Classe aleatória (80% Econômica, 20% Executiva)
      String classe = random.nextInt(10) > 7 ? 'Executiva' : 'Econômica';
      if (classe == 'Executiva') {
        preco *= 2.5; // Executiva é ~2.5x mais cara
      }
      
      voosMockados.add(Voo(
        id: i + 1000, // ID fictício alto para não conflitar
        cidadeOrigemId: cidadeOrigem[0]['id'] as int,
        cidadeDestinoId: cidadeDestino[0]['id'] as int,
        data: data ?? '',
        horario: horario,
        preco: preco,
        companhia: cias[random.nextInt(cias.length)],
        classeVoo: classe,
        nomeOrigem: cidadeOrigem[0]['nome'] as String,
        siglaOrigem: cidadeOrigem[0]['siglaAeroporto'] as String,
        nomeDestino: cidadeDestino[0]['nome'] as String,
        siglaDestino: cidadeDestino[0]['siglaAeroporto'] as String,
      ));
    }
    
    // Ordenar por horário
    voosMockados.sort((a, b) => a.horario.compareTo(b.horario));
    
    return voosMockados;
  }

  // Criar Reserva
  Future<int> createReserva(Reserva reserva) async {
    final db = await instance.database;
    print("💾 Inserindo reserva no banco: ${reserva.toMap()}");
    final id = await db.insert('reservas', reserva.toMap());
    print("✅ Reserva inserida com ID: $id");
    return id;
  }

  // Buscar Reservas do Usuário (dados já estão na tabela)
  Future<List<Reserva>> getUserReservas(int userId) async {
    final db = await instance.database;
    final result = await db.query('reservas', where: 'userId = ?', whereArgs: [userId], orderBy: 'id DESC');
    return result.map((json) => Reserva.fromMap(json)).toList();
  }

  // Buscar TODAS Reservas (Admin) com nome do usuário
  Future<List<Reserva>> getAllReservas() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT r.*, u.nome as userName
      FROM reservas r
      INNER JOIN users u ON r.userId = u.id
      ORDER BY r.id DESC
    ''');
    return result.map((json) => Reserva.fromMap(json)).toList();
  }

  // Buscar Cidades (Autocomplete)
  Future<List<Cidade>> buscarCidades(String query) async {
    final db = await instance.database;
    final result = await db.query('cidades', where: 'nome LIKE ?', whereArgs: ['%$query%'], limit: 10);
    return result.map((json) => Cidade.fromMap(json)).toList();
  }

  // === ADMIN: GERENCIAR USUÁRIOS ===
  
  // Buscar todos os usuários
  Future<List<User>> getAllUsers() async {
    final db = await instance.database;
    final result = await db.query('users', orderBy: 'id ASC');
    return result.map((json) => User.fromMap(json)).toList();
  }

  // Deletar usuário
  Future<void> deleteUser(int userId) async {
    final db = await instance.database;
    await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }

  // Tornar usuário admin ou remover admin
  Future<void> toggleUserAdmin(int userId, int currentStatus) async {
    final db = await instance.database;
    int newStatus = currentStatus == 1 ? 0 : 1;
    await db.update('users', {'isAdmin': newStatus}, where: 'id = ?', whereArgs: [userId]);
  }
}

// ==========================================
// 3. VIEWMODEL (MVVM Pattern)
// ==========================================

class AppViewModel extends ChangeNotifier {
  User? _currentUser;
  List<Voo> _voosExibidos = [];
  List<Voo> _voosVolta = [];
  List<Reserva> _minhasReservas = [];
  List<Reserva> _todasReservasAdmin = [];
  List<User> _todosUsuariosAdmin = [];
  bool _isLoading = false;
  String? _dataSelecionadaIda;
  String? _dataSelecionadaVolta;

  User? get currentUser => _currentUser;
  List<Voo> get voosIda => _voosExibidos;
  List<Voo> get voosVolta => _voosVolta;
  List<Reserva> get minhasReservas => _minhasReservas;
  List<Reserva> get todasReservasAdmin => _todasReservasAdmin;
  List<User> get todosUsuariosAdmin => _todosUsuariosAdmin;
  bool get isLoading => _isLoading;
  String? get dataSelecionadaIda => _dataSelecionadaIda;
  String? get dataSelecionadaVolta => _dataSelecionadaVolta;

  Future<bool> login(String email, String senha) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 800));
    
    final user = await DatabaseHelper.instance.getUser(email, senha);
    if (user != null) {
      _currentUser = user;
      if (user.isAdmin == 1) {
        await carregarDadosAdmin();
      } else {
        await carregarDadosUsuario();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> registrar(String nome, String email, String senha) async {
    await DatabaseHelper.instance.createUser(User(nome: nome, email: email, senha: senha));
  }

  void logout() {
    _currentUser = null;
    _voosExibidos = [];
    _voosVolta = [];
    _minhasReservas = [];
    _todasReservasAdmin = [];
    notifyListeners();
  }

  // Busca de voos
  Future<void> buscarVoos({String? origem, String? destino, String? data}) async {
    _isLoading = true;
    _dataSelecionadaIda = data;
    notifyListeners();
    
    await Future.delayed(const Duration(milliseconds: 700));
    _voosExibidos = await DatabaseHelper.instance.buscarVoos(origem: origem, destino: destino, data: data);
    
    _isLoading = false;
    notifyListeners();
  }

  // Busca voos de volta (opcional)
  Future<void> buscarVoosVolta({String? origem, String? destino, String? data}) async {
    _isLoading = true;
    _dataSelecionadaVolta = data;
    notifyListeners();
    
    await Future.delayed(const Duration(milliseconds: 500));
    // Inverte origem e destino para buscar volta
    _voosVolta = await DatabaseHelper.instance.buscarVoos(origem: destino, destino: origem, data: data);
    
    _isLoading = false;
    notifyListeners();
  }

  void limparBuscaVolta() {
    _voosVolta = [];
    _dataSelecionadaVolta = null;
    notifyListeners();
  }

  // Realizar reserva (agora salva dados dos voos mockados diretamente)
  Future<void> realizarReserva({required Voo vooIda, Voo? vooVolta}) async {
    if (_currentUser == null) return;

    print("🔵 Iniciando reserva para userId: ${_currentUser!.id}");
    print("🔵 Voo IDA: ${vooIda.nomeOrigem} → ${vooIda.nomeDestino}");

    final novaReserva = Reserva(
      userId: _currentUser!.id!,
      origemNome: vooIda.nomeOrigem ?? '',
      destinoNome: vooIda.nomeDestino ?? '',
      dataIda: vooIda.data,
      horarioIda: vooIda.horario,
      precoIda: vooIda.preco,
      companhiaIda: vooIda.companhia,
      dataVolta: vooVolta?.data,
      horarioVolta: vooVolta?.horario,
      precoVolta: vooVolta?.preco,
      companhiaVolta: vooVolta?.companhia,
      dataReserva: DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()),
    );

    print("🔵 Salvando reserva no banco...");
    final reservaId = await DatabaseHelper.instance.createReserva(novaReserva);
    print("✅ Reserva salva com ID: $reservaId");
    
    print("🔵 Recarregando dados do usuário...");
    await carregarDadosUsuario();
    print("✅ Total de reservas após reload: ${_minhasReservas.length}");
    
    notifyListeners();
  }

  Future<void> carregarDadosUsuario() async {
    if (_currentUser != null) {
      print("🔵 Carregando reservas do userId: ${_currentUser!.id}");
      _minhasReservas = await DatabaseHelper.instance.getUserReservas(_currentUser!.id!);
      print("✅ ${_minhasReservas.length} reservas encontradas!");
      notifyListeners();
    }
  }

  Future<void> carregarDadosAdmin() async {
    _todasReservasAdmin = await DatabaseHelper.instance.getAllReservas();
    _todosUsuariosAdmin = await DatabaseHelper.instance.getAllUsers();
    notifyListeners();
  }

  // === ADMIN: GERENCIAR USUÁRIOS ===
  
  Future<void> removerUsuario(int userId) async {
    await DatabaseHelper.instance.deleteUser(userId);
    await carregarDadosAdmin();
  }

  Future<void> toggleAdminUsuario(int userId, int currentStatus) async {
    await DatabaseHelper.instance.toggleUserAdmin(userId, currentStatus);
    await carregarDadosAdmin();
  }
}

// ==========================================
// 4. UI / TELAS
// ==========================================

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AppViewModel())],
      child: const TravelApp(),
    ),
  );
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '123 Viagens Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const UserHomeScreen(),
        '/admin': (context) => const AdminDashboardScreen(),
      },
    );
  }
}

// --- TELA DE LOGIN ---
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final vm = Provider.of<AppViewModel>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade700, Colors.blue.shade400],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.flight_takeoff, size: 80, color: Colors.blue.shade700),
                    const SizedBox(height: 15),
                    const Text("Travel Planner", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const Text("Sua viagem dos sonhos começa aqui", style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 30),
                    TextField(
                      controller: emailCtrl,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(Icons.email),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        prefixIcon: const Icon(Icons.lock),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 25),
                    vm.isLoading
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () async {
                              bool ok = await vm.login(emailCtrl.text, passCtrl.text);
                              if (ok && context.mounted) {
                                if (vm.currentUser!.isAdmin == 1) {
                                  Navigator.pushReplacementNamed(context, '/admin');
                                } else {
                                  Navigator.pushReplacementNamed(context, '/home');
                                }
                              } else if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Email ou senha incorretos!"), backgroundColor: Colors.red),
                                );
                              }
                            },
                            child: const Text("ACESSAR SISTEMA", style: TextStyle(fontSize: 16)),
                          ),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/register'),
                      child: const Text("Criar nova conta"),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- TELA DE REGISTRO ---
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nomeCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final vm = Provider.of<AppViewModel>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text("Criar Conta"), backgroundColor: Colors.blue.shade700, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            TextField(
              controller: nomeCtrl,
              decoration: InputDecoration(
                labelText: 'Nome Completo',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: emailCtrl,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Senha',
                prefixIcon: const Icon(Icons.lock),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (nomeCtrl.text.isEmpty || emailCtrl.text.isEmpty || passCtrl.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Preencha todos os campos!"), backgroundColor: Colors.red),
                  );
                  return;
                }
                
                await vm.registrar(nomeCtrl.text, emailCtrl.text, passCtrl.text);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("✅ Conta criada! Faça login."), backgroundColor: Colors.green),
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text("CRIAR CONTA", style: TextStyle(fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }
}

// --- HOME DO USUÁRIO ---
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _index = 0;
  final _origemCtrl = TextEditingController();
  final _destinoCtrl = TextEditingController();
  final _dataIdaCtrl = TextEditingController();
  final _dataVoltaCtrl = TextEditingController();
  bool _somenteIda = false;
  Voo? _vooIdaSelecionado;
  Voo? _vooVoltaSelecionado;

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<AppViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? "Buscar Voos" : "Minhas Reservas"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              vm.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          )
        ],
      ),
      body: _index == 0 ? _buildSearchTab(context, vm) : _buildMyTripsTab(vm),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Buscar'),
          BottomNavigationBarItem(icon: Icon(Icons.airplane_ticket), label: 'Minhas Reservas'),
        ],
      ),
    );
  }

  Widget _buildSearchTab(BuildContext context, AppViewModel vm) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Card de Busca
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Para onde vamos?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _origemCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.flight_takeoff, color: Colors.blue),
                      labelText: 'Origem',
                      hintText: 'Ex: São Paulo, Rio de Janeiro...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _destinoCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.flight_land, color: Colors.green),
                      labelText: 'Destino',
                      hintText: 'Ex: Paris, Orlando, Tóquio...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _dataIdaCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.calendar_today),
                      labelText: 'Data de Ida',
                      hintText: 'dd/MM/yyyy',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        _dataIdaCtrl.text = DateFormat('dd/MM/yyyy').format(picked);
                      }
                    },
                    readOnly: true,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Checkbox(
                        value: _somenteIda,
                        onChanged: (val) {
                          setState(() {
                            _somenteIda = val ?? false;
                            if (_somenteIda) {
                              _dataVoltaCtrl.clear();
                              vm.limparBuscaVolta();
                            }
                          });
                        },
                      ),
                      const Text("Somente Ida"),
                    ],
                  ),
                  if (!_somenteIda) ...[
                    TextField(
                      controller: _dataVoltaCtrl,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.calendar_today),
                        labelText: 'Data de Volta',
                        hintText: 'dd/MM/yyyy',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onTap: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          _dataVoltaCtrl.text = DateFormat('dd/MM/yyyy').format(picked);
                        }
                      },
                      readOnly: true,
                    ),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.search),
                    label: const Text("BUSCAR VOOS", style: TextStyle(fontSize: 16)),
                    onPressed: () {
                      if (_origemCtrl.text.isEmpty || _destinoCtrl.text.isEmpty || _dataIdaCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Preencha Origem, Destino e Data de Ida!"), backgroundColor: Colors.orange),
                        );
                        return;
                      }
                      
                      vm.buscarVoos(origem: _origemCtrl.text, destino: _destinoCtrl.text, data: _dataIdaCtrl.text);
                      
                      if (!_somenteIda && _dataVoltaCtrl.text.isNotEmpty) {
                        vm.buscarVoosVolta(origem: _origemCtrl.text, destino: _destinoCtrl.text, data: _dataVoltaCtrl.text);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          
          // Resultados da Busca
          if (vm.isLoading) 
            const Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            )
          else if (vm.voosIda.isEmpty && vm.dataSelecionadaIda != null)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text("Nenhum voo encontrado para esta rota/data.", style: TextStyle(fontSize: 16)),
            )
          else if (vm.voosIda.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text("✈️ Voos de Ida", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: vm.voosIda.length > 20 ? 20 : vm.voosIda.length,
              itemBuilder: (ctx, index) => _buildVooCard(context, vm.voosIda[index], vm, isIda: true),
            ),
            
            if (vm.voosVolta.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text("🔄 Voos de Volta", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: vm.voosVolta.length > 20 ? 20 : vm.voosVolta.length,
                itemBuilder: (ctx, index) => _buildVooCard(context, vm.voosVolta[index], vm, isIda: false),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildVooCard(BuildContext context, Voo voo, AppViewModel vm, {required bool isIda}) {
    Color ciaColor = _getCompanhiaColor(voo.companhia);
    bool selecionado = isIda ? _vooIdaSelecionado?.id == voo.id : _vooVoltaSelecionado?.id == voo.id;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: selecionado ? 6 : 2,
      color: selecionado ? Colors.green.shade50 : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: selecionado ? BorderSide(color: Colors.green.shade700, width: 2) : BorderSide.none,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: ciaColor,
          child: Icon(Icons.flight, color: Colors.white),
        ),
        title: Text(
          "${voo.nomeOrigem} (${voo.siglaOrigem}) → ${voo.nomeDestino} (${voo.siglaDestino})",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text("${voo.companhia} • ${voo.classeVoo}"),
            Text("📅 ${voo.data} às ${voo.horario}", style: const TextStyle(fontSize: 12)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "R\$ ${voo.preco.toStringAsFixed(0)}",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green.shade700),
            ),
            const SizedBox(height: 4),
            Text(selecionado ? "✓ Selecionado" : "Selecionar", style: TextStyle(fontSize: 11, color: selecionado ? Colors.green : Colors.blue)),
          ],
        ),
        onTap: () {
          setState(() {
            if (isIda) {
              _vooIdaSelecionado = voo;
            } else {
              _vooVoltaSelecionado = voo;
            }
          });

          // Se tiver ida selecionada E for somente ida OU tiver ida+volta, mostra botão de compra
          if (_vooIdaSelecionado != null && (_somenteIda || _vooVoltaSelecionado != null)) {
            _mostrarResumoCompra(context, vm);
          }
        },
      ),
    );
  }

  void _mostrarResumoCompra(BuildContext context, AppViewModel vm) {
    double total = (_vooIdaSelecionado?.preco ?? 0) + (_vooVoltaSelecionado?.preco ?? 0);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmar Reserva"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("🛫 Ida: ${_vooIdaSelecionado!.nomeOrigem} → ${_vooIdaSelecionado!.nomeDestino}"),
            Text("   ${_vooIdaSelecionado!.data} às ${_vooIdaSelecionado!.horario}"),
            Text("   ${_vooIdaSelecionado!.companhia} - R\$ ${_vooIdaSelecionado!.preco.toStringAsFixed(2)}"),
            
            if (_vooVoltaSelecionado != null) ...[
              const Divider(),
              Text("🛬 Volta: ${_vooVoltaSelecionado!.nomeOrigem} → ${_vooVoltaSelecionado!.nomeDestino}"),
              Text("   ${_vooVoltaSelecionado!.data} às ${_vooVoltaSelecionado!.horario}"),
              Text("   ${_vooVoltaSelecionado!.companhia} - R\$ ${_vooVoltaSelecionado!.preco.toStringAsFixed(2)}"),
            ],
            
            const Divider(),
            Text("💰 TOTAL: R\$ ${total.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              Navigator.pop(ctx);
              await vm.realizarReserva(vooIda: _vooIdaSelecionado!, vooVolta: _vooVoltaSelecionado);
              
              if (mounted) {
                setState(() {
                  _vooIdaSelecionado = null;
                  _vooVoltaSelecionado = null;
                });
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("✅ Reserva Confirmada! Veja em 'Minhas Reservas'."),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text("CONFIRMAR COMPRA"),
          )
        ],
      ),
    );
  }

  Widget _buildMyTripsTab(AppViewModel vm) {
    if (vm.minhasReservas.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.airplane_ticket_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 20),
            Text("Você ainda não fez reservas.", style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: vm.minhasReservas.length,
      itemBuilder: (context, index) {
        final res = vm.minhasReservas[index];
        return Card(
          color: Colors.green.shade50,
          margin: const EdgeInsets.symmetric(vertical: 6),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(Icons.check_circle, color: Colors.white),
            ),
            title: Text("${res.origemNome} → ${res.destinoNome}", style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${res.dataIda} às ${res.horarioIda} - ${res.companhiaIda}\nReservado em: ${res.dataReserva} | Status: ${res.status}"),
            trailing: Text("R\$ ${res.precoTotal.toStringAsFixed(0)}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  Color _getCompanhiaColor(String cia) {
    switch (cia.toLowerCase()) {
      case 'latam': return Colors.red;
      case 'gol': return Colors.orange;
      case 'azul': return Colors.blue;
      case 'emirates': return Colors.red.shade900;
      case 'air france': return Colors.blue.shade900;
      default: return Colors.grey;
    }
  }
}

// --- PAINEL ADMIN ---
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<AppViewModel>(context);
    Future.microtask(() => vm.carregarDadosAdmin());

    double totalVendas = vm.todasReservasAdmin.fold(0.0, (sum, item) => sum + item.precoTotal);
    int totalReservas = vm.todasReservasAdmin.length;
    int totalUsuarios = vm.todosUsuariosAdmin.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Painel Administrativo"),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              vm.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          indicatorColor: Colors.orange,
          tabs: const [
            Tab(icon: Icon(Icons.receipt_long), text: "Reservas"),
            Tab(icon: Icon(Icons.people), text: "Usuários"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: RESERVAS
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(child: _metricCard("Reservas", "$totalReservas", Colors.orange, Icons.airplane_ticket)),
                    const SizedBox(width: 12),
                    Expanded(child: _metricCard("Receita", "R\$ ${totalVendas.toStringAsFixed(0)}", Colors.green, Icons.attach_money)),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text("📊 Últimas Reservas", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              Expanded(
                child: vm.todasReservasAdmin.isEmpty
                    ? const Center(child: Text("Nenhuma reserva realizada ainda."))
                    : ListView.builder(
                        itemCount: vm.todasReservasAdmin.length,
                        itemBuilder: (context, index) {
                          final res = vm.todasReservasAdmin[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue.shade700,
                                child: Text(res.userName != null ? res.userName![0].toUpperCase() : "?", style: const TextStyle(color: Colors.white)),
                              ),
                              title: Text("${res.userName} → ${res.destinoNome}"),
                              subtitle: Text("${res.origemNome} | ${res.dataIda} ${res.horarioIda} (${res.companhiaIda})"),
                              trailing: Text(
                                "R\$ ${res.precoTotal.toStringAsFixed(0)}",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green.shade700),
                              ),
                            ),
                          );
                        },
                      ),
              )
            ],
          ),

          // TAB 2: USUÁRIOS
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: _metricCard("Total de Usuários", "$totalUsuarios", Colors.blue, Icons.people),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text("👥 Gerenciar Usuários", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              Expanded(
                child: vm.todosUsuariosAdmin.isEmpty
                    ? const Center(child: Text("Nenhum usuário cadastrado."))
                    : ListView.builder(
                        itemCount: vm.todosUsuariosAdmin.length,
                        itemBuilder: (context, index) {
                          final user = vm.todosUsuariosAdmin[index];
                          bool isAdmin = user.isAdmin == 1;
                          
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isAdmin ? Colors.red.shade700 : Colors.blue.shade700,
                                child: Icon(
                                  isAdmin ? Icons.admin_panel_settings : Icons.person,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(user.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                "${user.email}\n${isAdmin ? '👑 Administrador' : '👤 Usuário Comum'}",
                                style: TextStyle(color: isAdmin ? Colors.red.shade700 : Colors.grey.shade600),
                              ),
                              isThreeLine: true,
                              trailing: PopupMenuButton(
                                icon: const Icon(Icons.more_vert),
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    child: Row(
                                      children: [
                                        Icon(isAdmin ? Icons.person : Icons.admin_panel_settings, size: 20),
                                        const SizedBox(width: 8),
                                        Text(isAdmin ? "Remover Admin" : "Tornar Admin"),
                                      ],
                                    ),
                                    onTap: () {
                                      Future.delayed(Duration.zero, () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: Text(isAdmin ? "Remover Admin?" : "Tornar Admin?"),
                                            content: Text(
                                              isAdmin 
                                                ? "Deseja remover privilégios de administrador de ${user.nome}?"
                                                : "Deseja tornar ${user.nome} um administrador?"
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(ctx),
                                                child: const Text("CANCELAR"),
                                              ),
                                              ElevatedButton(
                                                onPressed: () {
                                                  vm.toggleAdminUsuario(user.id!, user.isAdmin);
                                                  Navigator.pop(ctx);
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text(isAdmin ? "Admin removido!" : "Admin adicionado!"),
                                                      backgroundColor: Colors.green,
                                                    ),
                                                  );
                                                },
                                                child: const Text("CONFIRMAR"),
                                              ),
                                            ],
                                          ),
                                        );
                                      });
                                    },
                                  ),
                                  PopupMenuItem(
                                    child: const Row(
                                      children: [
                                        Icon(Icons.delete, color: Colors.red, size: 20),
                                        SizedBox(width: 8),
                                        Text("Deletar Usuário", style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                    onTap: () {
                                      Future.delayed(Duration.zero, () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text("Deletar Usuário?"),
                                            content: Text("Deseja realmente deletar ${user.nome}? Esta ação não pode ser desfeita!"),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(ctx),
                                                child: const Text("CANCELAR"),
                                              ),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                                onPressed: () {
                                                  vm.removerUsuario(user.id!);
                                                  Navigator.pop(ctx);
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(
                                                      content: Text("Usuário deletado!"),
                                                      backgroundColor: Colors.red,
                                                    ),
                                                  );
                                                },
                                                child: const Text("DELETAR"),
                                              ),
                                            ],
                                          ),
                                        );
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }
}